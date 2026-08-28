// 会话草稿存取(web conversation 草稿对齐):
// - web 按 sessionId 存 localStorage(key `dsh.conversation.chat.<sid>`),
//   只存文本;每次输入即写;挂载时 seed 恢复;发送成功 commit 后清空。
// - App 侧:内存 Map(sessionId→草稿文本)+ 防抖整体落盘
//   `~/.singleman/drafts.json`(形状 {"version":1,"drafts":{sid:text}})。
// - 附件/队列开关等不入草稿(web 同款:只存文本)。
//
// 会话删除功能落地时需调用 remove(sessionId) 清理对应草稿
// (对齐 web pruneStoreScope —— 会话删除时清 localStorage 的草稿 key)。
//
// 持久化布局照抄 DeviceNameStore:overridePath 优先(测试)→ HOME/.singleman
// → path_provider 兜底;读写失败静默(不阻断会话)。
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// 条目上限:超限按最后写入时间淘汰最旧(Map 迭代序维护,不引入 LRU 结构)。
const int kDraftMaxEntries = 500;

/// 防抖窗口:输入停顿后整体写盘一次。
const Duration kDraftFlushDebounce = Duration(milliseconds: 600);

class DraftStore {
  DraftStore({
    String? overridePath,
    this.maxEntries = kDraftMaxEntries,
    this.debounce = kDraftFlushDebounce,
  }) : _overridePath = overridePath;

  final String? _overridePath;
  File? _resolved;

  final int maxEntries;

  /// 防抖窗口(测试可注入短窗)。
  final Duration debounce;

  /// 插入序即最后写入序(重写 = 删除再插入);迭代首个 = 最旧。
  final Map<String, String> _drafts = <String, String>{};
  Timer? _flushTimer;
  Future<void>? _lastPersist;

  Future<File> _file() async {
    final resolved = _resolved;
    if (resolved != null) return resolved;

    final overridePath = _overridePath;
    if (overridePath != null) {
      final file = File(overridePath);
      _resolved = file;
      return file;
    }

    final home = Platform.environment['HOME'];
    if (home != null && home.isNotEmpty) {
      final directory = Directory('$home/.singleman');
      await directory.create(recursive: true);
      final file = File('${directory.path}/drafts.json');
      _resolved = file;
      return file;
    }

    File file;
    try {
      final support = await getApplicationSupportDirectory();
      await support.create(recursive: true);
      file = File('${support.path}/drafts.json');
    } on Object {
      file = File('drafts.json');
    }
    _resolved = file;
    return file;
  }

  /// 装载:读失败/损坏静默重置为空(草稿是尽力而为的便利功能)。
  Future<void> load() async {
    try {
      final f = await _file();
      if (!await f.exists()) return;
      final decoded = jsonDecode(await f.readAsString());
      if (decoded is! Map) return;
      final drafts = decoded['drafts'];
      if (drafts is! Map) return;
      _drafts.clear();
      drafts.forEach((key, value) {
        if (key is String && value is String && value.trim().isNotEmpty) {
          _drafts[key] = value;
        }
      });
      // 超限裁剪(保最新)。
      while (_drafts.length > maxEntries) {
        _drafts.remove(_drafts.keys.first);
      }
    } on Object {
      // 读失败/损坏 → 静默重置为空。
      _drafts.clear();
    }
  }

  /// 读草稿;空/白串规范为 null(未存过同款)。
  String? read(String sessionId) {
    final v = _drafts[sessionId];
    if (v == null || v.trim().isEmpty) return null;
    return v;
  }

  bool contains(String sessionId) => read(sessionId) != null;

  /// 写草稿:trim 后为空 → 移除该 key;值未变化 no-op;变更后重置防抖
  /// 计时器,到点整体写盘。发送清空/命令菜单回填都走 controller 变更 →
  /// 单一写路径(空串规范为移除 = 发送成功即清草稿)。
  void write(String sessionId, String text) {
    if (text.trim().isEmpty) {
      if (_drafts.remove(sessionId) != null) {
        _scheduleFlush();
      }
      return;
    }
    if (_drafts[sessionId] == text) return;
    _drafts.remove(sessionId);
    _drafts[sessionId] = text;
    while (_drafts.length > maxEntries) {
      _drafts.remove(_drafts.keys.first);
    }
    _scheduleFlush();
  }

  /// 移除并立即落盘(会话删除清理入口;见文件头注释)。
  void remove(String sessionId) {
    if (_drafts.remove(sessionId) == null) return;
    _flushTimer?.cancel();
    _flushTimer = null;
    _lastPersist = _persist();
  }

  void _scheduleFlush() {
    _flushTimer?.cancel();
    _flushTimer = Timer(debounce, () {
      _flushTimer = null;
      _lastPersist = _persist();
    });
  }

  Future<void> _persist() async {
    try {
      final f = await _file();
      final encoded = jsonEncode(<String, dynamic>{
        'version': 1,
        'drafts': _drafts,
      });
      await f.writeAsString(encoded);
    } on Object {
      // 持久化失败静默(下次启动丢草稿可接受)。
    }
  }

  /// 测试钩子:最近一次落盘 future(null = 从未写过;不抛错,_persist 内部
  /// 已吞异常,settled 即写盘完成或已静默失败)。
  @visibleForTesting
  Future<void>? get lastPersistForTest => _lastPersist;

  /// 测试钩子:取消防抖计时器不落盘(widget 测试收尾清 pending timer 用;
  /// 生产代码不调用)。
  @visibleForTesting
  void cancelPendingFlushForTest() {
    _flushTimer?.cancel();
    _flushTimer = null;
  }

  /// 测试钩子:立即冲刷(取消防抖计时器直接落盘;生产代码不调用)。
  @visibleForTesting
  Future<void> flushForTest() async {
    _flushTimer?.cancel();
    _flushTimer = null;
    _lastPersist = _persist();
    await _lastPersist;
  }
}
