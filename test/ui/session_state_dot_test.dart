// SessionStateDot 渲染测试(M5,对齐 dsh web StateDot 规格):
// - idle 不渲染任何东西(标题左缘对齐保持);
// - running 渲染像素追逐(公开类型 SessionPixelChaseDot,非 loading 环);
// - unread 渲染 halo 点;needsInput/error 附加可辨识图标;
// - 每种状态提供准确、非颜色依赖的读屏语义。
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/session_attention_store.dart';
import 'package:singleman/ui/session_state_dot.dart';

void main() {
  Widget host(SessionRowStatus status) => MaterialApp(
    home: Scaffold(
      body: Center(child: SessionStateDot(status: status)),
    ),
  );

  testWidgets('idle:零渲染', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(host(SessionRowStatus.idle));
    expect(find.byType(SessionStateDot), findsOneWidget);
    expect(find.byType(SessionPixelChaseDot), findsNothing);
    expect(find.bySemanticsLabel('会话状态：空闲'), findsOneWidget);
    expect(
      tester.getSize(find.byType(SessionStateDot)),
      const Size(0, 0),
      reason: 'SizedBox.shrink 不占空间',
    );
    semantics.dispose();
  });

  testWidgets('running:像素追逐动画(非 CircularProgressIndicator)', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(host(SessionRowStatus.running));
    expect(find.byType(SessionPixelChaseDot), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.bySemanticsLabel('会话状态：运行中'), findsOneWidget);
    // 动画在跑:推进 250ms 不抛异常、仍挂载。
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byType(SessionPixelChaseDot), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('unread:halo 点(web success 绿)', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(host(SessionRowStatus.unread));
    expect(find.byType(SessionPixelChaseDot), findsNothing);
    expect(find.byIcon(Icons.question_mark_rounded), findsNothing);
    expect(find.byIcon(Icons.priority_high_rounded), findsNothing);
    expect(find.bySemanticsLabel('会话状态：有未读消息'), findsOneWidget);
    final dot = tester.widget<SessionStateDot>(find.byType(SessionStateDot));
    expect(dot.status, SessionRowStatus.unread);
    semantics.dispose();
  });

  testWidgets('needsInput / error:图标形状与读屏语义可区分', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(host(SessionRowStatus.needsInput));
    expect(find.byType(SessionPixelChaseDot), findsNothing);
    expect(find.byIcon(Icons.question_mark_rounded), findsOneWidget);
    expect(find.byIcon(Icons.priority_high_rounded), findsNothing);
    expect(find.bySemanticsLabel('会话状态：等待输入'), findsOneWidget);

    await tester.pumpWidget(host(SessionRowStatus.error));
    expect(find.byType(SessionPixelChaseDot), findsNothing);
    expect(find.byIcon(Icons.question_mark_rounded), findsNothing);
    expect(find.byIcon(Icons.priority_high_rounded), findsOneWidget);
    expect(find.bySemanticsLabel('会话状态：错误'), findsOneWidget);
    expect(find.byType(SessionStateDot), findsOneWidget);
    semantics.dispose();
  });
}
