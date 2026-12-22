// ContextMeter(R5)验收:投影解析(镜像 dsh web context-occupancy)、
// 环形渲染、明细面板(已用/上限 + 三段构成)、投影缺失整块零渲染。
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/l10n/tr.dart';
import 'package:singleman/sessions/session_stats.dart';
import 'package:singleman/ui/context_meter.dart';

Future<void> _pumpMeter(
  WidgetTester tester, {
  required ContextOccupancy occupancy,
  ContextBreakdown? breakdown,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: ContextMeterButton(occupancy: occupancy, breakdown: breakdown),
        ),
      ),
    ),
  );
}

void main() {
  group('contextOccupancyOf(web context-occupancy 同语义)', () {
    test('projectedTokens 优先于 pressureTokens;percent 四舍五入', () {
      final o = contextOccupancyOf(<String, dynamic>{
        'projectedTokens': 45000,
        'pressureTokens': 30000,
        'contextWindow': 100000,
      });
      expect(o, isNotNull);
      expect(o!.percent, 45);
      expect(o.usedTokens, 45000);
      expect(o.contextWindow, 100000);
    });

    test('无 projectedTokens 时回落 pressureTokens', () {
      final o = contextOccupancyOf(<String, dynamic>{
        'pressureTokens': 25000,
        'contextWindow': 100000,
      });
      expect(o!.percent, 25);
      expect(o.usedTokens, 25000);
    });

    test('四舍五入到整数百分比', () {
      final o = contextOccupancyOf(<String, dynamic>{
        'projectedTokens': 1,
        'contextWindow': 3,
      });
      expect(o!.percent, 33); // 33.33 → 33
    });

    test('JSON double 形状也吃', () {
      final o = contextOccupancyOf(<String, dynamic>{
        'projectedTokens': 1200.0,
        'contextWindow': 4800.0,
      });
      expect(o!.percent, 25);
      expect(o.usedTokens, 1200);
    });

    test('percent 上限 100(脏投影不画出越界弧)', () {
      final o = contextOccupancyOf(<String, dynamic>{
        'projectedTokens': 999999,
        'contextWindow': 1000,
      });
      expect(o!.percent, 100);
    });

    test('分子或分母缺失 → null(宿主未装 token-meter 零渲染)', () {
      expect(contextOccupancyOf(null), isNull);
      expect(contextOccupancyOf(<String, dynamic>{}), isNull);
      expect(
        contextOccupancyOf(<String, dynamic>{'projectedTokens': 100}),
        isNull,
        reason: '缺 contextWindow = 容量未知',
      );
      expect(
        contextOccupancyOf(<String, dynamic>{'contextWindow': 100}),
        isNull,
        reason: '缺分子 = 尚无 provider 采样',
      );
    });

    test('contextWindow<=0 → null(不画满环)', () {
      expect(
        contextOccupancyOf(<String, dynamic>{
          'projectedTokens': 100,
          'contextWindow': 0,
        }),
        isNull,
      );
    });
  });

  group('contextBreakdownOf', () {
    test('三桶齐全 → 值 + total', () {
      final b = contextBreakdownOf(<String, dynamic>{
        'systemTokens': 1000,
        'toolsTokens': 2000,
        'messageTokens': 3000,
      });
      expect(b!.total, 6000);
      expect(b.systemTokens, 1000);
      expect(b.toolsTokens, 2000);
      expect(b.messageTokens, 3000);
    });

    test('字段缺失/非法 → null(构成整块零渲染)', () {
      expect(contextBreakdownOf(null), isNull);
      expect(
        contextBreakdownOf(<String, dynamic>{'systemTokens': 1}),
        isNull,
      );
      expect(
        contextBreakdownOf(<String, dynamic>{
          'systemTokens': 'x',
          'toolsTokens': 1,
          'messageTokens': 1,
        }),
        isNull,
      );
    });

    test('负值钳到 0(启发式估算不产生负桶)', () {
      final b = contextBreakdownOf(<String, dynamic>{
        'systemTokens': -5,
        'toolsTokens': 2,
        'messageTokens': 3,
      });
      expect(b!.systemTokens, 0);
      expect(b.total, 5);
    });
  });

  testWidgets('环 + 百分比;点击弹明细:标题/已用上限/三段构成', (tester) async {
    const occupancy = ContextOccupancy(
      percent: 45,
      usedTokens: 45000,
      contextWindow: 100000,
    );
    const breakdown = ContextBreakdown(
      systemTokens: 1000,
      toolsTokens: 2000,
      messageTokens: 3000,
    );
    await _pumpMeter(tester, occupancy: occupancy, breakdown: breakdown);
    expect(find.byKey(const ValueKey('context-meter')), findsOneWidget);
    expect(find.text('45%'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('context-meter')));
    await tester.pumpAndSettle();
    expect(find.text(tr.chat.contextDetailTitle), findsOneWidget);
    expect(
      find.text(
        tr.chat.contextFigures(formatTokens(45000), formatTokens(100000)),
      ),
      findsOneWidget,
    );
    expect(find.text(tr.chat.contextSystemLabel), findsOneWidget);
    expect(find.text(tr.chat.contextToolsLabel), findsOneWidget);
    expect(find.text(tr.chat.contextMessagesLabel), findsOneWidget);
    // 三段各自的启发式读数(明细行 = 「~值」)。
    expect(find.text('~${formatTokens(2000)}'), findsOneWidget);
  });

  testWidgets('breakdown 缺席:明细只有读数,构成整块零渲染', (tester) async {
    await _pumpMeter(
      tester,
      occupancy: const ContextOccupancy(
        percent: 10,
        usedTokens: 10000,
        contextWindow: 100000,
      ),
    );
    await tester.tap(find.byKey(const ValueKey('context-meter')));
    await tester.pumpAndSettle();
    expect(find.text(tr.chat.contextDetailTitle), findsOneWidget);
    expect(find.text(tr.chat.contextSystemLabel), findsNothing);
    expect(find.text(tr.chat.contextMessagesLabel), findsNothing);
  });

  testWidgets('ContextUsageRing 越界百分比钳位不抛(脏投影兜底)', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: ContextUsageRing(percent: 240))),
      ),
    );
    expect(find.byType(ContextUsageRing), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
