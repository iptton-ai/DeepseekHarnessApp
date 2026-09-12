// TeamStore 域测试(dsh 0.1.5 experimental agent-team):
// - view 解析(members/tasks)+ wire 形状({args:{agent:<root>}});
// - root 解析(子会话沿 parentSessionId 上溯);
// - 能力探测:404 → missing(入口隐藏,本代际不重探);瞬态 500 →
//   error(入口可见,可重试);refresh 成功回 ready;
// - 事件触发:team/* 日志事件 → 防抖重拉;非 team 事件不触发;
// - createTask/updateTask wire 形状与业务信封({ok,value}|{ok:false,
//   error:team-task-conflict});冲突回执 conflict 位 + 自动重拉;
// - setFocus 换 root:旧快照失效并重新探测。
// 模式:自建最小假主机(describe + 3 个 agentTeams 端点 + mux 流),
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

  /// 下一次 createTask/updateTask 的业务失败信封(null = 成功)。
  Map<String, dynamic>? nextMutationError;

  /// 接下来 N 次 view 返回 500(载波故障注入)。
  int viewFailTimes = 0;
  int viewRequests = 0;
  Map<String, dynamic>? lastViewArgs;
  Map<String, dynamic>? lastMutationArgs;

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
    if (req.method == 'POST' && path == '/api/session/modelCatalog') {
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
      if (!teamEnabled) {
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
    if (req.method == 'POST' &&
        (path == '/api/agentTeams/createTask' ||
            path == '/api/agentTeams/updateTask')) {
      final envelope = await _readJson(req);
      lastMutationArgs =
          (envelope['payload'] as Map<String, dynamic>)['args'] as Map<String, dynamic>?;
      if (!teamEnabled) {
        req.response.statusCode = 404;
        await req.response.close();
        return;
      }
      final failure = nextMutationError;
      if (failure != null) {
        nextMutationError = null;
        await _respond(req, envelope['rpcId'], failure);
        return;
      }
      final request =
          (lastMutationArgs!['request'] as Map<String, dynamic>? ?? const {});
      if (path.endsWith('/createTask')) {
        await _respond(req, envelope['rpcId'], {
          'ok': true,
          'value': {
            'id': 'task-1',
            'revision': 1,
            'subject': request['subject'],
            'description': request['description'] ?? '',
            'status': 'pending',
            'blockedBy': request['blockedBy'] ?? <String>[],
            'writeScopes': request['writeScopes'] ?? <String>[],
            'ready': true,
            'writeScopeWarnings': <String>[],
          },
        });
      } else {
        await _respond(req, envelope['rpcId'], {
          'ok': true,
          'value': {
            'id': request['taskId'],
            'revision': ((request['expectedRevision'] as num?) ?? 0) + 1,
            'subject': 't',
            'description': '',
            'status': 'completed',
            'blockedBy': <String>[],
            'writeScopes': <String>[],
            'ready': true,
            'writeScopeWarnings': <String>[],
          },
        });
      }
      return;
    }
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
      host.teamEnabled = false;
      store.setFocus('root-a');
      await store.refresh();
      expect(store.snapshot.phase, TeamLoadPhase.missing);
      expect(store.snapshot.entryVisible, isFalse);
      final after = host.viewRequests;
      store.setFocus('root-a');
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(host.viewRequests, after);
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

    test('createTask:wire 形状 agent+request,成功后自动重拉', () async {
      store.setFocus('root-a');
      await store.refresh();
      final before = host.viewRequests;
      final result = await store.createTask(
        subject: 'fix it',
        description: 'now',
        blockedBy: const ['task-0'],
        writeScopes: const ['src/'],
      );
      expect(result.ok, isTrue);
      expect(host.lastMutationArgs, {
        'agentId': 'root-a',
        'request': {
          'subject': 'fix it',
          'description': 'now',
          'blockedBy': ['task-0'],
          'writeScopes': ['src/'],
        },
      });
      // 写成功 → 权威重拉(view 计数推进)。
      await Future<void>.delayed(const Duration(milliseconds: 250));
      expect(host.viewRequests, greaterThan(before));
    });

    test('updateTask CAS 冲突:conflict 回执 + 自动重拉', () async {
      store.setFocus('root-a');
      await store.refresh();
      host.nextMutationError = {
        'ok': false,
        'error': {
          'code': 'team-task-conflict',
          'message': 'stale revision',
        },
      };
      final result = await store.updateTask(
        'task-1',
        expectedRevision: 7,
        action: 'complete',
      );
      expect(result.ok, isFalse);
      expect(result.conflict, isTrue);
      expect(host.lastMutationArgs!['agentId'], 'root-a');
      expect((host.lastMutationArgs!['request']
          as Map<String, dynamic>)['expectedRevision'], 7);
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
  });
}
