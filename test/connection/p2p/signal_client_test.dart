// 信令客户端测试:进程内假网关(HttpServer + WebSocketTransformer)。
// 覆盖:connect/ack、ping→pong、offer/answer 与 candidate 往返、
// host-offline 退避重试、断线重连、令牌被拒终态。
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/p2p/signal_client.dart';

/// 假网关:记录收到的消息,支持脚本化下发。构造后先 `await bind()`。
class FakeGateway {
  late final HttpServer _server;
  late final Uri base;
  final received = <Map<String, dynamic>>[];
  final serverSockets = <WebSocket>[];
  final _waiters = <Completer<Map<String, dynamic>>>[];
  int connections = 0;
  bool rejectUpgrade = false;
  List<Map<String, dynamic>> scriptOnOpen = [];

  Future<void> bind() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    base = Uri.parse('http://127.0.0.1:${_server.port}');
    _server.listen((req) async {
      if (rejectUpgrade) {
        req.response.statusCode = 401;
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

void main() {
  test('connect → ack:事件与 ICE 列表透传', () async {
    final gw = FakeGateway();
    await gw.bind();
    final client = SignalClient(
      gatewayBase: gw.base,
      token: () => 'tok-1',
      initialBackoff: const Duration(milliseconds: 10),
    );
    final ackFuture = client.events.where((e) => e is SignalAck).cast<SignalAck>().first;
    final connected = client.states.firstWhere((s) => s.phase == SignalPhase.connected);
    client.start();
    await connected.timeout(const Duration(seconds: 3));

    final connect = await gw.nextMessage();
    expect(connect['t'], 'connect');
    gw.send(<String, dynamic>{
      't': 'ack',
      'sid': 42,
      'ice': <Map<String, dynamic>>[
        <String, dynamic>{'urls': 'stun:stun.example.com'},
      ],
    });
    final ack = await ackFuture.timeout(const Duration(seconds: 3));
    expect(ack.sid, 42);
    expect(ack.iceServers.single['urls'], 'stun:stun.example.com');

    await client.dispose();
    await gw.stop();
  });

  test('网关 ping → 客户端 pong(心跳应答)', () async {
    final gw = FakeGateway();
    await gw.bind();
    final client = SignalClient(gatewayBase: gw.base, token: () => 'tok');
    client.start();
    await gw.nextMessage(); // connect
    gw.send(<String, dynamic>{'t': 'ping'});
    final pong = await gw.nextMessage();
    expect(pong['t'], 'pong');

    await client.dispose();
    await gw.stop();
  });

  test('offer → sendAnswer / candidate 往返(信封统一 signal)', () async {
    final gw = FakeGateway();
    await gw.bind();
    final client = SignalClient(gatewayBase: gw.base, token: () => 'tok');
    final offerFuture = client.events.where((e) => e is SignalOffer).cast<SignalOffer>().first;
    client.start();
    await gw.nextMessage(); // connect
    gw.send(<String, dynamic>{
      't': 'signal',
      'sid': 7,
      'data': <String, dynamic>{'type': 'offer', 'sdp': 'v=0 offer'},
    });
    final offer = await offerFuture.timeout(const Duration(seconds: 3));
    expect(offer.sid, 7);
    expect(offer.sdp, 'v=0 offer');

    client.sendAnswer(7, 'v=0 answer');
    final answer = await gw.nextMessage();
    expect(answer['t'], 'signal');
    expect(answer['sid'], 7);
    expect((answer['data'] as Map)['type'], 'answer');

    client.sendCandidate(7, <String, dynamic>{
      'candidate': 'candidate:1 udp',
      'sdpMid': '0',
      'sdpMLineIndex': 0,
    });
    final cand = await gw.nextMessage();
    expect((cand['data'] as Map)['type'], 'candidate');

    await client.dispose();
    await gw.stop();
  });

  test('host-offline:报 error 事件并退避重发 connect', () async {
    final gw = FakeGateway();
    await gw.bind();
    final client = SignalClient(
      gatewayBase: gw.base,
      token: () => 'tok',
      initialBackoff: const Duration(milliseconds: 20),
    );
    final errFuture = client.events.where((e) => e is SignalServerError).cast<SignalServerError>().first;
    client.start();
    await gw.nextMessage(); // 第一次 connect
    gw.send(<String, dynamic>{'t': 'error', 'error': 'host-offline'});
    final err = await errFuture.timeout(const Duration(seconds: 3));
    expect(err.error, 'host-offline');
    // 退避后第二次 connect 到达。
    final reconnect = await gw.nextMessage(timeout: const Duration(seconds: 5));
    expect(reconnect['t'], 'connect');

    await client.dispose();
    await gw.stop();
  });

  test('断线重连:新连接重新发送 connect', () async {
    final gw = FakeGateway();
    await gw.bind();
    final client = SignalClient(
      gatewayBase: gw.base,
      token: () => 'tok',
      initialBackoff: const Duration(milliseconds: 20),
    );
    client.start();
    await gw.nextMessage(); // 第一次 connect
    await gw.killSockets();
    final reconnect = await gw.nextMessage(timeout: const Duration(seconds: 5));
    expect(reconnect['t'], 'connect', reason: '异常断开后自动重连');

    await client.dispose();
    await gw.stop();
  });

  test('令牌被拒(401)→ rejected 终态,不再重试', () async {
    final gw = FakeGateway();
    await gw.bind();
    gw.rejectUpgrade = true;
    final client = SignalClient(
      gatewayBase: gw.base,
      token: () => 'bad-token',
      initialBackoff: const Duration(milliseconds: 20),
    );
    final phases = <SignalPhase>[];
    client.states.listen((s) => phases.add(s.phase));
    client.start();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(client.phase, SignalPhase.rejected);
    expect(gw.connections, 0, reason: '升级被拒,不应有连接建立');
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(gw.connections, 0, reason: '终态不重试');

    await client.dispose();
    await gw.stop();
  });
}
