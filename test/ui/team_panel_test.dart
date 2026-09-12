// Agent Teams 面板 widget 测试:入口证据驱动可见性/徽标、弹层成员区
// (Lead 徽标/状态 chip)、任务卡动作分发(claim/complete/reopen/edit/
// reassign/delete)、新建表单校验、冲突回执不炸。
// 纯 widget 层:fake TeamStoreView(手推快照),零网络。
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/team_store.dart';
import 'package:singleman/ui/team_panel.dart';

class _FakeTeamStore implements TeamStoreView {
  _FakeTeamStore([TeamSnapshot? seed]) : _snapshot = seed ?? const TeamSnapshot();

  final StreamController<TeamSnapshot> _snapshots =
      StreamController<TeamSnapshot>.broadcast();
  TeamSnapshot _snapshot;
  String? focusedWith;
  final List<String> refreshed = <String>[];
  final List<({String taskId, int revision, String action, String? owner})>
      taskActions = <({String taskId, int revision, String action, String? owner})>[];
  final List<Map<String, dynamic>> created = <Map<String, dynamic>>[];

  /// 下一次任务动作/创建的回执(缺省成功)。
  TeamActionResult nextResult = const TeamActionResult(ok: true);

  void emit(TeamSnapshot snap) {
    _snapshot = snap;
    _snapshots.add(snap);
  }

  @override
  TeamSnapshot get snapshot => _snapshot;

  @override
  Stream<TeamSnapshot> get snapshots => _snapshots.stream;

  @override
  String? rootOf(String? sessionId) => sessionId;

  @override
  void setFocus(String? sessionId) => focusedWith = sessionId;

  @override
  Future<void> refresh() async {
    refreshed.add('view');
  }

  @override
  Future<TeamActionResult> createTask({
    required String subject,
    String description = '',
    List<String> blockedBy = const <String>[],
    List<String> writeScopes = const <String>[],
  }) async {
    created.add({
      'subject': subject,
      'description': description,
      'blockedBy': blockedBy,
      'writeScopes': writeScopes,
    });
    return nextResult;
  }

  @override
  Future<TeamActionResult> updateTask(
    String taskId, {
    required int expectedRevision,
    required String action,
    String? subject,
    String? description,
    List<String>? blockedBy,
    List<String>? writeScopes,
    String? owner,
  }) async {
    taskActions.add((
      taskId: taskId,
      revision: expectedRevision,
      action: action,
      owner: owner,
    ));
    return nextResult;
  }

  @override
  void dispose() {}
}

const _lead = TeamMember(
  id: 'root-a',
  name: 'lead',
  role: 'lead',
  status: 'idle',
  model: 'fake-model',
);
const _coder = TeamMember(
  id: 'child-1',
  name: 'coder',
  role: 'teammate',
  status: 'running',
  description: 'writes code',
);
const _tester = TeamMember(
  id: 'child-2',
  name: 'tester',
  role: 'teammate',
  status: 'failed',
);

TeamSnapshot _readySnapshot({
  List<TeamMember> members = const [_lead, _coder, _tester],
  List<TeamTask> tasks = const [],
}) =>
    TeamSnapshot(
      phase: TeamLoadPhase.ready,
      members: members,
      tasks: tasks,
      rootSessionId: 'root-a',
    );

Future<void> _pumpEntry(WidgetTester tester, _FakeTeamStore store) async {
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: TeamEntryButton(store: store, sessionId: 'root-a'),
    ),
  ));
  await tester.pump();
}

Future<void> _openPanel(WidgetTester tester, _FakeTeamStore store) async {
  await _pumpEntry(tester, store);
  await tester.tap(find.byKey(const ValueKey('team-entry')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('missing 相位:入口零渲染(宿主未装 profile)', (tester) async {
    final store = _FakeTeamStore(const TeamSnapshot(
      phase: TeamLoadPhase.missing,
      rootSessionId: 'root-a',
    ));
    await _pumpEntry(tester, store);
    expect(find.byKey(const ValueKey('team-entry')), findsNothing);
  });

  testWidgets('ready 相位:入口渲染 + 运行数徽标 + setFocus 已绑定', (tester) async {
    final store = _FakeTeamStore(_readySnapshot());
    await _pumpEntry(tester, store);
    expect(find.byKey(const ValueKey('team-entry')), findsOneWidget);
    expect(find.text('1'), findsOneWidget); // running 徽标 = coder
    expect(store.focusedWith, 'root-a');
  });

  testWidgets('弹层:成员区渲染(Lead 徽标/状态 chip/模型行)+ 任务板空态',
      (tester) async {
    final store = _FakeTeamStore(_readySnapshot());
    await _openPanel(tester, store);
    expect(find.text('成员'), findsOneWidget);
    expect(find.text('lead'), findsOneWidget);
    expect(find.text('主控'), findsOneWidget);
    expect(find.text('coder'), findsOneWidget);
    expect(find.text('运行中'), findsOneWidget);
    expect(find.text('失败'), findsOneWidget);
    expect(find.text('模型 fake-model'), findsOneWidget);
    expect(find.text('任务板'), findsOneWidget);
    expect(find.text('还没有共享任务'), findsOneWidget);
  });

  testWidgets('任务卡:状态 chip/负责人/阻塞行 + 主动作分发(complete 带 revision)',
      (tester) async {
    final store = _FakeTeamStore(_readySnapshot(tasks: [
      const TeamTask(
        id: 'task-3',
        revision: 5,
        subject: '实现导出',
        description: '导出 CSV',
        status: 'in_progress',
        blockedBy: ['task-1', 'task-2'],
        writeScopes: [],
        ownerName: 'coder',
      ),
    ]));
    await _openPanel(tester, store);
    expect(find.text('实现导出'), findsOneWidget);
    expect(find.text('进行中'), findsOneWidget);
    expect(find.text('负责人 coder'), findsOneWidget);
    expect(find.text('被 2 个任务阻塞'), findsOneWidget);
    await tester.ensureVisible(
        find.byKey(const ValueKey('team-task-task-3-complete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('team-task-task-3-complete')));
    await tester.pump();
    expect(store.taskActions.single.taskId, 'task-3');
    expect(store.taskActions.single.revision, 5);
    expect(store.taskActions.single.action, 'complete');
  });

  testWidgets('pending 未就绪任务:无领取按钮,依赖提示可见', (tester) async {
    final store = _FakeTeamStore(_readySnapshot(tasks: [
      const TeamTask(
        id: 'task-9',
        revision: 1,
        subject: '被挡住的任务',
        status: 'pending',
        ready: false,
      ),
    ]));
    await _openPanel(tester, store);
    expect(find.text('依赖未满足'), findsOneWidget);
    expect(find.byKey(const ValueKey('team-task-task-9-claim')), findsNothing);
  });

  testWidgets('ready 的 pending 任务:领取按钮分发 claim', (tester) async {
    final store = _FakeTeamStore(_readySnapshot(tasks: [
      const TeamTask(
          id: 'task-4', revision: 2, subject: '待领取', description: '', status: 'pending'),
    ]));
    await _openPanel(tester, store);
    final claim = find.byKey(const ValueKey('team-task-task-4-claim'));
    await tester.ensureVisible(claim);
    await tester.pumpAndSettle();
    await tester.tap(claim);
    await tester.pump();
    expect(store.taskActions.single.action, 'claim');
    expect(store.taskActions.single.revision, 2);
  });

  testWidgets('新建表单:空标题拦截;填标题后创建分发', (tester) async {
    final store = _FakeTeamStore(_readySnapshot());
    await _openPanel(tester, store);
    await tester.tap(find.byKey(const ValueKey('team-new-task')));
    await tester.pump();
    // 空标题:拦截且不分发。
    final submit = find.byKey(const ValueKey('team-create-submit'));
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pump();
    expect(store.created, isEmpty);
    final subjectField = find.byKey(const ValueKey('team-create-subject'));
    await tester.enterText(subjectField, '新任务甲');
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pump();
    expect(store.created.single['subject'], '新任务甲');
  });

  testWidgets('冲突回执:toast 提示且不炸', (tester) async {
    final store = _FakeTeamStore(_readySnapshot(tasks: [
      const TeamTask(
          id: 'task-5', revision: 3, subject: '会被抢的任务', status: 'in_progress'),
    ]));
    store.nextResult = const TeamActionResult(
      ok: false,
      conflict: true,
      message: '任务已被他人更新,已重新加载',
    );
    await _openPanel(tester, store);
    final complete = find.byKey(const ValueKey('team-task-task-5-complete'));
    await tester.ensureVisible(complete);
    await tester.pumpAndSettle();
    await tester.tap(complete);
    await tester.pump();
    expect(store.taskActions.single.action, 'complete');
    expect(find.text('任务已被他人更新,已重新加载'), findsOneWidget);
  });

  testWidgets('completed 任务:重开主动作 + 溢出菜单含删除/改派/编辑', (tester) async {
    final store = _FakeTeamStore(_readySnapshot(tasks: [
      const TeamTask(
          id: 'task-6', revision: 4, subject: '已完成任务', description: '', status: 'completed'),
    ]));
    await _openPanel(tester, store);
    expect(find.byKey(const ValueKey('team-task-task-6-reopen')), findsOneWidget);
    final menu = find.byKey(const ValueKey('team-task-menu-task-6'));
    await tester.ensureVisible(menu);
    await tester.pumpAndSettle();
    await tester.tap(menu);
    await tester.pumpAndSettle();
    expect(find.text('编辑'), findsOneWidget);
    expect(find.text('改派'), findsOneWidget);
    expect(find.text('删除'), findsOneWidget);
    await tester.tap(find.text('删除'));
    await tester.pumpAndSettle();
    // 确认对话框 → 确认。
    await tester.tap(find.byKey(const ValueKey('team-delete-confirm-task-6')));
    await tester.pump();
    expect(store.taskActions.single.action, 'delete');
  });
}
