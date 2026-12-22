// Agent Teams 面板 widget 测试:入口证据驱动可见性/徽标、弹层成员区
// (Lead 徽标/状态 chip)、任务板只读渲染(0.1.7-alpha.2 起 Remote 仅
// view,新建/claim/complete/reopen/edit/reassign/delete 全部退役)。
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

  /// setEnabled 调用记录 / 注入失败 / 成功后是否广播翻转后的快照。
  final List<bool> setEnabledCalls = <bool>[];
  Object? setEnabledError;
  bool emitAfterSetEnabled = true;
  @override
  bool conversationStarted = false;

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
  Future<void> setEnabled(bool enabled) async {
    setEnabledCalls.add(enabled);
    final error = setEnabledError;
    if (error != null) throw error;
    if (!emitAfterSetEnabled) return;
    final s = _snapshot;
    emit(TeamSnapshot(
      phase: s.phase,
      error: s.error,
      members: s.members,
      tasks: s.tasks,
      rootSessionId: s.rootSessionId,
      enabled: enabled,
      failure: s.failure,
      modeToggleAvailable: s.modeToggleAvailable,
    ));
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
  bool enabled = true,
  bool modeToggleAvailable = false,
  String? failure,
}) =>
    TeamSnapshot(
      phase: TeamLoadPhase.ready,
      members: members,
      tasks: tasks,
      rootSessionId: 'root-a',
      enabled: enabled,
      modeToggleAvailable: modeToggleAvailable,
      failure: failure,
    );

/// 0.3.0 形状快照:无 members、模式开关可用。
TeamSnapshot _modeSnapshot({
  bool enabled = true,
  List<TeamTask> tasks = const [],
  String? failure,
}) =>
    _readySnapshot(
      members: const [],
      tasks: tasks,
      enabled: enabled,
      modeToggleAvailable: true,
      failure: failure,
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

  testWidgets('任务板只读:任务卡渲染但无任何动作入口', (tester) async {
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
      const TeamTask(
          id: 'task-6', revision: 4, subject: '已完成任务', description: '', status: 'completed'),
    ]));
    await _openPanel(tester, store);
    // 只读信息仍渲染。
    expect(find.text('实现导出'), findsOneWidget);
    expect(find.text('进行中'), findsOneWidget);
    expect(find.text('负责人 coder'), findsOneWidget);
    expect(find.text('被 2 个任务阻塞'), findsOneWidget);
    // 动作入口全部不存在(0.1.7-alpha.2 任务板只读)。
    expect(find.byKey(const ValueKey('team-new-task')), findsNothing);
    expect(find.byKey(const ValueKey('team-create-form')), findsNothing);
    expect(find.byKey(const ValueKey('team-task-task-3-complete')), findsNothing);
    expect(find.byKey(const ValueKey('team-task-task-6-reopen')), findsNothing);
    expect(find.byKey(const ValueKey('team-task-task-9-claim')), findsNothing);
    expect(find.byKey(const ValueKey('team-task-menu-task-3')), findsNothing);
  });

  // ── 0.3.0 模式开关(web client-ui-agent-team TeamModeToggle 对齐)──────

  testWidgets('开启态:chip「开启」+ 开关行 + 说明 + 任务板;关闭直接调用(未开始对话)', (tester) async {
    final store = _FakeTeamStore(_modeSnapshot(tasks: const [
      TeamTask(id: 't1', revision: 1, subject: '共享任务一', status: 'pending'),
    ]));
    await _openPanel(tester, store);
    expect(find.byKey(const ValueKey('team-mode-chip')), findsOneWidget);
    expect(find.text('开启'), findsOneWidget);
    expect(find.byKey(const ValueKey('team-mode-row')), findsOneWidget);
    expect(find.text('开启智能体团队协作'), findsOneWidget);
    expect(find.text('任务板'), findsOneWidget);
    expect(find.text('共享任务一'), findsOneWidget);
    // 0.3.0 无 members:计数只显任务数。
    expect(find.text('1'), findsOneWidget);
    final toggle = tester.widget<Switch>(
        find.byKey(const ValueKey('team-mode-switch')));
    expect(toggle.value, isTrue);
    await tester.tap(find.byKey(const ValueKey('team-mode-switch')));
    await tester.pumpAndSettle();
    // 未开始对话 → 不弹确认,直接调用并翻转。
    expect(find.byKey(const ValueKey('team-disable-confirm')), findsNothing);
    expect(store.setEnabledCalls, <bool>[false]);
    expect(find.text('关闭'), findsOneWidget);
    expect(find.byKey(const ValueKey('team-disabled-hint')), findsOneWidget);
    expect(find.text('任务板'), findsNothing, reason: '关闭即无团队活动');
  });

  testWidgets('关闭态:chip「关闭」+ 已关闭占位;开启直接调用并翻转', (tester) async {
    final store = _FakeTeamStore(_modeSnapshot(enabled: false));
    await _openPanel(tester, store);
    expect(find.text('关闭'), findsOneWidget);
    expect(find.byKey(const ValueKey('team-disabled-hint')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('team-mode-switch')));
    await tester.pumpAndSettle();
    expect(store.setEnabledCalls, <bool>[true]);
    expect(find.text('开启'), findsOneWidget);
    expect(find.byKey(const ValueKey('team-disabled-hint')), findsNothing);
    expect(find.text('任务板'), findsOneWidget);
  });

  testWidgets('对话已开始时关闭:弹确认框;取消不调用,确认后调用', (tester) async {
    final store = _FakeTeamStore(_modeSnapshot())
      ..conversationStarted = true;
    await _openPanel(tester, store);
    await tester.tap(find.byKey(const ValueKey('team-mode-switch')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('team-disable-confirm')), findsOneWidget);
    expect(find.text('关闭智能体团队协作？'), findsOneWidget);
    expect(store.setEnabledCalls, isEmpty, reason: '确认前不写入');
    await tester.tap(find.byKey(const ValueKey('team-disable-cancel')));
    await tester.pumpAndSettle();
    expect(store.setEnabledCalls, isEmpty);
    expect(find.text('开启'), findsOneWidget, reason: '取消后状态不变');
    // 再关一次并确认。
    await tester.tap(find.byKey(const ValueKey('team-mode-switch')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('team-disable-ok')));
    await tester.pumpAndSettle();
    expect(store.setEnabledCalls, <bool>[false]);
    expect(find.text('关闭'), findsOneWidget);
  });

  testWidgets('保存失败:内联报错(web mode.failed),开关仍在可重试', (tester) async {
    final store = _FakeTeamStore(_modeSnapshot())
      ..setEnabledError = Exception('boom');
    await _openPanel(tester, store);
    await tester.tap(find.byKey(const ValueKey('team-mode-switch')));
    await tester.pumpAndSettle();
    expect(store.setEnabledCalls, <bool>[false]);
    expect(find.byKey(const ValueKey('team-mode-error')), findsOneWidget);
    expect(find.textContaining('boom'), findsOneWidget);
    // 不做乐观假翻;开关回到可用状态供重试。
    final toggle = tester.widget<Switch>(
        find.byKey(const ValueKey('team-mode-switch')));
    expect(toggle.value, isTrue);
    expect(toggle.onChanged, isNotNull);
  });

  testWidgets('failure(任务记录无效)以 attention 行呈现', (tester) async {
    final store = _FakeTeamStore(_modeSnapshot(failure: 'tasks[3]: bad status'));
    await _openPanel(tester, store);
    expect(find.byKey(const ValueKey('team-failure')), findsOneWidget);
    expect(find.text('任务记录无效：tasks[3]: bad status'), findsOneWidget);
  });

  testWidgets('无模式开关的快照(旧宿主/旧形状/子会话焦点):无 chip 无开关行', (tester) async {
    final store = _FakeTeamStore(_readySnapshot());
    await _openPanel(tester, store);
    expect(find.byKey(const ValueKey('team-mode-chip')), findsNothing);
    expect(find.byKey(const ValueKey('team-mode-row')), findsNothing);
    expect(find.text('任务板'), findsOneWidget);
  });
}
