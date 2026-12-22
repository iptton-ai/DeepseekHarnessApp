// SessionStore — M2 会话领域状态。
//
// 职责(PLAN M2 / DSH-PROTOCOL §5;dsh 0.1.2-alpha 形态):
// - 代际 ready → 全量重取 session.list(无 since 续传,重连=重开流+重取)
// - 历史首页 = session/follow 快照(开流即得初始窗口 + cursor/hasMore);
//   更早页 = session/page HTTP(throughSeq 取 follow 快照 cursor)
// - follow 追加事件按 seq 去重合并(重连重放安全;代际翻转重开 follow)
// - session/projection 高 seq 覆盖低 seq;api-session/* 折叠 running/增删
// - 多客户端折叠:api-session/added → 新会话即时入列(web 端新建的手机
//   可见);api-session/removed → 普通会话移出、subagent 只折 running;
//   api-session/activity → 摘要 updatedAt 推进(旧形态由 mux user/message
//   事件推导;alpha 有专门广播,且覆盖未打开会话)
// - session.prompt(mode:queue)上行(带 requestId;alpha 必填,队列项回带)
//
// 上层(UI)只消费广播流,不碰 wire。
import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'package:singleman/connection/alpha_wire.dart';
import 'package:singleman/connection/api_client.dart';
import 'package:singleman/sessions/attachments.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

/// blank 会话复用判定(web connectWorkspace 语义对齐):
/// 点「新会话」落在某工作区时,先扫描复用已有 blank 会话 ——
/// 四条件:summary.blank && summary.cwd === workspace.path &&
/// workspace.sessionIds.includes(summary.id) && !archivedIds 包含。
/// 命中返回第一个 id(草稿按 sessionId 跟随,天然带回);workspace
/// null(未分组)→ 不复用,由调用方 session.create。
String? reusableBlankId({
  required List<SessionSummary> sessions,
  required WorkspaceView? workspace,
  required Set<String> archivedIds,
}) {
  if (workspace == null) return null;
  for (final s in sessions) {
    if (!s.blank) continue;
    if (s.cwd != workspace.path) continue;
    if (!workspace.sessionIds.contains(s.sessionId)) continue;
    if (archivedIds.contains(s.sessionId)) continue;
    return s.sessionId;
  }
  return null;
}

/// 单个会话的事件日志与投影。
class SessionLog {
  SessionLog(this.sessionId);

  final String sessionId;
  final List<SessionEvent> _events = <SessionEvent>[];
  final Set<int> _seenSeqs = <int>{};
  final Map<String, dynamic> projections = <String, dynamic>{};
  int projectionWatermark = -1;

  /// 最近触碰时间(epoch ms;快照缓存 LRU 排序键:事件追加/投影更新都算)。
  int lastTouchMs = DateTime.now().millisecondsSinceEpoch;

  final StreamController<List<SessionEvent>> _eventsController =
      StreamController<List<SessionEvent>>.broadcast();

  /// 当前日志快照(seq 升序)。
  List<SessionEvent> get events => List<SessionEvent>.unmodifiable(_events);

  /// 日志变更流(追加/去重后)。
  Stream<List<SessionEvent>> get eventStream => _eventsController.stream;

  int get lastSeq => _events.isEmpty ? -1 : _events.last.seq;

  /// 按 seq 去重追加;重连后的重放帧天然安全。返回是否真的追加。
  bool append(SessionEvent event) {
    if (_seenSeqs.contains(event.seq)) return false;
    _seenSeqs.add(event.seq);
    var insertAt = _events.length;
    while (insertAt > 0 && _events[insertAt - 1].seq > event.seq) {
      insertAt -= 1;
    }
    _events.insert(insertAt, event);
    lastTouchMs = DateTime.now().millisecondsSinceEpoch;
    if (!_eventsController.isClosed) {
      _eventsController.add(List<SessionEvent>.unmodifiable(_events));
    }
    return true;
  }

  /// 批量追加(历史页装载用):seq 去重后**只发一次**广播。
  /// 逐条 append 会造成 O(n²) 的全列表复制 + 每条一次全屏 rebuild
  /// (启动装载风暴的根因之一,见 PROGRESS 性能回写)。
  int appendAll(Iterable<SessionEvent> events) {
    var added = 0;
    for (final event in events) {
      if (_seenSeqs.contains(event.seq)) continue;
      _seenSeqs.add(event.seq);
      var insertAt = _events.length;
      while (insertAt > 0 && _events[insertAt - 1].seq > event.seq) {
        insertAt -= 1;
      }
      _events.insert(insertAt, event);
      added += 1;
    }
    if (added > 0) {
      lastTouchMs = DateTime.now().millisecondsSinceEpoch;
      if (!_eventsController.isClosed) {
        _eventsController.add(List<SessionEvent>.unmodifiable(_events));
      }
    }
    return added;
  }

  /// 已装载的最早 seq(loadOlder 的 beforeSeq 锚点)。
  int? get earliestLoadedSeq => _events.isEmpty ? null : _events.first.seq;

  /// 某 seq 是否已装载(缺口回填的衔接判定;与 earliest 无关 ——
  /// 日志可因缓存/翻页持有低于缺口的更早事件)。
  bool containsSeq(int seq) => _seenSeqs.contains(seq);

  /// 服务端还有更早的历史(loadHistory 尾页 hasMore 回填;loadOlder 消费)。
  bool hasOlder = false;

  /// follow 快照回带的服务端日志游标(session/page 的 throughSeq 锚点;
  /// -1 = 未知,page 请求用大哨兵替代)。
  int cursor = -1;

  /// 投影单元覆盖:高 seq 赢,低 seq/同 seq 丢弃。
  void applyProjection(String key, dynamic value, int seq) {
    if (seq < projectionWatermark) return;
    projectionWatermark = seq;
    projections[key] = value;
    lastTouchMs = DateTime.now().millisecondsSinceEpoch;
  }

  Future<void> dispose() => _eventsController.close();
}

/// UI 依赖的窄视图(便于 widget 测试用假实现注入,不碰 socket)。
abstract class SessionStoreView {
  Stream<List<SessionSummary>> get summaries;
  List<SessionSummary> get currentSummaries;
  SessionLog logFor(String sessionId);

  /// 拉取某会话的历史尾页(默认 50 条;性能契约见实现)。
  /// 实现必须幂等安全(重复调用靠 seq 去重)。
  Future<void> loadHistory(String sessionId);

  /// 向前补一页更早历史(无更早时 no-op)。
  Future<void> loadOlder(String sessionId);

  /// 从 atSeq 锚点分叉子会话,返回子会话 id(web 消息操作区「分叉」)。
  Future<String> fork(String sessionId, {int? atSeq});
}

class SessionStore implements SessionStoreView {
  SessionStore({
    required this.api,
    required this.connection,
    this.snapshotTimeout = const Duration(seconds: 20),
  }) {
    _summariesController = StreamController<List<SessionSummary>>.broadcast();
    _logActivityController = StreamController<void>.broadcast();
  }

  /// follow 快照等待上限(默认 20s;测试可注入缩短)。流活着但宿主
  /// 不回快照时装载不能永久悬挂 —— 超时折 ApiTimeout,交由调用方的
  /// 重试循环/错误横幅收口。
  final Duration snapshotTimeout;

  final ApiClient api;
  final ConnectionController connection;

  late final StreamController<List<SessionSummary>> _summariesController;
  late final StreamController<void> _logActivityController;
  final Map<String, SessionLog> _logs = <String, SessionLog>{};
  List<SessionSummary> _summaries = <SessionSummary>[];

  /// 网络侧是否已落地过权威数据(session.list 成功)。
  /// 快照缓存的水合守卫:真数据先到,缓存整体作废(见 hydrateFromCache)。
  bool _networkSeeded = false;

  // 会话投影 overlay(复刻 rc.6 web ProjectionValueStore):
  // host 是唯一计算点(title 的 fallback=首条用户消息前 N 词、LLM 摘要
  // 均在 host 侧落成 session/title 事件),客户端只收整值 ——
  // session/list 行内基线、session/history 尾页块、session/projection 推送
  // 帧、rename 回执四路汇入,单一规则「高 seq 覆盖低 seq」。
  // 侧栏读摘要流,不读懒注册的日志 —— 没有这层 overlay,标题永远停在
  // list 快照(回落 cwd 目录名),fallback→LLM 摘要的演进不可见。
  final Map<String, Map<String, dynamic>> _projectionValues =
      <String, Map<String, dynamic>>{};
  final Map<String, Map<String, int>> _projectionSeqs =
      <String, Map<String, int>>{};
  StreamSubscription<ConnectionSnapshot>? _snapshotsSub;
  StreamSubscription<MuxFrame>? _muxSub;
  StreamSubscription<HostFrame>? _hostSub;
  StreamSubscription<AlphaActivity>? _activitySub;
  int _lastReadyGeneration = 0;
  bool _started = false;
  int listCalls = 0;

  // ── session/follow 流(每打开的日志一条;代际翻转重开)────────────────
  final Map<String, AlphaStreamHandle<AlphaFollowFrame>> _follows = {};
  final Map<String, StreamSubscription<AlphaFollowFrame>> _followSubs = {};

  /// follow 流意外终止(快照已到后 end/error)的自愈重开:按会话退避。
  /// 此前 onDone/onError 只处理「快照前终止」的等待者,快照后终止静默 ——
  /// 流死了日志永远停更,mux 却活着(网关 ping 照常),上层毫无感知
  /// (2026-12-16 手机端「消息不更新」实锤)。
  final Map<String, int> _followReopenAttempts = {};
  final Map<String, Timer> _followReopenTimers = {};
  final Map<String, int?> _followMaxMessages = {};
  int _requestSeq = 0;

  /// 会话列表快照流。
  Stream<List<SessionSummary>> get summaries => _summariesController.stream;

  /// 日志活动流(本地快照缓存的脏信号:事件落地/投影覆盖)。
  /// 载荷无意义,事件计数即「有东西可持久化」;摘要列表变化走
  /// [summaries] 流,不在这里重复。
  Stream<void> get logActivity => _logActivityController.stream;

  void _touchLogActivity() {
    if (!_logActivityController.isClosed) _logActivityController.add(null);
  }

  /// 当前快照。
  /// 当前快照(已合并投影 overlay;title 等键为最新值)。
  List<SessionSummary> get currentSummaries =>
      List<SessionSummary>.unmodifiable(_projectedSummaries(_summaries));

  /// 取(或建)某会话的日志。
  SessionLog logFor(String sessionId) =>
      _logs.putIfAbsent(sessionId, () => SessionLog(sessionId));

  void start() {
    if (_started) return;
    _started = true;
    _snapshotsSub = connection.snapshots.listen((snap) {
      if (!_disposed &&
          snap.phase == ConnectionPhase.ready &&
          snap.generation > _lastReadyGeneration) {
        _lastReadyGeneration = snap.generation;
        // 重连=全量重取(无 since);已积累的事件日志靠 seq 去重保留。
        unawaited(
          refresh().catchError((Object e) {
            // dispose 竞态下的连接取消不外泄(refresh 由下一次代际重试)。
          }),
        );
        _reopenFollows();
      }
    });
    _muxSub = connection.muxFrames.listen(_onMuxFrame);
    _hostSub = connection.hostFrames.listen(_onHostFrame);
    _activitySub = connection.activity.listen((a) {
      if (!_disposed) _bumpActivity(a.sessionId, a.updatedAt);
    });
    final current = connection.current;
    if (current != null &&
        current.phase == ConnectionPhase.ready &&
        current.generation > _lastReadyGeneration) {
      _lastReadyGeneration = current.generation;
      // 后台一致性拉取:失败静默(下一次代际 ready 重试),但不得成为
      // zone 未处理异步错误。
      unawaited(refresh().catchError((Object _) {}));
      _reopenFollows();
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    await _snapshotsSub?.cancel();
    await _muxSub?.cancel();
    await _hostSub?.cancel();
    await _activitySub?.cancel();
    for (final sub in _followSubs.values) {
      await sub.cancel();
    }
    for (final handle in _follows.values) {
      unawaited(handle.cancel());
    }
    _followSubs.clear();
    _follows.clear();
    for (final t in _followReopenTimers.values) {
      t.cancel();
    }
    _followReopenTimers.clear();
    for (final log in _logs.values) {
      await log.dispose();
    }
    await _summariesController.close();
    await _logActivityController.close();
  }

  bool _disposed = false;

  /// 投影单键落地(高 seq 覆盖低 seq;低/等 seq 丢弃,重放帧零副作用)。
  /// 返回是否有键值更新(调用方据此决定是否重发摘要流)。
  bool _applyProjectionValue(
    String sessionId,
    String key,
    dynamic value,
    int seq,
  ) {
    final seqs = _projectionSeqs.putIfAbsent(sessionId, () => <String, int>{});
    if ((seqs[key] ?? -1) >= seq) return false;
    seqs[key] = seq;
    _projectionValues.putIfAbsent(sessionId, () => <String, dynamic>{})[key] =
        value;
    return true;
  }

  /// 把 overlay 合并进摘要列表(仅重建有新键值的行;无 overlay 原样返回)。
  List<SessionSummary> _projectedSummaries(List<SessionSummary> items) {
    if (_projectionValues.isEmpty) return items;
    return [for (final s in items) _mergeOne(s)];
  }

  SessionSummary _mergeOne(SessionSummary s) {
    final overlay = _projectionValues[s.sessionId];
    if (overlay == null || overlay.isEmpty) return s;
    final seqs = _projectionSeqs[s.sessionId] ?? const <String, int>{};
    final base = s.projections?.values ?? const <String, dynamic>{};
    // overlay 即读路径(web ProjectionValueStore 语义):refresh 已把行内
    // 块 per-key 应用进 overlay(此后 overlay seq >= 块水位),推送帧只在
    // 更高 seq 时改写 —— 因此 overlay 键无条件胜出行块值。列表块是
    // 「部分基线」(冷缓存只带 version-matching 键;活体实测 rc.6 host
    // 的 list 行可带 6+ 键但唯独缺 title,且 asOfSeq 很高),缺席的键
    // 不能凭块级水位清掉已收到的 title —— 那正是「标题变回目录名」
    // 的根因:块 asOfSeq(= 各键最低水位或日志尾)高于 overlay title
    // seq 时,旧门槛判据把 title 丢掉,显示回落 cwd 目录名。
    final merged = <String, dynamic>{...base, ...overlay};
    var asOf = s.projections?.asOfSeq ?? -1;
    for (final entry in overlay.entries) {
      final seq = seqs[entry.key] ?? -1;
      if (seq > asOf) asOf = seq;
    }
    return SessionSummary(
      sessionId: s.sessionId,
      updatedAt: s.updatedAt,
      running: s.running,
      blank: s.blank,
      parentSessionId: s.parentSessionId,
      origin: s.origin,
      cwd: s.cwd,
      agentPreset: s.agentPreset,
      projections: SessionProjectionsBlock(asOfSeq: asOf, values: merged),
    );
  }

  /// 重发摘要流(投影/状态帧后调用,侧栏即时更新)。
  void _emitSummaries() {
    if (_summariesController.isClosed) return;
    _summariesController.add(
      List<SessionSummary>.unmodifiable(_projectedSummaries(_summaries)),
    );
  }

  // ── 本地快照缓存(冷启动显示垫层;网络永远是唯一权威) ────────────────
  //
  // 水合只灌「网络尚未落地的 store」(_networkSeeded 守卫);任何代际 ready
  // 的全量对账逻辑不变 —— 缓存垫显示,网络收敛一致性。事件走 appendAll
  // seq 去重,网络快照后到也幂等。

  /// 缓存日志条目上限(LRU 取最近触碰的 N 个会话)。
  static const int kCacheMaxLogs = 8;

  /// 每会话缓存的事件条数上限(只保尾巴;更早历史打开时照常翻页)。
  static const int kCacheMaxEventsPerLog = 200;

  /// 水合本地快照(形状见 [snapshotForCache])。返回是否注入。
  ///
  /// 单条损坏(事件/摘要)跳过不炸整份;日志 metadata(cursor/hasOlder/
  /// watermark/projections)只在该日志仍纯净(网络从未装载过)时采纳 ——
  /// 事件本身随时可并(去重幂等)。
  bool hydrateFromCache(Map<String, dynamic> json) {
    if (_disposed || _networkSeeded) return false;
    try {
      final summaries = <SessionSummary>[];
      final rawSummaries = json['summaries'];
      if (rawSummaries is List) {
        for (final item in rawSummaries) {
          if (item is! Map<String, dynamic>) continue;
          try {
            summaries.add(SessionSummary.fromJson(item));
          } on Object {
            // 单条损坏跳过(缓存是尽力而为的垫层)。
          }
        }
      }
      final overlayValues = <String, Map<String, dynamic>>{};
      final rawValues = json['projectionValues'];
      if (rawValues is Map<String, dynamic>) {
        rawValues.forEach((sessionId, keys) {
          if (keys is Map<String, dynamic>) overlayValues[sessionId] = keys;
        });
      }
      final overlaySeqs = <String, Map<String, int>>{};
      final rawSeqs = json['projectionSeqs'];
      if (rawSeqs is Map<String, dynamic>) {
        rawSeqs.forEach((sessionId, keys) {
          if (keys is! Map<String, dynamic>) return;
          final seqs = <String, int>{};
          keys.forEach((key, value) {
            if (value is num) seqs[key] = value.toInt();
          });
          overlaySeqs[sessionId] = seqs;
        });
      }
      final rawLogs = json['logs'];
      if (rawLogs is List) {
        for (final entry in rawLogs) {
          if (entry is! Map<String, dynamic>) continue;
          final sessionId = entry['sessionId'];
          if (sessionId is! String || sessionId.isEmpty) continue;
          final log = logFor(sessionId);
          final pristine =
              log.events.isEmpty && log.cursor < 0 && !log.hasOlder;
          final events = <SessionEvent>[];
          final rawEvents = entry['events'];
          if (rawEvents is List) {
            for (final raw in rawEvents) {
              if (raw is! Map<String, dynamic>) continue;
              try {
                events.add(SessionEvent.fromJson(raw));
              } on Object {
                // 单条损坏跳过。
              }
            }
          }
          log.appendAll(events);
          if (pristine) {
            final cursor = entry['cursor'];
            if (cursor is num && cursor.toInt() >= 0)
              log.cursor = cursor.toInt();
            final hasOlder = entry['hasOlder'];
            if (hasOlder is bool) log.hasOlder = hasOlder;
            final watermark = entry['projectionWatermark'];
            if (watermark is num &&
                watermark.toInt() > log.projectionWatermark) {
              log.projectionWatermark = watermark.toInt();
            }
            final projections = entry['projections'];
            if (projections is Map<String, dynamic>) {
              log.projections.addAll(projections);
            }
          }
        }
      }
      _summaries = summaries;
      _projectionValues.clear();
      _projectionValues.addAll(overlayValues);
      _projectionSeqs.clear();
      _projectionSeqs.addAll(overlaySeqs);
      _emitSummaries();
      return true;
    } on Object {
      // 形状意外 → 当无缓存(网络对账会补齐)。
      return false;
    }
  }

  /// 序列化当前状态供快照缓存落盘(拉取式:flush 时调用,单一事实源在
  /// 本 store)。摘要取合并投影后的视图,overlay 两张表原样带出 ——
  /// 恢复后侧栏标题等键立即可见,不必等会话被打开重新 seed。
  Map<String, dynamic> snapshotForCache() {
    final logs = _logs.values.toList()
      ..sort((a, b) => b.lastTouchMs.compareTo(a.lastTouchMs));
    return <String, dynamic>{
      'summaries': [for (final s in currentSummaries) s.toJson()],
      'projectionValues': _projectionValues,
      'projectionSeqs': _projectionSeqs,
      'logs': [
        for (final log in logs.take(kCacheMaxLogs))
          <String, dynamic>{
            'sessionId': log.sessionId,
            'events': [
              // 只保尾巴:earliestLoadedSeq 锚点随截断前移,loadOlder 照常。
              for (final e in log.events.skip(
                max(0, log.events.length - kCacheMaxEventsPerLog),
              ))
                e.toJson(),
            ],
            'cursor': log.cursor,
            'hasOlder': log.hasOlder,
            'projectionWatermark': log.projectionWatermark,
            'projections': log.projections,
          },
      ],
    };
  }

  /// 全量重取会话列表。
  ///
  /// 并发合并(web manager listInflight 同构):同一时刻只允许一个
  /// session.list 在飞,后续调用共享同一次往返 —— 两个并发响应乱序
  /// 落地时,陈旧快照会把已应用的新状态整体盖回去。
  Future<void> refresh() {
    if (_disposed) return Future<void>.value();
    return _refreshInFlight ??= _doRefresh();
  }

  Future<void>? _refreshInFlight;

  /// 拉取期间到达的变更帧缓存(响应落地后按序重放;web listMutations)。
  List<void Function()> _pendingMutations = <void Function()>[];

  /// 变更帧在拉取在飞时登记重放(HTTP 响应慢于 WS 帧时,快照里是旧值;
  /// 不重放会把已折叠的变更覆盖回去 —— running=false 已到却被快照里的
  /// true 盖回,侧栏 loading 永久卡死,即用户实报 bug)。
  void _recordMutation(void Function() replay) {
    if (_refreshInFlight != null) _pendingMutations.add(replay);
  }

  Future<void> _doRefresh() async {
    try {
      final value = await api.call(
        RpcMethods.sessionList,
        <String, dynamic>{},
        parse: SessionListValue.fromJson,
      );
      if (_disposed) return;
      _summaries = value.items;
      _networkSeeded = true;
      // 行内投影基线 seed 进 overlay(冷会话的持久化缓存行,可能滞后但不错;
      // asOfSeq 标明多旧),再由 overlay 统一投影回摘要。
      final alive = <String>{};
      for (final s in _summaries) {
        alive.add(s.sessionId);
        final block = s.projections;
        if (block == null) continue;
        for (final key in block.values.keys) {
          _applyProjectionValue(
            s.sessionId,
            key,
            block.values[key],
            block.asOfSeq,
          );
        }
      }
      // 已消失会话的 overlay 行回收(防长期增长)。
      _projectionValues.removeWhere((id, _) => !alive.contains(id));
      _projectionSeqs.removeWhere((id, _) => !alive.contains(id));
      // 基线落地 → 重放拉取期间到达的变更。先清在飞标记:重放的折叠
      // 会再过 _recordMutation,不得二次登记(否则自增殖)。
      _refreshInFlight = null;
      final pending = _pendingMutations;
      _pendingMutations = <void Function()>[];
      for (final replay in pending) {
        replay();
      }
      _emitSummaries();
      listCalls += 1;
      // 懒注册:不预建日志 —— 会话在 UI 打开(logFor/loadHistory)时才登记;
      // 已存在日志靠 seq 去重天然保留(重连重取安全)。
    } catch (_) {
      // 失败的拉取不落地基线:本轮登记的变更无需重放 —— 帧到达时的直接
      // 折叠已生效,下一次拉取的快照比它们新(web:失败拉取的
      // listMutations 作废;跨拉取重放反而会用陈旧值覆盖新快照)。
      _pendingMutations = <void Function()>[];
      rethrow;
    } finally {
      _refreshInFlight = null;
    }
  }

  /// 装载历史尾页(beforeSeq 缺席 = 最新 50 条,附带 projections 水位快照)。
  ///
  /// 性能契约(2026-08-15 回写):默认只拉一页 —— 启动/切会话必须首屏快;
  /// 更早历史走 [loadOlder](轨迹页「加载更早」/未来聊天窗向上翻页)。
  /// full: true 保留取全量语义(无 lib 内调用方,冒烟/调试用)。
  @override
  Future<void> loadHistory(
    String sessionId, {
    int? maxMessages,
    bool full = false,
  }) async {
    maxMessages ??= 50;
    final log = logFor(sessionId);
    var hasMore = await _fetchPage(sessionId, log, maxMessages: maxMessages);
    while (full && hasMore) {
      final earliest = log.earliestLoadedSeq;
      if (earliest == null) break;
      hasMore = await _fetchPage(
        sessionId,
        log,
        maxMessages: maxMessages,
        beforeSeq: earliest,
      );
    }
  }

  /// 向前补一页(轨迹「加载更早」;幂等:无更早时 no-op)。
  @override
  Future<void> loadOlder(String sessionId, {int? maxMessages}) async {
    final log = logFor(sessionId);
    final earliest = log.earliestLoadedSeq;
    if (!log.hasOlder || earliest == null) return;
    await _fetchPage(
      sessionId,
      log,
      maxMessages: maxMessages ?? 50,
      beforeSeq: earliest,
    );
  }

  /// session.history 单次尝试的时限。历史装载走主机事件日志回放,大日志/
  /// 冷启动时可能超过 30s 默认 unary 超时(实测 ApiTimeout 即此因),放宽到 45s。
  static const Duration _kHistoryTimeout = Duration(seconds: 45);

  /// 瞬时故障(超时/载波)自动重试次数(含首次共 3 次)与退避间隔。
  /// 业务错误(RpcBusinessError,如 session-not-found)不重试,直接上抛。
  static const int _kHistoryAttempts = 3;
  static const List<Duration> _kHistoryBackoff = [
    Duration(milliseconds: 500),
    Duration(milliseconds: 1500),
  ];

  /// 拉单页并落地;返回服务端 hasMore(空页视作无更多)。
  /// 超时/载波故障自动退避重试,重试耗尽抛最后错误(调用方决定提示与
  /// 手动重试入口 —— 见 ChatViewModel.retryHistory)。
  ///
  /// alpha 形态:首页(beforeSeq 缺席)= session/follow 快照(开流即得
  /// 初始窗口,顺带 cursor);更早页 = session/page HTTP(throughSeq =
  /// follow cursor)。首页窗口与既有日志尾巴之间出现中段缺口时自动
  /// 回填(见 [_backfillAfterWindow])。
  Future<bool> _fetchPage(
    String sessionId,
    SessionLog log, {
    required int maxMessages,
    int? beforeSeq,
  }) async {
    if (beforeSeq == null) {
      // follow 依赖活代际(远程经 WS);连接未就绪(桌面直连裸 ApiClient /
      // 代际重建窗口)回落 HTTP 首页 —— cursor 未知时 page 不带 throughSeq
      // (0.3.0 起可选,宿主取日志尾;见 [_fetchHttpPage])。
      if (connection.current?.phase != ConnectionPhase.ready) {
        final result = await _fetchHttpPage(
          sessionId,
          log,
          maxMessages: maxMessages,
        );
        return result.hasMore;
      }
      return _fetchFirstPageViaFollow(sessionId, log, maxMessages: maxMessages);
    }
    final result = await _fetchHttpPage(
      sessionId,
      log,
      maxMessages: maxMessages,
      beforeSeq: beforeSeq,
    );
    return result.hasMore;
  }

  /// 缺口回填页数上限:防病态序列(宿主日志异常/谎报 hasMore)导致
  /// 回填循环失控。
  static const int _kGapFillMaxPages = 20;

  /// 首页窗口头与既有日志尾巴之间的中段缺口回填。
  ///
  /// 场景:断线/冷启动窗口期间新事件超过快照窗口(maxMessages)时,
  /// 窗口头部与本地已装载尾巴之间出现空洞 —— seq 去重只处理重叠,
  /// 不补中段(存量隐患:热重连期间 >50 事件即永远缺洞;快照缓存
  /// 放大了触发面)。
  ///
  /// 衔接判定 = 既有尾巴的下一格([SessionLog.containsSeq]),不能用
  /// earliestLoadedSeq —— 缓存/翻页可持有低于缺口的更早事件,会让
  /// 「已衔接」误判。锚点推进 = 上一页的窗口头(而非全局 earliest,
  /// 同因)。失败/页数上限静默(缺口保留,loadOlder 手动路径不受影响)。
  Future<void> _backfillAfterWindow(
    String sessionId,
    SessionLog log, {
    required int? windowHead,
    required int priorTail,
  }) async {
    if (windowHead == null || priorTail < 0 || windowHead <= priorTail + 1) {
      return;
    }
    try {
      var anchor = windowHead;
      for (var page = 0; page < _kGapFillMaxPages; page++) {
        if (log.containsSeq(priorTail + 1)) return;
        final result = await _fetchHttpPage(
          sessionId,
          log,
          maxMessages: 50,
          beforeSeq: anchor,
        );
        if (!result.hasMore) return;
        final next = result.windowHead;
        if (next == null || next >= anchor) return; // 无进展,防死循环
        anchor = next;
      }
    } on Object {
      // 回填失败静默:主装载路径已完成,缺口由 loadOlder 兜底。
    }
  }

  /// HTTP session/page 单次尝试循环(首页回落与 loadOlder 共用)。
  /// HTTP session/page 单次尝试循环(首页回落、loadOlder 与缺口回填共用)。
  ///
  /// 返回 hasMore + 本页窗口头(页内最小 seq;缺口回填的锚点推进用)。
  /// 首页(beforeSeq 缺席)落地后自动做缺口检查:窗口头 vs 既有尾巴。
  Future<({bool hasMore, int? windowHead})> _fetchHttpPage(
    String sessionId,
    SessionLog log, {
    required int maxMessages,
    int? beforeSeq,
  }) async {
    final payload = <String, dynamic>{
      'sessionId': sessionId,
      // throughSeq = follow 快照回带的日志游标(切面锚点)。dsh 0.3.0-rc.2
      // 起该字段可选:cursor 未知时**省略**(宿主取当前日志尾)—— 旧做法发
      // 大哨兵 1<<40 只对测试假主机成立,真宿主校验 cut ≤ cursor 会拒
      // (活体实锤:gateway/bad-request「history cut … exceeds …」)。
      if (log.cursor > 0) 'throughSeq': log.cursor,
      'maxMessages': maxMessages,
      if (beforeSeq != null) 'beforeSeq': beforeSeq,
    };
    Object? lastError;
    for (var attempt = 0; attempt < _kHistoryAttempts; attempt++) {
      try {
        final value = await api.call(
          RpcMethods.sessionHistory,
          payload,
          parse: SessionHistoryValue.fromJson,
          timeout: _kHistoryTimeout,
        );
        // 首页(beforeSeq 缺席)才做缺口检查:窗口头 vs 既有尾巴。
        final priorTail = beforeSeq == null ? log.lastSeq : -1;
        final entries = value.events;
        final pageHead = entries.isEmpty
            ? null
            : entries.map((e) => e.event.seq).reduce(min);
        if (log.appendAll([for (final entry in entries) entry.event]) > 0) {
          _touchLogActivity();
        }
        final block = value.projections;
        var overlayChanged = false;
        if (block != null) {
          for (final key in block.values.keys) {
            log.projections[key] = block.values[key];
            // 尾页投影块同样 seed overlay(web installWindow → store.seed):
            // 打开一个冷会话,其侧栏行标题随即对齐持久化缓存值。
            if (_applyProjectionValue(
              sessionId,
              key,
              block.values[key],
              block.asOfSeq,
            )) {
              overlayChanged = true;
            }
          }
          // 尾页块是「全量基线」(host 侧所有已注册投影键的一致切面,
          // 与 list 行的部分基线不同):块中缺席且 seq 不高于切面的
          // overlay 键 = 该能力在切面处已缺席,清除防幻影键
          // (web seed 的 clear 分支);更新的推送帧(seq > 切面)保留。
          final valuesMap = _projectionValues[sessionId];
          final seqsMap = _projectionSeqs[sessionId];
          if (valuesMap != null && seqsMap != null) {
            final dead = <String>[
              for (final key in valuesMap.keys)
                if (!block.values.containsKey(key) &&
                    (seqsMap[key] ?? -1) <= block.asOfSeq)
                  key,
            ];
            for (final key in dead) {
              valuesMap.remove(key);
              seqsMap.remove(key);
              overlayChanged = true;
            }
          }
          if (block.asOfSeq > log.projectionWatermark) {
            log.projectionWatermark = block.asOfSeq;
          }
        }
        if (overlayChanged) _emitSummaries();
        log.hasOlder = value.hasMore && value.events.isNotEmpty;
        if (beforeSeq == null && pageHead != null) {
          await _backfillAfterWindow(
            sessionId,
            log,
            windowHead: pageHead,
            priorTail: priorTail,
          );
        }
        return (hasMore: log.hasOlder, windowHead: pageHead);
      } on ApiTimeout catch (e) {
        lastError = e;
      } on CarrierError catch (e) {
        lastError = e;
      }
      if (attempt < _kHistoryAttempts - 1) {
        await Future<void>.delayed(_kHistoryBackoff[attempt]);
      }
    }
    throw lastError!;
  }

  /// 首页 = follow 快照。开流(或复用已开流)等第一帧 snapshot:
  /// 记录 cursor、追加记录、seed 投影;事件帧由常驻订阅持续合并。
  Future<bool> _fetchFirstPageViaFollow(
    String sessionId,
    SessionLog log, {
    required int maxMessages,
  }) async {
    Object? lastError;
    for (var attempt = 0; attempt < _kHistoryAttempts; attempt++) {
      try {
        // 快照的 records 追加与缺口回填已收敛在 _openFollow 监听器
        // (单一追加路径);waiter 在回填完成后才放行,这里只消费
        // cursor/projections/hasMore。
        final snapshot = await _awaitFollowSnapshot(
          sessionId,
          log,
          maxMessages: maxMessages,
        );
        log.cursor = snapshot.cursor;
        final block = snapshot.projections;
        if (block != null) {
          final asOf = block['asOfSeq'];
          final values = block['values'];
          if (asOf is num && values is Map<String, dynamic>) {
            var overlayChanged = false;
            values.forEach((key, v) {
              log.projections[key] = v;
              if (_applyProjectionValue(sessionId, key, v, asOf.toInt())) {
                overlayChanged = true;
              }
            });
            // 快照块与旧尾页块同为「全量基线」:块中缺席且 seq 不高于切面的
            // overlay 键 = 该能力在切面处已缺席,清除防幻影键;更新的
            // 推送帧(seq > 切面)保留。
            final valuesMap = _projectionValues[sessionId];
            final seqsMap = _projectionSeqs[sessionId];
            if (valuesMap != null && seqsMap != null) {
              final dead = <String>[
                for (final key in valuesMap.keys)
                  if (!values.containsKey(key) &&
                      (seqsMap[key] ?? -1) <= asOf.toInt())
                    key,
              ];
              for (final key in dead) {
                valuesMap.remove(key);
                seqsMap.remove(key);
                overlayChanged = true;
              }
            }
            if (asOf.toInt() > log.projectionWatermark) {
              log.projectionWatermark = asOf.toInt();
            }
            if (overlayChanged) _emitSummaries();
          }
        }
        log.hasOlder = snapshot.hasMore && snapshot.records.isNotEmpty;
        return log.hasOlder;
      } on ApiTimeout catch (e) {
        lastError = e;
      } on CarrierError catch (e) {
        lastError = e;
      }
      if (attempt < _kHistoryAttempts - 1) {
        await Future<void>.delayed(_kHistoryBackoff[attempt]);
      }
    }
    throw lastError!;
  }

  /// 开/复用 follow 并等首个 snapshot。在飞等待者共享(并发首页装载);
  /// 已开流(快照已被消费)则重开一条取新快照。
  ///
  /// 带超时:流活着但宿主不回快照(半死连接/宿主挂起)时不能永久悬挂
  /// —— 超时折 ApiTimeout 进调用方重试循环,并摘除本等待者(否则下
  /// 一次装载会共享到这个永不完成的 completer,永远挂着)。
  Future<AlphaFollowSnapshot> _awaitFollowSnapshot(
    String sessionId,
    SessionLog log, {
    int? maxMessages,
  }) async {
    final pending = _snapshotWaiters[sessionId];
    if (pending != null) return pending.future;
    if (_follows.containsKey(sessionId)) {
      // 先关旧再开新:unawaited 交错会把新等待者/新订阅连带清掉。
      await _closeFollow(sessionId);
    }
    _openFollow(sessionId, maxMessages: maxMessages);
    final completer = Completer<AlphaFollowSnapshot>();
    _snapshotWaiters[sessionId] = completer;
    try {
      return await completer.future.timeout(
        snapshotTimeout,
        onTimeout: () =>
            throw ApiTimeout('session/follow snapshot', snapshotTimeout),
      );
    } finally {
      if (identical(_snapshotWaiters[sessionId], completer)) {
        _snapshotWaiters.remove(sessionId);
      }
    }
  }

  final Map<String, Completer<AlphaFollowSnapshot>> _snapshotWaiters = {};

  /// 开流并常驻订阅。快照处理收敛在监听器(单一追加路径):
  /// - records 立即 appendAll(seq 去重,装载路径/重开路径共用;
  ///   此前重开路径只更新 cursor 丢弃 records —— 断线期间落在快照
  ///   窗口里的事件整体丢失,存量隐患);
  /// - 窗口头与既有尾巴有缺口时自动回填([_backfillAfterWindow]);
  /// - 装载等待者(_awaitFollowSnapshot)等回填完成才放行 ——
  ///   loadHistory 返回即已连续。
  AlphaStreamHandle<AlphaFollowFrame> _openFollow(
    String sessionId, {
    int? maxMessages,
  }) {
    final handle = connection.openFollow(sessionId, maxMessages: maxMessages);
    _follows[sessionId] = handle;
    _followMaxMessages[sessionId] = maxMessages;
    _followReopenTimers.remove(sessionId)?.cancel();
    _followSubs[sessionId]?.cancel();
    _followSubs[sessionId] = handle.frames.listen(
      (frame) {
        if (_disposed) return;
        if (frame is AlphaFollowSnapshot) {
          _followReopenAttempts.remove(sessionId);
          final waiter = _snapshotWaiters.remove(sessionId);
          final log = logFor(sessionId);
          log.cursor = frame.cursor;
          final priorTail = log.lastSeq;
          final windowHead = frame.records.isEmpty
              ? null
              : frame.records.map((e) => e.seq).reduce(min);
          if (log.appendAll(frame.records) > 0) {
            _touchLogActivity();
          }
          final settled = _backfillAfterWindow(
            sessionId,
            log,
            windowHead: windowHead,
            priorTail: priorTail,
          );
          if (waiter != null && !waiter.isCompleted) {
            settled.whenComplete(() {
              if (!waiter.isCompleted) waiter.complete(frame);
            });
          }
        }
        // AlphaFollowEvent:控制器已合成 mux 帧,_onMuxFrame 投递日志。
      },
      onError: (Object e) {
        final waiter = _snapshotWaiters.remove(sessionId);
        if (waiter != null && !waiter.isCompleted) {
          waiter.completeError(_followError(e));
        }
        _onFollowGone(sessionId, handle, 'error: $e');
      },
      onDone: () {
        final waiter = _snapshotWaiters.remove(sessionId);
        if (waiter != null && !waiter.isCompleted) {
          waiter.completeError(
            const CarrierError('follow ended before snapshot'),
          );
        }
        _onFollowGone(sessionId, handle, 'ended');
      },
    );
    return handle;
  }

  /// follow 流终止后的自愈:句柄仍是当前会话的在册句柄(= 非本方主动
  /// 关闭/替换)才重开;主动关闭路径先摘句柄再 cancel,不会误触发。
  /// 退避 1s·2ⁿ 封顶 30s,快照到达即清零;日志已卸载/已 dispose 不重开。
  void _onFollowGone(
    String sessionId,
    AlphaStreamHandle<AlphaFollowFrame> handle,
    String why,
  ) {
    if (_disposed) return;
    if (!identical(_follows[sessionId], handle)) return;
    if (!_logs.containsKey(sessionId)) return;
    // 死句柄先下册:重开计时器与 loadHistory 都以「在册句柄」判占用,
    // 留着死句柄会让两者都以为流还活着。
    _follows.remove(sessionId);
    final attempt = (_followReopenAttempts[sessionId] ?? 0) + 1;
    _followReopenAttempts[sessionId] = attempt;
    final delay = Duration(
      milliseconds: min(1000 * (1 << (attempt - 1)), 30000),
    );
    debugPrint(
      'follow: $sessionId $why → reopen in ${delay.inMilliseconds}ms (attempt $attempt)',
    );
    _followReopenTimers.remove(sessionId)?.cancel();
    _followReopenTimers[sessionId] = Timer(delay, () {
      _followReopenTimers.remove(sessionId);
      if (_disposed || !_logs.containsKey(sessionId)) return;
      if (_follows.containsKey(sessionId)) return;
      _openFollow(sessionId, maxMessages: _followMaxMessages[sessionId]);
    });
  }

  /// follow 流错误折叠:业务码(host 明确拒绝)→ RpcBusinessError,
  /// 其余保持载波错误(重试循环处理)。
  Object _followError(Object e) {
    if (e is CarrierError && e.reason.contains(':')) {
      final code = e.reason.split(':').first;
      if (!code.startsWith('stream-') &&
          code != 'unavailable' &&
          code != 'bad-request-generic') {
        try {
          return RpcBusinessError(
            RpcError.fromJson({
              'code': code,
              'message': e.reason,
              'details': <String, dynamic>{},
            }),
          );
        } on Object {
          // 未知码:保持载波错误。
        }
      }
    }
    return e is CarrierError ? e : CarrierError('follow: ' + e.toString());
  }

  Future<void> _closeFollow(String sessionId) async {
    final handle = _follows.remove(sessionId);
    _followReopenTimers.remove(sessionId)?.cancel();
    _followReopenAttempts.remove(sessionId);
    await _followSubs.remove(sessionId)?.cancel();
    await handle?.cancel();
    _snapshotWaiters.remove(sessionId);
  }

  /// 代际翻转:已打开的日志全部重开 follow(快照 seq 去重合并,幂等)。
  void _reopenFollows() {
    for (final sessionId in _logs.keys.toList()) {
      unawaited(
        _closeFollow(sessionId).then((_) {
          if (!_disposed) _openFollow(sessionId);
        }),
      );
    }
  }

  /// session.create:workspaceId 与 cwd 至多一个(服务端 refine,双侧都发必被拒)。
  /// 创建后立刻 refresh 列表并把新会话登记进日志表。
  Future<SessionCreateValue> createSession({
    String? workspaceId,
    String? cwd,
    String? agentPreset,
  }) async {
    final payload = <String, dynamic>{};
    if (workspaceId != null) payload['workspaceId'] = workspaceId;
    if (cwd != null) payload['cwd'] = cwd;
    if (agentPreset != null) payload['agentPreset'] = agentPreset;
    final value = await api.call(
      RpcMethods.sessionCreate,
      payload,
      parse: SessionCreateValue.fromJson,
    );
    logFor(value.sessionId);
    // 合成 upsert 登记(web create 后 recordMutation 同构):refresh 已并
    // 发合并,若共享的在飞拉取快照早于本次创建,响应里没有新会话 ——
    // 基线落地后重放此记录保证新行可见。
    _recordMutation(
      () => _mergeAddedFields(
        sessionId: value.sessionId,
        blank: true,
        cwd: cwd,
        agentPreset: value.agentPreset,
      ),
    );
    // 后台一致性拉取(新行可见性兜底):失败静默,代际 ready 会重试。
    unawaited(refresh().catchError((Object _) {}));
    return value;
  }

  /// session.models:目录 + 当前选择 + routable(prompt 前不可路由 → model-unavailable)。
  Future<SessionModelsValue> sessionModels(String sessionId) => api.call(
    RpcMethods.sessionModels,
    <String, dynamic>{'sessionId': sessionId},
    parse: SessionModelsValue.fromJson,
  );

  /// session.selectModel:选择可与目录成员无关(服务端语义)。
  Future<SessionSelectModelValue> selectModel(
    String sessionId, {
    required String provider,
    required String model,
    String? reasoningEffort,
  }) => api.call(RpcMethods.sessionSelectModel, <String, dynamic>{
    'sessionId': sessionId,
    'provider': provider,
    'model': model,
    if (reasoningEffort != null) 'reasoningEffort': reasoningEffort,
  }, parse: SessionSelectModelValue.fromJson);

  /// session.search:侧栏搜索(query ≤500 字符,分页 hasMore)。
  Future<SessionSearchValue> sessionSearch(String query) => api.call(
    RpcMethods.sessionSearch,
    <String, dynamic>{'query': query},
    parse: SessionSearchValue.fromJson,
  );

  /// 窄视图适配:返回子会话 id(VM 直接切换到子会话,对齐 web open(childId))。
  @override
  Future<String> fork(String sessionId, {int? atSeq}) async =>
      (await forkSession(sessionId, atSeq: atSeq)).sessionId;

  /// session.fork:atSeq 锚点须映射到已闭合 turn(turn 未闭合 → fork-unavailable)。
  /// fork 后 refresh(新会话入列)。
  Future<SessionForkValue> forkSession(String sessionId, {int? atSeq}) async {
    final value = await api.call(RpcMethods.sessionFork, <String, dynamic>{
      'sessionId': sessionId,
      if (atSeq != null) 'atSeq': atSeq,
    }, parse: SessionForkValue.fromJson);
    logFor(value.sessionId);
    _recordMutation(
      () => _mergeAddedFields(sessionId: value.sessionId, blank: true),
    );
    unawaited(refresh().catchError((Object _) {}));
    return value;
  }

  /// session.rename:响应回带的规范化 title+seq 先落本地格,
  /// 推送 session/projection 帧高 seq 覆盖(乱序安全,见 DSH-PROTOCOL §5)。
  Future<SessionRenameValue> renameSession(
    String sessionId,
    String title,
  ) async {
    final value = await api.call(RpcMethods.sessionRename, <String, dynamic>{
      'sessionId': sessionId,
      'title': title,
    }, parse: SessionRenameValue.fromJson);
    // 显式用户动作 → 登记日志(懒注册的例外:受用户操作次数约束,不受帧流量约束);
    // 登记后服务端投影回声帧才能落地。title 投影值是**纯字符串**
    // (rc.6 wire:SessionProjectionMap['title']: string | null),非嵌套 map。
    final log = logFor(sessionId);
    log.applyProjection('title', value.title, value.seq);
    if (_applyProjectionValue(sessionId, 'title', value.title, value.seq)) {
      _emitSummaries();
    }
    unawaited(refresh().catchError((Object _) {}));
    return value;
  }

  /// 会话导出:GET /api/session.export 流式 ZIP(非 RPC 面)到本地文件。
  Future<void> exportSessionZip(
    String sessionId,
    String filePath, {
    bool includeDescendants = true,
  }) async {
    final sink = File(filePath).openWrite();
    try {
      await api.download(
        '/api/session.export',
        queryParameters: <String, String>{
          'sessionId': sessionId,
          'includeDescendants': includeDescendants.toString(),
        },
        consume: (c) async => sink.add(c),
      );
    } finally {
      await sink.close();
    }
  }

  /// 从投影水位取 imageLimits(未装载历史时为 null —— 预拒退化为服务端权威)。
  AttachmentLimits? attachmentLimitsFor(String sessionId) {
    final values = _logs[sessionId]?.projections;
    if (values == null) return null;
    final raw = values['imageLimits'];
    if (raw is! Map<String, dynamic>) return null;
    return AttachmentLimits.fromProjection(raw);
  }

  /// 带图 prompt:本地预拒(imageLimits 缺失时跳过预检,服务端权威)。
  Future<SessionPromptValue> promptWithImages(
    String sessionId,
    String text,
    List<PendingImage> images, {
    String mode = 'queue',
    String? clientTimeZone,
  }) async {
    final limits = attachmentLimitsFor(sessionId);
    if (limits != null) {
      final err = validateImages(images, limits);
      if (err != null) {
        throw ArgumentError('图片被本地预拒: ' + err);
      }
    }
    final request = <String, dynamic>{
      'sessionId': sessionId,
      'mode': mode,
      'content': buildPromptContent(text, images),
    };
    if (clientTimeZone != null) request['clientTimeZone'] = clientTimeZone;
    // alpha 必填:requestId 客户端自铸(队列项回带同 id,本地 echo 退休用)。
    request['requestId'] = _mintRequestId();
    return api.call(
      RpcMethods.sessionPrompt,
      request,
      parse: SessionPromptValue.fromJson,
    );
  }

  /// 发送纯文本 prompt(mode:queue)。
  Future<SessionPromptValue> promptText(
    String sessionId,
    String text, {
    String mode = 'queue',
    String? clientTimeZone,
  }) async {
    final request = <String, dynamic>{
      'sessionId': sessionId,
      'mode': mode,
      'content': <Map<String, dynamic>>[
        <String, dynamic>{'type': 'text', 'text': text},
      ],
    };
    if (clientTimeZone != null) request['clientTimeZone'] = clientTimeZone;
    request['requestId'] = _mintRequestId();
    return api.call(
      RpcMethods.sessionPrompt,
      request,
      parse: SessionPromptValue.fromJson,
    );
  }

  /// SessionRequestId:进程内唯一即可(web 用 crypto uuid;host 只回显)。
  String _mintRequestId() =>
      'app-${DateTime.now().microsecondsSinceEpoch}-${_requestSeq += 1}';

  void _onMuxFrame(MuxFrame frame) {
    // 懒注册:只向「已打开」的日志投递(UI 经 logFor/loadHistory 打开后才存在)。
    // 无差别 logFor 会让每个活跃会话(含全部 subagent)都在本地长出一份日志,
    // 长连接下内存无界增长;未打开会话的历史在打开时按页拉取即可。
    if (frame is MuxFrameSessionEvent) {
      if (_logs[frame.sessionId]?.append(frame.event) ?? false) {
        _touchLogActivity();
      }
      // 活动折叠(复刻 web recordMutation 'activity'):任何客户端(含 web 端)
      // 直发的用户消息都推进摘要 updatedAt —— 侧栏「最后会话时间」的数据源。
      // 不做这步,终止会话被 web 端重启后,手机侧该行永远停在旧时间。
      if (frame.event.type == 'user/message' && frame.event.data is Map) {
        final source = (frame.event.data as Map)['source'];
        if (source is Map && source['kind'] == 'user') {
          _bumpActivity(frame.sessionId, frame.event.time);
        }
      }
    } else if (frame is MuxFrameSessionProjection) {
      _logs[frame.sessionId]?.applyProjection(
        frame.key,
        frame.value,
        frame.seq,
      );
      // overlay 无条件落地(不限已打开会话 —— web 语义:标题投影对整个
      // 列表生效,侧栏未打开的会话也要随 fallback→LLM 摘要演进刷新)。
      if (_applyProjectionValue(
        frame.sessionId,
        frame.key,
        frame.value,
        frame.seq,
      )) {
        _touchLogActivity();
        _emitSummaries();
      }
    }
    // session/subscribed 水位、queue/jobs 快照收敛:M3 再折叠。
  }

  void _onHostFrame(HostFrame frame) {
    if (frame is HostFrameHostSessionStatus) {
      _applyStatusFlip(frame.sessionId, frame.running);
    } else if (frame is HostFrameHostSessionAdded) {
      _mergeAddedSession(frame);
    } else if (frame is HostFrameHostSessionRemoved) {
      _removeSummary(frame.sessionId);
    }
  }

  /// running 翻转(复刻 web applyMutation 'status'):running=true 清 blank
  /// (首 turn 开跑即非空会话);同值重放(重连重放帧)零副作用。
  void _applyStatusFlip(String sessionId, bool running) {
    _recordMutation(() => _applyStatusFlip(sessionId, running));
    final idx = _summaries.indexWhere((s) => s.sessionId == sessionId);
    if (idx < 0) return;
    final old = _summaries[idx];
    if (old.running == running && !(running && old.blank)) return;
    // SessionSummary 是不可变 wire 模型;重建列表项(running/blank 翻转)。
    final updated = SessionSummary(
      sessionId: old.sessionId,
      updatedAt: old.updatedAt,
      running: running,
      blank: old.blank && !running,
      parentSessionId: old.parentSessionId,
      origin: old.origin,
      cwd: old.cwd,
      agentPreset: old.agentPreset,
      projections: old.projections,
    );
    final next = List<SessionSummary>.of(_summaries);
    next[idx] = updated;
    _summaries = next;
    _emitSummaries();
  }

  /// host/session-added 并入(复刻 web mergeSummary upsert):任何客户端新建
  /// 的会话(含 web 端)即时入列 —— 不做这步,web 端新开的会话在手机侧栏
  /// 要等到下次重连 refresh 才出现。已存在的行(与 refresh 竞态)只补缺失
  /// 字段,绝不覆盖列表刷新带来的数据。
  void _mergeAddedSession(HostFrameHostSessionAdded frame) {
    _recordMutation(() => _mergeAddedSession(frame));
    _mergeAddedFields(
      sessionId: frame.sessionId,
      blank: frame.blank,
      parentSessionId: frame.parentSessionId,
      origin: frame.origin,
      cwd: frame.cwd,
      agentPreset: frame.agentPreset,
    );
  }

  /// added/upsert 折叠本体(host/session-added 帧、create/fork 合成记录共用)。
  void _mergeAddedFields({
    required String sessionId,
    required bool blank,
    String? parentSessionId,
    String? origin,
    String? cwd,
    String? agentPreset,
  }) {
    final idx = _summaries.indexWhere((s) => s.sessionId == sessionId);
    if (idx < 0) {
      _summaries = <SessionSummary>[
        SessionSummary(
          sessionId: sessionId,
          updatedAt: DateTime.now().millisecondsSinceEpoch.toDouble(),
          running: false,
          blank: blank,
          parentSessionId: parentSessionId,
          origin: origin,
          cwd: cwd,
          agentPreset: agentPreset,
        ),
        ..._summaries,
      ];
      _emitSummaries();
      return;
    }
    final old = _summaries[idx];
    final mergedBlank = old.blank && blank;
    final mergedParent = old.parentSessionId ?? parentSessionId;
    final mergedOrigin = old.origin ?? origin;
    final mergedCwd = old.cwd ?? cwd;
    final mergedPreset = old.agentPreset ?? agentPreset;
    if (old.blank == mergedBlank &&
        old.parentSessionId == mergedParent &&
        old.origin == mergedOrigin &&
        old.cwd == mergedCwd &&
        old.agentPreset == mergedPreset) {
      return; // 竞态后到帧无新信息:零副作用
    }
    final next = List<SessionSummary>.of(_summaries);
    next[idx] = SessionSummary(
      sessionId: old.sessionId,
      updatedAt: old.updatedAt,
      running: old.running,
      blank: mergedBlank,
      parentSessionId: mergedParent,
      origin: mergedOrigin,
      cwd: mergedCwd,
      agentPreset: mergedPreset,
      projections: old.projections,
    );
    _summaries = next;
    _emitSummaries();
  }

  /// host/session-removed(复刻 web durableSubagent 语义):subagent 会话在
  /// host 侧 dispose 后仍可从磁盘 resume,只折叠 running 不删行;普通会话
  /// 即时移出并回收投影 overlay(防幽灵行 + 防长期增长)。
  void _removeSummary(String sessionId) {
    _recordMutation(() => _removeSummary(sessionId));
    final idx = _summaries.indexWhere((s) => s.sessionId == sessionId);
    if (idx < 0) return;
    if (_summaries[idx].origin == 'subagent') {
      _applyStatusFlip(sessionId, false);
      return;
    }
    _summaries = <SessionSummary>[
      for (var i = 0; i < _summaries.length; i++)
        if (i != idx) _summaries[i],
    ];
    _projectionValues.remove(sessionId);
    _projectionSeqs.remove(sessionId);
    _emitSummaries();
  }

  /// 活动时间推进(复刻 web applyMutation 'activity'):只前进不回退,
  /// 重连重放的同事件(同 time)天然零副作用。
  void _bumpActivity(String sessionId, double time) {
    _recordMutation(() => _bumpActivity(sessionId, time));
    final idx = _summaries.indexWhere((s) => s.sessionId == sessionId);
    if (idx < 0) return;
    final old = _summaries[idx];
    if (time <= old.updatedAt) return;
    final updated = SessionSummary(
      sessionId: old.sessionId,
      updatedAt: time,
      running: old.running,
      blank: old.blank,
      parentSessionId: old.parentSessionId,
      origin: old.origin,
      cwd: old.cwd,
      agentPreset: old.agentPreset,
      projections: old.projections,
    );
    final next = List<SessionSummary>.of(_summaries);
    next[idx] = updated;
    _summaries = next;
    _emitSummaries();
  }
}
