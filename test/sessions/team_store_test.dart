// TeamStore 域测试(dsh 0.1.5 experimental agent-team):
// - view 解析(members/tasks)+ wire 形状({args:{agent:<root>}});
// - root 解析(子会话沿 parentSessionId 上溯);
// - 能力探测:404 → missing(入口隐藏,本代际不重探);瞬态 500 →
//   error(入口可见,可重试);refresh 成功回 ready;
// - 事件触发:team/* 日志事件 → 防抖重拉;非 team 事件不触发;
// - 0.1.7-alpha.2:任务板只读(Remote 仅 view;createTask/updateTask 已
//   退役,假主机同步 404);
// - 0.2.1-rc.2 起(含 0.3.0):agentTeam 投影 = {enabled, tasks, failure?},
//   members 已移除;任务滤 deleted 墓碑、ownerName 缺席回退 ownerId(假主机
//   默认发 0.3.0 形态,rc.1 旧形状按测试显式切换);
// - 0.3.0 模式开关:投影在场即 ready(enabled=false 不再视同缺席 → 入口
//   即开启入口);setEnabled 走 agentTeams/setEnabled {args:{agentId,enabled}}
//   并权威重拉;子会话焦点/无 enabled 键的旧形状不出开关;failure 透传;
//   conversationStarted 由 modelSelection.lastUsed 决定;
// - setFocus 换 root:旧快照失效并重新探测。
// 模式:自建最小假主机(describe + agentTeams/view + mux 流),
// 镜像真实路由形状;SessionStoreView 用持有真 SessionLog 的假实现。
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../helpers/alpha_mux_server.dart';
import 'package:singleman/connection/api_client.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/sessions/session_store.dart';
import 'package:singleman/sessions/team_store.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

class _FakeHost with AlphaMuxServer {
  _FakeHost._(this._server);
  final HttpServer _server;

  Future<void> stop() async {
    for (final ws in muxSockets.toList()) {
      try {
        await ws.close();
      } catch (_) {}
    }
    muxSockets.clear();
    await _server.close(force: true);
  }

  bool teamEnabled = true;
  List<Map<String, dynamic>> members = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> tasks = <Map<String, dynamic>>[];

  /// 接下来 N 次 view 返回 500(载波故障注入)。
  int viewFailTimes = 0;
  int viewRequests = 0;
  Map<String, dynamic>? lastViewArgs;

  /// 0.2.1 形态:agentTeams/view 退役(404),数据走 session/projections
  /// 的 agentTeam 投影。
  bool viewRetired = false;
  bool projectionHasTeam = true;
  /// agentTeam.enabled 的下发值:null = 不带该键(0.2.1-rc.1 旧形状)。
  bool? projectionEnabled = true;
  /// 仅 0.2.1-rc.1 旧形状下发 members;空 = 不带该键(0.2.1-rc.2+ 形态)。
  List<Map<String, dynamic>> projectionMembers = <Map<String, dynamic>>[];
  int projectionRequests = 0;
  Map<String, dynamic>? lastProjectionArgs;

  /// agentTeams/setEnabled(0.3.0 唯一 agentTeams 端点;view 未退役的旧
  /// 宿主没有它 → 404)。
  int setEnabledRequests = 0;
  Map<String, dynamic>? lastSetEnabledArgs;
  int setEnabledFailTimes = 0;

  /// 投影 agentTeam.failure(任务记录无效)。
  String? projectionFailure;

  Uri get baseUri => Uri.parse('http://127.0.0.1:${_server.port}');

  static Future<_FakeHost> start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final host = _FakeHost._(server);
    server.listen((req) => host._handle(req));
    return host;
  }

  Future<void> _handle(HttpRequest req) async {
    final path = req.uri.path;
    // cookie 铸造链路 + remote.mux WS($events ready 等内建端点)。
    if (await handleAlphaCommon(req)) return;
    if (req.method == 'POST' && path == '/api/models/catalog') {
      await handleProbe(req);
      return;
    }
    if (req.method == 'POST' && path == '/api/agentTeams/view') {
      viewRequests += 1;
      final envelope = await _readJson(req);
      lastViewArgs =
          (envelope['payload'] as Map<String, dynamic>)['args'] as Map<String, dynamic>?;
      if (viewFailTimes > 0) {
        viewFailTimes -= 1;
        req.response.statusCode = 500;
        req.response.write('boom');
        await req.response.close();
        return;
      }
      if (!teamEnabled || viewRetired) {
        req.response.statusCode = 404;
        await req.response.close();
        return;
      }
      await _respond(req, envelope['rpcId'], {
        'members': members,
        'tasks': tasks,
      });
      return;
    }
    if (req.method == 'POST' && path == '/api/session/projections') {
      projectionRequests += 1;
      final envelope = await _readJson(req);
      lastProjectionArgs =
          (envelope['payload'] as Map<String, dynamic>)['args'] as Map<String, dynamic>?;
      await _respond(req, envelope['rpcId'], <String, dynamic>{
        'asOfSeq': 10,
        'kind': 'sequenced',
        'values': <String, dynamic>{
          if (projectionHasTeam)
            'agentTeam': <String, dynamic>{
              if (projectionEnabled != null) 'enabled': projectionEnabled,
              if (projectionMembers.isNotEmpty) 'members': projectionMembers,
              if (projectionFailure != null) 'failure': projectionFailure,
              'tasks': tasks,
            },
        },
      });
      return;
    }
    if (req.method == 'POST' && path == '/api/agentTeams/setEnabled') {
      final envelope = await _readJson(req);
      // 旧宿主(0.1.5~0.1.7 view 在册)没有 setEnabled。
      if (!viewRetired) {
        req.response.statusCode = 404;
        await req.response.close();
        return;
      }
      setEnabledRequests += 1;
      lastSetEnabledArgs =
          (envelope['payload'] as Map<String, dynamic>)['args'] as Map<String, dynamic>?;
      if (setEnabledFailTimes > 0) {
        setEnabledFailTimes -= 1;
        req.response.statusCode = 500;
        req.response.write('boom');
        await req.response.close();
        return;
      }
      // 写入落地:投影的 enabled 随之翻转(权威重拉应读到新值)。
      projectionEnabled = lastSetEnabledArgs?['enabled'] as bool?;
      await _respond(req, envelope['rpcId'], <String, dynamic>{});
      return;
    }
    // 0.1.7-alpha.2:agentTeams/createTask|updateTask 已从 Remote API 退役
    // (任务板只读)——假主机同步退役,未知端点一律 404。
    req.response.statusCode = 404;
    await req.response.close();
  }

  Future<Map<String, dynamic>> _readJson(HttpRequest req) async {
    final body = await utf8.decoder.bind(req).join();
    return jsonDecode(body) as Map<String, dynamic>;
  }

  Future<void> _respond(HttpRequest req, Object? rpcId, Object value) async {
    req.response.statusCode = 200;
    req.response.headers.contentType = ContentType.json;
    req.response.write(jsonEncode({
      'type': 'server-response',
      'rpcId': rpcId,
      'result': {'ok': true, 'value': value},
    }));
    await req.response.close();
  }
}

/// SessionStoreView 假件:单一日志 + 可编程摘要表(rootOf 解析用)。
class _FakeSessions implements SessionStoreView {
  _FakeSessions(String rootId) : log = SessionLog(rootId);

  final SessionLog log;
  List<SessionSummary> rows = <SessionSummary>[];

  @override
  Stream<List<SessionSummary>> get summaries => const Stream.empty();

  @override
  List<SessionSummary> get currentSummaries => rows;

  @override
  SessionLog logFor(String sessionId) => log;

  @override
  Future<void> loadHistory(String sessionId) async {}

  @override
  Future<void> loadOlder(String sessionId) async {}

  @override
  Future<String> fork(String sessionId, {int? atSeq}) async => 'fork';
}

SessionSummary _summary(String id, {String? parent}) => SessionSummary(
      sessionId: id,
      updatedAt: 0,
      running: false,
      blank: false,
      parentSessionId: parent,
    );

Map<String, dynamic> _memberRow({
  required String id,
  required String name,
  String role = 'teammate',
  String status = 'idle',
}) =>
    <String, dynamic>{
      'id': id,
      'name': name,
      'role': role,
      'status': status,
      'description': 'desc of $name',
      'context': 'fresh',
      'model': 'fake-model',
      'diagnostics': <String>[],
    };

Map<String, dynamic> _taskRow({
  String id = 'task-1',
  int revision = 1,
  String status = 'pending',
  bool ready = true,
}) =>
    <String, dynamic>{
      'id': id,
      'revision': revision,
      'subject': 'subject of $id',
      'description': 'do things',
      'status': status,
      'blockedBy': <String>[],
      'writeScopes': <String>['src/'],
      'ownerName': status == 'pending' ? null : 'lead',
      'ready': ready,
      'writeScopeWarnings': <String>[],
    };

void main() {
  group('TeamStore 域', () {
    late _FakeHost host;
    late ConnectionController controller;
    late ApiClient api;
    late _FakeSessions sessions;
    late TeamStore store;

    setUp(() async {
      host = await _FakeHost.start();
      controller = ConnectionController(
        baseUri: host.baseUri,
        initialBackoff: const Duration(milliseconds: 30),
        maxBackoff: const Duration(milliseconds: 150),
        probeTimeout: const Duration(milliseconds: 400),
      );
      api = ApiClient(
        baseUri: host.baseUri,
        defaultTimeout: const Duration(milliseconds: 300),
      );
      sessions = _FakeSessions('root-a');
      // 静默窗注入缩短(生产默认 1.5s;测试防抖语义 60ms 即可)。
      store = TeamStore(
          api: api,
          connection: controller,
          sessions: sessions,
          refreshWindow: const Duration(milliseconds: 60));
      controller.start();
      await controller.snapshots
          .firstWhere((s) => s.phase == ConnectionPhase.ready)
          .timeout(const Duration(seconds: 3));
    });

    tearDown(() async {
      store.dispose();
      await controller.dispose();
      api.dispose();
      await host.stop();
    });

    test('view 解析 members/tasks + wire 形状 {args:{agent:<root>}}', () async {
      host.members = [
        _memberRow(id: 'root-a', name: 'lead', role: 'lead', status: 'idle'),
        _memberRow(id: 'child-1', name: 'coder'),
      ];
      host.tasks = [_taskRow()];
      store.setFocus('root-a');
      await store.refresh();
      final snap = store.snapshot;
      expect(snap.phase, TeamLoadPhase.ready);
      expect(snap.entryVisible, isTrue);
      expect(snap.rootSessionId, 'root-a');
      expect(snap.members, hasLength(2));
      expect(snap.members.first.isLead, isTrue);
      expect(snap.members.last.name, 'coder');
      expect(snap.tasks.single.status, 'pending');
      expect(snap.tasks.single.writeScopes, ['src/']);
      expect(host.lastViewArgs, {
        'agentId': 'root-a',
      });
    });

    test('root 解析:子会话沿 parentSessionId 上溯', () async {
      sessions.rows = [
        _summary('root-a'),
        _summary('child-1', parent: 'root-a'),
      ];
      store.setFocus('child-1');
      await store.refresh();
      expect(host.lastViewArgs, {'agentId': 'root-a'});
      expect(store.snapshot.rootSessionId, 'root-a');
    });

    test('404 → missing:入口隐藏且本代际不重探', () async {
      // 宿主无团队能力:view 404 + 投影源同样无 agentTeam 键
      // (0.1.5/0.1.6 老宿主则连 session/projections 端点都 404,殊途同归)。
      host.teamEnabled = false;
      host.projectionHasTeam = false;
      store.setFocus('root-a');
      await store.refresh();
      expect(store.snapshot.phase, TeamLoadPhase.missing);
      expect(store.snapshot.entryVisible, isFalse);
      final after = host.viewRequests;
      final projectionsAfter = host.projectionRequests;
      store.setFocus('root-a');
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(host.viewRequests, after);
      expect(host.projectionRequests, projectionsAfter);
    });

    test('载波故障 → error(入口可见,可重试)→ 重试回 ready', () async {
      // 注入连续两次 500:view 在幂等读白名单里,单次 5xx 会被
      // ApiClient 的 350ms 瞬态补发救回(纪律行为)—— 必须超过重试
      // 预算才能暴露 error 相位。
      host.viewFailTimes = 2;
      store.setFocus('root-a');
      await store.refresh();
      expect(store.snapshot.phase, TeamLoadPhase.error);
      expect(store.snapshot.entryVisible, isTrue);
      expect(store.snapshot.error, isNotNull);
      await store.refresh();
      expect(store.snapshot.phase, TeamLoadPhase.ready);
      expect(store.snapshot.error, isNull);
    });

    test('team/* 日志事件触发静默窗重拉;非 team 事件不触发', () async {
      store.setFocus('root-a');
      await store.refresh();
      final baseline = host.viewRequests;
      sessions.log.append(SessionEvent(
        seq: 1,
        time: 0,
        type: 'team/task',
        data: <String, dynamic>{
          'version': 2,
          'teamId': 'root-a',
          'task': _taskRow(status: 'in_progress'),
        },
      ));
      await Future<void>.delayed(const Duration(milliseconds: 250));
      expect(host.viewRequests, greaterThan(baseline));
      // 事件本身不该出现在快照数据里(权威状态只来自 view)。
      final next = host.viewRequests;
      sessions.log.append(SessionEvent(
        seq: 2,
        time: 0,
        type: 'assistant/message',
        data: <String, dynamic>{'text': 'hello'},
      ));
      await Future<void>.delayed(const Duration(milliseconds: 250));
      expect(host.viewRequests, next);
    });

    test('message/* 事件不触发重拉(水位推进);member/task 事件触发', () async {
      host.members = [_memberRow(id: 'root-a', name: 'lead', role: 'lead')];
      store.setFocus('root-a');
      await store.refresh();
      final baseline = host.viewRequests;

      // 每条 teammate 消息两个事件(queued+delivered):view 不含消息,
      // 不可能改变内容 → 不触发。
      sessions.log.append(SessionEvent(
        seq: 1,
        time: 0,
        type: 'team/message/queued',
        data: <String, dynamic>{'version': 2, 'teamId': 'root-a'},
      ));
      sessions.log.append(SessionEvent(
        seq: 2,
        time: 0,
        type: 'team/message/delivered',
        data: <String, dynamic>{'version': 2, 'teamId': 'root-a'},
      ));
      await Future<void>.delayed(const Duration(milliseconds: 250));
      expect(host.viewRequests, baseline, reason: '消息事件零重拉');

      // 结构事件(member/task)照常触发。
      sessions.log.append(SessionEvent(
        seq: 3,
        time: 0,
        type: 'team/task',
        data: <String, dynamic>{
          'version': 2,
          'teamId': 'root-a',
          'task': _taskRow(status: 'in_progress'),
        },
      ));
      await Future<void>.delayed(const Duration(milliseconds: 250));
      expect(host.viewRequests, greaterThan(baseline));
    });

    test('api-session/status → 成员 running/idle 行内翻转(零 RPC)', () async {
      host.members = [
        _memberRow(id: 'root-a', name: 'lead', role: 'lead', status: 'idle'),
        _memberRow(id: 'child-1', name: 'coder', status: 'idle'),
      ];
      store.setFocus('root-a');
      await store.refresh();
      final baseline = host.viewRequests;
      final memberBefore = store.snapshot.members.last;
      final leadBefore = store.snapshot.members.first;

      host.pushLegacyHostFrame({
        'type': 'host/session-status',
        'sessionId': 'child-1',
        'running': true,
      });
      await Future<void>.delayed(const Duration(milliseconds: 100));
      final running = store.snapshot.members.last;
      expect(running.status, 'running');
      expect(host.viewRequests, baseline, reason: '行内翻转零 RPC');
      expect(identical(running, memberBefore), isFalse);
      // 未涉及的成员引用稳定。
      expect(identical(store.snapshot.members.first, leadBefore), isTrue);

      host.pushLegacyHostFrame({
        'type': 'host/session-status',
        'sessionId': 'child-1',
        'running': false,
      });
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(store.snapshot.members.last.status, 'idle');
      expect(host.viewRequests, baseline);
    });

    test('view 零变化:快照引用稳定且不广播', () async {
      host.members = [
        _memberRow(id: 'root-a', name: 'lead', role: 'lead'),
        _memberRow(id: 'c1', name: 'coder'),
      ];
      host.tasks = [_taskRow()];
      store.setFocus('root-a');
      final first = await store.refresh().then((_) => store.snapshot);
      final memberRef = first.members.last;
      final taskRef = first.tasks.single;

      var emissions = 0;
      final sub = store.snapshots.listen((_) => emissions += 1);
      addTearDown(() => sub.cancel());

      await store.refresh();
      await Future<void>.delayed(Duration.zero);

      expect(identical(first, store.snapshot), isTrue);
      expect(identical(memberRef, store.snapshot.members.last), isTrue);
      expect(identical(taskRef, store.snapshot.tasks.single), isTrue);
      expect(emissions, 0, reason: '零变化不广播');
    });

    test('setFocus 换 root:旧快照失效并重新探测新团队', () async {
      host.members = [_memberRow(id: 'root-a', name: 'lead', role: 'lead')];
      store.setFocus('root-a');
      await store.refresh();
      expect(store.snapshot.rootSessionId, 'root-a');
      sessions.rows = [
        _summary('root-b'),
        _summary('kid', parent: 'root-b'),
      ];
      store.setFocus('kid');
      await store.refresh();
      expect(store.snapshot.rootSessionId, 'root-b');
      expect(host.lastViewArgs, {'agentId': 'root-b'});
    });

    test('未探测时入口不可见;ready 后运行数徽标来源正确', () async {
      expect(store.snapshot.entryVisible, isFalse);
      host.members = [
        _memberRow(id: 'root-a', name: 'lead', role: 'lead', status: 'idle'),
        _memberRow(id: 'c1', name: 'coder', status: 'running'),
        _memberRow(id: 'c2', name: 'tester', status: 'running'),
      ];
      store.setFocus('root-a');
      await store.refresh();
      expect(store.snapshot.runningCount, 2);
    });

    // ── 0.2.1-rc.1:agentTeams/view 退役 → session/projections 投影源 ──

    test('view 404 → 投影源回退:phase→status 映射 + wire 形状', () async {
      host.viewRetired = true;
      // 0.2.1-rc.1 旧形状:无 enabled 键、带 members(phase 生命周期)。
      host.projectionEnabled = null;
      host.projectionMembers = <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'root-a',
          'name': 'lead',
          'role': 'lead',
          'phase': 'active',
        },
        <String, dynamic>{
          'id': 'c1',
          'name': 'coder',
          'role': 'teammate',
          'phase': 'failed',
          'error': 'provider exploded',
        },
        <String, dynamic>{
          'id': 'c2',
          'name': 'provisioner',
          'role': 'teammate',
          'phase': 'provisioning',
        },
      ];
      host.tasks = <Map<String, dynamic>>[_taskRow(status: 'in_progress')];
      store.setFocus('root-a');
      final snap = await store.snapshots
          .firstWhere((s) => s.phase == TeamLoadPhase.ready)
          .timeout(const Duration(seconds: 3));
      expect(snap.members.length, 3);
      // phase=active 无本地 running → idle;failed/provisioning 终态落位。
      expect(snap.members[0].status, kMemberIdle);
      expect(snap.members[0].isLead, isTrue);
      expect(snap.members[1].status, kMemberFailed);
      expect(snap.members[1].diagnostics, <String>['provider exploded']);
      expect(snap.members[2].status, kMemberProvisioning);
      expect(snap.tasks.single.inProgress, isTrue);
      // 先试过一次 view(404 触发锁存),再走投影。
      expect(host.viewRequests, 1);
      expect(host.projectionRequests, 1);
      expect(host.lastProjectionArgs, <String, dynamic>{
        'request': <String, dynamic>{'sessionId': 'root-a'},
      });
    });

    test('投影缺席 → missing:入口隐藏(0.1.5/0.1.6 无 profile 宿主同款)', () async {
      host.viewRetired = true;
      host.projectionHasTeam = false;
      store.setFocus('root-a');
      final snap = await store.snapshots
          .firstWhere((s) => s.phase == TeamLoadPhase.missing)
          .timeout(const Duration(seconds: 3));
      expect(snap.entryVisible, isFalse);
      expect(host.viewRequests, 1);
      expect(host.projectionRequests, 1);
    });

    test('viewRetired 锁存:后续刷新直接走投影,不再白付 404', () async {
      host.viewRetired = true;
      host.projectionEnabled = null; // rc.1 旧形状(带 members)
      host.projectionMembers = <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'root-a',
          'name': 'lead',
          'role': 'lead',
          'phase': 'active',
        },
      ];
      store.setFocus('root-a');
      await store.snapshots
          .firstWhere((s) => s.phase == TeamLoadPhase.ready)
          .timeout(const Duration(seconds: 3));
      expect(host.viewRequests, 1);
      expect(host.projectionRequests, 1);

      await store.refresh();
      await Future<void>.delayed(Duration.zero);
      expect(host.viewRequests, 1, reason: '锁存后不再打 view');
      expect(host.projectionRequests, 2);
    });

    test('投影 phase=active:行内 running 翻转在重拉后保留(投影不含轮次活动)', () async {
      host.viewRetired = true;
      host.projectionEnabled = null; // rc.1 旧形状(带 members)
      host.projectionMembers = <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'root-a',
          'name': 'lead',
          'role': 'lead',
          'phase': 'active',
        },
        <String, dynamic>{
          'id': 'c1',
          'name': 'coder',
          'role': 'teammate',
          'phase': 'active',
        },
      ];
      store.setFocus('root-a');
      await store.snapshots
          .firstWhere((s) => s.phase == TeamLoadPhase.ready)
          .timeout(const Duration(seconds: 3));

      host.pushLegacyHostFrame({
        'type': 'host/session-status',
        'sessionId': 'c1',
        'running': true,
      });
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(store.snapshot.members.last.status, 'running');

      // 投影重拉(phase 仍 active):running 是行内维护的轮次活动,不回退。
      await store.refresh();
      await Future<void>.delayed(Duration.zero);
      expect(store.snapshot.members.last.status, 'running');
    });

    // ── 0.3.0-rc.2(0.2.1-rc.2 起的现行形态):{enabled, tasks},无 members ──

    test('0.3.0 形态:enabled=true 且无 members → ready(空 roster)+ 任务板', () async {
      host.viewRetired = true;
      host.tasks = <Map<String, dynamic>>[_taskRow(status: 'in_progress')];
      store.setFocus('root-a');
      final snap = await store.snapshots
          .firstWhere((s) => s.phase == TeamLoadPhase.ready)
          .timeout(const Duration(seconds: 3));
      expect(snap.entryVisible, isTrue);
      // 成员归子代理导航:面板只显示任务(空 roster 时成员区自然隐藏)。
      expect(snap.members, isEmpty);
      expect(snap.runningCount, 0);
      expect(snap.tasks.single.inProgress, isTrue);
      expect(host.projectionRequests, 1);
    });

    test('0.3.0 形态:enabled=false(Team 模式关)→ ready + 入口可见(开启入口)+ 开关可用', () async {
      host.viewRetired = true;
      host.projectionEnabled = false;
      store.setFocus('root-a');
      final snap = await store.snapshots
          .firstWhere((s) => s.phase == TeamLoadPhase.ready)
          .timeout(const Duration(seconds: 3));
      // web 0.3.0 TeamModeToggle:投影在场即出「智能体团队协作 关闭」行 ——
      // 用户由此才能开启;此前把关闭当缺席隐藏,新会话永远看不到入口。
      expect(snap.entryVisible, isTrue);
      expect(snap.enabled, isFalse);
      expect(snap.modeToggleAvailable, isTrue);
      expect(snap.failure, isNull);
      // 任务板语义由 UI 按 enabled 决定(web teamActivities 对 !enabled
      // 返回空);快照本身仍携带保存的非删除任务。
      expect(snap.tasks, isEmpty);
    });

    test('team/task 事件触发重拉:模式打开且任务落地后快照自愈', () async {
      host.viewRetired = true;
      host.projectionEnabled = true;
      host.tasks = <Map<String, dynamic>>[_taskRow()];
      store.setFocus('root-a');
      // 首拉后由事件触发重拉;这里直接走 refresh 验证自愈路径。
      await store.snapshots
          .firstWhere((s) => s.phase == TeamLoadPhase.ready)
          .timeout(const Duration(seconds: 3));
      await store.refresh();
      final snap = store.snapshot;
      expect(snap.enabled, isTrue);
      expect(snap.tasks, hasLength(1));
    });

    test('setEnabled:wire {args:{agentId,enabled}} + 成功后权威重拉翻转开关', () async {
      host.viewRetired = true;
      host.projectionEnabled = false;
      store.setFocus('root-a');
      await store.snapshots
          .firstWhere((s) => s.phase == TeamLoadPhase.ready)
          .timeout(const Duration(seconds: 3));
      expect(store.snapshot.enabled, isFalse);
      final before = host.projectionRequests;
      await store.setEnabled(true);
      expect(host.setEnabledRequests, 1);
      expect(host.lastSetEnabledArgs,
          <String, dynamic>{'agentId': 'root-a', 'enabled': true});
      // 写后权威重拉:投影读到新值,快照翻转并广播。
      expect(host.projectionRequests, before + 1);
      expect(store.snapshot.enabled, isTrue);
      expect(store.snapshot.modeToggleAvailable, isTrue);
      // 关闭同款。
      await store.setEnabled(false);
      expect(store.snapshot.enabled, isFalse);
      expect(host.lastSetEnabledArgs,
          <String, dynamic>{'agentId': 'root-a', 'enabled': false});
    });

    test('setEnabled 失败上抛(写操作不自动重发),快照不变', () async {
      host.viewRetired = true;
      store.setFocus('root-a');
      await store.snapshots
          .firstWhere((s) => s.phase == TeamLoadPhase.ready)
          .timeout(const Duration(seconds: 3));
      host.setEnabledFailTimes = 1;
      await expectLater(store.setEnabled(false), throwsA(isA<Object>()));
      expect(host.setEnabledRequests, 1);
      expect(store.snapshot.enabled, isTrue, reason: '失败不做乐观假翻');
    });

    test('子会话焦点:开关不可用(web TeamModeToggle 对子会话返回 null)', () async {
      host.viewRetired = true;
      sessions.rows = <SessionSummary>[
        _summary('root-a'),
        _summary('child-a', parent: 'root-a'),
      ];
      store.setFocus('child-a');
      final snap = await store.snapshots
          .firstWhere((s) => s.phase == TeamLoadPhase.ready)
          .timeout(const Duration(seconds: 3));
      // 团队仍按 root 取数(rootOf 上溯),但模式开关不出。
      expect(snap.rootSessionId, 'root-a');
      expect(snap.modeToggleAvailable, isFalse);
      expect(snap.enabled, isTrue);
    });

    test('旧形状(无 enabled 键)/旧宿主 view:无模式开关', () async {
      // 0.2.1-rc.1 投影形状。
      host.viewRetired = true;
      host.projectionEnabled = null;
      store.setFocus('root-a');
      final snap = await store.snapshots
          .firstWhere((s) => s.phase == TeamLoadPhase.ready)
          .timeout(const Duration(seconds: 3));
      expect(snap.enabled, isTrue);
      expect(snap.modeToggleAvailable, isFalse);
    });

    test('旧宿主(view 在册)调用 setEnabled → 端点 404 上抛', () async {
      store.setFocus('root-a');
      await store.snapshots
          .firstWhere((s) => s.phase == TeamLoadPhase.ready)
          .timeout(const Duration(seconds: 3));
      await expectLater(store.setEnabled(false), throwsA(isA<CarrierError>()));
      expect(host.setEnabledRequests, 0);
    });

    test('failure 透传(任务记录无效);conversationStarted 由 modelSelection 决定', () async {
      host.viewRetired = true;
      host.projectionFailure = 'tasks[3]: status is not a known value';
      store.setFocus('root-a');
      final snap = await store.snapshots
          .firstWhere((s) => s.phase == TeamLoadPhase.ready)
          .timeout(const Duration(seconds: 3));
      expect(snap.failure, 'tasks[3]: status is not a known value');
      expect(store.conversationStarted, isFalse);
      // 对话开始后(modelSelection.lastUsed 由 follow 投影帧落进会话日志)
      // → 关闭前需确认。TeamStore 不写日志投影,这里直接落日志模拟。
      sessions.log.projections['modelSelection'] = <String, dynamic>{
        'lastUsed': <String, dynamic>{'provider': 'p', 'model': 'm'},
        'next': null,
      };
      expect(store.conversationStarted, isTrue);
    });

    test('0.3.0 形态:deleted 墓碑不入面板;ownerName 缺席回退 ownerId', () async {
      host.viewRetired = true;
      host.tasks = <Map<String, dynamic>>[
        // 历史记录:只有会话 id(0.2.2-alpha.3 前指派)。
        <String, dynamic>{
          ..._taskRow(id: 't1', status: 'in_progress'),
          'ownerName': null,
          'ownerId': 'ses_child_1',
        },
        // 新指派:带代理名 + 会话 id。
        <String, dynamic>{
          ..._taskRow(id: 't2', status: 'completed'),
          'ownerName': 'reviewer',
          'ownerId': 'ses_child_2',
        },
        // 墓碑:web visibleTasks 同款过滤。
        <String, dynamic>{..._taskRow(id: 't3'), 'status': 'deleted'},
      ];
      store.setFocus('root-a');
      final snap = await store.snapshots
          .firstWhere((s) => s.phase == TeamLoadPhase.ready)
          .timeout(const Duration(seconds: 3));
      expect(snap.tasks.map((t) => t.id).toList(), <String>['t1', 't2']);
      expect(snap.tasks[0].ownerName, isNull);
      expect(snap.tasks[0].ownerId, 'ses_child_1');
      expect(snap.tasks[1].ownerName, 'reviewer');
      expect(snap.tasks[1].ownerId, 'ses_child_2');
    });
  });
}
