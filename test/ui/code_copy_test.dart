// 代码块复制+语言标签 / 用户消息一键复制 验收(R3 P1,web CodeBlock.tsx
// 与 MessageIconActions 对齐)。Clipboard 走 mock 通道拦截,零真实副作用。
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/event_nodes.dart';
import 'package:singleman/ui/node_widgets.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

SessionEvent _ev(int seq, String type, dynamic data) => SessionEvent(
  type: type,
  seq: seq,
  time: 1786723605000 + seq.toDouble(),
  data: data,
);

EventNodeInput _in(int seq, String type, dynamic data) =>
    EventNodeInput(_ev(seq, type, data));

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

/// Clipboard.setData 拦截器:返回写入过的最后一段文本。
String? setupClipboardMock() {
  String? last;
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          last = call.arguments['text'] as String?;
        }
        return null;
      });
  returnLast() => last;
  returnLast();
  return null;
}

void main() {
  final clipboard = <String>[];

  setUp(() {
    clipboard.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            clipboard.add(call.arguments['text'] as String);
          }
          return null;
        });
  });

  testWidgets('代码块:语言标签 + 复制按钮写入剪贴板', (tester) async {
    final nodes = extractNodes([
      _in(1, 'assistant/message', {
        'turn': 1,
        'step': 1,
        'message': {
          'content': [
            {
              'type': 'text',
              'text': '示例:\n\n```dart\nvoid main() {\n  print(1);\n}\n```',
            },
          ],
        },
      }),
      _in(2, 'step/done', {'turn': 1, 'step': 1}),
    ]);
    await tester.pumpWidget(_wrap(ChatNodeList(nodes: nodes)));
    await tester.pump();

    expect(find.byKey(const ValueKey('code-block-lang')), findsOneWidget);
    expect(find.text('dart'), findsOneWidget);
    expect(find.byKey(const ValueKey('code-block-copy')), findsOneWidget);
    final copySize = tester.getSize(
      find.byKey(const ValueKey('code-block-copy')),
    );
    expect(copySize.width, greaterThanOrEqualTo(44));
    expect(copySize.height, greaterThanOrEqualTo(44));

    await tester.tap(find.byKey(const ValueKey('code-block-copy')));
    await tester.pump();
    expect(clipboard.last, 'void main() {\n  print(1);\n}');
    expect(find.byKey(const ValueKey('code-copy-done')), findsOneWidget);
    // ✓ 复位 timer(800ms)排掉,避免 pending timer 断言。
    await tester.pump(const Duration(milliseconds: 900));
  });

  testWidgets('无语言 fence:复制按钮仍在,无语言标签', (tester) async {
    final nodes = extractNodes([
      _in(1, 'assistant/message', {
        'turn': 1,
        'step': 1,
        'message': {
          'content': [
            {'type': 'text', 'text': '```\nplain\n```'},
          ],
        },
      }),
      _in(2, 'step/done', {'turn': 1, 'step': 1}),
    ]);
    await tester.pumpWidget(_wrap(ChatNodeList(nodes: nodes)));
    await tester.pump();
    expect(find.byKey(const ValueKey('code-block-lang')), findsNothing);
    expect(find.byKey(const ValueKey('code-block-copy')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('code-block-copy')));
    await tester.pump();
    expect(clipboard.last, 'plain');
    await tester.pump(const Duration(milliseconds: 900));
  });

  testWidgets('用户气泡:一键复制按钮', (tester) async {
    final nodes = extractNodes([
      _in(1, 'user/message', {'role': 'user', 'text': '帮我看下这个报错'}),
    ]);
    await tester.pumpWidget(_wrap(ChatNodeList(nodes: nodes)));
    await tester.pump();
    expect(find.byKey(const ValueKey('user-copy')), findsOneWidget);
    final copySize = tester.getSize(find.byKey(const ValueKey('user-copy')));
    expect(copySize.width, greaterThanOrEqualTo(44));
    expect(copySize.height, greaterThanOrEqualTo(44));
    // R1:时间 + 复制按钮在气泡**外**(气泡矩形之下),整体右对齐到气泡右缘。
    final bubble = tester.getRect(find.byKey(const ValueKey('user-bubble')));
    final copyRect = tester.getRect(find.byKey(const ValueKey('user-copy')));
    final timeRect = tester.getRect(find.byKey(const ValueKey('user-time')));
    expect(copyRect.top, greaterThanOrEqualTo(bubble.bottom));
    expect(timeRect.top, greaterThanOrEqualTo(bubble.bottom));
    // 整体右对齐:按钮右缘贴气泡右缘(气泡容器 margin 右 4 → 允许 ≤6px 内缩)。
    expect(bubble.right - copyRect.right, inInclusiveRange(0, 6));
    expect(timeRect.right, lessThanOrEqualTo(copyRect.left)); // 时间在按钮左侧
    await tester.tap(find.byKey(const ValueKey('user-copy')));
    await tester.pump();
    expect(clipboard.last, '帮我看下这个报错');
    expect(find.byKey(const ValueKey('user-copy-done')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 900));
  });
}
