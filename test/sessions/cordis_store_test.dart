// CordisStore 域测试(W4):inventory 解析(RemoteResult 内层信封)、
// 状态推导、4 个转发事件、审批对账、approve/decline/run/stop/remove
// 动作的 wire 形状、代际清场、老主机 404 降级。
// 契约锚定 rc.7 源码(dsh-cordis-host-runner typert.remote-client.d.ts):
// 斜杠端点 payload {args:{...}};RemoteResult 端点 result.value 多一层
// {ok,value|error} 内层信封;runHostHalf 六参数;事件经 host/remote-event
// 帧转发、重连不重放。
// 模式:自建最小假主机(describe + 5 个 cordis 端点 + 双 WS 下行),
// 镜像真实路由形状(非客户端拼出的路径)。
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/api_client.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/sessions/cordis_store.dart';

/// 动作端点的可编程响应。
enum _ActionMode { ok, fail, notRunning, ackAccepted, ackRejected }

class _FakeHost {
  _FakeHost._(this._server);
  final HttpServer _server;
  final List<WebSocket> _mux = <WebSocket>[];
  final List<WebSocket> _host = <WebSocket>[];
  int _frameNo = 0;

  bool inventory404 = false;
  List<Map<String, dynamic>> inventoryRows = <Map<String, dynamic>>[];
  int inventoryRequests = 0;

  _ActionMode runMode = _ActionMode.ok;
  _ActionMode resolveMode = _ActionMode.ackAccepted;
  _ActionMode stopMode = _ActionMode.ok;
  _ActionMode undefineMode = _ActionMode.ok;
  Map<String, dynamic>? lastRunPayload;
  Map<String, dynamic>? lastResolvePayload;
  Map<String, dynamic>? lastStopPayload;
  Map<String, dynamic>? lastUndefinePayload;

  Uri get baseUri => Uri.parse('http://127.0.0.1:' + _server.port.toString());

  static Future<_FakeHost> start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final host = _FakeHost._(server);
    server.listen((req) => host._handle(req));
    return host;
  }

  Future<void> _handle(HttpRequest req) async {
    final path = req.uri.path;
    if (req.method == 'POST' && path == '/api/host.describe') {
      final envelope = await _readJson(req);
      await _respond(req, {
        'type': 'server-response',
        'rpcId': envelope['rpcId'],
        'result': {
          'ok': true,
          'value': {
            'version': '0.0.1-fake',
            'cwd': '/tmp/fake',
            'provider': 'fake',
            'model': 'fake-model',
            'attachedSessions': 0,
            'home': '/tmp/fake',
            'canOpenPath': false,
          },
        },
      });
      return;
    }
    if (req.method == 'POST' && path == '/api/dynamicCordisRunner/inventory') {
      inventoryRequests += 1;
      final envelope = await _readJson(req);
      if (inventory404) {
        req.response.statusCode = 404;
        await req.response.close();
        return;
      }
      // 实测 wire 形态(typert RemoteResult 端点):result.value 是
      // 内层 {ok:true, value:[rows]} 信封。
      await _respond(req, {
        'type': 'server-response',
        'rpcId': envelope['rpcId'],
        'result': {
          'ok': true,
          'value': {
            'ok': true,
            'value': inventoryRows,
          },
        },
      });
      return;
    }
    for (final entry in const [
      ('runHostHalf', 'lastRunPayload'),
      ('stopFromPanel', 'lastStopPayload'),
      ('undefineFromPanel', 'lastUndefinePayload'),
    ]) {
      if (req.method == 'POST' &&
          path == '/api/dynamicCordisRunner/${entry.$1}') {
        final envelope = await _readJson(req);
        final mode = switch (entry.$1) {
          'runHostHalf' => runMode,
          'stopFromPanel' => stopMode,
          _ => undefineMode,
        };
        if (entry.$2 == 'lastRunPayload') {
          lastRunPayload = envelope['payload'] as Map<String, dynamic>?;
        } else if (entry.$2 == 'lastStopPayload') {
          lastStopPayload = envelope['payload'] as Map<String, dynamic>?;
        } else {
          lastUndefinePayload = envelope['payload'] as Map<String, dynamic>?;
        }
        final receipt = _receiptFor(mode);
        if (entry.$1 == 'runHostHalf' && mode == _ActionMode.ok) {
          // 真实主机语义:批准/运行成功 → attempt 离开 awaiting,
          // host 半启动(client 半待网页挂载)。
          _advanceAwaiting('client-pending');
        }
        await _respond(req, {
          'type': 'server-response',
          'rpcId': envelope['rpcId'],
          'result': {
            'ok': true,
            'value': receipt,
          },
        });
        return;
      }
    }
    if (req.method == 'POST' &&
        path == '/api/dynamicCordisRunner/resolveRequestRun') {
      final envelope = await _readJson(req);
      lastResolvePayload = envelope['payload'] as Map<String, dynamic>?;
      final accepted = resolveMode == _ActionMode.ackAccepted;
      // 无论 accepted(谁先答赢):attempt 都离开 awaiting → rejected。
      _advanceAwaiting('rejected');
      // ack 是 RemoteResult 里的 {accepted}(无 ok 键)。
      await _respond(req, {
        'type': 'server-response',
        'rpcId': envelope['rpcId'],
        'result': {
          'ok': true,
          'value': {'ok': true, 'value': {'accepted': accepted}},
        },
      });
      return;
    }
    if (path == '/api/events.mux' || path == '/api/events.host') {
      final ws = await WebSocketTransformer.upgrade(req);
      (path.endsWith('mux') ? _mux : _host).add(ws);
      ws.listen((_) {}, onDone: () {});
      return;
    }
    req.response.statusCode = 404;
    await req.response.close();
  }

  /// 动作端点 receipt(内层信封里的 value):
  /// runHostHalf/undefine 是 {ok,...};stop 失败态有 not-running;
  /// fail = {ok:false, reason, message}。
  Map<String, dynamic> _receiptFor(_ActionMode mode) => switch (mode) {
        _ActionMode.ok => {'ok': true, 'pluginRunId': 'run-1'},
        _ActionMode.notRunning => {
            'ok': false,
            'reason': 'not-running',
            'message': 'no active run',
          },
        _ActionMode.fail => {
            'ok': false,
            'reason': 'host-half-failed',
            'message': 'apply threw',
          },
        _ => {'ok': true},
      };

  Future<Map<String, dynamic>> _readJson(HttpRequest req) async {
    final body = await utf8.decoder.bind(req).join();
    return jsonDecode(body) as Map<String, dynamic>;
  }

  Future<void> _respond(HttpRequest req, Map<String, dynamic> body) async {
    req.response.statusCode = 200;
    req.response.headers.contentType = ContentType.json;
    req.response.write(jsonEncode(body));
    await req.response.close();
  }

  /// 动作端点成功后推进 awaiting 行状态(模拟真实主机的 attempt 翻转)。
  void _advanceAwaiting(String status) {
    inventoryRows = [
      for (final row in inventoryRows)
        if ((row['latestRun'] as Map<String, dynamic>?)?['status'] ==
            'awaiting-approval')
          <String, dynamic>{
            ...row,
            'latestRun': <String, dynamic>{
              ...(row['latestRun'] as Map<String, dynamic>),
              'status': status,
              'approvalRequestId': null,
              'requiresApproval': null,
            },
          }
        else
          row,
    ];
  }

  /// 推一条 host/remote-event 帧(host 流;cordis 事件)。
  void pushRemoteEvent(String event, [List<dynamic> args = const []]) {
    _frameNo += 1;
    final payload = <String, dynamic>{
      'type': 'host/remote-event',
      'event': event,
      'args': args,
    };
    for (final ws in _host) {
      try {
        ws.add(jsonEncode({
          'type': 'server-request',
          'rpcId': 'fake-host-$_frameNo',
          'method': 'host/remote-event',
          'payload': payload,
        }));
      } catch (_) {
        // 已关闭的旧 socket 忽略。
      }
    }
  }

  Future<void> stop() async {
    for (final ws in [..._mux, ..._host]) {
      try {
        await ws.close();
      } catch (_) {}
    }
    await _server.close(force: true);
  }
}

Map<String, dynamic> _pkg(String id, String name,
        {String purpose = '', bool host = true, bool client = false}) =>
    <String, dynamic>{
      'packageId': id,
      'name': name,
      'purpose': purpose,
      'hasHostHalf': host,
      'hasClientHalf': client,
    };

/// 标准行:运行中,单版本。
Map<String, dynamic> _runningRow({
  String pluginId = 'clock-1',
  String agentId = 'session-a',
  String status = 'running',
  String? approvalRequestId,
  bool? requiresApproval,
  String clientStatus = 'running',
}) =>
    <String, dynamic>{
      'pluginId': pluginId,
      'agentId': agentId,
      'packages': [_pkg('pkg-1', '时钟', purpose: '整点报时')],
      'currentPackageId': 'pkg-1',
      'activeRun': {'pluginRunId': 'run-9', 'packageId': 'pkg-1'},
      'latestRun': {
        'pluginRunId': 'run-9',
        'packageId': 'pkg-1',
        'mode': 'run',
        'status': status,
        if (approvalRequestId != null) 'approvalRequestId': approvalRequestId,
        if (requiresApproval != null) 'requiresApproval': requiresApproval,
        'host': {'status': 'running', 'waitingFor': <String>[]},
        'client': {'status': clientStatus, 'waitingFor': <String>[]},
      },
    };

void main() {
  group('CordisStore 域', () {
    late _FakeHost host;
    late ConnectionController controller;
    late ApiClient api;
    late CordisStore store;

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
      store = CordisStore(api: api, connection: controller);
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

    test('代际 ready 自动拉取 + RemoteResult 内层信封解析', () async {
      host.inventoryRows = [_runningRow()];
      await store.refresh();
      final snap = store.snapshot;
      expect(snap.phase, CordisLoadPhase.ready);
      expect(snap.rows, hasLength(1));
      final row = snap.rows.first;
      expect(row.pluginId, 'clock-1');
      expect(row.agentId, 'session-a');
      expect(row.currentPackageId, 'pkg-1');
      expect(row.packages.single.name, '时钟');
      expect(row.status, CordisPluginStatus.running);
      expect(snap.hasContent, isTrue);
    });

    test('状态推导矩阵:awaiting/client-pending/stopped/failed', () async {
      host.inventoryRows = [
        _runningRow(
            pluginId: 'p-await',
            status: 'awaiting-approval',
            approvalRequestId: 'req-1',
            requiresApproval: true,
            clientStatus: 'absent'),
        _runningRow(pluginId: 'p-pending', status: 'client-pending',
            clientStatus: 'pending'),
        _runningRow(pluginId: 'p-failed', status: 'failed'),
        <String, dynamic>{
          'pluginId': 'p-stopped',
          'agentId': 'session-a',
          'packages': [_pkg('pkg-2', '停用')],
          // 无 activeRun / latestRun。
        },
      ];
      await store.refresh();
      final byId = {
        for (final r in store.snapshot.rows) r.pluginId: r.status,
      };
      expect(byId['p-await'], CordisPluginStatus.awaitingApproval);
      expect(byId['p-pending'], CordisPluginStatus.clientPending);
      expect(byId['p-failed'], CordisPluginStatus.failed);
      expect(byId['p-stopped'], CordisPluginStatus.stopped);
    });

    test('request-run 事件(requiresApproval)→ 审批 + newApprovals + 重拉',
        () async {
      // 真实形状:主机先创建 awaiting attempt(inventory 已可见)再广播。
      host.inventoryRows = [
        _runningRow(
          status: 'awaiting-approval',
          approvalRequestId: 'req-9',
          requiresApproval: true,
          clientStatus: 'absent',
        ),
      ];
      final arrivals = <CordisApprovalRequest>[];
      final sub = store.newApprovals.listen(arrivals.add);
      await store.refresh();
      final callsBefore = host.inventoryRequests;

      host.pushRemoteEvent('cordis/request-run', <dynamic>[
        {
          'requestId': 'req-9',
          'agentId': 'session-a',
          'pluginId': 'clock-1',
          'packageId': 'pkg-1',
          'mode': 'run',
          'name': '时钟',
          'purpose': '整点报时',
          'requiresApproval': true,
        }
      ]);
      await Future<void>.delayed(const Duration(milliseconds: 250));

      expect(store.snapshot.approvals, hasLength(1));
      expect(store.snapshot.approvals.single.requestId, 'req-9');
      expect(store.snapshot.approvalCount, 1);
      expect(arrivals, hasLength(1));
      expect(arrivals.single.name, '时钟');
      // 事件只当触发器:120ms 去抖后必须重拉对账。
      expect(host.inventoryRequests, greaterThan(callsBefore));
      await sub.cancel();
    });

    test('request-run(requiresApproval=false)→ 不进审批列表但仍重拉',
        () async {
      host.inventoryRows = [];
      await store.refresh();
      host.pushRemoteEvent('cordis/request-run', <dynamic>[
        {
          'requestId': 'req-auto',
          'agentId': 'session-a',
          'pluginId': 'clock-1',
          'packageId': 'pkg-1',
          'mode': 'run',
          'name': '时钟',
          'purpose': '',
          'requiresApproval': false,
        }
      ]);
      await Future<void>.delayed(const Duration(milliseconds: 250));
      expect(store.snapshot.approvals, isEmpty);
      expect(host.inventoryRequests, greaterThanOrEqualTo(2));
    });

    test('request-run-resolved → 本地清 + 重拉', () async {
      host.inventoryRows = [
        _runningRow(
          status: 'awaiting-approval',
          approvalRequestId: 'req-5',
          requiresApproval: true,
          clientStatus: 'absent',
        ),
      ];
      host.pushRemoteEvent('cordis/request-run', <dynamic>[
        {
          'requestId': 'req-5',
          'agentId': 'session-a',
          'pluginId': 'clock-1',
          'packageId': 'pkg-1',
          'mode': 'run',
          'name': '时钟',
          'purpose': '',
          'requiresApproval': true,
        }
      ]);
      await Future<void>.delayed(const Duration(milliseconds: 250));
      expect(store.snapshot.approvals, isNotEmpty);

      // 主机先翻转 attempt(resolved 广播前),再广播。
      host.inventoryRows = [_runningRow()];
      host.pushRemoteEvent('cordis/request-run-resolved', <dynamic>[
        {'requestId': 'req-5', 'outcome': 'approved'}
      ]);
      await Future<void>.delayed(const Duration(milliseconds: 250));
      expect(store.snapshot.approvals, isEmpty);
    });

    test('dynamic-package / dynamic-retract → 重拉', () async {
      host.inventoryRows = [];
      await store.refresh();
      final before = host.inventoryRequests;
      host.pushRemoteEvent('cordis/dynamic-package', <dynamic>[
        {
          'pluginId': 'clock-1',
          'packageId': 'pkg-1',
          'pluginRunId': 'run-1',
          'name': '时钟',
        }
      ]);
      await Future<void>.delayed(const Duration(milliseconds: 250));
      expect(host.inventoryRequests, greaterThan(before));
    });

    test('inventory 对账:行内 awaiting-approval(未收事件)→ 审批补齐',
        () async {
      host.inventoryRows = [
        _runningRow(
          pluginId: 'p-x',
          status: 'awaiting-approval',
          approvalRequestId: 'req-inv',
          requiresApproval: true,
          clientStatus: 'absent',
        ),
      ];
      await store.refresh();
      expect(store.snapshot.approvals, hasLength(1));
      // 元数据从 packages 补齐(web reconcileApprovals 同款)。
      final a = store.snapshot.approvals.single;
      expect(a.name, '时钟');
      expect(a.purpose, '整点报时');
      expect(a.requestId, 'req-inv');
    });

    test('inventory 对账:重拉后已解决的审批被移除', () async {
      host.inventoryRows = [
        _runningRow(
          status: 'awaiting-approval',
          approvalRequestId: 'req-stale',
          requiresApproval: true,
          clientStatus: 'absent',
        ),
      ];
      host.pushRemoteEvent('cordis/request-run', <dynamic>[
        {
          'requestId': 'req-stale',
          'agentId': 'session-a',
          'pluginId': 'clock-1',
          'packageId': 'pkg-1',
          'mode': 'run',
          'name': '时钟',
          'purpose': '',
          'requiresApproval': true,
        }
      ]);
      await Future<void>.delayed(const Duration(milliseconds: 250));
      expect(store.snapshot.approvals, isNotEmpty);

      // inventory 无该审批 → 对账移除。
      host.inventoryRows = [_runningRow()];
      await store.refresh();
      expect(store.snapshot.approvals, isEmpty);
    });

    test('approve → runHostHalf 六参数信封;成功后审批清场 + 重拉', () async {
      host.inventoryRows = [
        _runningRow(
          status: 'awaiting-approval',
          approvalRequestId: 'req-ok',
          requiresApproval: true,
          clientStatus: 'absent',
        ),
      ];
      host.pushRemoteEvent('cordis/request-run', <dynamic>[
        {
          'requestId': 'req-ok',
          'agentId': 'session-a',
          'pluginId': 'clock-1',
          'packageId': 'pkg-1',
          'mode': 'update',
          'name': '时钟',
          'purpose': '',
          'requiresApproval': true,
        }
      ]);
      await Future<void>.delayed(const Duration(milliseconds: 250));

      final result = await store.approve('req-ok', approveFutureVersions: true);
      expect(result.ok, isTrue);
      final payload = host.lastRunPayload;
      expect(payload, isNotNull);
      final args = payload!['args'] as Map<String, dynamic>;
      expect(args['agentId'], 'session-a');
      expect(args['pluginId'], 'clock-1');
      expect(args['packageId'], 'pkg-1');
      expect(args['mode'], 'update');
      expect(args['requestId'], 'req-ok');
      expect(args['approveFutureVersions'], true);
      expect(store.snapshot.approvals, isEmpty);
    });

    test('approve 回执失败 → ok:false + message 透出', () async {
      host.runMode = _ActionMode.fail;
      host.inventoryRows = [
        _runningRow(
          status: 'awaiting-approval',
          approvalRequestId: 'req-bad',
          requiresApproval: true,
          clientStatus: 'absent',
        ),
      ];
      host.pushRemoteEvent('cordis/request-run', <dynamic>[
        {
          'requestId': 'req-bad',
          'agentId': 'session-a',
          'pluginId': 'clock-1',
          'packageId': 'pkg-1',
          'mode': 'run',
          'name': '时钟',
          'purpose': '',
          'requiresApproval': true,
        }
      ]);
      await Future<void>.delayed(const Duration(milliseconds: 250));
      final result = await store.approve('req-bad');
      expect(result.ok, isFalse);
      expect(result.message, contains('apply threw'));
    });

    test('approve 未知 requestId → 本地拒绝,不发 HTTP', () async {
      final before = host.inventoryRequests;
      final result = await store.approve('req-missing');
      expect(result.ok, isFalse);
      expect(result.message, contains('不在待处理列表'));
      expect(host.inventoryRequests, before);
    });

    test('decline → resolveRequestRun {ok:false,reason:rejected};ack 门控',
        () async {
      host.inventoryRows = [
        _runningRow(
          status: 'awaiting-approval',
          approvalRequestId: 'req-d',
          requiresApproval: true,
          clientStatus: 'absent',
        ),
      ];
      host.pushRemoteEvent('cordis/request-run', <dynamic>[
        {
          'requestId': 'req-d',
          'agentId': 'session-a',
          'pluginId': 'clock-1',
          'packageId': 'pkg-1',
          'mode': 'run',
          'name': '时钟',
          'purpose': '',
          'requiresApproval': true,
        }
      ]);
      await Future<void>.delayed(const Duration(milliseconds: 250));

      final result = await store.decline('req-d');
      expect(result.ok, isTrue);
      final args = host.lastResolvePayload!['args'] as Map<String, dynamic>;
      expect(args['requestId'], 'req-d');
      expect(
        args['resolution'],
        <String, dynamic>{'ok': false, 'reason': 'rejected'},
      );
      // 无论谁先答,请求已离开待决态:本地清场。
      expect(store.snapshot.approvals, isEmpty);

      // accepted=false(别处先答)→ ok:false 但同样清场。
      host.resolveMode = _ActionMode.ackRejected;
      host.inventoryRows = [
        _runningRow(
          status: 'awaiting-approval',
          approvalRequestId: 'req-late',
          requiresApproval: true,
          clientStatus: 'absent',
        ),
      ];
      host.pushRemoteEvent('cordis/request-run', <dynamic>[
        {
          'requestId': 'req-late',
          'agentId': 'session-a',
          'pluginId': 'clock-1',
          'packageId': 'pkg-1',
          'mode': 'run',
          'name': '时钟',
          'purpose': '',
          'requiresApproval': true,
        }
      ]);
      await Future<void>.delayed(const Duration(milliseconds: 250));
      final late = await store.decline('req-late');
      expect(late.ok, isFalse);
      expect(store.snapshot.approvals, isEmpty);
    });

    test('run:target=current → mode run;requestId null(面板手势)', () async {
      host.inventoryRows = [_runningRow()];
      await store.refresh();
      final result = await store.run('clock-1');
      expect(result.ok, isTrue);
      final args = host.lastRunPayload!['args'] as Map<String, dynamic>;
      expect(args['mode'], 'run');
      expect(args['requestId'], isNull);
      expect(args['approveFutureVersions'], false);
    });

    test('run:多版本选 ≠ current → mode update;未指定 → next 优先', () async {
      host.inventoryRows = [
        <String, dynamic>{
          'pluginId': 'clock-2',
          'agentId': 'session-a',
          'packages': [
            _pkg('pkg-a', 'v1'),
            _pkg('pkg-b', 'v2'),
          ],
          'currentPackageId': 'pkg-a',
          'nextPackageId': 'pkg-b',
        },
      ];
      await store.refresh();
      // 未指定:默认 target = next(pkg-b)≠ current → update。
      await store.run('clock-2');
      var args = host.lastRunPayload!['args'] as Map<String, dynamic>;
      expect(args['packageId'], 'pkg-b');
      expect(args['mode'], 'update');

      // 显式选 current → run(重启同版本)。
      await store.run('clock-2', packageId: 'pkg-a');
      args = host.lastRunPayload!['args'] as Map<String, dynamic>;
      expect(args['packageId'], 'pkg-a');
      expect(args['mode'], 'run');
    });

    test('stop:not-running 回执按已停止论(ok)', () async {
      host.inventoryRows = [_runningRow()];
      await store.refresh();
      host.stopMode = _ActionMode.notRunning;
      final result = await store.stop('clock-1');
      expect(result.ok, isTrue);
      final args = host.lastStopPayload!['args'] as Map<String, dynamic>;
      expect(args['agentId'], 'session-a');
      expect(args['pluginId'], 'clock-1');
    });

    test('remove → undefineFromPanel', () async {
      host.inventoryRows = [_runningRow()];
      await store.refresh();
      final result = await store.remove('clock-1');
      expect(result.ok, isTrue);
      final args = host.lastUndefinePayload!['args'] as Map<String, dynamic>;
      expect(args['pluginId'], 'clock-1');
      expect(args['agentId'], 'session-a');
    });

    test('动作缺行(已被别端删除)→ 本地拒绝不发 HTTP', () async {
      host.inventoryRows = [];
      await store.refresh();
      expect((await store.run('ghost-1')).ok, isFalse);
      expect((await store.stop('ghost-1')).ok, isFalse);
      expect((await store.remove('ghost-1')).ok, isFalse);
      expect(host.lastRunPayload, isNull);
      expect(host.lastStopPayload, isNull);
      expect(host.lastUndefinePayload, isNull);
    });

    test('老主机 404 → degraded + rows 空(入口隐藏依据)', () async {
      host.inventory404 = true;
      await store.refresh();
      final snap = store.snapshot;
      expect(snap.phase, CordisLoadPhase.degraded);
      expect(snap.rows, isEmpty);
      expect(snap.hasContent, isFalse);
      expect(snap.error, isNotNull);
    });

    test('拉取失败保留旧内容(降级不清场)', () async {
      host.inventoryRows = [_runningRow()];
      await store.refresh();
      expect(store.snapshot.rows, isNotEmpty);
      host.inventory404 = true;
      await store.refresh();
      final snap = store.snapshot;
      expect(snap.phase, CordisLoadPhase.degraded);
      expect(snap.rows, hasLength(1), reason: '降级保留旧 rows 供 UI 展示');
      expect(snap.hasContent, isTrue);
    });
  });
}
