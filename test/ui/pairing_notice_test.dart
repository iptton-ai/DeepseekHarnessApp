// 配对页顶部提示:令牌过期/被拒被挡回时说明原因;首次配对零渲染。
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/pairing.dart';
import 'package:singleman/connection/remote_auth.dart';
import 'package:singleman/l10n/tr.dart';
import 'package:singleman/ui/pairing_page.dart';

class _NoPairing implements RemotePairing {
  @override
  Future<PairingSession> pairStart(
    Uri baseUri, {
    String device = 'singleman',
    String? code,
  }) async => throw UnsupportedError('not used');

  @override
  Future<PairPollResult> pairPoll(PairingSession session) async =>
      throw UnsupportedError('not used');

  @override
  Future<RemoteLoginSuccess> pairConfirm(
    PairingSession session,
    PairOfferView offer,
  ) async => throw UnsupportedError('not used');
}

Widget _app({String? notice}) => MaterialApp(
  home: PairingPage(
    pairing: _NoPairing(),
    onDone: (_) async {},
    initialUrl: 'https://dsh.example.com',
    notice: notice,
  ),
);

void main() {
  testWidgets('expired notice renders in a live-region banner', (tester) async {
    await tester.pumpWidget(
      _app(notice: tr.pairing.tokenExpiredNotice('2026-11-26')),
    );
    await tester.pump();
    final banner = find.byKey(const Key('pairing-notice'));
    expect(banner, findsOneWidget);
    expect(
      find.descendant(of: banner, matching: find.textContaining('2026-11-26')),
      findsOneWidget,
    );
    // 仍是配对页本体(扫码/手输入口在提示下方)。
    expect(find.text(tr.pairing.chooseMethodHint), findsOneWidget);
  });

  testWidgets('rejected notice renders', (tester) async {
    await tester.pumpWidget(_app(notice: tr.pairing.tokenRejectedNotice));
    await tester.pump();
    expect(find.byKey(const Key('pairing-notice')), findsOneWidget);
    expect(find.text(tr.pairing.tokenRejectedNotice), findsOneWidget);
  });

  testWidgets('no notice on first pairing', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pump();
    expect(find.byKey(const Key('pairing-notice')), findsNothing);
  });
}
