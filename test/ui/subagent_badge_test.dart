// 会话行「运行中子代理」徽标验收(对齐 web rows/Rows.tsx sessionStatuses 的
// 「N 个子代理运行中」状态 chip):
// - 计数 >0 才渲染;流缺席(未注入)恒不渲染;
// - 流推送新计数实时更新,归零后徽标消失。
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/workspace_store.dart';
import 'package:singleman/ui/workspace_browser.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

class _FakeWsStore implements WorkspaceStoreView {
  final _ctrl = StreamController<List<WorkspaceView>>.broadcast();
  final _archivedCtrl = StreamController<List<String>>.broadcast();
  List<WorkspaceView> _items = const [];

  void emit(List<WorkspaceView> items) {
    _items = items;
    _ctrl.add(items);
  }

  @override
  Stream<List<WorkspaceView>> get workspaces => _ctrl.stream;
  @override
  List<WorkspaceView> get currentWorkspaces => _items;
  @override
  Stream<List<String>> get archivedSessionIds => _archivedCtrl.stream;
  @override
  List<String> get currentArchivedSessionIds => const [];
  @override
  bool isArchived(String sessionId) => false;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

WorkspaceView _ws(String id, List<String> sessionIds) => WorkspaceView(
      workspaceId: id,
      path: '/tmp/' + id,
      title: 'ws-$id',
      sessionIds: sessionIds,
      createdAt: '2026-08-15T00:00:00Z',
      updatedAt: '2026-08-15T00:00:00Z',
    );

SessionSummary _s(String id) => SessionSummary(
      sessionId: id,
      updatedAt: 1786760000000,
      running: false,
      blank: false,
    );

Future<void> _pump(
  WidgetTester tester, {
  required _FakeWsStore store,
  required List<SessionSummary> sessions,
  Stream<Map<String, int>>? counts,
  Map<String, int> initialCounts = const {},
}) async {
  // 本文件验收行内徽标:预设分组展开(目录默认收起,不展开则无行可渲染)。
  sidebarViewMemoryOf(store).open.add('w1');
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: WorkspaceBrowser(
        store: store,
        sessionStream: const Stream.empty(),
        initialSessions: sessions,
        callbacks: WorkspaceBrowserCallbacks(
          onSelectSession: (_) {},
          onNewSession: (_) {},
        ),
        subagentRunningCounts: counts,
        initialSubagentRunningCounts: initialCounts,
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('计数 >0 渲染徽标,0/缺席不渲染', (tester) async {
    final store = _FakeWsStore()..emit([_ws('w1', ['a', 'b'])]);
    final ctrl = StreamController<Map<String, int>>.broadcast();
    await _pump(
      tester,
      store: store,
      sessions: [_s('a'), _s('b')],
      counts: ctrl.stream,
      initialCounts: {'a': 3},
    );
    expect(find.byKey(const ValueKey('subagent-badge-a')), findsOneWidget);
    expect(find.byKey(const ValueKey('subagent-badge-b')), findsNothing);
    expect(find.text('3'), findsOneWidget);
    await ctrl.close();
  });

  testWidgets('流未注入时恒不渲染', (tester) async {
    final store = _FakeWsStore()..emit([_ws('w1', ['a'])]);
    await _pump(
      tester,
      store: store,
      sessions: [_s('a')],
      counts: null,
    );
    expect(find.byKey(const ValueKey('subagent-badge-a')), findsNothing);
  });

  testWidgets('流推送更新计数,归零消失', (tester) async {
    final store = _FakeWsStore()..emit([_ws('w1', ['a'])]);
    final ctrl = StreamController<Map<String, int>>.broadcast();
    await _pump(
      tester,
      store: store,
      sessions: [_s('a')],
      counts: ctrl.stream,
      initialCounts: const {},
    );
    expect(find.byKey(const ValueKey('subagent-badge-a')), findsNothing);
    ctrl.add({'a': 2});
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('subagent-badge-a')), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    ctrl.add({'a': 0});
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('subagent-badge-a')), findsNothing);
    await ctrl.close();
  });
}
