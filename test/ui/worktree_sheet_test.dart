// 工作树 UI 测试:入口证据、标题栏徽标、弹层检出线(web forge
// CheckoutRow 文案对齐)、已创建工作树列表、路径复制。
// 纯 widget 层:直接给 SessionLog 塞投影,零网络。
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:singleman/sessions/session_store.dart';
import 'package:singleman/sessions/worktree_store.dart';
import 'package:singleman/ui/worktree_sheet.dart';

const _wt = '/repo/.agents/worktrees/feat-x';
const _other = '/repo/.agents/worktrees/old';

Map<String, dynamic> _checkout(String path, String branch,
        {bool owned = true}) =>
    <String, dynamic>{
      'worktree': <String, dynamic>{
        'path': path,
        'branch': branch,
        'baseCommit': '0123456789abcdef0123456789abcdef01234567',
        'repositoryRoot': '/repo',
      },
      'owned': owned,
    };

/// 预置投影的会话日志。
SessionLog _log({
  String? cwd = _wt,
  List<Map<String, dynamic>> checkouts = const [],
}) {
  final log = SessionLog('s1');
  if (cwd != null) log.projections['workingDirectory'] = cwd;
  if (checkouts.isNotEmpty) {
    log.projections['worktree'] = <dynamic>[...checkouts];
  }
  return log;
}

/// 拦截 Clipboard 通道(widget 测试不 mock 则 await 永挂)。
String? Function() _mockClipboard() {
  String? copied;
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'Clipboard.setData') {
      copied = (call.arguments as Map)['text'] as String;
    }
    return null;
  });
  addTearDown(() => TestDefaultBinaryMessengerBinding
      .instance.defaultBinaryMessenger
      .setMockMethodCallHandler(SystemChannels.platform, null));
  return () => copied;
}

Future<void> _openSheet(WidgetTester tester, SessionLog? log) async {
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          key: const ValueKey('open'),
          onPressed: () => showWorktreeSheet(context, log: log),
          child: const Text('open'),
        ),
      ),
    ),
  ));
  await tester.tap(find.byKey(const ValueKey('open')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('入口证据:有检出记录或已知当前目录才出;两者皆无零渲染', (tester) async {
    expect(worktreeEntryVisible(null), isFalse);
    expect(worktreeEntryVisible(SessionLog('s')), isFalse);
    expect(worktreeEntryVisible(_log(cwd: null)), isFalse);
    expect(worktreeEntryVisible(_log(cwd: '/repo')), isTrue);
    expect(
      worktreeEntryVisible(
          _log(cwd: null, checkouts: [_checkout(_wt, 'feat-x')])),
      isTrue,
    );
  });

  testWidgets('标题栏徽标:仅工作树内渲染「⎇ 分支名」,点按回调', (tester) async {
    var taps = 0;
    Widget chip(SessionCheckoutState state) => MaterialApp(
          home: Scaffold(
            body: WorktreeHeaderChip(
              state: state,
              onTap: () => taps += 1,
            ),
          ),
        );
    await tester.pumpWidget(
        chip(sessionCheckoutOf(_log(cwd: '/repo').projections)));
    expect(find.byKey(const ValueKey('header-worktree')), findsNothing);
    await tester.pumpWidget(
        chip(sessionCheckoutOf(
            _log(checkouts: [_checkout(_wt, 'feat-x')]).projections)));
    expect(find.byKey(const ValueKey('header-worktree')), findsOneWidget);
    expect(find.text('feat-x'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('header-worktree')));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('弹层:工作树内检出线 =「工作树 · 基于 {base}」+ 分支/基准提交/仓库/路径;列表带当前与继承徽标',
      (tester) async {
    final copied = _mockClipboard();
    await _openSheet(
      tester,
      _log(checkouts: [
        _checkout(_wt, 'feat-x'),
        _checkout(_other, 'old', owned: false),
      ]),
    );
    expect(find.text('工作树'), findsOneWidget, reason: '弹层标题');
    expect(find.text('工作树 · 基于 0123456'), findsOneWidget,
        reason: '无 forge from → 基准提交缩写');
    expect(find.text('feat-x'), findsNWidgets(2), reason: '检出线 + 列表行');
    expect(find.text('基准提交 0123456'), findsOneWidget);
    expect(find.text('仓库 /repo'), findsOneWidget);
    expect(find.text(_wt), findsNWidgets(2), reason: '检出线路径 + 列表副标题');
    expect(find.byKey(const ValueKey('worktree-current-badge')), findsOneWidget);
    expect(find.byKey(const ValueKey('worktree-inherited-badge')), findsOneWidget);
    expect(find.text('继承'), findsOneWidget);
    expect(find.text('已创建的工作树'), findsOneWidget);
    // 复制当前路径 → ✓ 反馈(复制钮短暂变勾)。
    await tester.tap(find.byKey(const ValueKey('worktree-current-copy')));
    await tester.pump();
    expect(copied(), _wt);
    expect(find.byIcon(Icons.check), findsOneWidget);
    // 让反馈计时器走完,避免测试结束时遗留 Timer。
    await tester.pump(const Duration(milliseconds: 1600));
    expect(find.byIcon(Icons.check), findsNothing);
  });

  testWidgets('弹层:不在工作树 → 检出线「项目目录」+ 目录名;无检出记录出空态', (tester) async {
    await _openSheet(tester, _log(cwd: '/repo/packages/app'));
    expect(find.text('项目目录'), findsOneWidget);
    expect(find.text('app'), findsOneWidget, reason: '目录名');
    expect(find.text('/repo/packages/app'), findsOneWidget);
    expect(find.byKey(const ValueKey('worktree-empty')), findsOneWidget);
    expect(find.text('本会话还没有创建工作树。'), findsOneWidget);
    expect(find.textContaining('离开工作树会保留其文件与分支'), findsOneWidget,
        reason: '脚注');
  });

  testWidgets('弹层:forgeWorktree.from 指向当前检出 → 「工作树 · 基于 main」', (tester) async {
    final log = _log(checkouts: [_checkout(_wt, 'feat-x')]);
    log.projections['forgeWorktree'] = <String, dynamic>{
      'path': _wt,
      'branch': 'feat-x',
      'from': 'main',
      'baseCommit': '0123456789abcdef0123456789abcdef01234567',
      'repositoryRoot': '/repo',
    };
    await _openSheet(tester, log);
    expect(find.text('工作树 · 基于 main'), findsOneWidget);
  });
}
