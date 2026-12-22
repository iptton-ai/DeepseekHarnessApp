// 假中转网关:进程内 HttpServer + WebSocketTransformer,模拟 CF Worker 的
// /relay/client 端点语义(ack/ready/host-offline 503/吊销 401;二进制帧
// 透传给测试扮演的宿主侧)。供 relay 链路测试复用(与
// fake_signal_gateway.dart 同一模式)。
import 'dart:async';
import 'dart:convert';
import 'dart:io';

class FakeRelayGateway {
  late final HttpServer _server;
  late final Uri base;

  /// 非 0 = 拒绝升级并响应该状态码(模拟 401/403 吊销与 503 host-offline)。
  int rejectStatus = 0;

  /// 收到的升级请求数(重试断言用)。
  int upgradeAttempts = 0;

  /// 各次手机腿携带的 rsid(每次重连应生成新 rsid)。
  final rsids = <String>[];

  /// 手机腿 WebSocket(单测试一只足够)。
  WebSocket? clientLeg;

  final receivedTexts = <Map<String, dynamic>>[];

  final _hostBytes = StreamController<List<int>>.broadcast();

  /// 手机→宿主方向的二进制帧流(测试扮演宿主侧消费)。
  Stream<List<int>> get hostBytes => _hostBytes.stream;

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
      clientLeg = ws;
      final rsid = req.uri.queryParameters['rsid'] ?? '';
      rsids.add(rsid);
      ws.listen(
        (data) {
          if (data is String) {
            final m = jsonDecode(data) as Map<String, dynamic>;
            receivedTexts.add(m);
            if (m['t'] == 'ping') ws.add('{"t":"pong"}');
          } else {
            if (!_hostBytes.isClosed) _hostBytes.add(List<int>.from(data as List<int>));
          }
        },
        onDone: () {
          if (clientLeg == ws) clientLeg = null;
        },
        cancelOnError: true,
      );
      ws.add(jsonEncode(<String, dynamic>{'t': 'ack', 'rsid': rsid}));
      // ready 等宿主腿接入(admitHost)再发 —— 测试可控时序。
    });
  }

  /// 模拟宿主数据腿接入:向手机腿发 ready。此后宿主侧用 [sendToClient]
  /// 推帧、[hostBytes] 收帧。
  void admitHost() {
    clientLeg?.add(jsonEncode(<String, dynamic>{'t': 'ready', 'rsid': rsids.isEmpty ? '' : rsids.last}));
  }

  /// 网关侧心跳 ping(真网关每 20s 一次;看门狗「健康腿不触发」靶用)。
  void sendPing() => clientLeg?.add(jsonEncode(<String, dynamic>{'t': 'ping'}));

  /// 宿主→手机方向推二进制帧。
  void sendToClient(List<int> bytes) => clientLeg?.add(bytes);

  /// 网关侧掐断手机腿(模拟 CF 边缘断连)。
  void killClientLeg() {
    clientLeg?.close();
  }

  Future<void> dispose() async {
    await clientLeg?.close();
    await _hostBytes.close();
    await _server.close();
  }
}
