// 侧栏滚动位置记忆(2026-08-28):抽屉关闭即卸载 WorkspaceBrowser,
// 重开时恢复上次滚动位置;记忆按 store 实例(代)隔离 —— 切主机
// 整代重装后归零,不串台。
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/workspace_store.dart';
import 'package:singleman/ui/workspace_browser.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

class _FakeWsStore implements WorkspaceStoreView {
  final wsCtrl = StreamController<List<WorkspaceView>>.broadcast();
  final archivedCtrl = StreamController<List<String>>.broadcast();
  List<WorkspaceView> items = const [];
  List<String> archived = const [];

  void emitWorkspaces(List<WorkspaceView> list) {
    items = list;
    wsCtrl.add(list);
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

SessionSummary _s(String id) => SessionSummary(
      sessionId: id,
      updatedAt: 1786760000000,
      running: false,
      blank: false,
      origin: 'main',
    );

Widget _host(WorkspaceBrowser browser) => MaterialApp(
      home: Scaffold(body: browser),
    );

void main() {
  testWidgets('卸载重挂后恢复上次滚动位置;新代 store 归零', (tester) async {
    tester.view.physicalSize = const Size(800, 480);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final sessions = [for (var i = 0; i < 40; i++) _s('s${i.toString().padLeft(2, '0')}')];
    final ctrl = StreamController<List<SessionSummary>>.broadcast();
    final ws = _FakeWsStore();
    final cbs = WorkspaceBrowserCallbacks(
      onSelectSession: (_) {},
      onNewSession: (_) {},
    );

    Future<double> mount() async {
      await tester.pumpWidget(_host(WorkspaceBrowser(
        store: ws,
        sessionStream: ctrl.stream,
        initialSessions: sessions,
        groupMode: WorkspaceGroupMode.flat,
        callbacks: cbs,
      )));
      await tester.pumpAndSettle();
      final scroll = find
          .descendant(
            of: find.byType(WorkspaceBrowser),
            matching: find.byType(Scrollable),
          )
          .evaluate()
          .first
          .widget as Scrollable;
      return (scroll.controller!).offset;
    }

    // 第一挂载:滚到中段。
    await mount();
    final scrollable = find
        .descendant(
          of: find.byType(WorkspaceBrowser),
          matching: find.byType(Scrollable),
        )
        .evaluate()
        .first
        .widget as Scrollable;
    scrollable.controller!.jumpTo(300);
    await tester.pumpAndSettle();

    // 卸载(抽屉关闭)+ 重挂:位置恢复。
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: SizedBox())));
    await tester.pump();
    final restored = await mount();
    expect(restored, 300);

    // 新代 store(切主机整代重装):记忆归零。
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: SizedBox())));
    await tester.pump();
    final ws2 = _FakeWsStore();
    await tester.pumpWidget(_host(WorkspaceBrowser(
      store: ws2,
      sessionStream: ctrl.stream,
      initialSessions: sessions,
      groupMode: WorkspaceGroupMode.flat,
      callbacks: cbs,
    )));
    await tester.pumpAndSettle();
    final fresh = find
        .descendant(
          of: find.byType(WorkspaceBrowser),
          matching: find.byType(Scrollable),
        )
        .evaluate()
        .first
        .widget as Scrollable;
    expect(fresh.controller!.offset, 0);
  });


  testWidgets('分组收起与「展开其余」状态跨卸载恢复', (tester) async {
    // 视口要够高:全展开(甲组 8 行 + 展开钮 + 三组头 + 未分组行)须
    // 同时在视口内,ListView.builder 不构建屏幕外的条目。
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    // 两组各 8 条,超过默认折叠线 5 条 → 展开后有「展开其余」钮可点;
    // 另有一条未分组会话(未分组桶不是目录,默认展开)。
    final sessions = [
      for (var i = 0; i < 8; i++) _s('a$i'),
      for (var i = 0; i < 8; i++) _s('b$i'),
      _s('u0'),
    ];
    final ctrl = StreamController<List<SessionSummary>>.broadcast();
    final ws = _FakeWsStore();
    final cbs = WorkspaceBrowserCallbacks(
      onSelectSession: (_) {},
      onNewSession: (_) {},
    );

    Widget browser() => _host(WorkspaceBrowser(
          store: ws,
          sessionStream: ctrl.stream,
          initialSessions: sessions,
          callbacks: cbs,
        ));

    await tester.pumpWidget(browser());
    await tester.pumpAndSettle();
    ws.emitWorkspaces([
      _ws('wa', '甲组', [for (var i = 0; i < 8; i++) 'a$i']),
      _ws('wb', '乙组', [for (var i = 0; i < 8; i++) 'b$i']),
    ]);
    await tester.pumpAndSettle();
    // 目录初始收起;未分组桶默认展开。
    expect(find.text('a0'), findsNothing);
    expect(find.text('b0'), findsNothing);
    expect(find.text('u0'), findsOneWidget);

    // 点开甲组 → 组内前 5 条可见;「展开其余」补全 a5。
    await tester.tap(find.text('甲组'));
    await tester.pumpAndSettle();
    expect(find.text('a0'), findsOneWidget);
    expect(find.text('a5'), findsNothing);
    await tester.tap(find.textContaining('展开其余').first);
    await tester.pumpAndSettle();
    expect(find.text('a5'), findsOneWidget);

    // 收起未分组桶 → u0 不可见。
    await tester.tap(find.text('未分组'));
    await tester.pumpAndSettle();
    expect(find.text('u0'), findsNothing);

    // 卸载(抽屉关闭)+ 重挂:三种状态都恢复。
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: SizedBox())));
    await tester.pump();
    await tester.pumpWidget(browser());
    await tester.pumpAndSettle();
    expect(find.text('a5'), findsOneWidget, reason: '「展开其余」须跨卸载保留');
    expect(find.text('b0'), findsNothing, reason: '目录默认收起须跨卸载保留');
    expect(find.text('u0'), findsNothing, reason: '未分组收起须跨卸载保留');

    // 再点组头 → 重新展开(记忆同步写回,非单向)。
    await tester.tap(find.text('乙组'));
    await tester.pumpAndSettle();
    expect(find.text('b0'), findsOneWidget);
    await tester.tap(find.text('未分组'));
    await tester.pumpAndSettle();
    expect(find.text('u0'), findsOneWidget);
  });
}
