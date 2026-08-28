// 侧栏「远端会话内容搜索」widget 验收(web 侧栏 SearchResults 合并语义):
// - 输入 query → 本地标题匹配行在前 + 远端命中补充行在后,snippet 展示;
// - error 态:本地行仍在,状态行「内容搜索不可用」;
// - hasMore:状态行「仅显示前 N 条」。
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/session_store.dart';
import 'package:singleman/sessions/workspace_store.dart';
import 'package:singleman/ui/chat_screen.dart';
import 'package:singleman/ui/chat_view_model.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

class _FakeWorkspaceStore implements WorkspaceStoreView {
  final _ctrl = StreamController<List<WorkspaceView>>.broadcast();
  final _archivedCtrl = StreamController<List<String>>.broadcast();

  void emit(List<WorkspaceView> items) => _ctrl.add(items);

  @override
  Stream<List<WorkspaceView>> get workspaces => _ctrl.stream;
  @override
  List<WorkspaceView> get currentWorkspaces => const [];
  @override
  Stream<List<String>> get archivedSessionIds => _archivedCtrl.stream;
  @override
  List<String> get currentArchivedSessionIds => const [];
  @override
  bool isArchived(String sessionId) => false;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSessionView implements SessionStoreView {
  final _ctrl = StreamController<List<SessionSummary>>.broadcast();
  final logs = <String, SessionLog>{};
  List<SessionSummary> _current = const [];

  void emit(List<SessionSummary> list) {
    _current = list;
    _ctrl.add(list);
  }

  @override
  Stream<List<SessionSummary>> get summaries => _ctrl.stream;
  @override
  List<SessionSummary> get currentSummaries => _current;
  @override
  SessionLog logFor(String sessionId) =>
      logs.putIfAbsent(sessionId, () => SessionLog(sessionId));
  @override
  Future<void> loadHistory(String sessionId) async {}
  @override
  Future<void> loadOlder(String sessionId) async {}
  @override
  Future<String> fork(String sessionId, {int? atSeq}) async => 'forked';
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

WorkspaceView _ws(String id, List<String> sessionIds) => WorkspaceView(
      workspaceId: id,
      path: '/tmp/$id',
      title: 'ws-$id',
      sessionIds: sessionIds,
      createdAt: '2026-08-15T00:00:00Z',
      updatedAt: '2026-08-15T00:00:00Z',
    );

/// title 投影命中 'flutter' 的本地行 / 内容命中但标题不命的远端行。
SessionSummary _s(String id, {String? title}) => SessionSummary(
      sessionId: id,
      updatedAt: 1786760000000,
      running: false,
      blank: false,
      cwd: '/tmp/$id',
      projections: title == null
          ? null
          : SessionProjectionsBlock(asOfSeq: 1, values: {'title': title}),
    );

Future<ChatViewModel> _pumpWide(
  WidgetTester tester, {
  required _FakeSessionView sessions,
  required _FakeWorkspaceStore ws,
  required Future<SessionSearchValue> Function(String q) search,
}) async {
  await tester.binding.setSurfaceSize(const Size(1200, 800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final vm = ChatViewModel(store: sessions, connection: null);
  await tester.pumpWidget(
    MaterialApp(
      home: ChatScreen(
        vm: vm,
        workspaces: ws,
        onSessionSearch: search,
      ),
    ),
  );
  await tester.pump();
  return vm;
}

Future<void> _typeQuery(WidgetTester tester, String q) async {
  await tester.tap(find.byTooltip('搜索会话或工作区'));
  await tester.pump();
  final field = find.descendant(
    of: find.byKey(const ValueKey('wide-sidebar-pane')),
    matching: find.byType(TextField),
  );
  await tester.enterText(field, q);
  await tester.pump(); // onChanged → loading 态。
}

void main() {
  testWidgets('输入 query:本地匹配行 + 远端补充行 + snippet', (tester) async {
    final sessions = _FakeSessionView()
      ..emit([
        _s('local1', title: 'flutter 实战'),
        _s('remote1', title: '无关标题'),
      ]);
    final ws = _FakeWorkspaceStore()..emit([_ws('w1', ['local1', 'remote1'])]);
    await _pumpWide(
      tester,
      sessions: sessions,
      ws: ws,
      search: (q) async => SessionSearchValue(
        items: const [SessionSearchItem(sessionId: 'remote1', snippet: '…讨论 flutter 渲染…')],
        hasMore: false,
      ),
    );

    await _typeQuery(tester, 'flutter');
    // loading 态:状态行「搜索中…」。
    expect(find.byKey(const ValueKey('search-status')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 400)); // 防抖 250ms。
    await tester.pump();

    // 本地匹配行 + 远端补充行都在(远端行本地标题不命,靠内容命中补入)。
    expect(find.widgetWithText(ListTile, 'flutter 实战'), findsOneWidget);
    expect(find.widgetWithText(ListTile, '无关标题'), findsOneWidget);
    // snippet 命中片段展示(maxLines 2 小字)。
    expect(
      find.byKey(const ValueKey('search-snippet-remote1')),
      findsOneWidget,
    );
    // 无 hasMore → 无提示行。
    expect(find.byKey(const ValueKey('search-more')), findsNothing);
  });

  testWidgets('error 态:本地行仍在,状态行提示内容搜索不可用', (tester) async {
    final sessions = _FakeSessionView()
      ..emit([_s('local1', title: 'flutter 实战')]);
    final ws = _FakeWorkspaceStore()..emit([_ws('w1', ['local1'])]);
    await _pumpWide(
      tester,
      sessions: sessions,
      ws: ws,
      search: (q) async => throw Exception('network down'),
    );

    await _typeQuery(tester, 'flutter');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(find.byKey(const ValueKey('search-error')), findsOneWidget);
    expect(find.text('内容搜索不可用,仅显示标题匹配'), findsOneWidget);
    // 本地标题匹配行不受影响。
    expect(find.widgetWithText(ListTile, 'flutter 实战'), findsOneWidget);
  });

  testWidgets('hasMore:显示「仅显示前 N 条」', (tester) async {
    final sessions = _FakeSessionView()
      ..emit([_s('local1', title: 'flutter 实战')]);
    final ws = _FakeWorkspaceStore()..emit([_ws('w1', ['local1'])]);
    await _pumpWide(
      tester,
      sessions: sessions,
      ws: ws,
      search: (q) async => SessionSearchValue(
        items: const [SessionSearchItem(sessionId: 'local1', snippet: '命中')],
        hasMore: true,
      ),
    );

    await _typeQuery(tester, 'flutter');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(find.byKey(const ValueKey('search-more')), findsOneWidget);
    expect(find.text('仅显示前 1 条'), findsOneWidget);
  });
}
