// TeamStore — Agent Teams 域(dsh 0.1.5 experimental agent-team 包;web
// client-ui-agent-team 面板对齐)。
//
// 契约(事实源:packages/experimental/agent-team/src/index.ts @ 0.1.5-rc.2):
// - TeamService 是 TypertRemoteService(服务名 agentTeams),Remote API 只
//   有三个端点,wire 参数名 = TS 参数名逐字:
//     POST /api/agentTeams/view        {args:{agent:<rootSessionId>}}
//       → {members:[TeamMemberView], tasks:[TeamTaskView]}
//     POST /api/agentTeams/createTask  {args:{agent, request:{subject,
//       description, blockedBy, writeScopes}}}
//     POST /api/agentTeams/updateTask  {args:{agent, request:{taskId,
//       expectedRevision, action, subject?, description?, blockedBy?,
//       writeScopes?, owner?}}}
//       两者 value = {ok:true,value:TeamTaskView} | {ok:false,error:{code:
//       'team-task-conflict'|'team-rejected', message}} —— 业务结果不是
//       载波错误(服务端故意保留 Team 拒绝为结果)。
// - agent 参数 = root 会话 id 字符串(typert lookup 'agent' → 活 Agent);
//   当前会话是子会话时先沿 parentSessionId 解析到根(web leadSessionId
//   同款)。view/createTask 对任意成员可用,updateTask 按 owner/Lead 鉴权
//   —— 面板以 root 会话身份调用 = Lead 权威(与 web 一致)。
// - **无实时订阅**:agentTeam 投影只注册在 host-only 的
//   SessionProjectionStateMap,不进 follow 快照的 projections 块;客户端
//   权威状态只能拉 view 快照。team/* 事件(team/member、team/task、
//   team/message/queued、team/message/delivered,data.version=2)进 Lead
//   会话日志 —— **member/task 事件触发静默窗重拉**(风暴收敛),
//   **message/* 事件不触发**(view 不含消息,不可能改变其内容);
//   成员 running/idle 翻转不发 team/* 事件,由 api-session/status 帧
//   **行内维护**(零 RPC)。重拉结果按 id diff 合并,零变化不广播。
// - 无 spawn/interrupt 远程端点(那是模型工具面):客户端绝不伪造,
//   面板只读 roster + 任务板 CAS。
// - opt-in:宿主未装 @deepseek-ai/dsh-experimental-agent-team-profile 时
//   端点 404 → phase=missing → UI 入口隐藏(cordis rc.6 降级同款)。
//   experimental 包无稳定性承诺:解析全防御,未知字段收窄丢弃。
import 'dart:async';

import 'package:singleman/connection/api_client.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/l10n/tr.dart';
import 'package:singleman/sessions/session_store.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

/// 远程端点(dsh-experimental-agent-team;斜杠命名,typert 直连)。
abstract final class TeamMethods {
  TeamMethods._();
  static const String view = 'agentTeams/view';
  static const String createTask = 'agentTeams/createTask';
  static const String updateTask = 'agentTeams/updateTask';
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

/// roster 一行(TeamMemberView;web 同名视图对齐)。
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
  final String? ownerName;
  final bool ready;
  final List<String> writeScopeWarnings;

  bool get pending => status == kTaskPending;
  bool get inProgress => status == kTaskInProgress;
  bool get completed => status == kTaskCompleted;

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
/// - missing:宿主 404(未装 experimental profile)→ 入口隐藏,本代际
///   不再重探(代际翻转重置);
/// - error:瞬态失败 → 入口仍渲染(面板内重试;失败必须有重试入口纪律)。
enum TeamLoadPhase { idle, loading, ready, missing, error }

/// 域快照(单一事实源;UI 只读)。
class TeamSnapshot {
  const TeamSnapshot({
    this.phase = TeamLoadPhase.idle,
    this.error,
    this.members = const <TeamMember>[],
    this.tasks = const <TeamTask>[],
    this.rootSessionId,
  });
  final TeamLoadPhase phase;
  final String? error;
  final List<TeamMember> members;
  final List<TeamTask> tasks;

  /// 本快照描述的团队(= root 会话 id);null = 尚未定位。
  final String? rootSessionId;

  bool get ready => phase == TeamLoadPhase.ready;

  /// 入口可见性(ready/error 有证据;missing/无证据不渲染)。
  bool get entryVisible =>
      phase == TeamLoadPhase.ready || phase == TeamLoadPhase.error;

  /// 运行中成员数(徽标)。
  int get runningCount =>
      members.where((m) => m.status == kMemberRunning).length;
}

/// 动作回执(面板行内联展示;不抛异常)。
class TeamActionResult {
  const TeamActionResult({required this.ok, this.conflict = false, this.message});
  final bool ok;

  /// CAS 冲突(updateTask 的 team-task-conflict):权威状态已自动重拉,
  /// UI 提示用户在最新板上重试。
  final bool conflict;
  final String? message;
}

/// UI 注入面(测试可替换)。
abstract class TeamStoreView {
  TeamSnapshot get snapshot;
  Stream<TeamSnapshot> get snapshots;

  /// 当前焦点会话对应的 root 会话 id(子会话沿 parentSessionId 上溯)。
  String? rootOf(String? sessionId);

  /// UI 选中会话变化时调用:解析 root、重绑触发器、按需探测。
  void setFocus(String? sessionId);
  Future<void> refresh();
  Future<TeamActionResult> createTask({
    required String subject,
    String description = '',
    List<String> blockedBy = const <String>[],
    List<String> writeScopes = const <String>[],
  });
  Future<TeamActionResult> updateTask(
    String taskId, {
    required int expectedRevision,
    required String action,
    String? subject,
    String? description,
    List<String>? blockedBy,
    List<String>? writeScopes,
    String? owner,
  });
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
      final view = await api.callValue<TeamSnapshot>(
        TeamMethods.view,
        <String, dynamic>{
          // wire 参数名:Agent 类型参数在 typert 生成时统一叫 agentId
          // (与 goals 同款;活体实测 agentTeams/view descriptor)。
          'args': <String, dynamic>{'agentId': root},
        },
        parse: _parseView,
      );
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
      if (!membersChanged &&
          !tasksChanged &&
          previous.phase == TeamLoadPhase.ready &&
          previous.rootSessionId == root) {
        return; // 零变化:引用稳定,不广播
      }
      _snapshot = TeamSnapshot(
        phase: TeamLoadPhase.ready,
        members: mergedMembers,
        tasks: mergedTasks,
        rootSessionId: root,
      );
      _emit();
    } on CarrierError catch (e) {
      if (_disposed) return;
      // 404 = 宿主未装 agent-team profile:终态降级,本代际不再打扰。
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
        if (task != null) tasks.add(task);
      }
    }
    return TeamSnapshot(
      phase: TeamLoadPhase.ready,
      members: List.unmodifiable(members),
      tasks: List.unmodifiable(tasks),
    );
  }

  // ── 动作 ─────────────────────────────────────────────────────────────

  @override
  Future<TeamActionResult> createTask({
    required String subject,
    String description = '',
    List<String> blockedBy = const <String>[],
    List<String> writeScopes = const <String>[],
  }) {
    return _mutate(TeamMethods.createTask, <String, dynamic>{
      'subject': subject,
      'description': description,
      'blockedBy': blockedBy,
      'writeScopes': writeScopes,
    });
  }

  @override
  Future<TeamActionResult> updateTask(
    String taskId, {
    required int expectedRevision,
    required String action,
    String? subject,
    String? description,
    List<String>? blockedBy,
    List<String>? writeScopes,
    String? owner,
  }) {
    return _mutate(TeamMethods.updateTask, <String, dynamic>{
      'taskId': taskId,
      'expectedRevision': expectedRevision,
      'action': action,
      if (subject != null) 'subject': subject,
      if (description != null) 'description': description,
      if (blockedBy != null) 'blockedBy': blockedBy,
      if (writeScopes != null) 'writeScopes': writeScopes,
      if (owner != null) 'owner': owner,
    });
  }

  /// 统一写管道:业务 {ok,value}|{ok:false,error} 信封在 value 层,不在
  /// 载波层 —— team-task-conflict 折 conflict 位并触发权威重拉;其余
  /// 载波错误折失败回执(写操作绝不自动重发)。
  Future<TeamActionResult> _mutate(String method, Map<String, dynamic> request) async {
    final root = rootOf(_focusedSessionId);
    if (root == null) {
      return TeamActionResult(ok: false, message: tr.team.errorFallback);
    }
    try {
      final result = await api.callValue<TeamActionResult>(
        method,
        <String, dynamic>{
          'args': <String, dynamic>{
            'agentId': root,
            'request': request,
          },
        },
        parse: (dynamic value) {
          if (value is! Map) {
            throw const FormatException('agentTeams mutation: value 不是对象');
          }
          if (value['ok'] == true) {
            // 成功不就地拼装任务:权威状态一律重拉(view 快照含
            // ownerName/ready 等富化字段,本地拼不全)。
            return const TeamActionResult(ok: true);
          }
          final error = value['error'];
          var code = '';
          var message = '';
          if (error is Map) {
            code = error['code'] is String ? error['code'] as String : '';
            message = error['message'] is String ? error['message'] as String : '';
          }
          final conflict = code == 'team-task-conflict';
          return TeamActionResult(
            ok: false,
            conflict: conflict,
            message: message.isEmpty
                ? (conflict ? tr.team.conflictToast : tr.team.rejectedFallback)
                : message,
          );
        },
      );
      _scheduleRefresh(immediate: true);
      return result;
    } on RpcBusinessError catch (e) {
      return TeamActionResult(ok: false, message: _rpcMessage(e));
    } on ApiTimeout {
      return TeamActionResult(ok: false, message: tr.connection.actionTimedOut);
    } on CarrierError catch (e) {
      return TeamActionResult(
          ok: false, message: tr.connection.transportFailed(e.toString()));
    } on FormatException catch (e) {
      return TeamActionResult(ok: false, message: e.message);
    } on Object catch (e) {
      return TeamActionResult(ok: false, message: e.toString());
    }
  }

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
