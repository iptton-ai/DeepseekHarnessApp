// P2pLink 集成测试:真信令(进程内假网关)+ 假 RTC 会话 + 真本地代理,
// 打通 HttpClient → 代理 → vstream → 假通道 → 假 Mac echo 全链路。
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/p2p/p2p_link.dart';
import 'package:singleman/connection/p2p/rtc_session.dart';
import 'package:singleman/connection/p2p/vstream_proxy.dart';
import '../../helpers/fake_rtc_channel.dart';
import '../../helpers/fake_signal_gateway.dart';

/// 假 RTC 会话:offer 原样记录,answer 立即交付,通道即开(成对假件)。
class FakeRtcSession implements RtcSession {
  FakeRtcSession(
    this.phone, {
    required void Function(String sdp) onAnswer,
  }) {
    onAnswer('v=0 fake-answer');
  }

  final FakeChannel phone;
  final offers = <String>[];
  final remoteCandidates = <Map<String, dynamic>>[];
  int closeCount = 0;

  @override
  Future<void> answer(
      String offerSdp, List<Map<String, dynamic>> iceServers) async {
    offers.add(offerSdp);
  }

  @override
  Future<void> addRemoteCandidate(Map<String, dynamic> candidate) async {
    remoteCandidates.add(candidate);
  }

  @override
  Future<VstreamChannel> get channel => Future<VstreamChannel>.value(phone);

  @override
  Future<void> close() async {
    closeCount += 1;
    // 真实 pc.close 会关掉 DataChannel,这里同步模拟。
    phone.die();
  }
}

void main() {
  test('全链路:connect→ack/offer→answer→通道打开→HTTP 经隧道往返', () async {
    final gw = await (FakeGateway()..bind());
    final sessions = <FakeRtcSession>[];
    final link = await P2pLink.start(
      gatewayBase: gw.base,
      token: () => 'tok-full',
      rtc: ({required onAnswer, required onLocalCandidate}) {
        final (phone, mac) = FakeChannel.pair();
        FakeMacHttp(mac);
        final s = FakeRtcSession(phone, onAnswer: onAnswer);
        sessions.add(s);
        return s;
      },
    );
    final tunnelUp = link.states
        .where((s) => s.phase == P2pPhase.tunnelUp)
        .cast<P2pState>()
        .first;

    // 网关半边:ack + offer(对齐 Mac offerer 行为)。
    final connect = await gw.nextMessage();
    expect(connect['t'], 'connect');
    gw.send(<String, dynamic>{'t': 'ack', 'sid': 1, 'ice': const []});
    gw.send(<String, dynamic>{
      't': 'signal',
      'sid': 1,
      'data': <String, dynamic>{'type': 'offer', 'sdp': 'v=0 host-offer'},
    });

    await tunnelUp.timeout(const Duration(seconds: 5));

    // 网关应收到 answer 信封。
    final answer = await gw.nextMessage();
    expect(answer['t'], 'signal');
    expect(answer['sid'], '1', reason: 'sid 归一为字符串(数字入,字符串出)');
    expect((answer['data'] as Map)['type'], 'answer');

    // 业务流量:HttpClient 走代理 base,穿隧道到假 Mac echo。
    final req = await HttpClient().getUrl(
        Uri.parse(link.proxyBase.replace(path: '/api/host.describe').toString()));
    final res = await req.close();
    expect(res.statusCode, 200);
    final body = await res.transform(utf8.decoder).join();
    expect(body, contains('GET /api/host.describe'));

    await link.dispose();
    await gw.stop();
  });

  test('新 offer 更替旧会话:旧会话被 close', () async {
    final gw = await (FakeGateway()..bind());
    final sessions = <FakeRtcSession>[];
    final link = await P2pLink.start(
      gatewayBase: gw.base,
      token: () => 'tok',
      rtc: ({required onAnswer, required onLocalCandidate}) {
        final (phone, mac) = FakeChannel.pair();
        FakeMacHttp(mac);
        final s = FakeRtcSession(phone, onAnswer: onAnswer);
        sessions.add(s);
        return s;
      },
    );
    await gw.nextMessage();
    for (var i = 0; i < 2; i++) {
      gw.send(<String, dynamic>{'t': 'ack', 'sid': i + 1, 'ice': const []});
      gw.send(<String, dynamic>{
        't': 'signal',
        'sid': i + 1,
        'data': <String, dynamic>{'type': 'offer', 'sdp': 'offer-$i'},
      });
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    // 更替不发 down(旧通道监听已随更替注销;新通道随即 tunnelUp)。
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(sessions.length, 2);
    expect(sessions[0].offers, ['offer-0']);
    expect(sessions[1].offers, ['offer-1']);
    expect(sessions[0].closeCount, 1, reason: '旧会话被更替关闭');

    await link.dispose();
    await gw.stop();
  });

  test('通道死亡→down;宿主重发 offer→tunnelUp 恢复,端口不变', () async {
    final gw = await (FakeGateway()..bind());
    final channels = <VstreamChannel>[];
    final link = await P2pLink.start(
      gatewayBase: gw.base,
      token: () => 'tok',
      rtc: ({required onAnswer, required onLocalCandidate}) {
        final (phone, mac) = FakeChannel.pair();
        FakeMacHttp(mac);
        channels.add(phone);
        return FakeRtcSession(phone, onAnswer: onAnswer);
      },
    );
    await gw.nextMessage();
    gw.send(<String, dynamic>{'t': 'ack', 'sid': 1, 'ice': const []});
    gw.send(<String, dynamic>{
      't': 'signal',
      'sid': 1,
      'data': <String, dynamic>{'type': 'offer', 'sdp': 'offer-1'},
    });
    final firstUp = link.states
        .where((s) => s.phase == P2pPhase.tunnelUp)
        .cast<P2pState>()
        .first;
    await firstUp.timeout(const Duration(seconds: 3));
    final base1 = link.proxyBase;

    // 通道死亡 → down;随后宿主侧重连,新 offer → 恢复。
    (channels.first as FakeChannel).die();
    final secondUp = link.states
        .where((s) => s.phase == P2pPhase.tunnelUp)
        .cast<P2pState>()
        .first;
    gw.send(<String, dynamic>{'t': 'ack', 'sid': 2, 'ice': const []});
    gw.send(<String, dynamic>{
      't': 'signal',
      'sid': 2,
      'data': <String, dynamic>{'type': 'offer', 'sdp': 'offer-2'},
    });
    await secondUp.timeout(const Duration(seconds: 3));
    expect(link.proxyBase, base1, reason: '代理端口恒定,上层无需重建');

    // 恢复后业务流量照常。
    final req = await HttpClient()
        .getUrl(Uri.parse(link.proxyBase.replace(path: '/again').toString()));
    final res = await req.close();
    final body = await res.transform(utf8.decoder).join();
    expect(body, contains('GET /again'));

    await link.dispose();
    await gw.stop();
  });

  test('信令被拒 → 链路 rejected 终态', () async {
    final gw = await (FakeGateway()..bind());
    gw.rejectUpgrade = true;
    final link = await P2pLink.start(
      gatewayBase: gw.base,
      token: () => 'revoked',
      rtc: ({required onAnswer, required onLocalCandidate}) {
        final (phone, mac) = FakeChannel.pair();
        FakeMacHttp(mac);
        return FakeRtcSession(phone, onAnswer: onAnswer);
      },
    );
    final rejected = link.states
        .where((s) => s.phase == P2pPhase.rejected)
        .cast<P2pState>()
        .first;
    await rejected.timeout(const Duration(seconds: 3));
    await link.dispose();
    await gw.stop();
  });
}
