import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/interactor_store.dart';
import 'package:singleman/ui/interactor_widgets.dart';

const _first = PendingApproval(
  rpcId: 'rpc-1',
  sessionId: 'session-1',
  approvalId: 'approval-1',
  toolName: 'bash',
  reason: '需要执行命令',
);

const _second = PendingApproval(
  rpcId: 'rpc-2',
  sessionId: 'session-2',
  approvalId: 'approval-2',
  toolName: 'write_file',
);

Widget _host({
  List<PendingApproval> approvals = const [_first],
  required Future<void> Function(PendingApproval approval, bool allow)
  onRespond,
}) {
  return MaterialApp(
    home: Scaffold(
      body: ApprovalCards(approvals: approvals, onRespond: onRespond),
    ),
  );
}

Finder _outlinedButtonIn(String rpcId) => find.descendant(
  of: find.byKey(ValueKey('approval-$rpcId')),
  matching: find.byWidgetPredicate((widget) => widget is OutlinedButton),
);

Finder _filledButtonIn(String rpcId) => find.descendant(
  of: find.byKey(ValueKey('approval-$rpcId')),
  matching: find.byWidgetPredicate((widget) => widget is FilledButton),
);

void main() {
  testWidgets('同一 rpc 防双击且仅禁用当前卡，完成后恢复', (tester) async {
    final gate = Completer<void>();
    final calls = <String, int>{};
    final outcomes = <String, bool>{};
    await tester.pumpWidget(
      _host(
        approvals: const [_first, _second],
        onRespond: (approval, allow) {
          calls.update(approval.rpcId, (count) => count + 1, ifAbsent: () => 1);
          outcomes[approval.rpcId] = allow;
          return approval.rpcId == _first.rpcId
              ? gate.future
              : Future<void>.value();
        },
      ),
    );

    final firstAllow = _filledButtonIn(_first.rpcId);
    await tester.tap(firstAllow);
    await tester.tap(firstAllow);
    await tester.pump();

    expect(calls[_first.rpcId], 1);
    expect(outcomes[_first.rpcId], isTrue);
    expect(
      find.byKey(const ValueKey('approval-progress-rpc-1')),
      findsOneWidget,
    );
    expect(tester.widget<FilledButton>(firstAllow).onPressed, isNull);
    expect(
      tester.widget<OutlinedButton>(_outlinedButtonIn(_first.rpcId)).onPressed,
      isNull,
    );
    expect(
      tester.widget<FilledButton>(_filledButtonIn(_second.rpcId)).onPressed,
      isNotNull,
      reason: 'busy 必须按 rpcId 隔离，不能锁住其他审批卡',
    );

    gate.complete();
    await tester.pump();
    expect(find.byKey(const ValueKey('approval-progress-rpc-1')), findsNothing);
    expect(tester.widget<FilledButton>(firstAllow).onPressed, isNotNull);
  });

  testWidgets('应答失败显示 liveRegion 反馈并恢复按钮，可再次重试', (tester) async {
    final semantics = tester.ensureSemantics();
    var calls = 0;
    await tester.pumpWidget(
      _host(
        onRespond: (_, __) async {
          calls += 1;
          if (calls == 1) throw StateError('network down');
        },
      ),
    );

    final deny = _outlinedButtonIn(_first.rpcId);
    await tester.tap(deny);
    await tester.pump();
    expect(calls, 1);
    expect(find.byKey(const ValueKey('approval-error-rpc-1')), findsOneWidget);
    expect(find.bySemanticsLabel('审批处理失败，请重试'), findsOneWidget);
    expect(tester.widget<OutlinedButton>(deny).onPressed, isNotNull);
    expect(
      tester.widget<FilledButton>(_filledButtonIn(_first.rpcId)).onPressed,
      isNotNull,
    );

    await tester.tap(deny);
    await tester.pump();
    expect(calls, 2);
    expect(find.byKey(const ValueKey('approval-error-rpc-1')), findsNothing);
    semantics.dispose();
  });
}
