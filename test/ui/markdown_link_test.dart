// markdown 链接外开验收(R3 P0):
// - 助手消息的 MarkdownBody 已接 onTapLink(链接可点);
// - 回调走 link_launcher:白名单外开,非白名单拒绝+提示。
// fake urlLauncherImpl,零平台通道。链接 label 是段落 RichText 内的
// span(widget finder 无法单独命中),故以「接线存在 + 直接调用回调」
// 验证行为语义。
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:singleman/sessions/event_nodes.dart';
import 'package:singleman/ui/deliverables_row.dart';
import 'package:singleman/ui/link_launcher.dart';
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

void main() {
  testWidgets('助手消息 MarkdownBody 接 onTapLink;白名单外开/非白名单拒绝',
      (tester) async {
    final launched = <String>[];
    final original = urlLauncherImpl;
    urlLauncherImpl = (url) async {
      launched.add(url);
      return true;
    };
    addTearDown(() => urlLauncherImpl = original);

    final nodes = extractNodes([
      _in(1, 'user/message', {
        'role': 'user',
        'text': '看文档',
      }),
      _in(2, 'assistant/message', {
        'turn': 1,
        'step': 1,
        'message': {
          'content': [
            {
              'type': 'text',
              'text': '文档在 [官网](https://example.com/docs) 与 [指南](javascript:alert(1))',
            },
          ],
        },
      }),
      _in(3, 'step/done', {'turn': 1, 'step': 1}),
    ]);
    await tester.pumpWidget(_wrap(ChatNodeList(nodes: nodes)));
    await tester.pump();

    // 段落整体渲染(链接 label 为 span,不单独成 widget)。
    expect(find.textContaining('文档在', findRichText: true), findsOneWidget);

    // 接线存在:node 路径的 MarkdownBody 必须挂了 onTapLink。
    final bodies = tester
        .widgetList<MarkdownBody>(find.byType(MarkdownBody))
        .toList();
    expect(bodies, isNotEmpty);
    expect(bodies.every((b) => b.onTapLink != null), isTrue);

    // 白名单:走外开。
    bodies.first.onTapLink!('官网', 'https://example.com/docs', '');
    await tester.pump(const Duration(milliseconds: 50));
    expect(launched, ['https://example.com/docs']);

    // 非白名单:拒绝 + SnackBar 提示,不触发平台启动。
    bodies.first.onTapLink!('指南', 'javascript:alert(1)', '');
    await tester.pump(const Duration(milliseconds: 50));
    expect(launched.length, 1);
    expect(find.byKey(const ValueKey('link-open-toast')), findsOneWidget);
  });

  testWidgets('文件链接分流:路径 destination 进查看器回调,URL 照旧外开',
      (tester) async {
    final launched = <String>[];
    final opened = <(String, int?)>[];
    final original = urlLauncherImpl;
    urlLauncherImpl = (url) async {
      launched.add(url);
      return true;
    };
    addTearDown(() => urlLauncherImpl = original);

    final nodes = extractNodes([
      _in(1, 'assistant/message', {
        'turn': 1,
        'step': 1,
        'message': {
          'content': [
            {
              'type': 'text',
              'text': '见 [指南](<docs/guide.md#L4>) 与 [官网](https://example.com) 与 [坏链](<a.md?b=c>)',
            },
          ],
        },
      }),
      _in(2, 'step/done', {'turn': 1, 'step': 1}),
    ]);
    await tester.pumpWidget(_wrap(ChatNodeList(
      nodes: nodes,
      onOpenFile: (path, line) => opened.add((path, line)),
    )));
    await tester.pump();

    final bodies = tester
        .widgetList<MarkdownBody>(find.byType(MarkdownBody))
        .toList();
    expect(bodies, isNotEmpty);

    // 文件 destination(#L 锚)→ 查看器回调,绝不外开。
    bodies.first.onTapLink!('指南', 'docs/guide.md#L4', '');
    await tester.pump(const Duration(milliseconds: 50));
    expect(opened, [('docs/guide.md', 4)]);
    expect(launched, isEmpty);

    // URL destination → 照旧外开白名单。
    bodies.first.onTapLink!('官网', 'https://example.com', '');
    await tester.pump(const Duration(milliseconds: 50));
    expect(launched, ['https://example.com']);

    // 带 query 的 destination 不是文件链接 → 外开拒绝(scheme 缺失)。
    bodies.first.onTapLink!('坏链', 'a.md?b=c', '');
    await tester.pump(const Duration(milliseconds: 50));
    expect(opened.length, 1);
    expect(launched.length, 1);
    expect(find.byKey(const ValueKey('link-open-toast')), findsOneWidget);
  });

  testWidgets('产出文件 chip 接 onOpenFile → 查看器回调', (tester) async {
    final opened = <String>[];
    await tester.pumpWidget(_wrap(ProducedFilesRow(
      paths: const ['lib/ui/a.dart'],
      onOpenFile: opened.add,
    )));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('deliverables-chip-0')));
    await tester.pump();
    expect(opened, ['lib/ui/a.dart']);
  });
}
