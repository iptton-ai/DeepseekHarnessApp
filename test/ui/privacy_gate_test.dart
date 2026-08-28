// 隐私门页测试(OHOS 首启):关键文案可见/同意回调/不同意二次确认
// (再想想不退出、坚持退出才回调)+ 「只响应两个按钮」契约:
// 非按钮区域零响应、启动短窗误触免疫、确认弹窗 barrier/返回都关不掉。
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/ui/privacy_gate.dart';

void main() {
  Future<void> pumpPage(
    WidgetTester tester, {
    required Future<void> Function() onAgree,
    required VoidCallback onExit,
    bool armed = true,
  }) async {
    await tester.pumpWidget(
      MaterialApp(home: PrivacyConsentPage(onAgree: onAgree, onExit: onExit)),
    );
    if (armed) {
      // 按钮武装延迟(privacyGateArmDelay)推进完才可点。
      await tester.pump(privacyGateArmDelay + const Duration(milliseconds: 16));
    }
  }

  testWidgets('关键文案与按钮可见(摘要卡/同意/不同意/政策 URL)', (tester) async {
    await pumpPage(
      tester,
      onAgree: () async {},
      onExit: () {},
    );

    expect(find.text('欢迎使用 DshAPP'), findsOneWidget);
    expect(find.text('使用前,请阅读并同意《隐私政策》'), findsOneWidget);
    expect(find.byKey(const ValueKey('privacy-summary')), findsOneWidget);
    expect(find.byKey(const ValueKey('privacy-agree')), findsOneWidget);
    expect(find.byKey(const ValueKey('privacy-decline')), findsOneWidget);
    // 政策 URL 默认即正式公开页(dart-define 可覆盖)。
    expect(find.textContaining('apps.yltech.store/dshapp/privacy.html'),
        findsOneWidget);
    // 社区版声明(AGC 合规话术)必须可见。
    expect(find.byKey(const ValueKey('privacy-community-notice')), findsOneWidget);
    expect(find.textContaining('与 DeepSeek Harness 官方无任何直接联系'),
        findsOneWidget);
    // 全量正文章节标题都在。
    expect(find.text('一、我们如何收集和使用信息'), findsOneWidget);
    expect(find.text('六、政策更新与联系我们'), findsOneWidget);
  });

  testWidgets('点「同意并继续」触发 onAgree', (tester) async {
    var agreed = false;
    await pumpPage(
      tester,
      onAgree: () async => agreed = true,
      onExit: () {},
    );

    await tester.tap(find.byKey(const ValueKey('privacy-agree')));
    await tester.pumpAndSettle();

    expect(agreed, isTrue);
  });

  testWidgets('挂载短窗内点同意/不同意都不生效(启动误触免疫)', (tester) async {
    var agreed = false;
    var exited = false;
    await pumpPage(
      tester,
      armed: false,
      onAgree: () async => agreed = true,
      onExit: () => exited = true,
    );

    // 尚未武装:两个按钮都吞掉,页面原样。用短 pump(勿 pumpAndSettle,
    // 它会把假时钟推过武装点,变成武装后的点击)。
    await tester.tap(find.byKey(const ValueKey('privacy-agree')));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.byKey(const ValueKey('privacy-decline')));
    await tester.pump(const Duration(milliseconds: 50));

    expect(agreed, isFalse);
    expect(exited, isFalse);
    expect(find.byKey(const ValueKey('privacy-agree')), findsOneWidget);
    expect(find.text('不同意并退出?'), findsNothing);

    // 武装后同一点击正常生效。
    await tester.pump(privacyGateArmDelay + const Duration(milliseconds: 16));
    await tester.tap(find.byKey(const ValueKey('privacy-agree')));
    await tester.pumpAndSettle();
    expect(agreed, isTrue);
  });

  testWidgets('点页面非按钮区域不触发任何回调', (tester) async {
    var agreed = false;
    var exited = false;
    await pumpPage(
      tester,
      onAgree: () async => agreed = true,
      onExit: () => exited = true,
    );

    // 摘要卡、标题、政策 URL、按钮排中间空隙 —— 全都不是手势入口。
    await tester.tap(find.byKey(const ValueKey('privacy-summary')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('欢迎使用 DshAPP'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('完整隐私政策'), warnIfMissed: false);
    await tester.pumpAndSettle();
    final size = tester.getSize(find.byType(Scaffold));
    await tester.tapAt(Offset(size.width / 2, size.height / 2));
    await tester.pumpAndSettle();

    expect(agreed, isFalse);
    expect(exited, isFalse);
    expect(find.byKey(const ValueKey('privacy-agree')), findsOneWidget);
    expect(find.text('不同意并退出?'), findsNothing);
  });

  testWidgets('系统返回不能绕过门(无回调、页面不退)', (tester) async {
    var agreed = false;
    var exited = false;
    await pumpPage(
      tester,
      onAgree: () async => agreed = true,
      onExit: () => exited = true,
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(agreed, isFalse);
    expect(exited, isFalse);
    expect(find.byKey(const ValueKey('privacy-agree')), findsOneWidget);
  });

  testWidgets('320dp + 300% 字号无溢出，两个合规动作仍可达', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(3),
          ),
          child: PrivacyConsentPage(onAgree: () async {}, onExit: () {}),
        ),
      ),
    );
    await tester.pump(
      privacyGateArmDelay + const Duration(milliseconds: 16),
    );

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('privacy-agree')), findsOneWidget);
    expect(find.byKey(const ValueKey('privacy-decline')), findsOneWidget);
  });

  testWidgets('不同意 → 二次确认;「再想想」不退出', (tester) async {
    var exited = false;
    await pumpPage(
      tester,
      onAgree: () async {},
      onExit: () => exited = true,
    );

    await tester.tap(find.byKey(const ValueKey('privacy-decline')));
    await tester.pumpAndSettle();
    expect(find.text('不同意并退出?'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('privacy-exit-cancel')));
    await tester.pumpAndSettle();
    expect(find.text('不同意并退出?'), findsNothing);
    expect(exited, isFalse);
  });

  testWidgets('确认弹窗:barrier 点击与系统返回都关不掉', (tester) async {
    var exited = false;
    await pumpPage(
      tester,
      onAgree: () async {},
      onExit: () => exited = true,
    );

    await tester.tap(find.byKey(const ValueKey('privacy-decline')));
    await tester.pumpAndSettle();

    // barrier 覆盖全屏(弹窗居中),点四角 = 点 barrier。
    final size = tester.getSize(find.byType(Scaffold));
    for (final corner in <Offset>[
      const Offset(8, 8),
      Offset(size.width - 8, 8),
      Offset(8, size.height - 8),
      Offset(size.width - 8, size.height - 8),
    ]) {
      await tester.tapAt(corner);
      await tester.pump();
    }
    // 系统返回也只应被 PopScope 吞掉。
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('不同意并退出?'), findsOneWidget);
    expect(exited, isFalse);
  });

  testWidgets('不同意 → 坚持退出才触发 onExit', (tester) async {
    var exited = false;
    await pumpPage(
      tester,
      onAgree: () async {},
      onExit: () => exited = true,
    );

    await tester.tap(find.byKey(const ValueKey('privacy-decline')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('privacy-exit-confirm')));
    await tester.pumpAndSettle();

    expect(exited, isTrue);
  });
}
