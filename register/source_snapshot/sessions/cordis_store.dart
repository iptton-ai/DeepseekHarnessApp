// CordisStore — 动态 Cordis 插件域(web ui-cordis 侧栏面板对齐)。
//
// 契约(DSH-PROTOCOL §9 + dsh-cordis-host-runner/typert.remote-client,rc.7 源):
// - 拉取:POST /api/dynamicCordisRunner/inventory {args:{}} → 内层 RemoteResult
//   信封 {ok:true,value:[rows]}(typert RemoteResult 端点比裸数组端点多一层)
// - 推送:host/remote-event 转发 4 个 cordis 事件(request-run /
//   request-run-resolved / dynamic-package / dynamic-retract);转发事件
//   **重连不重放** → 事件只当触发器,权威状态一律重拉 inventory 对账
//   (web reconcileApprovals 同款)
// - 动作(全部斜杠端点,RemoteResult 内层信封):
//   批准  = runHostHalf {agentId,pluginId,packageId,mode,requestId,approveFutureVersions}
//   拒绝  = resolveRequestRun {requestId, resolution:{ok:false,reason:'rejected'}}
//   运行  = runHostHalf {requestId:null,approveFutureVersions:false}(用户手势
//           本身即授权;选包≠current → mode:'update')
//   停止  = stopFromPanel {agentId,pluginId}
//   删除  = undefineFromPanel {agentId,pluginId}
// - 移动端没有浏览器 Client 半:批准 = 启动 Host 半;带 client 半的包停在
//   client-pending(任一网页打开时自动挂载),面板如实展示该状态,绝不
//   伪造 client activation resolution
// - rc.6 及更早主机无此端点(404)→ degraded 且 rows 恒空 → UI 入口隐藏
import 'dart:async';

import 'package:singleman/connection/api_client.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/l10n/tr.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

/// 远程端点(dsh-cordis-host-runner;斜杠命名,typert 直连)。
abstract final class CordisMethods {
  CordisMethods._();
  static const String inventory = 'dynamicCordisRunner/inventory';
  static const String runHostHalf = 'dynamicCordisRunner/runHostHalf';
  static const String resolveRequestRun = 'dynamicCordisRunner/resolveRequestRun';
  static const String stopFromPanel = 'dynamicCordisRunner/stopFromPanel';
  static const String undefineFromPanel = 'dynamicCordisRunner/undefineFromPanel';
}

/// 转发的 cordis 事件名(host/remote-event 的 event 字符串)。
abstract final class CordisEventNames {
  CordisEventNames._();
  static const String requestRun = 'cordis/request-run';
  static const String requestRunResolved = 'cordis/request-run-resolved';
  static const String dynamicPackage = 'cordis/dynamic-package';
  static const String dynamicRetract = 'cordis/dynamic-retract';
}

/// 面板可见状态(移动端纯 inventory 推导;web 的 orchestrating 属于
/// 浏览器加载过程,移动端观察不到,归并进 starting)。
enum CordisPluginStatus {
  /// 有 client 半的激活请求等待用户决定。
  awaitingApproval,

  /// Host 半启动中。
  starting,

  /// 运行中(client 半已由某网页挂载或包无 client 半)。
  running,

  /// Host 半已启动,client 半等任一网页挂载(移动端批准后的常态)。
  clientPending,

  /// 无活动 run。
  stopped,

  /// 最近一次激活失败。
  failed,
}

String cordisStatusLabel(CordisPluginStatus s) => switch (s) {
      CordisPluginStatus.awaitingApproval => tr.connection.cordisAwaitingApproval,
      CordisPluginStatus.starting => tr.connection.cordisStarting,
      CordisPluginStatus.running => tr.connection.cordisRunning,
      CordisPluginStatus.clientPending => tr.connection.cordisClientPending,
      CordisPluginStatus.stopped => tr.connection.cordisStopped,
      CordisPluginStatus.failed => tr.connection.cordisFailed,
    };

/// inventory 行内的一个 Package 版本(源码无关元数据)。
class CordisPackageMeta {
  const CordisPackageMeta({
    required this.packageId,
    required this.name,
    required this.purpose,
    required this.hasHostHalf,
    required this.hasClientHalf,
  });
  final String packageId;
  final String name;
  final String purpose;
  final bool hasHostHalf;
  final bool hasClientHalf;

  static CordisPackageMeta? _parse(dynamic json) {
    if (json is! Map) return null;
    final id = json['packageId'];
    if (id is! String) return null;
    return CordisPackageMeta(
      packageId: id,
      name: json['name'] is String ? json['name'] as String : id,
      purpose: json['purpose'] is String ? json['purpose'] as String : '',
      hasHostHalf: json['hasHostHalf'] == true,
      hasClientHalf: json['hasClientHalf'] == true,
    );
  }
}

/// 最近一次激活尝试(latestRun;含审批位与两半状态)。
class CordisRunAttemptView {
  const CordisRunAttemptView({
    required this.pluginRunId,
    required this.packageId,
    required this.status,
    this.mode,
    this.approvalRequestId,
    this.requiresApproval,
    this.hostStatus,
    this.clientStatus,
    this.errorMessage,
  });
  final String pluginRunId;
  final String packageId;
  final String status;
  final String? mode;
  final String? approvalRequestId;
  final bool? requiresApproval;
  final String? hostStatus;
  final String? clientStatus;
  final String? errorMessage;

  static CordisRunAttemptView? _parse(dynamic json) {
    if (json is! Map) return null;
    final runId = json['pluginRunId'];
    final pkgId = json['packageId'];
    final status = json['status'];
    if (runId is! String || pkgId is! String || status is! String) return null;
    String? errorMessage;
    final error = json['error'];
    if (error is Map && error['message'] is String) {
      errorMessage = error['message'] as String;
    }
    return CordisRunAttemptView(
      pluginRunId: runId,
      packageId: pkgId,
      status: status,
      mode: json['mode'] is String ? json['mode'] as String? : null,
      approvalRequestId:
          json['approvalRequestId'] is String ? json['approvalRequestId'] as String? : null,
      requiresApproval: json['requiresApproval'] is bool ? json['requiresApproval'] as bool? : null,
      hostStatus: _halfStatus(json['host']),
      clientStatus: _halfStatus(json['client']),
      errorMessage: errorMessage,
    );
  }

  static String? _halfStatus(dynamic half) =>
      half is Map && half['status'] is String ? half['status'] as String : null;
}

/// inventory 一行 = 一个稳定 Plugin(跨版本)。
class CordisPluginRow {
  const CordisPluginRow({
    required this.pluginId,
    required this.agentId,
    required this.packages,
    this.currentPackageId,
    this.nextPackageId,
    this.activeRun,
    this.latestRun,
  });
  final String pluginId;
  final String agentId;
  final List<CordisPackageMeta> packages;
  final String? currentPackageId;
  final String? nextPackageId;
  final String? activeRun;

  /// 最近激活尝试(awaiting-approval 诊断都在这里)。
  final CordisRunAttemptView? latestRun;

  static CordisPluginRow? _parse(dynamic json) {
    if (json is! Map) return null;
    final pluginId = json['pluginId'];
    final agentId = json['agentId'];
    if (pluginId is! String || agentId is! String) return null;
    final pkgs = <CordisPackageMeta>[];
    if (json['packages'] is List) {
      for (final p in json['packages'] as List) {
        final meta = CordisPackageMeta._parse(p);
        if (meta != null) pkgs.add(meta);
      }
    }
    String? activeRun;
    final run = json['activeRun'];
    if (run is Map && run['pluginRunId'] is String) {
      activeRun = run['pluginRunId'] as String;
    }
    return CordisPluginRow(
      pluginId: pluginId,
      agentId: agentId,
      packages: List.unmodifiable(pkgs),
      currentPackageId:
          json['currentPackageId'] is String ? json['currentPackageId'] as String? : null,
      nextPackageId: json['nextPackageId'] is String ? json['nextPackageId'] as String? : null,
      activeRun: activeRun,
      latestRun: CordisRunAttemptView._parse(json['latestRun']),
    );
  }

  /// 面板可见状态(web cordisVisibleStatus 的 inventory-only 推导)。
  CordisPluginStatus get status {
    final latest = latestRun;
    if (latest != null) {
      switch (latest.status) {
        case 'awaiting-approval':
          return CordisPluginStatus.awaitingApproval;
        case 'starting-host':
          return CordisPluginStatus.starting;
        case 'failed':
        case 'rejected':
          return CordisPluginStatus.failed;
      }
    }
    if (activeRun == null) return CordisPluginStatus.stopped;
    if (latest?.status == 'client-pending' || latest?.clientStatus == 'pending') {
      return CordisPluginStatus.clientPending;
    }
    return CordisPluginStatus.running;
  }

  /// 待审批请求 id(latestRun 的 approvalRequestId;仅 awaiting 状态可信)。
  String? get pendingApprovalRequestId {
    final latest = latestRun;
    if (latest == null || latest.status != 'awaiting-approval') return null;
    return latest.approvalRequestId;
  }

  /// 选中目标版本(默认 next → current → 最新定义)。
  CordisPackageMeta? targetPackage([String? selectedId]) {
    if (selectedId != null) {
      for (final p in packages) {
        if (p.packageId == selectedId) return p;
      }
    }
    final id = nextPackageId ?? currentPackageId ??
        (packages.isEmpty ? null : packages.last.packageId);
    if (id == null) return null;
    for (final p in packages) {
      if (p.packageId == id) return p;
    }
    return null;
  }

  CordisPackageMeta? packageById(String? id) {
    if (id == null) return null;
    for (final p in packages) {
      if (p.packageId == id) return p;
    }
    return null;
  }
}

/// 一条待审批的 client 激活请求(cordis/request-run 事件 / inventory 对账)。
class CordisApprovalRequest {
  const CordisApprovalRequest({
    required this.requestId,
    required this.agentId,
    required this.pluginId,
    required this.packageId,
    required this.mode,
    required this.name,
    required this.purpose,
  });
  final String requestId;
  final String agentId;
  final String pluginId;
  final String packageId;
  final String mode;
  final String name;
  final String purpose;
}

/// 动作回执(面板行内联展示;不抛异常)。
class CordisActionResult {
  const CordisActionResult({required this.ok, this.message});
  final bool ok;
  final String? message;
}

/// 装载相位:degraded = 最近一次拉取失败(保留旧 rows,UI 可重试)。
enum CordisLoadPhase { loading, ready, degraded }

/// 域快照(单一事实源;UI 只读)。
class CordisSnapshot {
  const CordisSnapshot({
    this.phase = CordisLoadPhase.loading,
    this.error,
    this.rows = const <CordisPluginRow>[],
    this.approvals = const <CordisApprovalRequest>[],
  });
  final CordisLoadPhase phase;
  final String? error;
  final List<CordisPluginRow> rows;
  final List<CordisApprovalRequest> approvals;

  /// 入口可见性(web 同款:清单为空则整个入口不渲染)。
  bool get hasContent => rows.isNotEmpty || approvals.isNotEmpty;

  int get approvalCount => approvals.length;

  int get runningCount => rows
      .where((r) =>
          r.status == CordisPluginStatus.running ||
          r.status == CordisPluginStatus.clientPending ||
          r.status == CordisPluginStatus.starting)
      .length;
}

/// UI 注入面(测试/过渡期可替换)。
abstract class CordisStoreView {
  CordisSnapshot get snapshot;
  Stream<CordisSnapshot> get snapshots;

  /// 新审批到达(web 面板自动弹开的移动端对应物:toast/角标源)。
  Stream<CordisApprovalRequest> get newApprovals;

  Future<void> refresh();
  Future<CordisActionResult> approve(String requestId, {bool approveFutureVersions = false});
  Future<CordisActionResult> decline(String requestId);
  Future<CordisActionResult> run(String pluginId, {String? packageId});
  Future<CordisActionResult> stop(String pluginId);
  Future<CordisActionResult> remove(String pluginId);
  void dispose();
}

class CordisStore implements CordisStoreView {
  CordisStore({required this.api, required ConnectionController? connection}) {
    _snapshotsController = StreamController<CordisSnapshot>.broadcast();
    _newApprovalsController = StreamController<CordisApprovalRequest>.broadcast();
    if (connection != null) {
      _genSub = connection.snapshots.listen(_onGeneration);
      _hostSub = connection.hostFrames.listen(_onHostFrame);
    }
  }

  final ApiClient api;
  StreamSubscription<ConnectionSnapshot>? _genSub;
  StreamSubscription<HostFrame>? _hostSub;
  late final StreamController<CordisSnapshot> _snapshotsController;
  late final StreamController<CordisApprovalRequest> _newApprovalsController;

  CordisSnapshot _snapshot = const CordisSnapshot();
  Future<void>? _inFlight;
  Timer? _refreshDebounce;
  int _lastReadyGeneration = 0;
  bool _disposed = false;

  /// 测试钩子:inventory 实际 HTTP 调用次数(事件触发的去抖重拉计数)。
  int inventoryCalls = 0;

  @override
  CordisSnapshot get snapshot => _snapshot;

  @override
  Stream<CordisSnapshot> get snapshots => _snapshotsController.stream;

  @override
  Stream<CordisApprovalRequest> get newApprovals => _newApprovalsController.stream;

  @override
  Future<void> refresh() => _inFlight ??= _fetch().whenComplete(() => _inFlight = null);

  Future<void> _fetch() async {
    inventoryCalls += 1;
    try {
      final rows = await api.callValue<List<CordisPluginRow>>(
        CordisMethods.inventory,
        const <String, dynamic>{'args': <String, dynamic>{}},
        parse: _parseInventory,
      );
      if (_disposed) return;
      // 审批对账(web reconcileApprovals 语义):成功拉取后以 inventory 为
      // 权威全量重建 —— 行内仍 awaiting 的保留(事件先到的复用其更全的
      // name/purpose 元数据),不在清单的移除(已被别端解决/取消)。
      final previous = <String, CordisApprovalRequest>{
        for (final a in _snapshot.approvals) a.requestId: a,
      };
      final next = <String, CordisApprovalRequest>{};
      for (final row in rows) {
        final id = row.pendingApprovalRequestId;
        if (id == null) continue;
        final existing = previous[id];
        if (existing != null) {
          next[id] = existing;
          continue;
        }
        final pkg = row.packageById(row.latestRun?.packageId);
        final discovered = CordisApprovalRequest(
          requestId: id,
          agentId: row.agentId,
          pluginId: row.pluginId,
          packageId: row.latestRun?.packageId ?? '',
          mode: row.latestRun?.mode ?? 'run',
          name: pkg?.name ?? row.pluginId,
          purpose: pkg?.purpose ?? '',
        );
        next[id] = discovered;
        // 对账新发现的审批与事件到达同等通知(web 从 activeRuns 变化
        // 发现,等价):断线窗口错过事件时 toast 仍有第二来源。
        if (!_newApprovalsController.isClosed) {
          _newApprovalsController.add(discovered);
        }
      }
      _snapshot = CordisSnapshot(
        phase: CordisLoadPhase.ready,
        rows: rows,
        approvals: next.values.toList(growable: false),
      );
      _emit();
    } on Object catch (e) {
      if (_disposed) return;
      // 拉取失败保留旧内容 + 错误位(rc.6 主机 404 → rows 恒空 → 入口隐藏)。
      _snapshot = CordisSnapshot(
        phase: CordisLoadPhase.degraded,
        error: _errorText(e),
        rows: _snapshot.rows,
        approvals: _snapshot.approvals,
      );
      _emit();
    }
  }

  static List<CordisPluginRow> _parseInventory(dynamic value) {
    final inner = _stripRemoteResult(value);
    if (inner is! List) {
      throw const FormatException('dynamicCordisRunner/inventory: value 不是数组');
    }
    final rows = <CordisPluginRow>[];
    for (final item in inner) {
      final row = CordisPluginRow._parse(item);
      if (row != null) rows.add(row);
    }
    return rows;
  }

  /// typert RemoteResult 端点信封:{ok,value} | {ok:false,error} 多一层;
  /// 裸端点(commands/list 形态)直接透传。receipt 自带 ok 键但没有
  /// value/error 键,不会被误剥。
  static dynamic _stripRemoteResult(dynamic value) {
    if (value is Map &&
        value['ok'] != null &&
        (value.containsKey('value') || value.containsKey('error'))) {
      if (value['ok'] == true) return value['value'];
      final error = value['error'];
      var message = 'remote error';
      if (error is Map && error['message'] is String) {
        final code = error['code'] is String ? '${error['code']}: ' : '';
        message = code + (error['message'] as String);
      }
      throw FormatException(message);
    }
    return value;
  }

  // ── 事件:只当触发器,权威状态靠重拉对账(转发事件重连不重放) ──

  void _onGeneration(ConnectionSnapshot snap) {
    if (_disposed) return;
    if (snap.phase != ConnectionPhase.ready) return;
    if (snap.generation == _lastReadyGeneration) return;
    _lastReadyGeneration = snap.generation;
    // 新代际 = 新主机世界(host 侧插件是进程本地态):清场重拉。
    _snapshot = const CordisSnapshot();
    _emit();
    _scheduleRefresh();
  }

  void _onHostFrame(HostFrame frame) {
    if (_disposed || frame is! HostFrameHostRemoteEvent) return;
    switch (frame.event) {
      case CordisEventNames.requestRun:
        final request = frame.args.isEmpty ? null : frame.args.first;
        _onRequestRun(request is Map ? request : null);
      case CordisEventNames.requestRunResolved:
        // requestId 离开待决态(任何端先答/取消):本地清 + 重拉对账。
        final resolved = frame.args.isEmpty ? null : frame.args.first;
        if (resolved is Map && resolved['requestId'] is String) {
          _removeApproval(resolved['requestId'] as String);
        }
        _scheduleRefresh();
      case CordisEventNames.dynamicPackage:
      case CordisEventNames.dynamicRetract:
        // 状态翻转(run 上线/撤下):重拉。
        _scheduleRefresh();
    }
  }

  void _onRequestRun(Map<dynamic, dynamic>? request) {
    final requestId = request?['requestId'];
    final agentId = request?['agentId'];
    final pluginId = request?['pluginId'];
    if (requestId is! String || agentId is! String || pluginId is! String) {
      _scheduleRefresh();
      return;
    }
    // requiresApproval=false = 浏览器页可自动激活的通知,不是审批。
    if (request!['requiresApproval'] == true && !_approvalIds().contains(requestId)) {
      final approval = CordisApprovalRequest(
        requestId: requestId,
        agentId: agentId,
        pluginId: pluginId,
        packageId: request['packageId'] is String ? request['packageId'] as String : '',
        mode: request['mode'] is String ? request['mode'] as String : 'run',
        name: request['name'] is String ? request['name'] as String : pluginId,
        purpose: request['purpose'] is String ? request['purpose'] as String : '',
      );
      _snapshot = CordisSnapshot(
        phase: _snapshot.phase,
        error: _snapshot.error,
        rows: _snapshot.rows,
        approvals: [..._snapshot.approvals, approval],
      );
      _emit();
      if (!_newApprovalsController.isClosed) _newApprovalsController.add(approval);
    }
    _scheduleRefresh();
  }

  void _removeApproval(String requestId) {
    if (!_approvalIds().contains(requestId)) return;
    _snapshot = CordisSnapshot(
      phase: _snapshot.phase,
      error: _snapshot.error,
      rows: _snapshot.rows,
      approvals: [
        for (final a in _snapshot.approvals)
          if (a.requestId != requestId) a,
      ],
    );
    _emit();
  }

  Set<String> _approvalIds() =>
      _snapshot.approvals.map((a) => a.requestId).toSet();

  void _scheduleRefresh() {
    _refreshDebounce?.cancel();
    _refreshDebounce = Timer(const Duration(milliseconds: 120), () {
      if (!_disposed) refresh();
    });
  }

  void _emit() {
    if (!_snapshotsController.isClosed) _snapshotsController.add(_snapshot);
  }

  // ── 动作(全部经 RemoteResult 内层信封;回执自带 ok/reason) ──

  @override
  Future<CordisActionResult> approve(String requestId,
      {bool approveFutureVersions = false}) async {
    final request = _snapshot.approvals
        .where((a) => a.requestId == requestId)
        .firstOrNull;
    if (request == null) {
      return CordisActionResult(
          ok: false, message: tr.connection.approvalNotPending);
    }
    final result = await _action(
      CordisMethods.runHostHalf,
      <String, dynamic>{
        'agentId': request.agentId,
        'pluginId': request.pluginId,
        'packageId': request.packageId,
        'mode': request.mode,
        'requestId': requestId,
        'approveFutureVersions': approveFutureVersions,
      },
      successWhen: (map) => map['ok'] == true,
    );
    if (result.ok) {
      // Host 半已启动;client 半等网页挂载(状态由重拉呈现)。
      _removeApproval(requestId);
      _scheduleRefresh();
    }
    return result;
  }

  @override
  Future<CordisActionResult> decline(String requestId) async {
    final result = await _action(
      CordisMethods.resolveRequestRun,
      <String, dynamic>{
        'requestId': requestId,
        'resolution': <String, dynamic>{'ok': false, 'reason': 'rejected'},
      },
      // ack:{accepted}(无 ok 键;accepted=false = 已被别处先答)。
      successWhen: (map) => map['accepted'] == true,
      failureMessage: tr.connection.approvalAlreadyResolved,
    );
    // 无论谁先答,请求都已离开待决态:本地清 + 对账。
    _removeApproval(requestId);
    _scheduleRefresh();
    return result;
  }

  @override
  Future<CordisActionResult> run(String pluginId, {String? packageId}) async {
    final row = _rowOf(pluginId);
    if (row == null) {
      return CordisActionResult(
          ok: false, message: tr.connection.pluginMissingFromInventory);
    }
    final target = row.targetPackage(packageId);
    if (target == null) {
      return CordisActionResult(
          ok: false, message: tr.connection.pluginNoRunnableVersion);
    }
    final mode =
        row.currentPackageId != null && target.packageId != row.currentPackageId
            ? 'update'
            : 'run';
    final result = await _action(
      CordisMethods.runHostHalf,
      <String, dynamic>{
        'agentId': row.agentId,
        'pluginId': pluginId,
        'packageId': target.packageId,
        'mode': mode,
        'requestId': null,
        'approveFutureVersions': false,
      },
      successWhen: (map) => map['ok'] == true,
    );
    if (result.ok) _scheduleRefresh();
    return result;
  }

  @override
  Future<CordisActionResult> stop(String pluginId) async {
    final row = _rowOf(pluginId);
    if (row == null) {
      return CordisActionResult(
          ok: false, message: tr.connection.pluginMissingFromInventory);
    }
    final result = await _action(
      CordisMethods.stopFromPanel,
      <String, dynamic>{'agentId': row.agentId, 'pluginId': pluginId},
      // {ok:false,reason:'not-running'} = 无活动 run,按已停止论(web 同款)。
      successWhen: (map) =>
          map['ok'] == true || map['reason'] == 'not-running',
      notRunningOk: true,
    );
    if (result.ok) _scheduleRefresh();
    return result;
  }

  @override
  Future<CordisActionResult> remove(String pluginId) async {
    final row = _rowOf(pluginId);
    if (row == null) {
      return CordisActionResult(
          ok: false, message: tr.connection.pluginMissingFromInventory);
    }
    final result = await _action(
      CordisMethods.undefineFromPanel,
      <String, dynamic>{'agentId': row.agentId, 'pluginId': pluginId},
      successWhen: (map) => map['ok'] == true,
    );
    if (result.ok) _scheduleRefresh();
    return result;
  }

  CordisPluginRow? _rowOf(String pluginId) {
    for (final row in _snapshot.rows) {
      if (row.pluginId == pluginId) return row;
    }
    return null;
  }

  /// 统一动作管道:args 信封 → RemoteResult 剥层 → receipt 判定。
  Future<CordisActionResult> _action(
    String method,
    Map<String, dynamic> args, {
    required bool Function(Map<dynamic, dynamic> map) successWhen,
    String? failureMessage,
    bool notRunningOk = false,
  }) async {
    try {
      return await api.callValue<CordisActionResult>(
        method,
        <String, dynamic>{'args': args},
        parse: (dynamic value) {
          final receipt = _stripRemoteResult(value);
          if (receipt is! Map) {
            return CordisActionResult(
                ok: false, message: tr.connection.malformedActionResponse);
          }
          if (successWhen(receipt)) {
            return CordisActionResult(
              ok: true,
              message: notRunningOk && receipt['reason'] == 'not-running'
                  ? tr.connection.noRunningInstance
                  : null,
            );
          }
          final reason =
              receipt['reason'] is String ? receipt['reason'] as String : null;
          final message = receipt['message'] is String
              ? receipt['message'] as String
              : (reason != null
                  ? tr.connection.actionFailedReason(reason)
                  : null);
          return CordisActionResult(
            ok: false,
            message:
                message ?? failureMessage ?? tr.connection.actionFailedFallback,
          );
        },
      );
    } on RpcBusinessError catch (e) {
      return CordisActionResult(ok: false, message: _rpcMessage(e));
    } on ApiTimeout {
      return CordisActionResult(
          ok: false, message: tr.connection.actionTimedOut);
    } on CarrierError catch (e) {
      return CordisActionResult(
          ok: false,
          message: tr.connection.transportFailed(e.toString()));
    } on FormatException catch (e) {
      return CordisActionResult(ok: false, message: e.message);
    } on Object catch (e) {
      return CordisActionResult(ok: false, message: e.toString());
    }
  }

  static String _rpcMessage(RpcBusinessError e) {
    // RpcError 是 sealed 生成类:code/message 经 toJson() 读。
    final json = e.error.toJson();
    final code = json['code'] is String ? json['code'] as String : 'rpc-error';
    final message = json['message'] is String ? json['message'] as String : '';
    return message.isEmpty ? code : '$code: $message';
  }

  static String _errorText(Object e) {
    if (e is CarrierError) {
      return tr.connection.transportFailed(e.toString());
    }
    if (e is ApiTimeout) return tr.connection.fetchTimedOut;
    if (e is RpcBusinessError) return _rpcMessage(e);
    return e.toString();
  }

  @override
  void dispose() {
    _disposed = true;
    _refreshDebounce?.cancel();
    _genSub?.cancel();
    _hostSub?.cancel();
    _snapshotsController.close();
    _newApprovalsController.close();
  }
}
