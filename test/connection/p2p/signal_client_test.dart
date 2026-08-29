// 信令客户端测试:进程内假网关(HttpServer + WebSocketTransformer)。
// 覆盖:connect/ack、ping→pong、offer/answer 与 candidate 往返、
// host-offline 退避重试、断线重连、令牌被拒终态。
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/p2p/signal_client.dart';
import '../../helpers/fake_signal_gateway.dart';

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
      'sid': '5d67d3ce-63c8-4649-ba4c-1106f1240fd5', // CF Worker 形态:UUID 串
      'ice': <Map<String, dynamic>>[
        <String, dynamic>{'urls': 'stun:stun.example.com'},
      ],
    });
    final ack = await ackFuture.timeout(const Duration(seconds: 3));
    expect(ack.sid, '5d67d3ce-63c8-4649-ba4c-1106f1240fd5');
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
      'sid': 7, // rust 形态:数字 sid 也要兼容(归一为字符串回传)
      'data': <String, dynamic>{'type': 'offer', 'sdp': 'v=0 offer'},
    });
    final offer = await offerFuture.timeout(const Duration(seconds: 3));
    expect(offer.sid, '7');
    expect(offer.sdp, 'v=0 offer');

    client.sendAnswer('7', 'v=0 answer');
    final answer = await gw.nextMessage();
    expect(answer['t'], 'signal');
    expect(answer['sid'], '7');
    expect((answer['data'] as Map)['type'], 'answer');

    client.sendCandidate('7', <String, dynamic>{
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
    gw.rejectStatus = 401;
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

  // ── 升级失败状态码分流(手动握手;真机实锤:旧实现把一切 WS 升级失败
  //    当「令牌吊销」终态,网关瞬时 5xx 即踢回配对页)───────────────────────
  test('网关瞬时 5xx → 退避重试,不进 rejected 终态', () async {
    final gw = FakeGateway();
    await gw.bind();
    gw.rejectStatus = 500;
    final client = SignalClient(
      gatewayBase: gw.base,
      token: () => 'tok',
      initialBackoff: const Duration(milliseconds: 20),
    );
    final phases = <SignalPhase>[];
    client.states.listen((s) => phases.add(s.phase));
    client.start();
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(phases, isNot(contains(SignalPhase.rejected)),
        reason: '网关 5xx 是瞬时故障,不得判终态');
    expect(gw.upgradeAttempts, greaterThanOrEqualTo(2), reason: '按退避重试');
    expect(client.phase, SignalPhase.connecting);

    await client.dispose();
    await gw.stop();
  });

  test('强制门户 302(不跟随)→ 同样退避重试', () async {
    final gw = FakeGateway();
    await gw.bind();
    gw.rejectStatus = 302;
    final client = SignalClient(
      gatewayBase: gw.base,
      token: () => 'tok',
      initialBackoff: const Duration(milliseconds: 20),
    );
    client.start();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(client.phase, isNot(SignalPhase.rejected));
    expect(gw.upgradeAttempts, greaterThanOrEqualTo(2));

    await client.dispose();
    await gw.stop();
  });

  test('403 → rejected 终态(令牌未绑定宿主同样不可重试)', () async {
    final gw = FakeGateway();
    await gw.bind();
    gw.rejectStatus = 403;
    final client = SignalClient(
      gatewayBase: gw.base,
      token: () => 'tok',
      initialBackoff: const Duration(milliseconds: 20),
    );
    client.start();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(client.phase, SignalPhase.rejected);
    expect(gw.upgradeAttempts, 1, reason: '终态不重试');

    await client.dispose();
    await gw.stop();
  });
}
