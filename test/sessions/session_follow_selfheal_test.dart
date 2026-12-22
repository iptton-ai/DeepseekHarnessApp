// follow 流快照后意外终止(宿主 end 帧 / 流错误)的自愈重开:
// 此前 onDone/onError 只处理「快照前终止」,快照后终止静默 —— mux 活着
// (网关 ping 照常)日志却永远停更(2026-12-16 手机端「消息不更新」实锤)。
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/api_client.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/sessions/session_store.dart';

import '../helpers/alpha_mux_server.dart';

Map<String, dynamic> _eventOf(int seq) => <String, dynamic>{
  'type': 'user/message',
  'seq': seq,
  'time': 1786723605000 + seq,
  'data': <String, dynamic>{'n': seq},
};

/// 最小假主机:session/list + follow 快照 + probe。
class _Host with AlphaMuxServer {
  _Host._(this._server);

  final HttpServer _server;
  final sessions = <String, List<Map<String, dynamic>>>{};

  static Future<_Host> start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final host = _Host._(server);
    server.listen((req) => host._handle(req));
    return host;
  }

  Uri get baseUri => Uri.parse('http://127.0.0.1:${_server.port}');

  @override
  List<Map<String, dynamic>> sessionEventsOf(String sessionId) =>
      sessions[sessionId] ?? const <Map<String, dynamic>>[];

  Future<void> stop() => _server.close(force: true);

  Future<void> _handle(HttpRequest req) async {
    if (await handleAlphaCommon(req)) return;
    final path = req.uri.path;
    if (req.method == 'POST' && path == '/api/models/catalog') {
      await handleProbe(req);
      return;
    }
    final body = await utf8.decoder.bind(req).join();
    final envelope = jsonDecode(body) as Map<String, dynamic>;
    final rpcId = envelope['rpcId'] as String;
    switch (path) {
      case '/api/session/list':
        req.response.statusCode = 200;
        req.response.headers.contentType = ContentType.json;
        req.response.write(
          jsonEncode({
            'type': 'server-response',
            'rpcId': rpcId,
            'result': {
              'ok': true,
              'value': {
                'items': [
                  for (final id in sessions.keys)
                    <String, dynamic>{
                      'sessionId': id,
                      'updatedAt': 1786723600000,
                      'running': false,
                      'blank': false,
                      'cwd': '/tmp/$id',
                    },
                ],
              },
            },
          }),
        );
        await req.response.close();
      default:
        req.response.statusCode = 404;
        await req.response.close();
    }
  }
}

void main() {
  late _Host host;
  late ConnectionController controller;
  late ApiClient api;
  late SessionStore store;

  setUp(() async {
    host = await _Host.start();
    host.sessions['s'] = [for (var i = 1; i <= 3; i++) _eventOf(i)];
    controller = ConnectionController(
      baseUri: host.baseUri,
      initialBackoff: const Duration(milliseconds: 30),
      maxBackoff: const Duration(milliseconds: 150),
      probeTimeout: const Duration(milliseconds: 400),
    );
    api = ApiClient(baseUri: host.baseUri);
    store = SessionStore(api: api, connection: controller);
  });

  tearDown(() async {
    await store.dispose();
    await controller.dispose();
    api.dispose();
    await host.stop();
  });

  Future<void> boot() async {
    controller.start();
    store.start();
    await controller.snapshots
        .firstWhere((s) => s.phase == ConnectionPhase.ready)
        .timeout(const Duration(seconds: 3));
    await store.loadHistory('s').timeout(const Duration(seconds: 5));
  }

  test('宿主 end 掉 follow 流(快照后)→ 退避自动重开,后续事件恢复投递', () async {
    await boot();
    expect(host.followSnapshotCalls, 1);
    final log = store.logFor('s');
    expect(log.events.length, 3);

    host.sessions['s']!.add(_eventOf(4));
    host.pushFollowEvent('s', _eventOf(4));
    await log.eventStream
        .firstWhere((e) => e.length == 4)
        .timeout(const Duration(seconds: 3));

    // 宿主结束该流(mux 不断):此前静默死亡,此后的事件永远收不到。
    host.endFollow('s');
    final deadline = DateTime.now().add(const Duration(seconds: 5));
    while (host.followSnapshotCalls < 2 && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    expect(host.followSnapshotCalls, 2, reason: 'follow 流终止后必须自动重开');

    // 重开后追加事件恢复投递。
    host.sessions['s']!.add(_eventOf(5));
    host.pushFollowEvent('s', _eventOf(5));
    await log.eventStream
        .firstWhere((e) => e.length == 5)
        .timeout(const Duration(seconds: 3));
  });

  test('dispose 后不触发重开', () async {
    await boot();
    host.endFollow('s');
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await store.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    expect(host.followSnapshotCalls, 1, reason: 'dispose 后不得重开');
  });
}
