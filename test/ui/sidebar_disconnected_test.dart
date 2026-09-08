// 侧栏断线错误态验收(网络异常可用性批):
// - down(断网退避重连中)且无任何数据 → 错误态 + 「立即重连」按钮
//   (手动重试入口),不再伪装成无限装载转圈;
// - connecting 且无数据 → 仍是装载转圈;
// - 已有数据时 down 照常显示旧列表(不闪空)。
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/workspace_store.dart';
import 'package:singleman/ui/workspace_browser.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

class _EmptyWorkspaceStore implements WorkspaceStoreView {
  final _ctrl = StreamController<List<WorkspaceView>>.broadcast();

  @override
  Stream<List<WorkspaceView>> get workspaces => _ctrl.stream;

  @override
  List<WorkspaceView> get currentWorkspaces => const [];

  @override
  Stream<List<String>> get archivedSessionIds => const Stream.empty();

  @override
  List<String> get currentArchivedSessionIds => const [];

  @override
  bool isArchived(String sessionId) => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

WorkspaceBrowser _browser({
  bool disconnected = false,
  bool loading = false,
  List<SessionSummary> sessions = const [],
  VoidCallback? onReconnect,
}) {
  return WorkspaceBrowser(
    store: _EmptyWorkspaceStore(),
    sessionStream: const Stream<List<SessionSummary>>.empty(),
    initialSessions: sessions,
    callbacks: WorkspaceBrowserCallbacks(
      onSelectSession: (_) {},
      onNewSession: (_) {},
    ),
    loading: loading,
    disconnected: disconnected,
    onReconnect: onReconnect,
  );
}

SessionSummary _s(String id) => SessionSummary(
      sessionId: id,
      updatedAt: 1786723600000,
      running: false,
      blank: false,
      projections: SessionProjectionsBlock(asOfSeq: 1, values: {'title': '会话 $id'}),
    );

void main() {
  testWidgets('断线且无数据:错误态 + 立即重连按钮(手动重试入口)', (tester) async {
    var reconnected = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: _browser(disconnected: true, onReconnect: () => reconnected++)),
    ));
    await tester.pump();
    expect(find.byKey(const ValueKey('session-list-error')), findsOneWidget);
    expect(find.byType(SessionListLoading), findsNothing);
    await tester.tap(find.byKey(const ValueKey('session-list-retry')));
    expect(reconnected, 1);
  });

  testWidgets('连接建立中且无数据:装载转圈(不是错误态)', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: _browser(loading: true)),
    ));
    await tester.pump();
    expect(find.byType(SessionListLoading), findsOneWidget);
    expect(find.byKey(const ValueKey('session-list-error')), findsNothing);
  });

  testWidgets('断线但已有数据:照常显示旧列表,不闪空不报错', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: _browser(disconnected: true, sessions: [_s('session-s1')]),
      ),
    ));
    await tester.pump();
    expect(find.byKey(const ValueKey('session-list-error')), findsNothing);
    expect(find.byType(SessionListLoading), findsNothing);
    expect(find.text('会话 session-s1'), findsOneWidget);
  });
}
