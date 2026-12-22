// FileViewerPage 验收(2026-10-27 文件链接查看批):
// - 首载渲染行号槽 + 内容;eof 提示;空文件占位;
// - 锚点行(#L)高亮定位;
// - 「加载更多」追加 / 「加载更早」前插(去重对齐);
// - 首载失败 = 全屏错误态 + 重试;翻页失败不清内容(SnackBar);
// - 复制全文 toast。
// 假 reader 纯内存,零 HTTP。
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/workspace_file_reader.dart';
import 'package:singleman/ui/file_viewer_page.dart';

WorkspaceFilePage _page(
  int offset,
  String text,
  int lines, {
  bool eof = false,
}) {
  return WorkspaceFilePage(
    offset: offset,
    text: text,
    lines: lines,
    eof: eof,
    absolutePath: '/abs/$offset',
    version: 'v1',
    bytes: 42,
  );
}

class _FakeReader implements WorkspaceFileReadView {
  _FakeReader(this.pagesByOffset);

  /// offset → 页(缺页 = 抛 StateError,仿宿主越界)。
  final Map<int, WorkspaceFilePage> pagesByOffset;
  final List<int> calls = <int>[];
  final List<int?> limits = <int?>[];

  /// 非空时下一次 readPage 抛该异常并清空(首载失败→重试靶)。
  Object? throwNext;

  @override
  Future<WorkspaceFilePage> readPage({
    required String sessionId,
    required String path,
    int offset = 1,
    int? limit,
  }) async {
    calls.add(offset);
    limits.add(limit);
    final err = throwNext;
    if (err != null) {
      throwNext = null;
      throw err;
    }
    final page = pagesByOffset[offset];
    if (page == null) throw StateError('no page at offset $offset');
    return page;
  }
}

Widget _wrap(Widget child) =>
    MaterialApp(home: Scaffold(body: child));

void main() {
  final clipboard = <String>[];

  setUp(() {
    clipboard.clear();
    // Clipboard 走 mock 通道拦截(code_copy_test.dart 同款惯例;fake-async
    // 下真实平台消息永不回包,缺 mock 会让复制 await 永久挂起)。
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        clipboard.add(call.arguments['text'] as String);
      }
      return null;
    });
  });

  testWidgets('首载:行号槽 + 内容 + eof 提示,无加载更多', (tester) async {
    final reader = _FakeReader({
      1: _page(1, 'alpha\nbeta', 2, eof: true),
    });
    await tester.pumpWidget(_wrap(
      FileViewerPage(reader: reader, sessionId: 's', path: 'docs/a.txt'),
    ));
    await tester.pump();
    expect(find.text('alpha'), findsOneWidget);
    expect(find.text('beta'), findsOneWidget);
    expect(find.text('1'), findsOneWidget); // 行号槽。
    expect(find.text('2'), findsOneWidget);
    expect(find.byKey(const ValueKey('file-eof')), findsOneWidget);
    expect(find.byKey(const ValueKey('file-load-more')), findsNothing);
    expect(find.byKey(const ValueKey('file-load-earlier')), findsNothing);
    expect(reader.calls, [1]);
  });

  testWidgets('锚点行高亮', (tester) async {
    final reader = _FakeReader({
      1: _page(1, 'one\ntwo\nthree', 3, eof: true),
    });
    await tester.pumpWidget(_wrap(
      FileViewerPage(
        reader: reader,
        sessionId: 's',
        path: 'a.md',
        initialLine: 2,
      ),
    ));
    await tester.pump();
    expect(find.byKey(const ValueKey('file-anchor-line')), findsOneWidget);
    // 锚点回看窗:直接从第 1 行起装载(offset ≥ 1)。
    expect(reader.calls, [1]);
  });

  testWidgets('空文件占位', (tester) async {
    final reader = _FakeReader({
      1: _page(1, '', 0, eof: true),
    });
    await tester.pumpWidget(_wrap(
      FileViewerPage(reader: reader, sessionId: 's', path: 'empty.md'),
    ));
    await tester.pump();
    expect(find.byKey(const ValueKey('file-empty')), findsOneWidget);
  });

  testWidgets('加载更多:追加下一页并收敛到 eof', (tester) async {
    final reader = _FakeReader({
      1: _page(1, 'a\nb', 2, eof: false),
      3: _page(3, 'c', 1, eof: true),
    });
    await tester.pumpWidget(_wrap(
      FileViewerPage(reader: reader, sessionId: 's', path: 'f.md'),
    ));
    await tester.pump();
    expect(find.text('a'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('file-load-more')));
    await tester.pump();
    expect(find.text('c'), findsOneWidget);
    expect(reader.calls, [1, 3]);
    expect(find.byKey(const ValueKey('file-eof')), findsOneWidget);
    expect(find.byKey(const ValueKey('file-load-more')), findsNothing);
  });

  testWidgets('加载更早:前插去重,不重复既有行', (tester) async {
    // 锚 20 → 首载 offset = 20-15 = 5(>1);页大小观测 = 2 → 前插步长 2。
    final reader = _FakeReader({
      5: _page(5, 'j\nk', 2, eof: true),
      3: _page(3, 'h\ni', 2, eof: false),
    });
    await tester.pumpWidget(_wrap(
      FileViewerPage(
        reader: reader,
        sessionId: 's',
        path: 'big.md',
        initialLine: 20,
      ),
    ));
    await tester.pump();
    expect(find.text('j'), findsOneWidget);
    expect(reader.calls, [5]);
    expect(find.byKey(const ValueKey('file-load-earlier')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('file-load-earlier')));
    await tester.pump();
    expect(reader.calls, [5, 3]);
    expect(reader.limits.last, 2); // limit = 旧头 - 新 offset。
    expect(find.text('h'), findsOneWidget);
    expect(find.text('i'), findsOneWidget);
    expect(find.text('j'), findsOneWidget); // 既有窗不动。
  });

  testWidgets('锚点回看窗:从 anchor-15 起装(钳 1)', (tester) async {
    final reader = _FakeReader({
      1: _page(1, 'head\nnext', 2, eof: false),
    });
    await tester.pumpWidget(_wrap(
      FileViewerPage(
        reader: reader,
        sessionId: 's',
        path: 'big.md',
        initialLine: 12,
      ),
    ));
    await tester.pump();
    expect(reader.calls, [1]);
    // 锚行 12 不在已装载窗口 → 无高亮,但页面正常渲染。
    expect(find.byKey(const ValueKey('file-anchor-line')), findsNothing);
    expect(find.text('head'), findsOneWidget);
  });

  testWidgets('首载失败 = 全屏错误态;重试成功后出内容', (tester) async {
    final reader = _FakeReader({
      1: _page(1, 'good', 1, eof: true),
    })..throwNext = Exception('boom');
    await tester.pumpWidget(_wrap(
      FileViewerPage(reader: reader, sessionId: 's', path: 'f.md'),
    ));
    await tester.pump();
    expect(find.byKey(const ValueKey('file-error')), findsOneWidget);
    expect(find.byKey(const ValueKey('file-retry')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('file-retry')));
    await tester.pump();
    expect(find.text('good'), findsOneWidget);
    expect(find.byKey(const ValueKey('file-error')), findsNothing);
  });

  testWidgets('复制全文:toast 反馈', (tester) async {
    final reader = _FakeReader({
      1: _page(1, 'x', 1, eof: true),
    });
    await tester.pumpWidget(_wrap(
      FileViewerPage(reader: reader, sessionId: 's', path: 'f.md'),
    ));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('file-copy')));
    await tester.pump();
    expect(find.byKey(const ValueKey('file-copied-toast')), findsOneWidget);
    expect(clipboard, ['x']); // 写入剪贴板 = 已加载全文(无行号)。
  });
}
