// 配对页直连卡 widget 测试:dshapp-direct 邀请(扫码/粘贴)→ 直连卡渲染 →
// 确认即回调入簿(不经网关配对);坏钥匙邀请退回无效邀请提示。
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/pairing.dart';
import 'package:singleman/connection/remote_auth.dart';
import 'package:singleman/ui/pairing_page.dart';

const _kKey = 'aA1-bB2_cC3-dD4_eE5-fF6_gG7-hH8_iI9-jJ0-kK1';

/// 直连用例不触达网关配对;任何 pairStart 都视为误发起。
class _NoPairing implements RemotePairing {
  int startCalls = 0;

  @override
  Future<PairingSession> pairStart(
    Uri baseUri, {
    String device = 'singleman',
    String? code,
  }) async {
    startCalls += 1;
    return PairingSession(
      baseUri: baseUri,
      pairingId: 'pr-1',
      code: 'ABCDEFGHJK',
      secret: 'secret-abcdefghijklmnopqrstuvwxyz99',
      expiresAt: DateTime.now().add(const Duration(minutes: 10)),
    );
  }

  @override
  Future<PairPollResult> pairPoll(PairingSession session) async =>
      const PairPollResult(status: PairPollStatus.waiting, offers: []);

  @override
  Future<RemoteLoginSuccess> pairConfirm(
    PairingSession session,
    PairOfferView offer,
  ) async =>
      RemoteLoginSuccess(baseUri: session.baseUri, token: 'tok');
}

Future<void> _pump(
  WidgetTester tester, {
  required RemotePairing pairing,
  required Future<void> Function(RemoteLoginSuccess) onDone,
}) {
  return tester.pumpWidget(
    MaterialApp(
      home: PairingPage(
        pairing: pairing,
        onDone: onDone,
        initialUrl: 'https://dsh.example.com',
      ),
    ),
  );
}

void _mockClipboard(WidgetTester tester, String text) {
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'Clipboard.getData') {
        return <String, Object>{'text': text};
      }
      return null;
    },
  );
}

void main() {
  testWidgets('粘贴直连邀请:直连卡出现,确认回调携带桥地址与钥匙', (tester) async {
    final invite =
        'dshapp-direct://connect?u=http%3A%2F%2F100.64.0.5%3A47816&k=$_kKey&l=mac-mini';
    _mockClipboard(tester, invite);
    final pairing = _NoPairing();
    RemoteLoginSuccess? received;

    await _pump(tester, pairing: pairing, onDone: (s) async => received = s);
    // 桌面形态无扫码包 → 按钮文案为粘贴。
    await tester.tap(find.text('粘贴邀请配对(推荐)'));
    await tester.pump();

    expect(find.text('直连'), findsOneWidget);
    expect(find.textContaining('mac-mini'), findsOneWidget);

    await tester.tap(find.text('直连连接'));
    await tester.pump();
    expect(received, isNotNull);
    expect(received!.baseUri, Uri.parse('http://100.64.0.5:47816'));
    expect(received!.token, '');
    expect(received!.directKey, _kKey);
    // home 形态下 pop 无栈可弹(路由页形态才出栈);此处断言阶段推进 + 未误发起配对。
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(pairing.startCalls, 0);
  });

  testWidgets('坏钥匙直连邀请:退回无效邀请内联错误,不出现直连卡', (tester) async {
    const invite =
        'dshapp-direct://connect?u=http%3A%2F%2F100.64.0.5%3A47816&k=tooshort';
    _mockClipboard(tester, invite);
    final pairing = _NoPairing();

    await _pump(tester, pairing: pairing, onDone: (_) async {});
    await tester.tap(find.text('粘贴邀请配对(推荐)'));
    await tester.pump();

    expect(find.text('直连'), findsNothing);
    expect(find.textContaining('不是有效的配对邀请'), findsOneWidget);
    // 配对流程未被误发起。
    expect(pairing.startCalls, 0);
  });
}
