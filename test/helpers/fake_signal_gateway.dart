// 假信令网关:进程内 HttpServer + WebSocketTransformer,供信令客户端与
// P2pLink 测试复用(与 test/helpers/fake_dsh_host.dart 同一模式)。
import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// 假网关:记录收到的消息,支持脚本化下发。构造后先 `await bind()`。
class FakeGateway {
  late final HttpServer _server;
  late final Uri base;
  final received = <Map<String, dynamic>>[];
  final serverSockets = <WebSocket>[];
  final _waiters = <Completer<Map<String, dynamic>>>[];
  int connections = 0;

  /// 非 0 = 拒绝升级并响应该状态码(模拟网关侧 401/403/5xx/302)。
  int rejectStatus = 0;

  /// 收到的升级请求数(含被拒的;重试次数断言用)。
  int upgradeAttempts = 0;
  List<Map<String, dynamic>> scriptOnOpen = [];

  Future<void> bind() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    base = Uri.parse('http://127.0.0.1:${_server.port}');
    _server.listen((req) async {
      upgradeAttempts += 1;
      if (rejectStatus != 0) {
        req.response.statusCode = rejectStatus;
        await req.response.close();
        return;
      }
      final ws = await WebSocketTransformer.upgrade(req);
      connections += 1;
      serverSockets.add(ws);
      ws.listen((data) {
        final m = jsonDecode(data as String) as Map<String, dynamic>;
        received.add(m);
        for (final w in List<Completer<Map<String, dynamic>>>.from(_waiters)) {
          w.complete(m);
          _waiters.remove(w);
          _drained += 1;
        }
      });
      for (final m in scriptOnOpen) {
        ws.add(jsonEncode(m));
      }
    });
  }

  Future<Map<String, dynamic>> nextMessage({Duration timeout = const Duration(seconds: 3)}) {
    // 已有积压消息先返回。
    if (received.length > _drained) {
      final m = received[_drained];
      _drained += 1;
      return Future.value(m);
    }
    final w = Completer<Map<String, dynamic>>();
    _waiters.add(w);
    return w.future.timeout(timeout);
  }

  int _drained = 0;

  void send(Map<String, dynamic> m) {
    serverSockets.last.add(jsonEncode(m));
  }

  Future<void> killSockets() async {
    for (final ws in serverSockets) {
      await ws.close(1011, 'gateway-drop');
    }
    serverSockets.clear();
  }

  Future<void> stop() async {
    await _server.close(force: true);
  }
}

