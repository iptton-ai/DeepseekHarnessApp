// Cordis 面板 widget 测试(W4):入口可见性/徽标、弹层分组与审批卡置顶、
// 版本 chips 与动作按钮语义、审批动作分发、新审批 toast。
// 纯 widget 层:fake CordisStoreView(手推快照),零网络。
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/cordis_store.dart';
import 'package:singleman/ui/cordis_panel.dart';

class _FakeCordisStore implements CordisStoreView {
  _FakeCordisStore([CordisSnapshot? seed])
      : _snapshot = seed ?? const CordisSnapshot();

  final StreamController<CordisSnapshot> _snapshots =
      StreamController<CordisSnapshot>.broadcast();
  final StreamController<CordisApprovalRequest> _newApprovals =
      StreamController<CordisApprovalRequest>.broadcast();
  CordisSnapshot _snapshot;

  /// 动作记录。
  final List<(String, bool)> approved = <(String, bool)>[]; // (requestId, trust)
  final List<String> declined = <String>[];
  final List<(String, String?)> runs = <(String, String?)>[]; // (pluginId, pkg)
  final List<String> stopped = <String>[];
  final List<String> removed = <String>[];
  int refreshes = 0;

  /// 下一次动作的回执(缺省成功)。
  CordisActionResult nextResult = const CordisActionResult(ok: true);

  void emit(CordisSnapshot snap) {
    _snapshot = snap;
    _snapshots.add(snap);
  }

  void announce(CordisApprovalRequest request) =>
      _newApprovals.add(request);

  @override
  CordisSnapshot get snapshot => _snapshot;

  @override
  Stream<CordisSnapshot> get snapshots => _snapshots.stream;

  @override
  Stream<CordisApprovalRequest> get newApprovals => _newApprovals.stream;

  @override
  Future<void> refresh() async {
    refreshes += 1;
  }

  @override
  Future<CordisActionResult> approve(String requestId,
      {bool approveFutureVersions = false}) async {
    approved.add((requestId, approveFutureVersions));
    return nextResult;
  }

  @override
  Future<CordisActionResult> decline(String requestId) async {
    declined.add(requestId);
    return nextResult;
  }

  @override
  Future<CordisActionResult> run(String pluginId, {String? packageId}) async {
    runs.add((pluginId, packageId));
    return nextResult;
  }

  @override
  Future<CordisActionResult> stop(String pluginId) async {
    stopped.add(pluginId);
    return nextResult;
  }

  @override
  Future<CordisActionResult> remove(String pluginId) async {
    removed.add(pluginId);
    return nextResult;
  }

  @override
  void dispose() {
    _snapshots.close();
    _newApprovals.close();
  }
}

CordisPackageMeta _pkg(String id, String name, {String purpose = '演示用途'}) =>
    CordisPackageMeta(
      packageId: id,
      name: name,
      purpose: purpose,
      hasHostHalf: true,
      hasClientHalf: false,
    );

CordisPluginRow _row(
  String pluginId,
  String agentId, {
  List<CordisPackageMeta> packages = const [],
  String? currentPackageId,
  String? nextPackageId,
  String? activeRun,
  CordisRunAttemptView? latestRun,
}) =>
    CordisPluginRow(
      pluginId: pluginId,
      agentId: agentId,
      packages: packages,
      currentPackageId: currentPackageId,
      nextPackageId: nextPackageId,
      activeRun: activeRun,
      latestRun: latestRun,
    );

const _approval = CordisApprovalRequest(
  requestId: 'req-1',
  agentId: 'session-me',
  pluginId: 'clock-1',
  packageId: 'pkg-1',
  mode: 'run',
  name: '时钟',
  purpose: '整点报时',
);

Widget _host(Widget child) => MaterialApp(
      home: Scaffold(body: child),
    );

void main() {
  group('CordisEntryRow 入口', () {
    testWidgets('清单空零渲染(web all.length===0 → null 同款)', (tester) async {
      final store = _FakeCordisStore();
      await tester.pumpWidget(_host(CordisEntryRow(store: store)));
      expect(find.text('插件'), findsNothing);
      store.dispose();
    });

    testWidgets('有内容渲染 + 待审批徽标 + 运行计数', (tester) async {
      final store = _FakeCordisStore();
      await tester.pumpWidget(_host(CordisEntryRow(store: store)));
      store.emit(const CordisSnapshot(
        rows: [],
        approvals: [_approval],
      ));
      await tester.pump();
      expect(find.text('插件'), findsOneWidget);
      expect(find.text('1'), findsOneWidget, reason: '待审批徽标计数');

      store.emit(const CordisSnapshot(
        phase: CordisLoadPhase.ready,
        rows: [],
        approvals: [],
      ));
      await tester.pump();
      // running 计数:activeRun 非空 → running。
      store.emit(CordisSnapshot(
        phase: CordisLoadPhase.ready,
        rows: [
          _row('clock-1', 'session-me',
              packages: [_pkg('pkg-1', '时钟')],
              currentPackageId: 'pkg-1',
              activeRun: 'run-1'),
        ],
      ));
      await tester.pump();
      expect(find.text('1 运行中'), findsOneWidget);
      store.dispose();
    });
  });

  group('CordisApprovalCard 审批卡', () {
    testWidgets('三动作分发:批准 / 信任并批准 / 拒绝', (tester) async {
      final store = _FakeCordisStore();
      await tester.pumpWidget(_host(CordisApprovalCard(
        approval: _approval,
        onApprove: (requestId, {approveFutureVersions = false}) async {
          store.approve(requestId, approveFutureVersions: approveFutureVersions);
        },
        onDecline: (requestId) => store.decline(requestId),
      )));
      expect(find.text('时钟'), findsOneWidget);
      expect(find.text('整点报时'), findsOneWidget);
      expect(find.text('待审批'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('cordis-approve-req-1')));
      await tester.pump();
      await tester
          .tap(find.byKey(const ValueKey('cordis-approve-trust-req-1')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cordis-decline-req-1')));
      await tester.pump();
      expect(store.approved, [
        ('req-1', false),
        ('req-1', true),
      ]);
      expect(store.declined, ['req-1']);
      store.dispose();
    });
  });

  group('插件面板', () {
    testWidgets('审批置顶 + 本会话/其他会话分组', (tester) async {
      final store = _FakeCordisStore(CordisSnapshot(
        phase: CordisLoadPhase.ready,
        rows: [
          _row('mine-1', 'session-me',
              packages: [_pkg('p1', '我的插件')],
              currentPackageId: 'p1',
              activeRun: 'r1'),
          _row('other-1', 'session-b',
              packages: [_pkg('p2', '别人的插件')]..toList(),
              currentPackageId: 'p2',
              activeRun: 'r2'),
        ],
        approvals: [_approval],
      ));
      await tester.pumpWidget(_host(SizedBox.shrink()));
      showCordisPanel(
        tester.element(find.byType(Scaffold)),
        store: store,
        currentSessionId: 'session-me',
      );
      await tester.pumpAndSettle();

      // 审批卡置顶(独立于行)。
      expect(find.byKey(const ValueKey('cordis-approval-req-1')),
          findsOneWidget);
      // 分组头。
      expect(find.text('本会话'), findsOneWidget);
      expect(find.text('其他会话'), findsOneWidget);
      // 行(带 key)。
      expect(find.byKey(const ValueKey('cordis-row-mine-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('cordis-row-other-1')), findsOneWidget);
      // 其他会话行显示会话短标识(session-b 长度 ≤10 → 原样)。
      expect(find.textContaining('会话 session-b'), findsOneWidget);
      store.dispose();
    });

    testWidgets('多版本 chips + 运行/更新语义 + 停止/删除', (tester) async {
      final store = _FakeCordisStore(CordisSnapshot(
        phase: CordisLoadPhase.ready,
        rows: [
          _row(
            'clock-2',
            'session-me',
            packages: [
              _pkg('pkg-a', 'v1'),
              _pkg('pkg-b', 'v2'),
            ],
            currentPackageId: 'pkg-a',
            nextPackageId: 'pkg-b',
            activeRun: 'r1',
            latestRun: const CordisRunAttemptView(
              pluginRunId: 'r1',
              packageId: 'pkg-b',
              status: 'running',
            ),
          ),
        ],
      ));
      await tester.pumpWidget(_host(SizedBox.shrink()));
      showCordisPanel(
        tester.element(find.byType(Scaffold)),
        store: store,
        currentSessionId: 'session-me',
      );
      await tester.pumpAndSettle();

      // 默认 target = next(pkg-b)≠ current → 更新按钮(swap_vert 图标 +
      // tooltip 更新)。
      expect(find.byTooltip('更新'), findsOneWidget);
      await tester.tap(find.byTooltip('更新'));
      await tester.pumpAndSettle();
      expect(store.runs, [('clock-2', null)],
          reason: '未手动选版本时按默认 target 发起');

      // 选回 current(chip pkg-a)→ 变成「运行」。
      await tester.tap(find.text('v1'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('运行'), findsOneWidget);
      await tester.tap(find.byTooltip('运行'));
      await tester.pumpAndSettle();
      expect(store.runs.last, ('clock-2', 'pkg-a'));

      // 运行中 → 停止按钮。
      await tester.tap(find.byTooltip('停止'));
      await tester.pumpAndSettle();
      expect(store.stopped, ['clock-2']);

      // 删除需确认。
      await tester.tap(find.byTooltip('删除'));
      await tester.pumpAndSettle();
      expect(find.text('删除插件'), findsOneWidget);
      expect(store.removed, isEmpty, reason: '未确认不删除');
      await tester.tap(find.widgetWithText(FilledButton, '删除'));
      await tester.pumpAndSettle();
      expect(store.removed, ['clock-2']);
      store.dispose();
    });

    testWidgets('面板内审批动作直连 store', (tester) async {
      final store = _FakeCordisStore(const CordisSnapshot(
        phase: CordisLoadPhase.ready,
        rows: [],
        approvals: [_approval],
      ));
      await tester.pumpWidget(_host(SizedBox.shrink()));
      showCordisPanel(
        tester.element(find.byType(Scaffold)),
        store: store,
      );
      await tester.pumpAndSettle();
      await tester
          .tap(find.byKey(const ValueKey('cordis-approve-trust-req-1')));
      await tester.pump();
      expect(store.approved, [('req-1', true)]);
      store.dispose();
    });

    testWidgets('失败回执 → SnackBar 提示', (tester) async {
      final store = _FakeCordisStore(const CordisSnapshot(
        phase: CordisLoadPhase.ready,
        rows: [],
        approvals: [_approval],
      ))..nextResult = const CordisActionResult(ok: false, message: 'apply threw');
      await tester.pumpWidget(_host(SizedBox.shrink()));
      showCordisPanel(
        tester.element(find.byType(Scaffold)),
        store: store,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('cordis-approve-req-1')));
      await tester.pump();
      expect(find.text('apply threw'), findsOneWidget);
      store.dispose();
    });
  });

  group('CordisApprovalToasts 新审批提示', () {
    testWidgets('newApprovals → SnackBar + 查看', (tester) async {
      final store = _FakeCordisStore();
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Column(children: [CordisApprovalToasts(store: store)]),
        ),
      ));
      store.announce(_approval);
      await tester.pump();
      expect(find.textContaining('请求批准'), findsOneWidget);
      expect(find.text('查看'), findsOneWidget);
      store.dispose();
    });
  });
}
