// TeamStore — Agent Teams 域(experimental agent-team 包;web
// client-ui-agent-team 面板对齐)。
//
// 契约(事实源:0.1.7 → 0.2.1-rc.1 快照 diff + 0.2.1 活体对拍):
// - **双源取数**(0.2.1:agentTeams/* Remote API 整体退役 —— 包里不再
//   有 typert 贡献,活体 POST /api/agentTeams/view = not found):
//   ① 0.1.5~0.1.7 宿主:`POST /api/agentTeams/view {args:{agentId:<root>}}`
//      → {members:[TeamMemberView(status), tasks:[TeamTaskView]};
//   ② 0.2.1+ 宿主:view 404 → 本代际记住(_viewRetired),改走
//      `session/projections` 的 **agentTeam 投影**(0.2.1 起从 host-only
//      状态图移入 follow/projections 值面):
//   投影整体缺席(宿主未装 agent-team profile / 会话无团队 / 迁移降级
//      0.2.1-rc.1:{members:[{id,name,role,phase,error?}], tasks, failure?};
//      **0.2.1-rc.2 起(含 0.3.0):{enabled, tasks, failure?}** —— members
//      整体移除(Team 改用标准 subagent 工具,成员浏览归子代理导航;web
//      面板只显示任务),enabled 是按会话保存的 Team 模式(新会话默认
//      关)。**0.3.0 起(web client-ui-agent-team 同款)**:投影在场即出
//      入口 —— enabled=false 不再视同缺席,而是 ready + enabled=false
//      (面板显示模式开关,任务板让位给「已关闭」占位;用户由此才能在
//      App 里**开启**团队协作 —— 此前把关闭当缺席隐藏,0.3.0 宿主上新
//      会话永远看不到入口)。投影键缺席仍是 missing(宿主未装包)。投影
//      带显式 enabled 键 = 宿主有 agentTeams/setEnabled(0.3.0 注册表
//      唯一 agentTeams 端点,{args:{agentId,enabled}})→ 模式开关可用;
//      rc.1 旧形状/旧宿主 view 无此概念 → 不出开关。failure(任务记录
//      无效)透传给面板以 attention 行呈现(web teamActivities 同款)。
//      members 解析仅为 rc.1 旧形状保留:phase 是**持久生命周期**,
//      running/idle 轮次活动由 api-session/status 帧行内维护。
// - 任务:status 'deleted' 是墓碑(web visibleTasks 同款过滤,不入面板);
//   负责人显示 ownerName ?? ownerId ?? 未分配(0.2.2-alpha.3 起新指派带
//   ownerName = 代理名;历史记录只有 ownerId)。
//   投影缺席 / Team 模式关闭 → phase=missing → 入口隐藏 —— 与旧 404
//   语义同位(team/task 等事件仍触发重拉:会话里打开 Team 模式、首个任务
//   落地后自愈)。
// - agent 参数 = root 会话 id 字符串;当前会话是子会话时先沿
//   parentSessionId 解析到根(web leadSessionId 同款)。view/projection
//   对任意成员可用。
// - **无实时订阅**:team/* 事件(team/member、team/task、
//   team/message/queued、team/message/delivered)进 Lead 会话日志 ——
//   **member/task 事件触发静默窗重拉**(风暴收敛),message/* 不触发
//   (快照不含消息);成员 running/idle 翻转不发 team/* 事件,由
//   api-session/status 帧行内维护(零 RPC)。重拉结果按 id diff 合并,
//   零变化不广播。
// - 无 spawn/interrupt 远程端点(那是模型工具面):客户端绝不伪造,
//   面板只读 roster + 任务板(0.1.7-alpha.2 起任务板只读;0.2.1 连
//   view 都退役,读写面全在模型侧)。
// - experimental 包无稳定性承诺:解析全防御,未知字段收窄丢弃。
import 'dart:async';

import 'package:singleman/connection/api_client.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/l10n/tr.dart';
import 'package:singleman/sessions/session_store.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

/// 远程端点(斜杠命名,typert 直连)。
/// 0.1.7 及以前:任务板只读,仅剩 view;0.2.1 起 view 也退役(Remote API
/// 整体撤面)—— 取数回退到 session/projections 的 agentTeam 投影,见
/// TeamStore._fetchProjection。
abstract final class TeamMethods {
  TeamMethods._();
  static const String view = 'agentTeams/view';
  static const String projections = 'session/projections';

  /// 0.3.0:按会话保存 Team 模式(写操作,不进幂等读重试集)。wire 参数
  /// 名 agentId 与 goals/view 同款(typert 对 Agent 参数统一改名)。
  static const String setEnabled = 'agentTeams/setEnabled';
}

/// roster 行角色。
const String kTeamRoleLead = 'lead';
const String kTeamRoleTeammate = 'teammate';

/// 成员运行态(派生,不持久)。
const String kMemberRunning = 'running';
const String kMemberIdle = 'idle';
const String kMemberInactive = 'inactive';
const String kMemberProvisioning = 'provisioning';
const String kMemberFailed = 'failed';

/// 任务状态(持久快照;'deleted' 墓碑不出现在 listTasks)。
const String kTaskPending = 'pending';
const String kTaskInProgress = 'in_progress';
const String kTaskCompleted = 'completed';
const String kTaskDeleted = 'deleted';

/// roster 一行(TeamMemberView;web 同名视图对齐;0.2.1-rc.2 起投影源
/// 不再下发成员,仅旧宿主 view/旧投影形状有值)。
class TeamMember {
  const TeamMember({
    required this.id,
    required this.name,
    required this.role,
    required this.status,
    this.description,
    this.provider,
    this.context,
    this.model,
    this.diagnostics = const <String>[],
  });
  final String id;
  final String name;
  final String role;
  final String status;
  final String? description;
  final String? provider;
  final String? context;
  final String? model;
  final List<String> diagnostics;

  bool get isLead => role == kTeamRoleLead;
  bool get isTeammate => role == kTeamRoleTeammate;

  static TeamMember? parse(dynamic json) {
    if (json is! Map) return null;
    final id = json['id'];
    final name = json['name'];
    final role = json['role'];
    final status = json['status'];
    if (id is! String || name is! String || role is! String || status is! String) {
      return null;
    }
    return TeamMember(
      id: id,
      name: name,
      role: role,
      status: status,
      description: json['description'] is String ? json['description'] as String : null,
      provider: json['provider'] is String ? json['provider'] as String : null,
      context: json['context'] is String ? json['context'] as String : null,
      model: json['model'] is String ? json['model'] as String : null,
      diagnostics: _stringList(json['diagnostics']),
    );
  }
}

/// 任务板一行(TeamTaskView;运行时富化:ownerName/ready/writeScopeWarnings)。
class TeamTask {
  const TeamTask({
    required this.id,
    required this.revision,
    required this.subject,
    this.description = '',
    required this.status,
    this.blockedBy = const <String>[],
    this.writeScopes = const <String>[],
    this.ownerId,
    this.ownerName,
    this.ready = true,
    this.writeScopeWarnings = const <String>[],
  });
  final String id;
  final int revision;
  final String subject;
  final String description;
  final String status;
  final List<String> blockedBy;
  final List<String> writeScopes;
  /// 负责人会话 id(历史记录只有它;0.2.2-alpha.3 起新指派另带 [ownerName])。
  final String? ownerId;
  final String? ownerName;
  final bool ready;
  final List<String> writeScopeWarnings;

  bool get pending => status == kTaskPending;
  bool get inProgress => status == kTaskInProgress;
  bool get completed => status == kTaskCompleted;
  bool get deleted => status == kTaskDeleted;

  static TeamTask? parse(dynamic json) {
    if (json is! Map) return null;
    final id = json['id'];
    final revision = json['revision'];
    final subject = json['subject'];
    final status = json['status'];
    if (id is! String || revision is! num || subject is! String || status is! String) {
      return null;
    }
    return TeamTask(
      id: id,
      revision: revision.toInt(),
      subject: subject,
      description: json['description'] is String ? json['description'] as String : '',
      status: status,
      blockedBy: _stringList(json['blockedBy']),
      writeScopes: _stringList(json['writeScopes']),
      ownerId: json['ownerId'] is String ? json['ownerId'] as String : null,
      ownerName: json['ownerName'] is String ? json['ownerName'] as String : null,
      ready: json['ready'] != false,
      writeScopeWarnings: _stringList(json['writeScopeWarnings']),
    );
  }
}

List<String> _stringList(dynamic value) {
  if (value is! List) return const <String>[];
  return <String>[
    for (final item in value)
      if (item is String) item,
  ];
}

/// 装载相位:
/// - idle/loading:无证据,入口不渲染(subagent 入口同款证据驱动);
/// - ready:端点存在,入口渲染;
/// - missing:宿主无团队能力(view 404 且投影缺席/迁移降级)→ 入口隐藏,
///   本代际不再重探(代际翻转重置);
/// - error:瞬态失败 → 入口仍渲染(面板内重试;失败必须有重试入口纪律)。
enum TeamLoadPhase { idle, loading, ready, missing, error }

/// 投影源缺席(agentTeam 键不在 values / values 整体不在)的内部信号:
/// 折成 missing 相位,不走 error。
class _TeamMissing implements Exception {
  const _TeamMissing();
}

/// 域快照(单一事实源;UI 只读)。
class TeamSnapshot {
  const TeamSnapshot({
    this.phase = TeamLoadPhase.idle,
    this.error,
    this.members = const <TeamMember>[],
    this.tasks = const <TeamTask>[],
    this.rootSessionId,
    this.enabled = true,
    this.failure,
    this.modeToggleAvailable = false,
  });
  final TeamLoadPhase phase;
  final String? error;
  final List<TeamMember> members;
  final List<TeamTask> tasks;

  /// 本快照描述的团队(= root 会话 id);null = 尚未定位。
  final String? rootSessionId;

  /// Team 模式(0.3.0 投影 enabled;旧宿主/旧形状恒 true)。false 时
  /// 宿主不提供共享任务工具与团队协调指令,任务板不显示。
  final bool enabled;

  /// 投影 failure:任务记录无效的原因(web 以 attention 行呈现)。
  final String? failure;

  /// 模式开关是否可出:宿主有 setEnabled(投影带显式 enabled 键)**且**
  /// 当前焦点是根会话(web TeamModeToggle 对子会话返回 null)。
  final bool modeToggleAvailable;

  bool get ready => phase == TeamLoadPhase.ready;

  /// 入口可见性(ready/error 有证据;missing/无证据不渲染)。0.3.0 起
  /// Team 模式关闭也算有证据(入口即开启入口)。
  bool get entryVisible =>
      phase == TeamLoadPhase.ready || phase == TeamLoadPhase.error;

  /// 运行中成员数(徽标)。
  int get runningCount =>
      members.where((m) => m.status == kMemberRunning).length;
}

/// UI 注入面(测试可替换)。
abstract class TeamStoreView {
  TeamSnapshot get snapshot;
  Stream<TeamSnapshot> get snapshots;

  /// 当前焦点会话对应的 root 会话 id(子会话沿 parentSessionId 上溯)。
  String? rootOf(String? sessionId);

  /// 焦点团队(root)是否已开始对话(modelSelection.lastUsed ≠ null;web
  /// 关闭确认框的触发条件 —— 对话中途关闭要二次确认)。
  bool get conversationStarted;

  /// UI 选中会话变化时调用:解析 root、重绑触发器、按需探测。
  void setFocus(String? sessionId);
  Future<void> refresh();

  /// 切换 Team 模式(0.3.0 agentTeams/setEnabled;写操作失败上抛,调用方
  /// 提示 + 手动重试)。成功后权威重拉投影。
  Future<void> setEnabled(bool enabled);
  void dispose();
}

class TeamStore implements TeamStoreView {
  TeamStore({
    required this.api,
    ConnectionController? connection,
    SessionStoreView? sessions,
    this.refreshWindow = const Duration(milliseconds: 1500),
  }) {
    _snapshotsController = StreamController<TeamSnapshot>.broadcast();
    _genSub = connection?.snapshots.listen(_onGeneration);
    _hostSub = connection?.hostFrames.listen(_onHostFrame);
    _sessions = sessions;
  }

  final ApiClient api;
  late final StreamController<TeamSnapshot> _snapshotsController;
  StreamSubscription<ConnectionSnapshot>? _genSub;
  StreamSubscription<HostFrame>? _hostSub;
  SessionStoreView? _sessions;

  /// 事件触发重拉的静默窗(默认 1.5s;测试可注入):team/member、
  /// team/task 事件的风暴只在窗口末拉一次 view(subagent 目录同款语义;
  /// 旧 120ms 定点防抖在活跃团队里 = 每个事件间隔超过 120ms 就拉一次)。
  final Duration refreshWindow;

  TeamSnapshot _snapshot = const TeamSnapshot();
  StreamSubscription<List<SessionEvent>>? _triggerSub;
  String? _focusedSessionId;

  /// 触发器水位:已响应过的最大 team/* 事件 seq。eventStream 每次广播
  /// 的是**全量日志快照**而非增量 —— 不设水位,首条 team 事件之后的
  /// 任意追加(assistant 消息/工具卡)都会被 .any 误判为团队活动,
  /// 每次追加都白白拉一次 view。
  int _teamWatermark = -1;
  Timer? _refreshDebounce;
  Future<void>? _inFlight;
  int _lastReadyGeneration = 0;
  /// 本代际已探测过的 root(失败终态也记录:setFocus 重放不重探;
  /// 换 root / 代际翻转才重探)。
  String? _probedRoot;

  /// 本代际 agentTeams/view 是否已 404(0.2.1+ 宿主 Remote API 退役):
  /// 首次 404 后本代际直接走投影源,免每次刷新都白付一发 404。
  bool _viewRetired = false;
  bool _disposed = false;

  /// 测试钩子:view 实际 HTTP 调用次数(事件触发去抖重拉的断言锚)。
  int viewCalls = 0;

  @override
  TeamSnapshot get snapshot => _snapshot;

  @override
  Stream<TeamSnapshot> get snapshots => _snapshotsController.stream;

  /// 当前焦点会话对应的 root 会话 id(沿 parentSessionId 上溯;摘要缺席
  /// 或已是根时原样返回)。
  @override
  String? rootOf(String? sessionId) {
    if (sessionId == null) return null;
    var current = sessionId;
    final sessions = _sessions;
    if (sessions == null) return current;
    for (var hop = 0; hop < 8; hop++) {
      String? parent;
      for (final s in sessions.currentSummaries) {
        if (s.sessionId == current) {
          parent = s.parentSessionId;
          break;
        }
      }
      if (parent == null || parent.isEmpty) return current;
      current = parent;
    }
    return current;
  }

  @override
  void setFocus(String? sessionId) {
    if (_disposed) return;
    final sameRoot = rootOf(_focusedSessionId) == rootOf(sessionId);
    _focusedSessionId = sessionId;
    if (!sameRoot) {
      _rebindTrigger(rootOf(sessionId));
      // 换了 root:旧团队快照即刻失效(面板/入口不该串门显示别家数据)。
      if (_snapshot.rootSessionId != rootOf(sessionId) &&
          _snapshot.phase != TeamLoadPhase.idle &&
          _snapshot.phase != TeamLoadPhase.loading) {
        _snapshot = const TeamSnapshot(phase: TeamLoadPhase.idle);
        _emit();
      }
    }
    _maybeProbe();
  }

  /// 探测节奏:同 root 的失败/就绪终态不重复自动探测(error 的重试
  /// 入口 = 面板手动刷新,refresh() 直连不受此节流);换 root 必探;
  /// 代际翻转重置 [_probedRoot] 后重探。
  void _maybeProbe() {
    if (_disposed) return;
    final root = rootOf(_focusedSessionId);
    if (root == null) return;
    if (_probedRoot == root && _snapshot.phase != TeamLoadPhase.idle) return;
    _scheduleRefresh(immediate: true);
  }

  void _rebindTrigger(String? root) {
    _triggerSub?.cancel();
    _triggerSub = null;
    _teamWatermark = -1;
    final sessions = _sessions;
    if (root == null || sessions == null) return;
    _triggerSub = sessions.logFor(root).eventStream.listen((batch) {
      // 增量判定:只认水位之上新增的 team/* 事件(全量快照广播防误触)。
      // 触发分型:view 只含 members+tasks —— team/message/queued、
      // team/message/delivered(每条 teammate 消息两个事件)不可能改变
      // view 内容,只推水位**不触发重拉**(旧实现对全部 team/* 触发,
      // 活跃团队消息流 = 不停重拉不停整页刷新);成员运行态翻转由
      // api-session/status 帧行内维护(见 _onHostFrame),不依赖这里。
      var latest = -1;
      var structural = false;
      for (final e in batch) {
        if (!e.type.startsWith('team/')) continue;
        if (e.seq > latest) latest = e.seq;
        if (e.type == 'team/member' || e.type == 'team/task') {
          structural = true;
        }
      }
      if (latest < 0 || latest <= _teamWatermark) return;
      _teamWatermark = latest;
      if (structural) _scheduleRefresh();
    });
  }

  @override
  Future<void> refresh() => _inFlight ??= _fetch().whenComplete(() => _inFlight = null);

  @override
  bool get conversationStarted {
    final root = rootOf(_focusedSessionId);
    final sessions = _sessions;
    if (root == null || sessions == null) return false;
    final selection = sessions.logFor(root).projections['modelSelection'];
    if (selection is! Map) return false;
    return selection['lastUsed'] != null;
  }

  /// 焦点会话是否子会话(摘要缺席按根会话处理;origin 为 subagent 的
  /// 列表行同样算 —— web TeamModeToggle 的双判定同款)。
  bool _focusIsSubagent() {
    final sessions = _sessions;
    final sid = _focusedSessionId;
    if (sessions == null || sid == null) return false;
    for (final s in sessions.currentSummaries) {
      if (s.sessionId != sid) continue;
      final parent = s.parentSessionId;
      return (parent != null && parent.isNotEmpty) || s.origin == 'subagent';
    }
    return false;
  }

  @override
  Future<void> setEnabled(bool enabled) async {
    final root = rootOf(_focusedSessionId);
    if (root == null) return;
    await api.callValue<Object?>(
      TeamMethods.setEnabled,
      <String, dynamic>{
        'args': <String, dynamic>{'agentId': root, 'enabled': enabled},
      },
      parse: (dynamic v) => v,
    );
    if (_disposed) return;
    // 先等在飞的重拉落地再权威重拉:在飞那次可能读到写入前的投影,
    // 若复用它的结果,开关会回跳到旧值直到下次事件触发。
    try {
      await _inFlight;
    } catch (_) {}
    if (_disposed) return;
    await _fetch();
  }

  void _scheduleRefresh({bool immediate = false}) {
    if (_disposed) return;
    _refreshDebounce?.cancel();
    // immediate(用户动作后的权威重拉/mutate 成功/探测)零延迟;
    // 事件触发走滑动静默窗 [refreshWindow] —— 风暴期间窗口持续滑动,
    // 静默期满才拉一次。
    _refreshDebounce = Timer(immediate ? Duration.zero : refreshWindow, () {
      if (!_disposed) refresh();
    });
  }

  Future<void> _fetch() async {
    final root = rootOf(_focusedSessionId);
    if (root == null) return;
    _probedRoot = root;
    viewCalls += 1;
    if (_snapshot.phase == TeamLoadPhase.idle) {
      _snapshot = const TeamSnapshot(phase: TeamLoadPhase.loading);
      _emit();
    }
    try {
      final view = await _fetchSource(root);
      if (_disposed) return;
      // 增量合并:按 id diff,未变行保留原对象引用;整个快照零变化时
      // 保留旧 snapshot 对象且不广播(重拉不再表现为「面板整页刷新」;
      // UI 的 identical 判断成立)。本地行内 status 翻转以服务端为权威
      // 覆盖(竞态窗口极小)。
      final previous = _snapshot;
      final (membersChanged, mergedMembers) = _mergeMembers(
          previous.phase == TeamLoadPhase.ready
              ? previous.members
              : const <TeamMember>[],
          view.members);
      final (tasksChanged, mergedTasks) = _mergeTasks(
          previous.phase == TeamLoadPhase.ready
              ? previous.tasks
              : const <TeamTask>[],
          view.tasks);
      final modeChanged = previous.enabled != view.enabled ||
          previous.failure != view.failure ||
          previous.modeToggleAvailable != view.modeToggleAvailable;
      if (!membersChanged &&
          !tasksChanged &&
          !modeChanged &&
          previous.phase == TeamLoadPhase.ready &&
          previous.rootSessionId == root) {
        return; // 零变化:引用稳定,不广播
      }
      _snapshot = TeamSnapshot(
        phase: TeamLoadPhase.ready,
        members: mergedMembers,
        tasks: mergedTasks,
        rootSessionId: root,
        enabled: view.enabled,
        failure: view.failure,
        modeToggleAvailable: view.modeToggleAvailable,
      );
      _emit();
    } on _TeamMissing catch (_) {
      if (_disposed) return;
      // 投影整体缺席:宿主无团队能力/会话无团队/迁移降级 —— 与旧 404 同位
      //(终态降级,入口隐藏;team/* 事件仍会触发重拉,团队晚建自愈)。
      _snapshot = TeamSnapshot(
        phase: TeamLoadPhase.missing,
        members: const <TeamMember>[],
        tasks: const <TeamTask>[],
        rootSessionId: root,
      );
      _emit();
    } on CarrierError catch (e) {
      if (_disposed) return;
      // 到这里的 404 = 源端点整条退役且投影源也不在(0.1.5/0.1.6 未装
      // profile 的宿主)→ missing;其余瞬态 → error(面板内重试)。
      final missing = e.httpStatus == 404;
      _snapshot = TeamSnapshot(
        phase: missing ? TeamLoadPhase.missing : TeamLoadPhase.error,
        error: missing ? null : _errorText(e),
        members: const <TeamMember>[],
        tasks: const <TeamTask>[],
        rootSessionId: root,
      );
      _emit();
    } on Object catch (e) {
      if (_disposed) return;
      _snapshot = TeamSnapshot(
        phase: TeamLoadPhase.error,
        error: _errorText(e),
        members: const <TeamMember>[],
        tasks: const <TeamTask>[],
        rootSessionId: root,
      );
      _emit();
    }
  }

  /// 源选择:0.1.5~0.1.7 宿主走 agentTeams/view;view 404(0.2.1+ 宿主
  /// Remote API 退役)后本代际记住,直接走投影源 —— 免得每次刷新都先
  /// 白付一发 404。注意不能在这里调 refresh():此刻 _inFlight 已指向
  /// 本调用链,重入 = 自等待死锁。
  Future<TeamSnapshot> _fetchSource(String root) {
    if (_viewRetired) return _fetchProjectionSnapshot(root);
    return _fetchViewSnapshot(root).catchError((Object e) {
      if (e is CarrierError && e.httpStatus == 404) {
        _viewRetired = true;
        return _fetchProjectionSnapshot(root);
      }
      throw e;
    });
  }

  /// 0.1.5~0.1.7 宿主:agentTeams/view 快照(members 带 status)。
  Future<TeamSnapshot> _fetchViewSnapshot(String root) async {
    return api.callValue<TeamSnapshot>(
      TeamMethods.view,
      <String, dynamic>{
        // wire 参数名:Agent 类型参数在 typert 生成时统一叫 agentId
        // (与 goals 同款;活体实测 agentTeams/view descriptor)。
        'args': <String, dynamic>{'agentId': root},
      },
      parse: _parseView,
    );
  }

  /// 0.2.1+ 宿主:session/projections 的 agentTeam 投影。
  /// 投影缺席抛 [_TeamMissing](missing 语义);成员 phase 折 status 时
  /// 保留本地 running/idle(投影不含轮次活动,行内维护值更新鲜)。
  /// 0.2.1-rc.2 起:enabled 显式 false(Team 模式关)= 缺席;无 members 键
  /// (成员归子代理导航);任务滤 'deleted' 墓碑。
  Future<TeamSnapshot> _fetchProjectionSnapshot(String root) async {
    final value = await api.callValue<Map<String, dynamic>?>(
      TeamMethods.projections,
      <String, dynamic>{
        'args': <String, dynamic>{
          'request': <String, dynamic>{'sessionId': root},
        },
      },
      parse: (dynamic v) => v is Map<String, dynamic> ? v : null,
    );
    final values = value?['values'];
    if (values is! Map<String, dynamic>) throw const _TeamMissing();
    final rawTeam = values['agentTeam'];
    if (rawTeam is! Map<String, dynamic>) throw const _TeamMissing();
    // enabled 缺键 = 0.2.1-rc.1 旧形状,按在场处理且无模式开关;显式
    // bool = 0.3.0 宿主(有 agentTeams/setEnabled)→ 开关可用(根会话才出)。
    final rawEnabled = rawTeam['enabled'];
    final enabled = rawEnabled is bool ? rawEnabled : true;
    final rawFailure = rawTeam['failure'];
    final failure = rawFailure is String && rawFailure.isNotEmpty
        ? rawFailure
        : null;
    final prevById = <String, TeamMember>{
      for (final m in _snapshot.members) m.id: m,
    };
    final members = <TeamMember>[];
    if (rawTeam['members'] is List) {
      for (final item in rawTeam['members'] as List) {
        if (item is! Map<String, dynamic>) continue;
        final member = _memberFromProjection(item, prevById[item['id']]);
        if (member != null) members.add(member);
      }
    }
    final tasks = <TeamTask>[];
    if (rawTeam['tasks'] is List) {
      for (final item in rawTeam['tasks'] as List) {
        final task = TeamTask.parse(item);
        if (task != null && !task.deleted) tasks.add(task);
      }
    }
    return TeamSnapshot(
      phase: TeamLoadPhase.ready,
      members: List.unmodifiable(members),
      tasks: List.unmodifiable(tasks),
      enabled: enabled,
      failure: failure,
      modeToggleAvailable: rawEnabled is bool && !_focusIsSubagent(),
    );
  }

  /// 投影成员行 → TeamMember。phase 是持久生命周期(active/provisioning/
  /// failed),不是运行态:active 时沿用本地行内维护的 running/idle(无
  /// 本地值记 idle),终态(failed/provisioning)直接落位;error 进
  /// diagnostics。
  static TeamMember? _memberFromProjection(
      Map<String, dynamic> json, TeamMember? prev) {
    final id = json['id'];
    final name = json['name'];
    final role = json['role'];
    final phase = json['phase'];
    if (id is! String || name is! String || role is! String || phase is! String) {
      return null;
    }
    final String status;
    switch (phase) {
      case 'failed':
        status = kMemberFailed;
      case 'provisioning':
        status = kMemberProvisioning;
      default:
        status = prev?.status == kMemberRunning ? kMemberRunning : kMemberIdle;
    }
    final error = json['error'];
    return TeamMember(
      id: id,
      name: name,
      role: role,
      status: status,
      diagnostics: error is String && error.isNotEmpty
          ? <String>[error]
          : const <String>[],
    );
  }

  static TeamSnapshot _parseView(dynamic value) {
    if (value is! Map) {
      throw const FormatException('agentTeams/view: value 不是对象');
    }
    final members = <TeamMember>[];
    if (value['members'] is List) {
      for (final item in value['members'] as List) {
        final member = TeamMember.parse(item);
        if (member != null) members.add(member);
      }
    }
    final tasks = <TeamTask>[];
    if (value['tasks'] is List) {
      for (final item in value['tasks'] as List) {
        final task = TeamTask.parse(item);
        if (task != null && !task.deleted) tasks.add(task);
      }
    }
    return TeamSnapshot(
      phase: TeamLoadPhase.ready,
      members: List.unmodifiable(members),
      tasks: List.unmodifiable(tasks),
    );
  }

  // ── 动作(0.1.7-alpha.2 起任务板只读,无远程写端点)─────────────────

  // ── 代际与生命周期 ───────────────────────────────────────────────────

  /// 成员运行态行内翻转:api-session/status(member id = 会话 id,见
  /// roster.ts)到达时零 RPC 更新对应成员行 —— 这是**唯一**能实时捕捉
  /// running/idle 翻转的通道(team/* 日志事件不含 status;旧实现靠消息
  /// 事件重拉顺带捞到,频率与语义都不对)。running=false 只折回 idle
  /// (provisioning/failed 等终态不翻转,交由 view 对账)。
  void _onHostFrame(HostFrame frame) {
    if (_disposed) return;
    if (frame is! HostFrameHostSessionStatus) return;
    final snap = _snapshot;
    if (snap.phase != TeamLoadPhase.ready) return;
    var changed = false;
    final members = <TeamMember>[];
    for (final m in snap.members) {
      if (m.id != frame.sessionId) {
        members.add(m);
        continue;
      }
      final target = frame.running
          ? kMemberRunning
          : (m.status == kMemberRunning ? kMemberIdle : m.status);
      if (target == m.status) {
        members.add(m);
      } else {
        changed = true;
        members.add(TeamMember(
          id: m.id,
          name: m.name,
          role: m.role,
          status: target,
          description: m.description,
          provider: m.provider,
          context: m.context,
          model: m.model,
          diagnostics: m.diagnostics,
        ));
      }
    }
    if (!changed) return;
    _snapshot = TeamSnapshot(
      phase: TeamLoadPhase.ready,
      members: members,
      tasks: snap.tasks,
      rootSessionId: snap.rootSessionId,
      enabled: snap.enabled,
      failure: snap.failure,
      modeToggleAvailable: snap.modeToggleAvailable,
    );
    _emit();
  }

  /// view 结果按 id 增量合并 members:字段全等保留旧对象引用。
  (bool, List<TeamMember>) _mergeMembers(
      List<TeamMember> oldMembers, List<TeamMember> fresh) {
    final oldById = <String, TeamMember>{for (final m in oldMembers) m.id: m};
    var changed = oldMembers.length != fresh.length;
    final out = <TeamMember>[];
    for (final f in fresh) {
      final o = oldById[f.id];
      if (o != null &&
          o.name == f.name &&
          o.role == f.role &&
          o.status == f.status &&
          o.description == f.description &&
          o.provider == f.provider &&
          o.context == f.context &&
          o.model == f.model &&
          _sameStrings(o.diagnostics, f.diagnostics)) {
        out.add(o);
        continue;
      }
      changed = true;
      out.add(f);
    }
    return (changed, changed ? out : oldMembers);
  }

  /// view 结果按 id 增量合并 tasks:字段全等保留旧对象引用。
  (bool, List<TeamTask>) _mergeTasks(
      List<TeamTask> oldTasks, List<TeamTask> fresh) {
    final oldById = <String, TeamTask>{for (final t in oldTasks) t.id: t};
    var changed = oldTasks.length != fresh.length;
    final out = <TeamTask>[];
    for (final f in fresh) {
      final o = oldById[f.id];
      if (o != null &&
          o.revision == f.revision &&
          o.subject == f.subject &&
          o.description == f.description &&
          o.status == f.status &&
          o.ownerId == f.ownerId &&
          o.ownerName == f.ownerName &&
          o.ready == f.ready &&
          _sameStrings(o.blockedBy, f.blockedBy) &&
          _sameStrings(o.writeScopes, f.writeScopes) &&
          _sameStrings(o.writeScopeWarnings, f.writeScopeWarnings)) {
        out.add(o);
        continue;
      }
      changed = true;
      out.add(f);
    }
    return (changed, changed ? out : oldTasks);
  }

  static bool _sameStrings(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _onGeneration(ConnectionSnapshot snap) {
    if (_disposed) return;
    if (snap.phase != ConnectionPhase.ready) return;
    if (snap.generation == _lastReadyGeneration) return;
    _lastReadyGeneration = snap.generation;
    _probedRoot = null;
    _viewRetired = false;
    _snapshot = const TeamSnapshot();
    _emit();
    // 新主机世界:按当前焦点重新探测(事件触发器随后由 setFocus/面板
    // 打开重绑;此处也直接重绑一次,防 UI 层没有再次 setFocus 的路径)。
    _rebindTrigger(rootOf(_focusedSessionId));
    _maybeProbe();
  }

  void _emit() {
    if (!_snapshotsController.isClosed) _snapshotsController.add(_snapshot);
  }

  static String _rpcMessage(RpcBusinessError e) {
    final json = e.error.toJson();
    final code = json['code'] is String ? json['code'] as String : 'rpc-error';
    final message = json['message'] is String ? json['message'] as String : '';
    return message.isEmpty ? code : '$code: $message';
  }

  static String _errorText(Object e) {
    if (e is CarrierError) return tr.connection.transportFailed(e.toString());
    if (e is ApiTimeout) return tr.connection.fetchTimedOut;
    if (e is RpcBusinessError) return _rpcMessage(e);
    return e.toString();
  }

  @override
  void dispose() {
    _disposed = true;
    _refreshDebounce?.cancel();
    _triggerSub?.cancel();
    _genSub?.cancel();
    _hostSub?.cancel();
    _snapshotsController.close();
  }
}
