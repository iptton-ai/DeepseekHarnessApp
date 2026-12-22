// RelayLink 中转链路测试:握手/ready/ready 后的 vstream 往返、host-offline
// 退避重试、401 吊销终态、断腿重连新 rsid。假网关见 helpers/fake_relay_gateway。
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/relay/relay_link.dart';
import 'package:singleman/connection/remote_link.dart';

import '../../helpers/fake_relay_gateway.dart';

Future<LinkState> waitForPhase(Stream<LinkState> states, LinkPhase phase,
    {Duration timeout = const Duration(seconds: 5)}) {
  return states
      .firstWhere((s) => s.phase == phase)
      .timeout(timeout, onTimeout: () => throw TimeoutException('phase $phase not seen'));
}

void main() {
  test('ready 后 vstream 帧双向往返(本地 TCP → 网关 → 宿主侧)', () async {
    final gw = FakeRelayGateway();
    await gw.bind();
    final link = await RelayLink.start(gatewayBase: gw.base, token: () => 'test-token');
    addTearDown(() => link.dispose());
    addTearDown(gw.dispose);

    final phase = waitForPhase(link.states, LinkPhase.tunnelUp);
    // 手机腿已 ack,宿主接入 → ready。
    await Future<void>.delayed(const Duration(milliseconds: 100));
    gw.admitHost();
    await phase;

    // 宿主侧解析 vstream OPEN,回一条 DATA。
    final hostGot = Completer<List<int>>();
    late final StreamSubscription<void> sub;
    sub = gw.hostBytes.listen((bytes) {
      if (bytes.isNotEmpty && bytes[0] == 0xD5 && bytes[5] == 1) {
        // OPEN(sid=bytes[1..5]):回显 DATA。
        final sid = (bytes[1] << 24) | (bytes[2] << 16) | (bytes[3] << 8) | bytes[4];
        final payload = Uint8List.fromList(utf8Bytes('pong-from-host'));
        final frame = <int>[
          0xD5,
          (sid >> 24) & 0xff, (sid >> 16) & 0xff, (sid >> 8) & 0xff, sid & 0xff,
          2,
          (payload.length >> 24) & 0xff, (payload.length >> 16) & 0xff,
          (payload.length >> 8) & 0xff, payload.length & 0xff,
          ...payload,
        ];
        gw.sendToClient(frame);
      }
      if (!hostGot.isCompleted) hostGot.complete(bytes);
      unawaited(sub.cancel());
    });

    // App 侧:连本地代理,发字节,等回包。
    final socket = await Socket.connect('127.0.0.1', link.proxyBase.port);
    socket.add(utf8Bytes('ping'));
    final back = Completer<String>();
    final chunks = <int>[];
    socket.listen((data) {
      chunks.addAll(data);
      if (!back.isCompleted) back.complete(String.fromCharCodes(chunks));
    });
    expect(await back.future, 'pong-from-host');
    await socket.close();
    await link.dispose();
  });

  test('host-offline(503)退避重试,宿主接入后恢复', () async {
    final gw = FakeRelayGateway();
    gw.rejectStatus = 503;
    await gw.bind();
    final link = await RelayLink.start(
      gatewayBase: gw.base,
      token: () => 'test-token',
    );
    addTearDown(() async => link.dispose());
    addTearDown(gw.dispose);

    // 首次退避 500ms:等两轮重试都打过来(503 → down 态退避)。
    final down = waitForPhase(link.states, LinkPhase.down);
    await down;
    await Future<void>.delayed(const Duration(milliseconds: 1300));
    expect(gw.upgradeAttempts, greaterThanOrEqualTo(2));

    // 宿主上线:网关放行 + admitHost → tunnelUp。
    gw.rejectStatus = 0;
    final phase = waitForPhase(link.states, LinkPhase.tunnelUp);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    await Future<void>.delayed(const Duration(milliseconds: 100));
    gw.admitHost();
    await phase;
  });

  test('401(令牌吊销)= rejected 终态,不重试', () async {
    final gw = FakeRelayGateway();
    gw.rejectStatus = 401;
    await gw.bind();
    final link = await RelayLink.start(
      gatewayBase: gw.base,
      token: () => 'revoked-token',
    );
    addTearDown(gw.dispose);

    await waitForPhase(link.states, LinkPhase.rejected);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    expect(gw.upgradeAttempts, 1);
    await link.dispose();
  });

  test('断腿重连生成新 rsid', () async {
    final gw = FakeRelayGateway();
    await gw.bind();
    final link = await RelayLink.start(gatewayBase: gw.base, token: () => 'test-token');
    addTearDown(() => link.dispose());
    addTearDown(gw.dispose);

    var phase = waitForPhase(link.states, LinkPhase.tunnelUp);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    gw.admitHost();
    await phase;
    final firstRsid = gw.rsids.first;
    expect(firstRsid, isNotEmpty);
    expect(firstRsid, matches(RegExp(r'^[A-Za-z0-9-]{8,64}$')));

    // 网关掐腿 → down → 重连(新 rsid)→ 宿主再接入 → tunnelUp。
    phase = waitForPhase(link.states, LinkPhase.down);
    gw.killClientLeg();
    await phase;
    phase = waitForPhase(link.states, LinkPhase.tunnelUp);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    gw.admitHost();
    await phase;
    expect(gw.rsids.length, greaterThanOrEqualTo(2));
    expect(gw.rsids.last, isNot(firstRsid));
    await link.dispose();
  });

  test('wake: 退避挂起时立即重试(host-offline 503 场景)', () async {
    final gw = FakeRelayGateway();
    gw.rejectStatus = 503;
    await gw.bind();
    final link = await RelayLink.start(
      gatewayBase: gw.base,
      token: () => 'test-token',
    );
    addTearDown(() async => link.dispose());
    addTearDown(gw.dispose);

    await waitForPhase(link.states, LinkPhase.down);
    // 首轮退避 500ms:100ms 处仍在退避窗内,此刻 wake 必须把下一次
    // upgrade 尝试提前到 ~立即(attempts 计数在网关侧)。
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final attemptsBefore = gw.upgradeAttempts;

    final attempts = Completer<int>();
    late final StreamSubscription<void> sub;
    sub = Stream<void>.periodic(const Duration(milliseconds: 20)).listen((_) {
      if (gw.upgradeAttempts > attemptsBefore && !attempts.isCompleted) {
        attempts.complete(gw.upgradeAttempts);
        unawaited(sub.cancel());
      }
    });
    final timer = Timer(const Duration(milliseconds: 300), () {
      if (!attempts.isCompleted) {
        attempts.completeError(TimeoutException('wake did not retry'));
      }
    });
    link.wake();
    expect(await attempts.future, greaterThan(attemptsBefore));
    timer.cancel();
  });

  test('wake: tunnelUp(健康链路)→ no-op,不重连', () async {
    final gw = FakeRelayGateway();
    await gw.bind();
    final link = await RelayLink.start(gatewayBase: gw.base, token: () => 'test-token');
    addTearDown(() => link.dispose());
    addTearDown(gw.dispose);

    final phase = waitForPhase(link.states, LinkPhase.tunnelUp);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    gw.admitHost();
    await phase;
    final attemptsBefore = gw.upgradeAttempts;

    link.wake();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(gw.upgradeAttempts, attemptsBefore,
        reason: '健康链路 wake 不得触发重连(新 rsid = 掉线重连)');
  });

  // ── 入站看门狗(半开死腿自愈;静默阈值/周期经构造注入缩短)──────────

  test('看门狗:入站静默超阈 → 断腿重连(新 rsid)', () async {
    final gw = FakeRelayGateway();
    await gw.bind();
    final link = await RelayLink.start(
      gatewayBase: gw.base,
      token: () => 'test-token',
      watchdogSilence: const Duration(milliseconds: 300),
      watchdogTick: const Duration(milliseconds: 80),
    );
    addTearDown(() => link.dispose());
    addTearDown(gw.dispose);

    var phase = waitForPhase(link.states, LinkPhase.tunnelUp);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    gw.admitHost();
    await phase;
    expect(gw.rsids, hasLength(1));

    // 网关此后完全静默(不 ping 不推帧):TCP 层无任何报错,只有看门狗
    // 能发现腿已半开 → 主动断腿退避重连。
    await waitForPhase(link.states, LinkPhase.down);
    phase = waitForPhase(link.states, LinkPhase.tunnelUp);
    // 首轮退避 500ms;重连升级在网关侧计数/登记 rsid,不依赖宿主接入。
    await Future<void>.delayed(const Duration(milliseconds: 800));
    gw.admitHost();
    await phase;
    expect(gw.rsids.length, greaterThanOrEqualTo(2),
        reason: '静默超阈必须换新 rsid 重连');
  });

  test('看门狗:网关 ping 持续刷新入站 → 健康腿不触发重连', () async {
    final gw = FakeRelayGateway();
    await gw.bind();
    final link = await RelayLink.start(
      gatewayBase: gw.base,
      token: () => 'test-token',
      watchdogSilence: const Duration(milliseconds: 300),
      watchdogTick: const Duration(milliseconds: 80),
    );
    addTearDown(() => link.dispose());
    addTearDown(gw.dispose);

    final phase = waitForPhase(link.states, LinkPhase.tunnelUp);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    gw.admitHost();
    await phase;

    // 模拟真网关 20s 心跳(压缩到 100ms 一拍):lastInbound 持续刷新,
    // 看门狗在整个窗口内不触发。
    for (var i = 0; i < 10; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      gw.sendPing();
    }
    expect(gw.rsids, hasLength(1));
    expect(gw.upgradeAttempts, 1,
        reason: '入站持续刷新的健康腿不得被看门狗误杀');
  });
}

List<int> utf8Bytes(String s) => s.codeUnits;
