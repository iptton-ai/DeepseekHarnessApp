// ChatViewModel — M2 UI 的纯状态层(不 import任何 socket/HttpClient,
// widget 测试用 _FakeView 注入即可,绕开 flutter_test 的 HttpClient 假货)。
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/connection/connection_diagnostic.dart';
import 'package:singleman/connection/remote_link.dart';
import 'package:singleman/l10n/tr.dart';
import 'package:singleman/sessions/event_nodes.dart';
import 'package:singleman/sessions/event_text.dart';
import 'package:singleman/sessions/interactor_store.dart';
import 'package:singleman/sessions/session_attention_store.dart';
import 'package:singleman/sessions/session_stats.dart';
import 'package:singleman/sessions/session_store.dart';
import 'package:singleman/sessions/workspace_store.dart';
import 'package:singleman/ui/stream_rebuild_throttle.dart';
import 'package:singleman/ui/todo_panel.dart'
    show SessionTodoItem, backscanSessionTodos;
import 'package:singleman/wire/generated/wire_generated.dart';

/// 一条渲染气泡(纯文本先行;markdown 与工具卡是 M3/M4)。
@immutable
class ChatBubble {
  const ChatBubble({
    required this.seq,
    required this.role,
    required this.text,
    required this.ephemeral,
  });

  final int seq;
  final String role; // 'user' | 'assistant' | 'system-notice'
  final String text;
  final bool ephemeral; // 乐观本地占位(真帧到达后被同 seq 覆盖)

  @override
  bool operator ==(Object other) =>
      other is ChatBubble &&
      other.seq == seq &&
      other.role == role &&
      other.text == text;
  @override
  int get hashCode => Object.hash(seq, role, text);
}

/// 从 session/event 提取文本(实现在 sessions/event_text.dart,纯 Dart 无 flutter 依赖)。

class ChatViewModel extends ChangeNotifier {
  ChatViewModel({
    required SessionStoreView store,
    required ConnectionController? connection,
    WorkspaceStoreView? workspaces,
  }) : _store = store,
       _connection = connection {
    _summariesSub = store.summaries.listen((list) {
      _sessions = List<SessionSummary>.of(list);
      _ensureSelection();
      notifyListeners();
    });
    final initial = store.currentSummaries;
    if (initial.isNotEmpty) {
      _sessions = List<SessionSummary>.of(initial);
      _ensureSelection();
    }
    // 归档清扫(web workspaces service project() 单规则):选中会话进入
    // 归档集即清空选择 —— 隐藏行不能继续留在列表背后打开。覆盖全部安装
    // 路径:本机归档回带、其他客户端的 changed 帧、重连基线(选中会话在
    // 离线期间被归档)。构造种子同步跑一次,防快照早于订阅到达。
    if (workspaces != null) {
      _archivedIds = workspaces.currentArchivedSessionIds.toSet();
      _sweepArchivedSelection();
      _archivedSub = workspaces.archivedSessionIds.listen((ids) {
        _archivedIds = ids.toSet();
        _sweepArchivedSelection();
      });
    }
    _connection?.snapshots.listen((snap) {
      phase = snap.phase;
      generation = snap.generation;
      failureReason = snap.failureReason;
      if (snap.phase == ConnectionPhase.ready) {
        describe = snap.describe;
        // 新代际:上一代的 view 渲染意图整体作废。
        _viewsSelected.clear();
      }
      notifyListeners();
    });
    _viewsSub = _connection?.muxFrames.listen((frame) {
      if (frame is MuxFrameSessionEvent &&
          frame.view != null &&
          frame.event.type.contains('tool')) {
        // 懒注册:只收当前选中会话的渲染意图 —— 全会话收集会随
        // 会话数无界增长(长连接下没人消费的会话也在堆积)。
        final selected = _selectedId;
        if (selected == null || frame.sessionId != selected) return;
        _viewsSelected.putIfAbsent(frame.event.seq, () => frame.view!);
      }
    });
  }

  final SessionStoreView _store;
  final ConnectionController? _connection;
  StreamSubscription<List<SessionSummary>>? _summariesSub;
  StreamSubscription<List<SessionEvent>>? _eventsSub;
  StreamSubscription<List<String>>? _archivedSub;
  StreamSubscription<LinkState>? _linkSub;
  LinkState? _lastLinkState;
  bool _isDirect = false;
  bool _isLoopback = false;

  /// 绑定远程链路状态与连接形态,用于生成可读断线诊断(可选注入)。
  void bindLinkContext({
    RemoteLink? link,
    bool isDirect = false,
    bool isLoopback = false,
  }) {
    _isDirect = isDirect;
    _isLoopback = isLoopback;
    _linkSub?.cancel();
    _lastLinkState = link?.currentState;
    _linkSub = link?.states.listen((state) {
      _lastLinkState = state;
      notifyListeners();
    });
  }

  /// 当前连接的结构化诊断(供 ConnectionNoticeBar 展示精准根因)。
  ConnectionDiagnostic get diagnostic => diagnoseConnection(
        phase: phase,
        failureReason: failureReason,
        linkState: _lastLinkState,
        isDirect: _isDirect,
        isLoopback: _isLoopback,
      );

  /// 当前中转链路加密状态('e2e' / 'plaintext' / null)。
  String? get linkEncryption =>
      _lastLinkState?.phase == LinkPhase.tunnelUp ? _lastLinkState?.detail : null;

  /// 归档会话 id 快照(workspace 域注入时维护;空 = 未注入)。
  Set<String> _archivedIds = const <String>{};

  /// 会话摘要的透传(W1 集成:WorkspaceBrowser 直接吃 store 流,
  /// 不经过 VM 的拷贝,避免双份状态)。
  Stream<List<SessionSummary>> get summaries => _store.summaries;

  List<SessionSummary> _sessions = <SessionSummary>[];
  String? _selectedId;
  final List<ChatBubble> _bubbles = <ChatBubble>[];

  // W1-E 集成:节点流(markdown/工具卡/think/todo/压缩/重试/错误)。
  // view = 主机算好的渲染意图,只在实时 mux 帧携带(MuxFrameSessionEvent.view)。
  // 生命周期:仅选中会话(懒注册)、切换即弃(view 不跨会话/不跨代保留)。
  List<ChatNode> _nodes = <ChatNode>[];
  List<SessionTodoItem> _todos = <SessionTodoItem>[];

  // A3 会话统计(投影优先/本地折叠兜底;随日志重建一起重算)。
  SessionStats _stats = const SessionStats();
  final Map<int, ToolEventView> _viewsSelected = <int, ToolEventView>{};
  StreamSubscription<MuxFrame>? _viewsSub;
  final List<ChatBubble> _ephemeral = <ChatBubble>[];
  ConnectionPhase phase = ConnectionPhase.connecting;
  int generation = 0;
  HostDescribeValue? describe;
  String? failureReason;
  String? lastError;

  List<SessionSummary> get sessions => List.unmodifiable(_sessions);
  String? get selectedId => _selectedId;

  /// 选中会话的日志(轨迹页等直接消费;未选中为 null)。
  SessionLog? get logForSelected =>
      _selectedId == null ? null : _store.logFor(_selectedId!);

  /// 选中会话 running(host/session-status 折叠;composer 插话/停止态用)。
  bool get selectedRunning {
    final s = _sessions.where((s) => s.sessionId == _selectedId).toList();
    return s.isNotEmpty && s.first.running;
  }

  /// 选中会话当前权限预设(访问模式;web permissions projection 对齐):
  /// 回溯会话日志最新 permission/preset 事件;无记录 = null(主机 default)。
  /// 切换经 /permission 斜杠命令,事件回流后此处自然收敛。
  String? get selectedPermissionPreset {
    final log = logForSelected;
    if (log == null) return null;
    for (final e in log.events.reversed) {
      if (e.type != 'permission/preset') continue;
      final d = e.data;
      if (d is Map) {
        for (final key in ['preset', 'value', 'name']) {
          final v = d[key];
          if (v is String && v.isNotEmpty) return v;
        }
      }
    }
    return null;
  }

  /// 选中会话的 Agent 预设 id(工作模式;null = 主机默认)。
  /// blank 会话切换预设不重建摘要:host 在 agentPreset.select 后追加会话
  /// 事件 `agent-preset/selected`(web ui-agent-preset 同源);优先回溯该
  /// 事件,无记录再落 summary 快照(创建时定档)—— 只读快照会导致
  /// 「切换 popup 消失但选中态不变」。
  String? get selectedAgentPreset {
    final log = logForSelected;
    if (log != null) {
      for (final e in log.events.reversed) {
        if (e.type != 'agent-preset/selected') continue;
        final d = e.data;
        if (d is Map) {
          final v = d['agentPreset'];
          if (v is String && v.isNotEmpty) return v;
        }
      }
    }
    final id = _selectedId;
    if (id == null) return null;
    for (final s in _sessions) {
      if (s.sessionId == id) return s.agentPreset;
    }
    return null;
  }

  List<ChatBubble> get bubbles =>
      List.unmodifiable([..._bubbles, ..._ephemeral]);

  /// 当前会话的任务清单(todo/write 投影;空 = 无清单或已随新一轮退役)。
  List<SessionTodoItem> get todos => List.unmodifiable(_todos);

  /// 当前会话统计(A3;空会话为全零,UI 零渲染)。
  SessionStats get stats => _stats;

  /// A8 goal 投影(web GoalDock 的 'goal' projection 同源):
  /// 值 = {goal:{id,revision,objective,phase,maxGoalRounds},roundsStarted,…}
  /// 或 null(无 goal);投影缺失时回退折叠 goal/change 事件。
  Map<String, dynamic>? get selectedGoalProjection {
    final log = logForSelected;
    if (log == null) return null;
    final proj = log.projections['goal'];
    if (proj is Map) return Map<String, dynamic>.from(proj);
    // 回退:最新一条 goal/change 的投影形 data(kind/version/operation 剔除)。
    for (final e in log.events.reversed) {
      if (e.type != 'goal/change' || e.data is! Map) continue;
      final d = Map<String, dynamic>.from(e.data as Map);
      if (d['goal'] is Map) return d;
    }
    return null;
  }

  /// 当前会话的节点流(空日志为空列表;UI 优先用它,bubbles 保留为兜底)。
  /// 乐观占位(刚发送、真帧未回流)以负数 seq 的 ChatNodeUser 追加在尾:
  /// 节点流渲染路径与 bubbles 路径的即发即见体验对齐。
  List<ChatNode> get nodes => _ephemeral.isEmpty
      ? List.unmodifiable(_nodes)
      : List.unmodifiable([
          ..._nodes,
          for (var i = 0; i < _ephemeral.length; i++)
            ChatNodeUser(
              seq: -1 - i,
              type: 'user/message/ephemeral',
              text: _ephemeral[i].text,
            ),
        ]);

  // M3 交互帧(interactor 可为 null:纯聊天场景/测试)。
  InteractorStore? interactor;

  // M5 会话行状态域(unread/error/needsInput 折叠;null = 侧栏回退仅
  // running 动画)。赋值即订阅:attention 变化透传 notifyListeners,
  // 整屏(侧栏行)随之刷新。
  SessionAttentionStore? _attention;

  SessionAttentionStore? get attention => _attention;

  set attention(SessionAttentionStore? value) {
    _attention?.removeListener(_onAttentionChanged);
    _attention = value;
    // 挂接即同步当前选中(构造后链式赋值时 select 可能已先行)。
    value?.markVisited(_selectedId);
    value?.addListener(_onAttentionChanged);
  }

  void _onAttentionChanged() => notifyListeners();

  /// 选中会话的历史尾页装载中(切换会话到装载完成之间为 true)。
  /// 非空会话在装载完成前应显示加载态,而非空白会话的空态 UI。
  bool historyLoading = false;

  /// 选中会话是否 blank(尚无任何 turn;摘要缺席时按非空处理,
  /// 让装载期显示加载态而非误导性的「新会话」空态)。
  bool get selectedBlank {
    final id = _selectedId;
    if (id == null) return true;
    for (final s in _sessions) {
      if (s.sessionId == id) return s.blank;
    }
    return false;
  }

  /// 有效会话存在即可继续编辑草稿;不与短暂的断线/重连状态绑定。
  bool get canCompose {
    final id = _selectedId;
    if (id == null || _archivedIds.contains(id)) return false;
    return _sessions.any(
      (session) => session.sessionId == id && session.origin != 'subagent',
    );
  }

  bool get canSend =>
      phase == ConnectionPhase.ready &&
      canCompose &&
      (describe == null || describe!.attachedSessions >= 0);

  void select(String sessionId) {
    if (_selectedId == sessionId) return;
    _selectedId = sessionId;
    // 进入即读:清该行未读/错误标记(M5 语义;待审批标记由 resolved 清)。
    _attention?.markVisited(sessionId);
    _bubbles.clear();
    _ephemeral.clear();
    _viewsSelected.clear();
    _eventsSub?.cancel();
    _rebuild.reset();
    final log = _store.logFor(sessionId);
    _lastEventCount = log.events.length; // 换会话:增量基准重置
    _rebuildFromLog(log);
    _eventsSub = log.eventStream.listen((events) => _onLogEvents(log, events));
    lastError = null;
    // 历史装载中:非空会话的首帧不该闪「准备好开始了吗」空白态。
    historyLoading = true;
    notifyListeners();
    // 切换会话即拉历史尾页(单页 50 条,首屏快;更早走 loadOlder)。
    unawaited(_loadSelectedHistory(sessionId));
  }

  /// 装载选中会话历史尾页;成功清错,失败(重试耗尽后)落 lastError。
  /// Store 层已做超时/载波自动重试;这里负责错误呈现与手动重试入口。
  Future<void> _loadSelectedHistory(String sessionId) async {
    try {
      await _store.loadHistory(sessionId);
      if (_selectedId != sessionId) return;
      lastError = null;
      historyLoading = false;
      _rebuildFromLog(_store.logFor(sessionId));
      _pruneEphemeral();
      notifyListeners();
    } on Object catch (e) {
      if (_selectedId != sessionId) return;
      lastError = tr.chat.historyLoadFailed(e);
      historyLoading = false;
      notifyListeners();
    }
  }

  /// 手动重试历史装载(错误横幅的「重试」按钮):清错后重新拉取。
  Future<void> retryHistory() {
    final id = _selectedId;
    if (id == null) return Future.value();
    lastError = null;
    historyLoading = true;
    notifyListeners();
    return _loadSelectedHistory(id);
  }

  /// 只有历史首屏装载失败可以走 [retryHistory];其他操作错误由各自
  /// 交互位呈现,避免通用「重试」误触发历史拉取。
  bool get canRetryLastError => lastError?.startsWith(tr.chat.historyLoadFailedPrefix) ?? false;

  /// 关闭当前错误横幅,不发起任何重试动作。
  void dismissLastError() {
    if (lastError == null) return;
    lastError = null;
    notifyListeners();
  }

  /// 选中会话是否还有更早历史(轨迹页 hasOlder)。
  bool get hasOlderSelected {
    final id = _selectedId;
    return id == null ? false : _store.logFor(id).hasOlder;
  }

  /// 「加载更早」进行中(主列表顶部按钮 loading 态;防重入)。
  bool loadingOlderSelected = false;

  /// 向前补一页更早历史(主列表/轨迹页「加载更早」;装载后经日志流
  /// 自动重算节点)。失败写 lastError 横幅(dismiss-only)—— 「加载更早」
  /// 按钮恢复可点本身就是重试入口,但失败不能再静默(窗口没变用户
  /// 无从得知点按没生效);不占用 historyLoadFailedPrefix(那是首屏
  /// 装载失败的带按钮横幅位)。
  Future<void> loadOlderSelected() async {
    final id = _selectedId;
    if (id == null || loadingOlderSelected) return;
    loadingOlderSelected = true;
    notifyListeners();
    try {
      await _store.loadOlder(id);
    } on Object catch (e) {
      debugPrint('loadOlder failed (kept window): $e');
      lastError = tr.chat.loadOlderFailed(e);
    } finally {
      loadingOlderSelected = false;
      notifyListeners();
    }
  }

  /// 消息操作区「分叉」:fork 当前选中会话(atSeq 锚定该消息)→
  /// 直接切换到子会话(对齐 web sessions.fork → open(childId))。
  Future<String?> forkSelectedAt(int seq) async {
    final id = _selectedId;
    if (id == null) return null;
    try {
      final childId = await _store.fork(id, atSeq: seq);
      select(childId);
      return childId;
    } on Object catch (e) {
      lastError = tr.chat.forkFailed(e);
      notifyListeners();
      return null;
    }
  }

  /// 流式重建节流:与子代理 transcript 页共用同一节拍器
  /// [StreamRebuildThrottle](microtask 合并 + 250ms 慢档 + 快慢分档;
  /// 策略细节与性能依据见该文件头注释)。
  late final StreamRebuildThrottle _rebuild = StreamRebuildThrottle(
    onFlush: _onThrottleFlush,
  );

  int _lastEventCount = 0;

  void _onLogEvents(SessionLog log, List<SessionEvent> events) {
    // 新增事件 = 尾部切片(中间插入时切片会混入旧事件 → 判非纯追加,
    // 走立即档,保守正确)。纯 chunk 追加才允许慢档。
    final fresh = events.length > _lastEventCount
        ? events.sublist(_lastEventCount)
        : const <SessionEvent>[];
    _lastEventCount = events.length;
    final slow =
        fresh.isNotEmpty && fresh.every((e) => e.type == 'assistant/chunk');
    _rebuild.schedule(log, slow: slow);
  }

  /// 节流落地:token = 排队批次所属日志;切换会话后旧日志的尾沿定时器
  /// 可能仍挂着,只重建仍选中的会话。
  void _onThrottleFlush(Object? token) {
    final log = token as SessionLog?;
    if (log == null || _selectedId != log.sessionId) return;
    _flushRebuild(log);
  }

  void _flushRebuild(SessionLog log) {
    _rebuildFromLog(log);
    _pruneEphemeral();
    notifyListeners();
  }

  void _ensureSelection() {
    final selected = _selectedId;
    if (selected != null &&
        (!_sessions.any((s) => s.sessionId == selected) ||
            _archivedIds.contains(selected))) {
      // 权威摘要已移除当前会话（其他客户端删除/归档等）：不能让 pane
      // 与 composer 继续指向一个侧栏中不存在的旧 id。
      _selectedId = null;
      _eventsSub?.cancel();
      _bubbles.clear();
      _ephemeral.clear();
      _viewsSelected.clear();
      _rebuild.reset();
      _lastEventCount = 0;
      historyLoading = false;
      lastError = null;
    }
    if (_selectedId == null && _sessions.isNotEmpty) {
      // 候选与侧栏可见性同规(web sessionVisible):跳过 subagent 与已
      // 归档会话 —— 自动选择不该把用户带进一个侧栏里根本看不见的会话。
      for (final s in _sessions) {
        if (s.origin == 'subagent' || _archivedIds.contains(s.sessionId)) {
          continue;
        }
        select(s.sessionId);
        return;
      }
    }
  }

  /// 归档清扫:选中会话进入归档集 → 清空选择(web project():清成
  /// New Session 视图状态)。App 无空选择 hero,落到「最近一条仍可见
  /// 的会话」;一条可见会话都不剩时清成空态(摘要流下次到达会再补选)。
  void _sweepArchivedSelection() {
    final id = _selectedId;
    if (id == null || !_archivedIds.contains(id)) return;
    _selectedId = null;
    final hasVisible = _sessions.any(
      (s) => s.origin != 'subagent' && !_archivedIds.contains(s.sessionId),
    );
    if (hasVisible) {
      _ensureSelection(); // 内部 select() 完成订阅/气泡清理与历史装载。
      return;
    }
    _eventsSub?.cancel();
    _bubbles.clear();
    _ephemeral.clear();
    _viewsSelected.clear();
    _rebuild.reset();
    historyLoading = false;
    lastError = null;
    notifyListeners();
  }

  void _rebuildFromLog(SessionLog log) {
    _bubbles.clear();
    for (final event in log.events) {
      final bubble = _bubbleFor(event);
      if (bubble != null) _bubbles.add(bubble);
    }
    // 节点流:结构化渲染(工具卡/think/todo/...);view 只对实时帧可用。
    // 选中会话才有收集的 view(懒注册);历史页(无实时帧)自然无 view。
    final views = _selectedId == log.sessionId ? _viewsSelected : null;
    _nodes = extractNodes([
      for (final e in log.events) EventNodeInput(e, views?[e.seq]),
    ]);
    // 任务清单投影(web backscanTodos):最后一条 todo/write 未被更新的
    // turn/start 退役时即当前清单;随日志重建一起重算。
    _todos = backscanSessionTodos(log.events);
    // A3 统计条:投影优先(整日志口径),缺失走本地窗口折叠。
    _stats = sessionStatsOf(log.events, log.projections);
  }

  ChatBubble? _bubbleFor(SessionEvent event) {
    if (event.type == 'user/message') {
      final text = extractText(event.data);
      if (text.isEmpty) return null;
      final source = event.data is Map && (event.data as Map)['source'] is Map
          ? ((event.data as Map)['source'] as Map)['kind']
          : null;
      // 直发人类消息才冒泡;agent.inject 的合成上下文不进聊天流。
      if (source != null && source != 'user') return null;
      return ChatBubble(
        seq: event.seq,
        role: 'user',
        text: text,
        ephemeral: false,
      );
    }
    if (event.type == 'assistant/message') {
      final text = extractText(event.data);
      if (text.isEmpty) return null;
      return ChatBubble(
        seq: event.seq,
        role: 'assistant',
        text: text,
        ephemeral: false,
      );
    }
    return null;
  }

  void _pruneEphemeral() {
    if (_ephemeral.isEmpty) return;
    // user 消息的 seq 是服务器分配的;乐观占位 seq=-1,真帧到达即撤。
    _ephemeral.removeWhere(
      (b) => b.seq < 0 && _bubbles.isNotEmpty && _lastUserArrived(b.text),
    );
  }

  bool _lastUserArrived(String text) =>
      _bubbles.any((b) => b.role == 'user' && b.text == text);

  /// 发送:先乐观占位,真帧由 mux 回流覆盖。
  Future<void> send(
    String text,
    Future<void> Function(String sessionId, String text) sender,
  ) async {
    final id = _selectedId;
    if (id == null || text.trim().isEmpty) return;
    lastError = null; // 新动作清旧错(旧错误横幅不再赖着不走)。
    _ephemeral.add(
      ChatBubble(seq: -1, role: 'user', text: text.trim(), ephemeral: true),
    );
    notifyListeners();
    try {
      await sender(id, text.trim());
    } on Object {
      _ephemeral.removeWhere((b) => b.text == text.trim());
      notifyListeners();
      rethrow;
    }
  }

  @override
  void dispose() {
    _attention?.removeListener(_onAttentionChanged);
    _summariesSub?.cancel();
    _eventsSub?.cancel();
    _archivedSub?.cancel();
    _linkSub?.cancel();
    _viewsSub?.cancel();
    _rebuild.dispose();
    super.dispose();
  }
}
