// 会话归档补全验收(2026-08-19):
// 1. 侧栏行菜单「归档」→ WorkspaceStore.archiveSession 真正落 RPC
//    (此前 chat_screen 里 onArchive 是 no-op 空实现,菜单项形同虚设);
// 2. 归档清扫(web workspaces service project() 单规则对齐):选中会话
//    进入归档集 → 选择清空;有其他可见会话则补选,一条不剩则清成空态;
// 3. 自动选择跳过归档/subagent 会话(web sessionVisible 同规);
// 4. 工作区组头长按拖拽重排(web commitWorkspaceDrag 对应物)→
//    workspace.insertBefore(wsId, beforeWorkspaceId?)。
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/session_store.dart';
import 'package:singleman/sessions/workspace_store.dart';
import 'package:singleman/ui/chat_screen.dart';
import 'package:singleman/ui/chat_view_model.dart';
import 'package:singleman/ui/workspace_browser.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

class _FakeSessionView implements SessionStoreView {
  final summariesController = StreamController<List<SessionSummary>>.broadcast();
  final logs = <String, SessionLog>{};
  List<SessionSummary> current = <SessionSummary>[];

  void emit() {
    summariesController.add(current);
  }

  @override
  Stream<List<SessionSummary>> get summaries => summariesController.stream;
  @override
  List<SessionSummary> get currentSummaries => current;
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

class _FakeWsStore implements WorkspaceStoreView {
  final wsCtrl = StreamController<List<WorkspaceView>>.broadcast();
  final archivedCtrl = StreamController<List<String>>.broadcast();
  List<WorkspaceView> items = const [];
  List<String> archived = const [];
  final archiveCalls = <String>[];
  final insertBeforeCalls = <(String, String?)>[];

  void emitWorkspaces(List<WorkspaceView> list) {
    items = list;
    wsCtrl.add(list);
  }

  void emitArchived(List<String> ids) {
    archived = ids;
    archivedCtrl.add(ids);
  }

  @override
  Stream<List<WorkspaceView>> get workspaces => wsCtrl.stream;
  @override
  List<WorkspaceView> get currentWorkspaces => items;
  @override
  Stream<List<String>> get archivedSessionIds => archivedCtrl.stream;
  @override
  List<String> get currentArchivedSessionIds => archived;
  @override
  bool isArchived(String sessionId) => archived.contains(sessionId);
  @override
  Future<WorkspaceArchiveSessionValue> archiveSession(String sessionId) async {
    archiveCalls.add(sessionId);
    return WorkspaceArchiveSessionValue(archivedSessionIds: [...archived, sessionId]);
  }
  @override
  Future<WorkspaceInsertBeforeValue> insertBefore(String workspaceId,
      {String? beforeWorkspaceId}) async {
    insertBeforeCalls.add((workspaceId, beforeWorkspaceId));
    return WorkspaceInsertBeforeValue(
        workspaceIds: [for (final w in items) w.workspaceId]);
  }
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

WorkspaceView _ws(String id, String title, List<String> sessionIds) =>
    WorkspaceView(
      workspaceId: id,
      path: '/tmp/' + id,
      title: title,
      sessionIds: sessionIds,
      createdAt: '2026-08-15T00:00:00Z',
      updatedAt: '2026-08-15T00:00:00Z',
    );

SessionSummary _s(String id,
        {double updatedAt = 1786760000000, String origin = 'main'}) =>
    SessionSummary(
      sessionId: id,
      updatedAt: updatedAt,
      running: false,
      blank: false,
      origin: origin,
    );

void main() {
  group('归档清扫(ChatViewModel + workspaces 注入)', () {
    test('选中会话被归档 → 选择切到下一条可见会话', () async {
      final sessions = _FakeSessionView();
      sessions.current = [_s('s1'), _s('s2')];
      final ws = _FakeWsStore();
      final vm = ChatViewModel(
        store: sessions,
        connection: null,
        workspaces: ws,
      );
      sessions.emit();
      await Future<void>.delayed(Duration.zero);
      expect(vm.selectedId, 's1'); // 自动选首条

      ws.emitArchived(['s1']); // 归档回带/changed 帧
      await Future<void>.delayed(Duration.zero);
      expect(vm.selectedId, 's2', reason: '归档会话不能继续留在背后打开');
      vm.dispose();
    });

    test('全部可见会话归档 → 清成空态(不残留隐藏选中)', () async {
      final sessions = _FakeSessionView();
      sessions.current = [_s('s1')];
      final ws = _FakeWsStore();
      final vm = ChatViewModel(
        store: sessions,
        connection: null,
        workspaces: ws,
      );
      sessions.emit();
      await Future<void>.delayed(Duration.zero);
      expect(vm.selectedId, 's1');

      ws.emitArchived(['s1']);
      await Future<void>.delayed(Duration.zero);
      expect(vm.selectedId, isNull, reason: '一条可见会话都不剩 → 空态');
      expect(vm.historyLoading, isFalse);
      vm.dispose();
    });

    test('构造种子:选中快照早于订阅 → 构造即清扫(web 重连基线场景)', () async {
      final sessions = _FakeSessionView();
      sessions.current = [_s('s1'), _s('s2')];
      final ws = _FakeWsStore();
      // 先有归档集,再构造 VM(离线期间被归档的持久化选择)。
      ws.archived = ['s1'];
      final vm = ChatViewModel(
        store: sessions,
        connection: null,
        workspaces: ws,
      );
      sessions.emit();
      await Future<void>.delayed(Duration.zero);
      expect(vm.selectedId, 's2', reason: '自动选择跳过已归档的首条');
      vm.dispose();
    });

    test('自动选择跳过 subagent 会话', () async {
      final sessions = _FakeSessionView();
      sessions.current = [_s('child', origin: 'subagent'), _s('main')];
      final ws = _FakeWsStore();
      final vm = ChatViewModel(
        store: sessions,
        connection: null,
        workspaces: ws,
      );
      sessions.emit();
      await Future<void>.delayed(Duration.zero);
      expect(vm.selectedId, 'main');
      vm.dispose();
    });
  });

  group('侧栏归档接线(ChatScreen 行菜单)', () {
    Future<ChatViewModel> pumpWide(
      WidgetTester tester, {
      required _FakeSessionView sessions,
      required _FakeWsStore ws,
    }) async {
      await tester.binding.setSurfaceSize(const Size(1200, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final vm = ChatViewModel(
        store: sessions,
        connection: null,
        workspaces: ws,
      );
      await tester.pumpWidget(
        MaterialApp(home: ChatScreen(vm: vm, workspaces: ws)),
      );
      await tester.pump();
      return vm;
    }

    testWidgets('行菜单「归档」→ archiveSession 落 RPC,行随归档集消失',
        (tester) async {
      final sessions = _FakeSessionView();
      sessions.current = [_s('s1'), _s('s2')];
      final ws = _FakeWsStore();
      ws.emitWorkspaces([_ws('w1', '归档工作区', ['s1', 's2'])]);
      // 行菜单验收需要行可见:预设分组展开(目录默认收起)。
      sidebarViewMemoryOf(ws).open.add('w1');

      final vm = await pumpWide(tester, sessions: sessions, ws: ws);
      sessions.emit();
      await tester.pump();
      expect(vm.selectedId, 's1');

      // 打开会话行菜单(组头也有「更多操作」,必须从会话行 ListTile 内定位),点「归档」。
      final s1Row = find.ancestor(
        of: find.text('s1'),
        matching: find.byType(ListTile),
      ).first;
      await tester.tap(
        find.descendant(of: s1Row, matching: find.byTooltip('更多操作')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('归档'));
      await tester.pumpAndSettle();

      expect(ws.archiveCalls, ['s1'], reason: '此前是 no-op,现在必须真调');
      // 归档集落地 → 行消失 + 选择清扫。
      ws.emitArchived(['s1']);
      await tester.pump();
      expect(vm.selectedId, 's2');
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('wide-sidebar-pane')),
          matching: find.text('归档工作区'),
        ),
        findsOneWidget,
      );
    });
  });

  group('工作区组头拖拽重排(WorkspaceBrowser)', () {
    Future<void> pumpBrowser(
      WidgetTester tester, {
      required _FakeWsStore ws,
      required List<SessionSummary> sessions,
    }) async {
      final sessionCtrl = StreamController<List<SessionSummary>>.broadcast();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WorkspaceBrowser(
              store: ws,
              sessionStream: sessionCtrl.stream,
              initialSessions: sessions,
              // 注意:工作区分组顺序不受 orderBy 影响(web 同款),
              // updated 默认模式下组头同样可拖。
              orderMode: WorkspaceOrderMode.updated,
              callbacks: WorkspaceBrowserCallbacks(
                onSelectSession: (_) {},
                onNewSession: (_) {},
                onReorderWorkspace: (wsId, before) =>
                    ws.insertBefore(wsId, beforeWorkspaceId: before),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    Finder _headerOf(String text) => find.ancestor(
          of: find.text(text),
          matching: find.byType(ListTile),
        ).first;

    testWidgets('组头长按拖拽 → insertBefore(wsId, anchor)', (tester) async {
      final ws = _FakeWsStore();
      await pumpBrowser(
        tester,
        ws: ws,
        sessions: [_s('a1'), _s('b1'), _s('c1')],
      );
      ws.emitWorkspaces([
        _ws('wa', '甲组', ['a1']),
        _ws('wb', '乙组', ['b1']),
        _ws('wc', '丙组', ['c1']),
      ]);
      // 侧栏流事件落地需要 pumpAndSettle(既有 session_reorder_test 同款;
      // 单次 pump 会漏掉 setState 调度的帧)。
      await tester.pumpAndSettle();

      // 把「丙组」拖到「甲组」上半侧 → insertBefore('wc', 'wa')。
      final start = tester.getCenter(_headerOf('丙组'));
      final g = await tester.startGesture(start);
      await tester.pump(const Duration(milliseconds: 420));
      await g.moveBy(const Offset(0, 6));
      await tester.pump();
      final target = tester.getTopLeft(_headerOf('甲组')) +
          Offset(60, tester.getRect(_headerOf('甲组')).height * .25);
      final steps = 6;
      for (var i = 1; i <= steps; i++) {
        await g.moveTo(Offset.lerp(start + const Offset(0, 6), target, i / steps)!);
        await tester.pump();
      }
      await g.up();
      await tester.pumpAndSettle();

      expect(ws.insertBeforeCalls, [('wc', 'wa')]);
    });

    testWidgets('未注入回调时组头不可拖(零渲染不变式)', (tester) async {
      final ws = _FakeWsStore();
      final sessionCtrl = StreamController<List<SessionSummary>>.broadcast();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WorkspaceBrowser(
              store: ws,
              sessionStream: sessionCtrl.stream,
              initialSessions: [_s('a1')],
              callbacks: WorkspaceBrowserCallbacks(
                onSelectSession: (_) {},
                onNewSession: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      ws.emitWorkspaces([_ws('wa', '甲组', ['a1'])]);
      await tester.pump();
      expect(find.byKey(const ValueKey('ws-header-reorder-wa')), findsNothing);
    });
  });
}
