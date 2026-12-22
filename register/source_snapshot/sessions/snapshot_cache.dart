// 本地快照缓存(stale-while-revalidate 显示垫层)。
//
// 设计一句话:网络永远是唯一权威,缓存只垫显示/提速 —— 水合只灌
// 「尚未被网络落地的 store」(store 侧守卫标志),任何代际 ready 仍走
// 全量对账(session.list + workspace baseline + follow 快照 seq 去重合并),
// 缓存永远没有机会覆盖网络。
//
// 缓存范围:只存事实性数据(会话列表/投影 overlay/工作区/事件日志尾巴);
// 交互态(审批/问答/队列/jobs)绝不缓存 —— 陈旧审批卡是操作 hazards。
//
// 持久化:按主机键隔离的 `~/.singleman/cache/snapshot-<key>.json`
// (key = 活动 HostBook 条目 id 或 loopback 常量;文件名 = 净化前缀 +
// FNV-1a 32 位指纹);临时文件 + rename 原子写;损坏/超 TTL 静默回退。
// 写路径:store 公开流当脏信号 → 防抖整体写盘(拉取式序列化,单一事实
// 源在 store);AppLifecycle paused/hidden 强制冲刷(main.dart _LifecycleHost)。
//
// 持久化布局照抄 DraftStore:overrideDirectory 优先(测试)→
// HOME/.singleman/cache → path_provider 兜底;读写失败静默。
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'package:singleman/sessions/session_store.dart';
import 'package:singleman/sessions/workspace_store.dart';

/// 防抖窗口:流式事件高频落地,写盘合并到停顿后一次。
const Duration kSnapshotFlushDebounce = Duration(seconds: 2);

/// 水合 TTL:超过即当无缓存(防远古快照闪现;反正随后会被网络对账覆盖)。
const Duration kSnapshotTtl = Duration(days: 7);

/// 信封版本(形状演进时递增,旧文件静默作废)。
const int kSnapshotEnvelopeVersion = 1;

class SnapshotCache {
  SnapshotCache({
    String? overrideDirectory,
    this.debounce = kSnapshotFlushDebounce,
    this.ttl = kSnapshotTtl,
  }) : _overrideDirectory = overrideDirectory;

  final String? _overrideDirectory;

  /// 防抖窗口(测试可注入短窗)。
  final Duration debounce;

  /// 水合有效期(测试可注入)。
  final Duration ttl;

  Directory? _resolvedDir;
  String? _hostKey;
  SessionStore? _sessions;
  WorkspaceStore? _workspaces;
  String? Function()? _selectionProvider;
  final List<StreamSubscription<void>> _subs = <StreamSubscription<void>>[];
  Timer? _flushTimer;
  Future<void>? _lastPersist;
  bool _dirty = false;
  String? _restoredSelection;

  /// 绑定一代的 store:先水合(网络未落地窗口),再挂脏信号。
  /// 整代重装(切主机/重配对)时重新 bind 即可 —— 旧订阅自动取消。
  ///
  /// 返回缓存里恢复出的选中会话 id(null = 无);调用方按需 select。
  /// 水合被 store 守卫拒绝(网络先到)时仍返回选择 id —— 选择是纯 UI
  /// 状态,对着活数据恢复安全。
  Future<String?> bind({
    required String hostKey,
    required SessionStore sessions,
    required WorkspaceStore workspaces,
    String? Function()? selectionProvider,
  }) async {
    for (final sub in _subs) {
      await sub.cancel();
    }
    _subs.clear();
    _flushTimer?.cancel();
    _flushTimer = null;
    _dirty = false;
    _hostKey = hostKey;
    _sessions = sessions;
    _workspaces = workspaces;
    _selectionProvider = selectionProvider;

    String? restored;
    try {
      final payload = await _readPayload(hostKey);
      if (payload != null) {
        final sessionsSection = payload['sessions'];
        if (sessionsSection is Map<String, dynamic>) {
          sessions.hydrateFromCache(sessionsSection);
        }
        final workspacesSection = payload['workspaces'];
        if (workspacesSection is Map<String, dynamic>) {
          workspaces.hydrateFromCache(workspacesSection);
        }
        final selected = payload['selectedSessionId'];
        if (selected is String && selected.isNotEmpty) restored = selected;
      }
    } on Object {
      // 读失败/损坏 → 当无缓存冷启(网络对账会补齐)。
    }
    _restoredSelection = restored;

    _subs.add(sessions.summaries.listen((_) => _markDirty()));
    _subs.add(sessions.logActivity.listen((_) => _markDirty()));
    _subs.add(workspaces.workspaces.listen((_) => _markDirty()));
    _subs.add(workspaces.archivedSessionIds.listen((_) => _markDirty()));
    return restored;
  }

  /// 当前绑定(未绑定 = 无持久化对象)。
  String? get hostKey => _hostKey;

  /// 最近一次水合恢复出的选择(bind 后可读;测试/接线用)。
  String? get restoredSelection => _restoredSelection;

  void _markDirty() {
    if (_sessions == null || _workspaces == null) return;
    _dirty = true;
    _flushTimer?.cancel();
    _flushTimer = Timer(debounce, () {
      _flushTimer = null;
      _lastPersist = _persist();
    });
  }

  Future<void> _persist() async {
    final sessions = _sessions;
    final workspaces = _workspaces;
    final hostKey = _hostKey;
    if (sessions == null || workspaces == null || hostKey == null) return;
    try {
      final file = await _resolveFile(hostKey);
      final selected = _selectionProvider?.call();
      final encoded = jsonEncode(<String, dynamic>{
        'version': kSnapshotEnvelopeVersion,
        'savedAt': DateTime.now().millisecondsSinceEpoch,
        'sessions': sessions.snapshotForCache(),
        'workspaces': workspaces.snapshotForCache(),
        if (selected != null && selected.isNotEmpty) 'selectedSessionId': selected,
      });
      // 原子写:先落临时文件再 rename —— 本文件比 drafts 大一个量级,
      // 进程中途被杀的撕裂写会让整份缓存报废。
      final tmp = File('${file.path}.tmp');
      await tmp.writeAsString(encoded, flush: true);
      await tmp.rename(file.path);
      _dirty = false;
    } on Object {
      // 写失败静默(缓存是尽力而为的垫层)。
    }
  }

  /// 强制冲刷(AppLifecycle paused/hidden):取消防抖立即写盘。
  /// 无条件写 —— 选择 id 等字段不走脏信号,退后台是最后的可靠窗口。
  void flush() {
    if (_sessions == null || _hostKey == null) return;
    _flushTimer?.cancel();
    _flushTimer = null;
    _lastPersist = _persist();
  }

  Future<void> dispose() async {
    for (final sub in _subs) {
      await sub.cancel();
    }
    _subs.clear();
    _flushTimer?.cancel();
    _flushTimer = null;
    _sessions = null;
    _workspaces = null;
    _selectionProvider = null;
    _hostKey = null;
  }

  Future<Map<String, dynamic>?> _readPayload(String hostKey) async {
    final file = await _resolveFile(hostKey);
    if (!await file.exists()) return null;
    final decoded = jsonDecode(await file.readAsString());
    if (decoded is! Map<String, dynamic>) return null;
    if (decoded['version'] is! int ||
        decoded['version'] != kSnapshotEnvelopeVersion) {
      return null;
    }
    final savedAt = decoded['savedAt'];
    if (savedAt is! num) return null;
    final age = DateTime.now().millisecondsSinceEpoch - savedAt.toInt();
    if (age < 0 || age > ttl.inMilliseconds) return null;
    return decoded;
  }

  Future<Directory> _resolveDir() async {
    final resolved = _resolvedDir;
    if (resolved != null) return resolved;
    final override = _overrideDirectory;
    Directory dir;
    if (override != null) {
      dir = Directory(override);
    } else {
      final home = Platform.environment['HOME'];
      if (home != null && home.isNotEmpty) {
        dir = Directory('$home/.singleman/cache');
      } else {
        try {
          final support = await getApplicationSupportDirectory();
          dir = Directory('${support.path}/cache');
        } on Object {
          dir = Directory('snapshot-cache');
        }
      }
    }
    await dir.create(recursive: true);
    _resolvedDir = dir;
    return dir;
  }

  Future<File> _resolveFile(String hostKey) async {
    final dir = await _resolveDir();
    return File('${dir.path}/snapshot-${_fsKey(hostKey)}.json');
  }

  /// 文件系统安全键:净化前缀(可读)+ FNV-1a 32 位指纹(防净化碰撞)。
  /// 主机条目 id 是复合键(gateway + `#hostRef`),含 `/` `:` `#` 不能直接当文件名。
  String _fsKey(String hostKey) {
    final sanitized = hostKey.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    final prefix = sanitized.length > 24 ? sanitized.substring(0, 24) : sanitized;
    final hash = _fnv1a32(hostKey).toRadixString(16).padLeft(8, '0');
    return '$prefix-$hash';
  }

  static int _fnv1a32(String s) {
    var h = 0x811c9dc5;
    for (final byte in utf8.encode(s)) {
      h ^= byte;
      h = (h * 0x01000193) & 0xFFFFFFFF;
    }
    return h;
  }

  /// 测试钩子:最近一次落盘 future(内部已吞异常,settled 即完成或已静默失败)。
  @visibleForTesting
  Future<void>? get lastPersistForTest => _lastPersist;

  /// 测试钩子:取消防抖计时器不落盘(测试收尾清 pending timer 用)。
  @visibleForTesting
  void cancelPendingFlushForTest() {
    _flushTimer?.cancel();
    _flushTimer = null;
  }

  /// 测试钩子:立即冲刷(取消防抖直接落盘)。
  @visibleForTesting
  Future<void> flushForTest() async {
    _flushTimer?.cancel();
    _flushTimer = null;
    _lastPersist = _persist();
    await _lastPersist;
  }

  /// 测试钩子:解析某主机的缓存文件路径(断言文件内容/隔离性用)。
  @visibleForTesting
  Future<File> fileForTest(String hostKey) => _resolveFile(hostKey);

  /// 测试钩子:主机键 → 文件名段(多主机隔离断言用)。
  @visibleForTesting
  String fsKeyForTest(String hostKey) => _fsKey(hostKey);

  /// 测试钩子:当前脏标记(防抖窗口内为 true)。
  @visibleForTesting
  bool get dirtyForTest => _dirty;
}
