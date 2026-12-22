// SubagentStore — W1-C subagent 域:子代理目录 + 子会话 transcript 的装载与续聊/中断。
//
// 契约(DSH-PROTOCOL §3 subagent 组 + subagents.schema.js):
// - 0.1.7-alpha.2:subagents/list 退役,目录种子改走 session/projections 的
//   subagentCatalog 投影({id, createdAt, mode, label?});目录按 parent 缓存,
//   失效点 = 代际 ready(重连=全量重取);host 帧行内维护(见下)
//   (0.2.2-alpha.3 起条目另有可选 name —— 同父下唯一的代理名;App 不消费)
// - subagent.history({parentSessionId, childSessionId, mode, beforeSeq?, maxMessages?})
//   → {events, hasMore};mode 取自目录行('one-shot'|'continuable'),store 不假设
// - subagent.prompt:0.2.1-rc.2 起请求不含 parentSessionId/mode(strictObject,
//   见 promptChild);subagent.interrupt 同批改 subagents/interruptByUser(child);
//   store 调用面 mode 恒 'continuable';仅当目录行 parentAvailable==true 时 UI
//   才暴露续聊入口(store 不复查,服务端仍权威)
// - transcript 是只读事件日志(复用 SessionEvent):分页装载 + seq 去重,缓存跨代际
//   保留;mux session/event 帧到达已缓存 child 时增量追加(运行中子会话实时更新)
//
// 目录状态机(对齐 web dsh-client-runtime sessions/manager.refreshSubagents):
// - per-parent 三态 loading/ready/error;错误保留旧 entries(UI 旧数据可用 + 可重试);
// - 单飞复用(同一 parent 并发刷新共享一次往返);
// - host/session-status → child 行 activity **行内翻转**(零 RPC,不整目录失效);
// - host/session-added(origin=subagent)→ 子行 hasChildren 正提示 + **本地占位行
//   upsert**(新行即时可见,零 RPC;label/mode 未知先以 id 呈现)+ 静默窗对账重拉
//   其父目录补齐字段(见 _scheduleCatalogRefresh;spawn 风暴收敛为窗口末一次 RPC);
// - host/session-removed → 行内折 activity;该会话作为目录 owner 时 parentAvailable
//   即时置 false(web:removed 会话不再是任何 catalog 的投递属主)。
//
// 后代聚合(对齐 web indexSubagentDescendants):注入会话摘要流后,origin=='subagent'
// 的行沿 parentId 链向上累计 count/runningCount(普通 fork 断链 —— 每个可见会话只
// 拥有「不间断 subagent 血统」的后代);入口按钮计数与可见性以此为准。
//
// 不变式:transcript 事件 seq 严格去重;错误不吞,原样抛给 UI
// (subagentErrorMessage 提供可读文案)。
import 'dart:async';

import 'package:singleman/connection/alpha_wire.dart';
import 'package:singleman/connection/api_client.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/l10n/tr.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

/// 单个子会话的只读事件日志(seq 去重追加,与 SessionLog 同语义)。
class SubagentTranscript {
  SubagentTranscript(this.childSessionId);

  final String childSessionId;
  final List<SessionEvent> _events = <SessionEvent>[];
  final Set<int> _seenSeqs = <int>{};
  final StreamController<List<SessionEvent>> _eventsController =
      StreamController<List<SessionEvent>>.broadcast();

  /// 当前事件快照(seq 升序)。
  List<SessionEvent> get events => List<SessionEvent>.unmodifiable(_events);

  /// 事件变更流(装载/增量追加后)。
  Stream<List<SessionEvent>> get eventStream => _eventsController.stream;

  int get lastSeq => _events.isEmpty ? -1 : _events.last.seq;

  /// 已装载的最早 seq(loadOlder 的 beforeSeq 锚点)。
  int? get earliestLoadedSeq => _events.isEmpty ? null : _events.first.seq;

  /// 服务端还有更早历史(readTranscript 尾页 hasMore 回填)。
  bool hasOlder = false;

  /// follow 快照回带的日志游标(session/page 的 throughSeq 锚点;
  /// -1 = 未知,page 请求用大哨兵替代)。
  int cursor = -1;

  /// 按 seq 去重追加(翻页补齐 + mux 增量共用,重连重放安全)。
  bool append(SessionEvent event) {
    if (_seenSeqs.contains(event.seq)) return false;
    _seenSeqs.add(event.seq);
    var insertAt = _events.length;
    while (insertAt > 0 && _events[insertAt - 1].seq > event.seq) {
      insertAt -= 1;
    }
    _events.insert(insertAt, event);
    if (!_eventsController.isClosed) {
      _eventsController.add(List<SessionEvent>.unmodifiable(_events));
    }
    return true;
  }

  /// 批量追加(历史页装载):去重后只发一次广播
  /// (对齐 SessionLog.appendAll 的性能契约)。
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
    if (added > 0 && !_eventsController.isClosed) {
      _eventsController.add(List<SessionEvent>.unmodifiable(_events));
    }
    return added;
  }

  Future<void> dispose() => _eventsController.close();
}

/// 目录行可用性:diagnostic 行可读但不可操作(UI 据此禁用查看/续聊)。
bool subagentEntryUsable(SubagentListEntry entry) => entry is SubagentListEntryChild;

/// 目录行标题:child 用 label(无则回退 id);diagnostic 行显示诊断原因。
String subagentEntryTitle(SubagentListEntry entry) => switch (entry) {
      SubagentListEntryChild c => c.label ?? c.id,
      SubagentListEntryDiagnostic d =>
        tr.connection.subagentDiagnosticTitle(d.reason.toString()),
    };

/// subagent 业务错误 → 用户可读文案(UI 直接呈现,不许静默吞)。
String subagentErrorMessage(Object error) {
  if (error is RpcBusinessError) {
    return switch (error.error) {
      RpcErrorSubagentNotFound() => tr.connection.subagentNotFound,
      RpcErrorSubagentParentUnavailable() =>
        tr.connection.subagentParentUnavailable,
      RpcErrorSubagentNotResumable() => tr.connection.subagentNotResumable,
      RpcErrorSubagentUnauthorized() => tr.connection.subagentUnauthorized,
      RpcErrorSubagentDeliveryUnavailable() =>
        tr.connection.subagentDeliveryUnavailable,
      RpcErrorSubagentCatalogDiagnostic() =>
        tr.connection.subagentCatalogDiagnostic,
      _ => tr.connection.opFailedTyped(error.error.runtimeType.toString()),
    };
  }
  if (error is CarrierError) {
    return tr.connection.transportFailed(error.toString());
  }
  if (error is ApiTimeout) {
    return tr.connection.requestTimeoutDetail(error.toString());
  }
  return tr.connection.opFailedDetail(error.toString());
}

/// 目录装载状态(对齐 web runtime refreshSubagents 三态)。
enum SubagentCatalogPhase { loading, ready, error }

/// 一个 parent 的子代理目录快照 + 装载状态。
///
/// error 态保留上次的 [entries](UI 旧数据仍可用,带重试);loading 态
/// 同样保留(展开分支时的既有行不闪烁)。
class SubagentCatalogState {
  const SubagentCatalogState({
    required this.entries,
    required this.parentAvailable,
    required this.phase,
    this.error,
  });

  final List<SubagentListEntry> entries;
  final bool parentAvailable;
  final SubagentCatalogPhase phase;
  final Object? error;
}

/// 某会话的「不间断 subagent 血统」后代计数(对齐 web SubagentDescendantSummary)。
class SubagentDescendants {
  const SubagentDescendants({required this.count, required this.runningCount});

  final int count;
  final int runningCount;
}

/// 纯聚合:每个 origin=='subagent' 的会话沿 parentId 链向上累计,直到链断
/// (父不是 subagent origin / 父不在列表 / 环)。普通 fork(无 origin)不传播
/// —— 每个可见会话只拥有不间断血统的后代。环容错(seen 集)。
Map<String, SubagentDescendants> indexSubagentDescendants(
    List<SessionSummary> summaries) {
  final byId = <String, SessionSummary>{
    for (final s in summaries) s.sessionId: s,
  };
  final indexed = <String, _MutableDescendants>{};
  for (final descendant in summaries) {
    if (descendant.origin != 'subagent') continue;
    final running = descendant.running;
    var current = descendant;
    final seen = <String>{};
    while (current.parentSessionId != null &&
        current.origin == 'subagent' &&
        !seen.contains(current.sessionId)) {
      seen.add(current.sessionId);
      final parent = byId[current.parentSessionId!];
      if (parent == null) break;
      final aggregate = indexed.putIfAbsent(
          current.parentSessionId!, () => _MutableDescendants());
      aggregate.count += 1;
      if (running) aggregate.runningCount += 1;
      current = parent;
    }
  }
  return {
    for (final e in indexed.entries)
      e.key: SubagentDescendants(
          count: e.value.count, runningCount: e.value.runningCount),
  };
}

class _MutableDescendants {
  int count = 0;
  int runningCount = 0;
}

/// UI 依赖的窄视图(便于 widget 测试用假实现注入,不碰 socket;
/// 与 SessionStoreView 同哲学)。UI 只消费广播流与方法,不碰 wire。
abstract class SubagentStoreView {
  Stream<Map<String, SubagentCatalogState>> get catalogs;
  Stream<Map<String, SubagentDescendants>> get descendants;
  Map<String, SubagentDescendants> get currentDescendants;
  SubagentCatalogState? catalogFor(String parentSessionId);
  SessionSummary? summaryFor(String sessionId);
  SubagentTranscript transcriptFor(String childSessionId);
  Future<SubagentCatalogState> listChildren(String parentSessionId,
      {bool force = false});
  Future<List<SessionEvent>> readTranscript(
    String parentSessionId,
    String childSessionId, {
    required String mode,
    int? maxMessages,
    bool full,
  });
  Future<List<SessionEvent>> loadOlderTranscript(
    String parentSessionId,
    String childSessionId, {
    required String mode,
    int? maxMessages,
  });
  Future<SubagentPromptValue> promptChild(
    String parentSessionId,
    String childSessionId,
    String text, {
    String? clientTimeZone,
  });
  Future<SubagentInterruptValue> interruptChild(
      String parentSessionId, String childSessionId);
  Future<void> invalidateChildren(String parentSessionId);
}

class SubagentStore implements SubagentStoreView {
  SubagentStore({required this.api, required this.connection,
      Stream<List<SessionSummary>>? summaries,
      this.snapshotTimeout = const Duration(seconds: 20),
      this.catalogReconcileWindow = const Duration(milliseconds: 1500)}) {
    _catalogsController =
        StreamController<Map<String, SubagentCatalogState>>.broadcast();
    _descendantsController =
        StreamController<Map<String, SubagentDescendants>>.broadcast();
    _snapshotsSub = connection.snapshots.listen(_onSnapshot);
    _muxSub = connection.muxFrames.listen(_onMuxFrame);
    _hostSub = connection.hostFrames.listen(_onHostFrame);
    _summariesSub = summaries?.listen(_onSummaries);
  }

  final ApiClient api;
  final ConnectionController connection;

  /// follow 快照等待上限(默认 20s;测试可注入缩短)。流活着但宿主
  /// 不回快照时防永久悬挂 —— 与 SessionStore 同规。
  final Duration snapshotTimeout;

  /// 目录对账静默窗(默认 1.5s;测试可注入缩短):session-added 风暴期间
  /// 窗口持续滑动,静默期满才拉一次全量 —— spawn 密集时从「每次出生一拉」
  /// 收敛为「风暴末尾一拉」(新行先由占位行即时可见,见 _upsertPlaceholderRow)。
  final Duration catalogReconcileWindow;

  late final StreamController<Map<String, SubagentCatalogState>> _catalogsController;
  late final StreamController<Map<String, SubagentDescendants>>
      _descendantsController;
  final Map<String, SubagentCatalogState> _catalogs =
      <String, SubagentCatalogState>{};
  final Map<String, SubagentTranscript> _transcripts =
      <String, SubagentTranscript>{};
  final Map<String, SessionSummary> _summariesById = <String, SessionSummary>{};
  Map<String, SubagentDescendants> _descendants =
      <String, SubagentDescendants>{};
  final Map<String, Future<void>> _catalogInflight = <String, Future<void>>{};
  final Set<String> _catalogStale = <String>{};
  final Map<String, Timer> _catalogDebounce = <String, Timer>{};
  /// loading 垫场前的 ready 态基准(force 重拉不破坏引用稳定:零变化时
  /// 恢复同一 state 对象,UI identical 判断成立)。
  final Map<String, SubagentCatalogState> _catalogBasis = <String, SubagentCatalogState>{};
  StreamSubscription<ConnectionSnapshot>? _snapshotsSub;
  StreamSubscription<MuxFrame>? _muxSub;
  StreamSubscription<HostFrame>? _hostSub;
  StreamSubscription<List<SessionSummary>>? _summariesSub;
  int _lastReadyGeneration = 0;
  bool _disposed = false;

  /// 目录快照广播流(parentSessionId -> 装载状态)。
  @override
  Stream<Map<String, SubagentCatalogState>> get catalogs =>
      _catalogsController.stream;

  /// 后代聚合广播流(注入摘要流后每快照一发)。
  @override
  Stream<Map<String, SubagentDescendants>> get descendants =>
      _descendantsController.stream;

  /// 当前后代聚合快照。
  @override
  Map<String, SubagentDescendants> get currentDescendants => _descendants;

  /// 会话摘要镜像(行内标题/指标读取用;未注入摘要流为空表)。
  @override
  SessionSummary? summaryFor(String sessionId) => _summariesById[sessionId];

  /// 当前目录快照(未装载为 null)。
  @override
  SubagentCatalogState? catalogFor(String parentSessionId) =>
      _catalogs[parentSessionId];

  /// 取(或建)某子会话的只读日志。
  @override
  SubagentTranscript transcriptFor(String childSessionId) =>
      _transcripts.putIfAbsent(
          childSessionId, () => SubagentTranscript(childSessionId));

  /// 拉取(或命中缓存)某 parent 的直接 child 目录。
  ///
  /// 缓存命中即返回 ready 快照([force] 跳过);未命中/force 走 RPC 并推进
  /// loading→ready/error 状态机。**单飞**:同一 parent 并发刷新共享一次往返
  /// (对齐 web catalogInflight)。错误保留旧 entries,由调用方决定重试。
  @override
  Future<SubagentCatalogState> listChildren(String parentSessionId,
      {bool force = false}) async {
    // 单飞检查先行:loading 态已写入缓存表,后到者必须共享在飞往返
    // 而不是把 loading 快照当命中结果返回。
    if (!force && _catalogInflight.containsKey(parentSessionId)) {
      await _catalogInflight[parentSessionId];
      return _catalogs[parentSessionId]!;
    }
    if (!force &&
        _catalogs.containsKey(parentSessionId) &&
        _catalogs[parentSessionId]!.phase != SubagentCatalogPhase.error &&
        _catalogs[parentSessionId]!.phase != SubagentCatalogPhase.loading) {
      return _catalogs[parentSessionId]!;
    }
    final previous = _catalogs[parentSessionId];
    if (previous != null && previous.phase == SubagentCatalogPhase.ready) {
      _catalogBasis[parentSessionId] = previous;
    }
    _catalogs[parentSessionId] = SubagentCatalogState(
      entries: previous?.entries ?? const <SubagentListEntry>[],
      parentAvailable: previous?.parentAvailable ?? false,
      phase: SubagentCatalogPhase.loading,
    );
    // loading 态仅在首载(无既有行)广播:背景对账(静默窗/发送后兜底刷新)
    // 不制造一次「转场」广播 —— 旧 entries 原样保留,视觉零差别;零变化时
    // 引用稳定契约让 fetch 收尾也不广播,整轮对账对 UI 完全静默。
    if (previous == null || previous.entries.isEmpty) {
      _emitCatalogs();
    }
    final operation = _fetchCatalog(parentSessionId);
    _catalogInflight[parentSessionId] = operation;
    try {
      await operation;
    } finally {
      _catalogInflight.remove(parentSessionId);
      // 在飞响应早于触发 stale 的帧:settle 后补一拉才能收敛到最新。
      if (_catalogStale.remove(parentSessionId)) {
        unawaited(listChildren(parentSessionId, force: true));
      }
    }
    return _catalogs[parentSessionId]!;
  }

  Future<void> _fetchCatalog(String parentSessionId) async {
    try {
      // 0.1.7-alpha.2:subagents/list 退役,目录事实源 = session/projections
      // 的 subagentCatalog 投影({id, createdAt, mode, label?})。投影不再
      // 携带 activity/hasChildren/parentAvailable —— activity 以摘要行
      // (running)优先、缺席时沿用本地行内维护值(host/session-status 帧
      // 维护),hasChildren 沿用本地值(孙出生帧 _markExpandable 维护),
      // parentAvailable 仅在投影整体缺席(会话未知)时判 false。
      final value = await api.callValue<Map<String, dynamic>?>(
        'session/projections',
        <String, dynamic>{
          'args': <String, dynamic>{
            'request': <String, dynamic>{'sessionId': parentSessionId},
          },
        },
        parse: (dynamic v) => v is Map<String, dynamic> ? v : null,
      );
      if (_disposed) return;
      final values = value?['values'];
      if (values is! Map<String, dynamic>) {
        // 投影整体缺席:会话未知/已退役 → parentAvailable 翻 false(保留旧行)。
        final previous = _catalogs[parentSessionId];
        if (previous == null || previous.parentAvailable) {
          _catalogs[parentSessionId] = SubagentCatalogState(
            entries: previous?.entries ?? const <SubagentListEntry>[],
            parentAvailable: false,
            phase: SubagentCatalogPhase.ready,
          );
          _emitCatalogs();
        }
        return;
      }
      final prevCatalog = _catalogs[parentSessionId];
      final prevById = <String, SubagentListEntryChild>{
        for (final e in prevCatalog?.entries ?? const <SubagentListEntry>[])
          if (e is SubagentListEntryChild) e.id: e,
      };
      final rawCatalog = values['subagentCatalog'];
      final entries = <SubagentListEntry>[];
      if (rawCatalog is List) {
        final rows = <(int, SubagentListEntryChild)>[];
        for (final raw in rawCatalog) {
          if (raw is! Map<String, dynamic>) continue;
          final id = raw['id'];
          final mode = raw['mode'];
          if (id is! String || mode is! String) continue;
          final label = raw['label'] is String ? raw['label'] as String? : null;
          final createdAt =
              raw['createdAt'] is num ? (raw['createdAt'] as num).toInt() : 0;
          final prev = prevById[id];
          final summary = _summariesById[id];
          rows.add((
            createdAt,
            SubagentListEntryChild(
              id: id,
              mode: mode,
              activity: (summary?.running ?? false)
                  ? 'running'
                  : (prev?.activity ?? 'inactive'),
              hasChildren: prev?.hasChildren ?? false,
              label: label,
            ),
          ));
        }
        // createdAt 升序(毫秒并列保投影帧内顺序;稳定排序)。
        final indexed = [for (var i = 0; i < rows.length; i++) (i, rows[i])];
        indexed.sort((a, b) {
          final c = a.$2.$1.compareTo(b.$2.$1);
          return c != 0 ? c : a.$1.compareTo(b.$1);
        });
        entries.addAll([for (final r in indexed) r.$2.$2]);
      }
      final parsed = SubagentListValue(
        entries: entries,
        parentAvailable: true,
      );
      // 增量合并:按 id diff,未变行保留原对象引用(UI identical 判断成立 →
      // 未变目录零 rebuild);整个目录零变化时保留旧 state 对象且不 emit
      //(重拉不再表现为「任何数据变化都整页刷新」)。
      final previous = _catalogs[parentSessionId];
      // loading/error 态保留的旧 entries 同样参与 diff(强制刷新零变化 → 不广播);
      // 引用稳定的比对基准是 loading 垫场前的 ready 态(_catalogBasis),
      // 这样 force 重拉零变化时恢复**同一个** state 对象。
      final basis = _catalogBasis.remove(parentSessionId) ??
          (previous != null && previous.phase == SubagentCatalogPhase.ready
              ? previous
              : null);
      final (changed, merged) = _mergeCatalogEntries(
          basis?.entries ?? previous?.entries ?? const <SubagentListEntry>[],
          parsed.entries);
      if (!changed &&
          basis != null &&
          basis.parentAvailable == parsed.parentAvailable) {
        _catalogs[parentSessionId] = basis; // 引用稳定:零变化不广播
        return;
      }
      _catalogs[parentSessionId] = SubagentCatalogState(
        entries: merged,
        parentAvailable: parsed.parentAvailable,
        phase: SubagentCatalogPhase.ready,
      );
    } on Object catch (e) {
      // 错误保留旧 entries(UI 旧数据可用 + 可重试;对齐 web error 态)。
      final previous = _catalogs[parentSessionId];
      _catalogs[parentSessionId] = SubagentCatalogState(
        entries: previous?.entries ?? const <SubagentListEntry>[],
        parentAvailable: previous?.parentAvailable ?? false,
        phase: SubagentCatalogPhase.error,
        error: e,
      );
    }
    _emitCatalogs();
  }

  /// 显式重拉某 parent 的目录(prompt/interrupt 后 activity 可能翻转;host
  /// 帧行内维护已覆盖常规路径,此方法留作 UI 主动刷新入口)。
  @override
  Future<void> invalidateChildren(String parentSessionId) =>
      listChildren(parentSessionId, force: true);

  /// 装载子会话 transcript(subagent.history 分页取完;重复调用幂等,靠 seq 去重)。
  /// [mode] 来自目录行('one-shot'|'continuable'),store 不假设。
  /// 读子会话 transcript**尾页**(默认 50 条;性能契约对齐 loadHistory:
  /// 打开即全量拉取是隐性 DoS,更早走 [loadOlderTranscript])。
  @override
  Future<List<SessionEvent>> readTranscript(
    String parentSessionId,
    String childSessionId, {
    required String mode,
    int? maxMessages,
    bool full = false,
  }) async {
    final transcript =
        await _fetchTranscriptPage(parentSessionId, childSessionId, mode,
            maxMessages: maxMessages ?? 50);
    if (!full) return transcript.events;
    while (transcript.hasOlder) {
      final earliest = transcript.earliestLoadedSeq;
      if (earliest == null) break;
      await _fetchTranscriptPage(parentSessionId, childSessionId, mode,
          maxMessages: maxMessages ?? 50, beforeSeq: earliest);
    }
    return transcript.events;
  }

  /// 向前补一页(幂等:无更早时 no-op)。
  @override
  Future<List<SessionEvent>> loadOlderTranscript(
    String parentSessionId,
    String childSessionId, {
    required String mode,
    int? maxMessages,
  }) async {
    final transcript = transcriptFor(childSessionId);
    final earliest = transcript.earliestLoadedSeq;
    if (!transcript.hasOlder || earliest == null) return transcript.events;
    return _fetchTranscriptPage(parentSessionId, childSessionId, mode,
        maxMessages: maxMessages ?? 50, beforeSeq: earliest)
        .then((_) => transcript.events);
  }

  Future<SubagentTranscript> _fetchTranscriptPage(
    String parentSessionId,
    String childSessionId,
    String mode, {
    required int maxMessages,
    int? beforeSeq,
  }) async {
    final transcript = transcriptFor(childSessionId);
    // 首页 = subagent 地址 follow 快照(开流即得初始窗口 + cursor);
    // 更早页 = session/page HTTP。
    if (beforeSeq == null) {
      final snapshot = await _awaitSubagentSnapshot(
          parentSessionId, childSessionId, mode,
          maxMessages: maxMessages);
      transcript.cursor = snapshot.cursor;
      transcript.appendAll(snapshot.records);
      transcript.hasOlder = snapshot.hasMore && snapshot.records.isNotEmpty;
      return transcript;
    }
    final payload = <String, dynamic>{
      'parentSessionId': parentSessionId,
      'childSessionId': childSessionId,
      'mode': mode,
      // 同 SessionStore:0.3.0 起 throughSeq 可选,cursor 未知时省略
      // (大哨兵会被真宿主以 cut ≤ cursor 校验拒绝)。
      if (transcript.cursor > 0) 'throughSeq': transcript.cursor,
      'maxMessages': maxMessages,
      'beforeSeq': beforeSeq,
    };
    final value = await api.call(
      RpcMethods.subagentHistory,
      payload,
      parse: SubagentHistoryValue.fromJson,
    );
    transcript.appendAll([for (final entry in value.events) entry.event]);
    transcript.hasOlder = value.hasMore && value.events.isNotEmpty;
    return transcript;
  }

  /// 续聊:mode 恒 'continuable';仅当目录行 parentAvailable==true 且 child 非
  /// one-shot/非运行中时 UI 才暴露入口(store 不复查,服务端仍权威)。
  /// delivery 恒 'queue':0.1.3-alpha.2 起该字段在 wire 上必填(区分 web 的
  /// 「排队下一轮 vs 插话进最近 step」),而 App 的 composer 在 child 运行中
  /// 恒禁用(见 SubagentTranscriptPage),故只可能排队 —— 'steer' 无触达路径。
  ///
  /// dsh 0.2.1-rc.2 起请求为 strictObject `{requestId, childSessionId,
  /// delivery, content, clientTimeZone?}`:parentSessionId 与 mode 已删除,
  /// **不得上 wire**(宿主只寻址目标会话;谱系仍留在 history 地址与创建
  /// 记录里)。[parentSessionId] 仅为调用方上下文,不进请求。
  @override
  Future<SubagentPromptValue> promptChild(
    String parentSessionId,
    String childSessionId,
    String text, {
    String? clientTimeZone,
  }) {
    final request = <String, dynamic>{
      'childSessionId': childSessionId,
      'delivery': 'queue',
      'content': <Map<String, dynamic>>[
        <String, dynamic>{'type': 'text', 'text': text},
      ],
    };
    if (clientTimeZone != null) request['clientTimeZone'] = clientTimeZone;
    // alpha 必填:requestId 客户端自铸(同 session/prompt)。
    request['requestId'] =
        'app-${DateTime.now().microsecondsSinceEpoch}-${_requestSeq += 1}';
    return api.call(
      RpcMethods.subagentPrompt,
      request,
      parse: SubagentPromptValue.fromJson,
    );
  }

  int _requestSeq = 0;

  /// 中断运行中的可继续子会话。dsh 0.2.1-rc.2:`subagents/interruptByParent
  /// (child, parent, mode)` → `subagents/interruptByUser(child)` —— wire 上
  /// 只有 childSessionId([parentSessionId] 仅调用方上下文)。
  @override
  Future<SubagentInterruptValue> interruptChild(
          String parentSessionId, String childSessionId) =>
      api.call(
        RpcMethods.subagentInterrupt,
        <String, dynamic>{
          'childSessionId': childSessionId,
        },
        parse: SubagentInterruptValue.fromJson,
      );

  void _emitCatalogs() {
    if (!_catalogsController.isClosed) {
      _catalogsController
          .add(Map<String, SubagentCatalogState>.unmodifiable(_catalogs));
    }
  }

  void _onSummaries(List<SessionSummary> summaries) {
    if (_disposed) return;
    _summariesById
      ..clear()
      ..addAll({for (final s in summaries) s.sessionId: s});
    final next = indexSubagentDescendants(summaries);
    // 等值不重发(摘要流高频:每个投影帧/状态帧都整表发)。
    var changed = next.length != _descendants.length;
    if (!changed) {
      for (final e in next.entries) {
        final old = _descendants[e.key];
        if (old == null || old.count != e.value.count || old.runningCount != e.value.runningCount) {
          changed = true;
          break;
        }
      }
    }
    if (changed) {
      _descendants = next;
      if (!_descendantsController.isClosed) _descendantsController.add(next);
    } else {
      _descendants = next;
    }
  }

  void _onSnapshot(ConnectionSnapshot snap) {
    if (_disposed || snap.phase != ConnectionPhase.ready) return;
    if (snap.generation <= _lastReadyGeneration) return;
    _lastReadyGeneration = snap.generation;
    // 重连=全量重取:目录缓存清空;transcript 保留(seq 去重,幂等补齐)。
    if (_catalogs.isNotEmpty) {
      _catalogs.clear();
      _catalogBasis.clear();
      _emitCatalogs();
    }
    // 已打开的 transcript 重开 follow(子会话实时增量;快照去重幂等)。
    _reopenSubagentFollows();
  }

  // ── subagent 地址 follow 流(childSessionId 键控)──────────────────────
  final Map<String, AlphaStreamHandle<AlphaFollowFrame>> _follows = {};
  final Map<String, StreamSubscription<AlphaFollowFrame>> _followSubs = {};
  final Map<String, Completer<AlphaFollowSnapshot>> _snapshotWaiters = {};
  // child -> (parent, mode):代际重开时重建 address 用。
  final Map<String, (String, String)> _followOwners = {};

  Future<AlphaFollowSnapshot> _awaitSubagentSnapshot(
      String parentSessionId, String childSessionId, String mode,
      {int? maxMessages}) async {
    final pending = _snapshotWaiters[childSessionId];
    if (pending != null) return pending.future;
    if (_follows.containsKey(childSessionId)) {
      // 先关旧再开新:unawaited 交错会把新等待者/新订阅连带清掉
      //(close 内部 remove 的是同名键,无法区分新旧代)。
      await _closeSubagentFollow(childSessionId);
    }
    _openSubagentFollow(parentSessionId, childSessionId, mode,
        maxMessages: maxMessages);
    final completer = Completer<AlphaFollowSnapshot>();
    _snapshotWaiters[childSessionId] = completer;
    // 超时防悬挂(同 SessionStore._awaitFollowSnapshot):超时摘等待者,
    // 错误进调用方(transcript 页错误态 + 重试)。
    try {
      return await completer.future.timeout(
        snapshotTimeout,
        onTimeout: () => throw ApiTimeout('subagent follow snapshot', snapshotTimeout),
      );
    } finally {
      if (identical(_snapshotWaiters[childSessionId], completer)) {
        _snapshotWaiters.remove(childSessionId);
      }
    }
  }

  void _openSubagentFollow(String parentSessionId, String childSessionId,
      String mode,
      {int? maxMessages}) {
    final handle = connection.openFollowAddress(<String, dynamic>{
      'kind': 'subagent',
      'parentSessionId': parentSessionId,
      'childSessionId': childSessionId,
      'mode': mode,
    }, maxMessages: maxMessages);
    _follows[childSessionId] = handle;
    _followOwners[childSessionId] = (parentSessionId, mode);
    _followSubs[childSessionId]?.cancel();
    _followSubs[childSessionId] = handle.frames.listen(
      (frame) {
        if (_disposed) return;
        if (frame is AlphaFollowSnapshot) {
          final waiter = _snapshotWaiters.remove(childSessionId);
          transcriptFor(childSessionId).cursor = frame.cursor;
          if (waiter != null && !waiter.isCompleted) {
            waiter.complete(frame);
          }
        }
        // 追加事件由控制器合成 mux 帧,_onMuxFrame 投递 transcript。
      },
      onError: (Object e) {
        final waiter = _snapshotWaiters.remove(childSessionId);
        if (waiter != null && !waiter.isCompleted) {
          waiter.completeError(_followError(e));
        }
      },
      onDone: () {
        final waiter = _snapshotWaiters.remove(childSessionId);
        if (waiter != null && !waiter.isCompleted) {
          waiter.completeError(const CarrierError('subagent follow ended before snapshot'));
        }
      },
    );
  }

  /// follow 流错误折叠(同 SessionStore._followError)。
  Object _followError(Object e) {
    if (e is CarrierError && e.reason.contains(':')) {
      final code = e.reason.split(':').first;
      if (!code.startsWith('stream-') && code != 'unavailable') {
        try {
          return RpcBusinessError(RpcError.fromJson(
              {'code': code, 'message': e.reason, 'details': <String, dynamic>{}}));
        } on Object {
          // 未知码:保持载波错误。
        }
      }
    }
    return e is CarrierError ? e : CarrierError('subagent follow: ' + e.toString());
  }

  Future<void> _closeSubagentFollow(String childSessionId) async {
    await _followSubs.remove(childSessionId)?.cancel();
    final handle = _follows.remove(childSessionId);
    await handle?.cancel();
    _snapshotWaiters.remove(childSessionId);
  }

  void _reopenSubagentFollows() {
    for (final entry in _followOwners.entries.toList()) {
      final child = entry.key;
      final (parent, mode) = entry.value;
      unawaited(_closeSubagentFollow(child).then((_) {
        if (!_disposed) _openSubagentFollow(parent, child, mode);
      }));
    }
  }

  void _onMuxFrame(MuxFrame frame) {
    // 子会话事件实时增量(仅已缓存 transcript;未打开过的 child 不预登记)。
    if (frame is MuxFrameSessionEvent) {
      _transcripts[frame.sessionId]?.append(frame.event);
    }
  }

  void _onHostFrame(HostFrame frame) {
    switch (frame) {
      case HostFrameHostSessionStatus():
        // child 运行翻转 → 所有已装目录的对应行**行内**翻转(零 RPC;
        // parentAvailable 只能重拉得知,常规路径由 added/removed 兜住)。
        _applyActivity(frame.sessionId, frame.running);
      case HostFrameHostSessionAdded():
        if (frame.origin == 'subagent' && frame.parentSessionId != null) {
          // 孙出生:① 子行(所有含该行的目录)hasChildren 正提示 —— 即使
          // 目录快照还没带上它,展开箭头先出现(web markCatalogParent
          // Expandable);② **本地占位行 upsert**:新孙行在父目录里即时
          // 可见(零 RPC,label/mode 未知先以 id 呈现,对账后补齐);
          // ③ 静默窗对账重拉「子」的目录补齐字段(spawn 风暴收敛为一拉)。
          _markExpandable(frame.parentSessionId!);
          _upsertPlaceholderRow(frame.parentSessionId!, frame.sessionId);
          _scheduleCatalogRefresh(frame.parentSessionId!);
        }
      case HostFrameHostSessionRemoved():
        // 行内折 activity(web:Activation 脱离≠删除 durable 子代,行保留)。
        _applyActivity(frame.sessionId, false);
        // 被移除的会话不再可能是任何目录的投递属主:parentAvailable 即时
        // 置 false(不等重拉 —— 关着的目录永远不会重拉)。
        final owned = _catalogs[frame.sessionId];
        if (owned != null && owned.parentAvailable) {
          _catalogs[frame.sessionId] = SubagentCatalogState(
            entries: owned.entries,
            parentAvailable: false,
            phase: owned.phase,
            error: owned.error,
          );
          _emitCatalogs();
        }
      default:
        break;
    }
  }

  /// 行内翻转某 child 在所有已装目录里的 activity(以及摘要镜像)。
  void _applyActivity(String sessionId, bool running) {
    final activity = running ? 'running' : 'inactive';
    var changed = false;
    for (final key in _catalogs.keys.toList()) {
      final catalog = _catalogs[key]!;
      var rowChanged = false;
      final entries = <SubagentListEntry>[];
      for (final e in catalog.entries) {
        if (e is SubagentListEntryChild &&
            e.id == sessionId &&
            e.activity != activity) {
          entries.add(SubagentListEntryChild(
            id: e.id,
            mode: e.mode,
            activity: activity,
            hasChildren: e.hasChildren,
            label: e.label,
          ));
          rowChanged = true;
        } else {
          entries.add(e);
        }
      }
      if (rowChanged) {
        _catalogs[key] = SubagentCatalogState(
          entries: entries,
          parentAvailable: catalog.parentAvailable,
          phase: catalog.phase,
          error: catalog.error,
        );
        changed = true;
      }
    }
    if (changed) _emitCatalogs();
  }

  /// 把所有已装目录里 id==[childSessionId] 的行标成可展开(hasChildren=true)。
  void _markExpandable(String childSessionId) {
    var changed = false;
    for (final key in _catalogs.keys.toList()) {
      final catalog = _catalogs[key]!;
      var rowChanged = false;
      final entries = <SubagentListEntry>[];
      for (final e in catalog.entries) {
        if (e is SubagentListEntryChild &&
            e.id == childSessionId &&
            !e.hasChildren) {
          entries.add(SubagentListEntryChild(
            id: e.id,
            mode: e.mode,
            activity: e.activity,
            hasChildren: true,
            label: e.label,
          ));
          rowChanged = true;
        } else {
          entries.add(e);
        }
      }
      if (rowChanged) {
        _catalogs[key] = SubagentCatalogState(
          entries: entries,
          parentAvailable: catalog.parentAvailable,
          phase: catalog.phase,
          error: catalog.error,
        );
        changed = true;
      }
    }
    if (changed) _emitCatalogs();
  }

  /// 静默窗对账重拉某 parent 的目录([catalogReconcileWindow],滑动窗:
  /// 窗口内每帧重置计时,spawn 风暴只在静默期满拉一次)。在飞响应早于
  /// 触发帧时标 stale,settle 后由 listChildren 的 finally 补拉。
  ///
  /// 50ms 定点防抖的存量问题:spawn 间隔 >50ms 时每次子会话出生都是一次
  /// 全量 list RPC;新行已由占位行即时可见,这里的重拉只负责补齐字段。
  void _scheduleCatalogRefresh(String parentSessionId) {
    if (!_catalogs.containsKey(parentSessionId)) return;
    _catalogDebounce.remove(parentSessionId)?.cancel();
    _catalogDebounce[parentSessionId] = Timer(catalogReconcileWindow, () {
      _catalogDebounce.remove(parentSessionId);
      if (_catalogInflight.containsKey(parentSessionId)) {
        _catalogStale.add(parentSessionId);
        return;
      }
      unawaited(listChildren(parentSessionId, force: true));
    });
  }

  /// session-added 本地占位行:往已装目录 upsert 一条最小行(id 已知;
  /// activity 由 host/session-status 帧行内翻转,label/mode 等对账补齐)。
  /// 已有同 id 行(或目录未装)时 no-op —— 占位行只在「行尚不可见」时垫场。
  void _upsertPlaceholderRow(String parentSessionId, String childSessionId) {
    final catalog = _catalogs[parentSessionId];
    if (catalog == null) return;
    final exists = catalog.entries.any((e) =>
        e is SubagentListEntryChild && e.id == childSessionId);
    if (exists) return;
    _catalogs[parentSessionId] = SubagentCatalogState(
      entries: <SubagentListEntry>[
        ...catalog.entries,
        SubagentListEntryChild(
          id: childSessionId,
          mode: null, // 占位:mode 未知(UI 禁点,对账后补齐)
          activity: 'inactive',
          hasChildren: false,
          label: null,
        ),
      ],
      parentAvailable: catalog.parentAvailable,
      phase: catalog.phase,
      error: catalog.error,
    );
    _emitCatalogs();
  }

  /// 重拉结果按 id 增量合并:字段(id/mode/activity/label/hasChildren)全等
  /// 的 child 行**保留旧对象引用**(UI identical 判断成立);乐观 hasChildren
  /// (_markExpandable 置位)不回退(真实出生信号,服务端稍后确认)。
  /// 返回 (是否有变化, 合并后列表);零变化时原样返回旧列表。
  (bool, List<SubagentListEntry>) _mergeCatalogEntries(
      List<SubagentListEntry> oldEntries, List<SubagentListEntry> fresh) {
    final oldById = <String, SubagentListEntryChild>{
      for (final e in oldEntries)
        if (e is SubagentListEntryChild) e.id: e,
    };
    var changed = oldEntries.length != fresh.length;
    final out = <SubagentListEntry>[];
    for (final freshEntry in fresh) {
      if (freshEntry is! SubagentListEntryChild) {
        // diagnostic 行不合并(无稳定字段可比),原样收下。
        changed = true;
        out.add(freshEntry);
        continue;
      }
      final old = oldById[freshEntry.id];
      if (old == null) {
        changed = true;
        out.add(freshEntry);
        continue;
      }
      final hasChildren = freshEntry.hasChildren || old.hasChildren;
      final same = old.mode == freshEntry.mode &&
          old.activity == freshEntry.activity &&
          old.label == freshEntry.label &&
          old.hasChildren == hasChildren;
      if (same) {
        out.add(old); // 引用稳定:未变行复用旧对象
        continue;
      }
      changed = true;
      out.add(hasChildren == freshEntry.hasChildren
          ? freshEntry
          : SubagentListEntryChild(
              id: freshEntry.id,
              mode: freshEntry.mode,
              activity: freshEntry.activity,
              hasChildren: hasChildren,
              label: freshEntry.label,
            ));
    }
    return (changed, changed ? out : oldEntries);
  }

  Future<void> dispose() async {
    _disposed = true;
    for (final t in _catalogDebounce.values) {
      t.cancel();
    }
    _catalogDebounce.clear();
    await _snapshotsSub?.cancel();
    await _muxSub?.cancel();
    await _hostSub?.cancel();
    await _summariesSub?.cancel();
    for (final sub in _followSubs.values) {
      await sub.cancel();
    }
    for (final handle in _follows.values) {
      unawaited(handle.cancel());
    }
    _followSubs.clear();
    _follows.clear();
    for (final t in _transcripts.values) {
      await t.dispose();
    }
    await _catalogsController.close();
    await _descendantsController.close();
  }
}
