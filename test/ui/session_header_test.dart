// 会话标题行(R5)+ 标题栏「更多」popup(R6)+ 多选操作条(R4)验收。
//
// 纪律:窄/宽 ChatScreen 布局存在长驻动画,一律不用 pumpAndSettle(与
// mobile_layout_test 的存量超时同源);需要动画推进时显式 pump(ms)。
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/l10n/tr.dart';
import 'package:singleman/sessions/agent_preset_store.dart';
import 'package:singleman/sessions/event_nodes.dart';
import 'package:singleman/sessions/session_store.dart';
import 'package:singleman/sessions/team_store.dart';
import 'package:singleman/ui/chat_screen.dart';
import 'package:singleman/ui/chat_view_model.dart';
import 'package:singleman/ui/context_meter.dart';
import 'package:singleman/ui/message_selection.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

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

/// 内置预设目录假 store(trust=system;code 的内置显示名 = PTC 模式)。
class _FakePresetStore implements AgentPresetStoreView {
  @override
  Future<AgentPresetListValue> list({bool force = false}) async =>
      AgentPresetListValue(
        presets: const [
          AgentPresetEntry(id: 'standard', trust: 'system', isDefault: true),
          AgentPresetEntry(id: 'code', trust: 'system', isDefault: false),
        ],
        authorable: false,
        hasDocument: false,
      );
  @override
  Future<AgentPresetSelectValue> select(
          String sessionId, String agentPreset) async =>
      AgentPresetSelectValue(agentPreset: agentPreset);
}

/// 团队域假实现:只实现弹层行需要的 snapshot/rootOf(setFocus 走 noSuchMethod)。
class _FakeTeam implements TeamStoreView {
  _FakeTeam(this.snapshot);

  @override
  TeamSnapshot snapshot;

  @override
  String? rootOf(String? sessionId) => sessionId == null ? null : 'r-$sessionId';

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

SessionSummary _summary(String id, {String? preset}) => SessionSummary(
  sessionId: id,
  updatedAt: 1786760000000,
  running: false,
  blank: false,
  agentPreset: preset,
);

SessionEvent _msgEvent(int seq, String role, String text) => SessionEvent(
  type: '$role/message',
  seq: seq,
  time: (1786760000000 + seq).toDouble(),
  data: <String, dynamic>{
    'id': 'm-$seq',
    'role': role,
    'content': <Map<String, dynamic>>[
      <String, dynamic>{'type': 'text', 'text': text},
    ],
    'source': <String, dynamic>{'kind': role == 'user' ? 'user' : 'model'},
  },
);

/// 建一个选中 s1 的 VM;可预置投影与日志事件。
ChatViewModel _vmFor(
  _FakeSessionView sessions, {
  Map<String, dynamic>? pressure,
  Map<String, dynamic>? breakdown,
  List<SessionEvent> events = const [],
  String? preset,
}) {
  final log = sessions.logFor('s1');
  for (final e in events) {
    log.append(e);
  }
  if (pressure != null) log.projections['contextPressure'] = pressure;
  if (breakdown != null) log.projections['contextBreakdown'] = breakdown;
  sessions.emit([_summary('s1', preset: preset)]);
  return ChatViewModel(store: sessions, connection: null);
}

Future<void> _pumpHeader(
  WidgetTester tester, {
  required String title,
  required ChatViewModel vm,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SessionHeaderTitle(
          title: title,
          vm: vm,
          presets: _FakePresetStore(),
        ),
      ),
    ),
  );
  // initState 的目录拉取是异步的:多 pump 一帧让其落地。
  await tester.pump();
  await tester.pump();
}

/// 剪贴板拦截:平台通道同时承载 SystemChrome/Sound 等噪声,只收写入调用。
List<MethodCall> _mockClipboard(WidgetTester tester) {
  final calls = <MethodCall>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'Clipboard.setData') calls.add(call);
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return calls;
}

void main() {
  testWidgets('标题行:标题 + preset 显示名 + 上下文环(投影齐备)', (tester) async {
    final sessions = _FakeSessionView();
    final vm = _vmFor(
      sessions,
      preset: 'code',
      pressure: <String, dynamic>{
        'projectedTokens': 45000,
        'contextWindow': 100000,
      },
    );
    addTearDown(vm.dispose);
    await _pumpHeader(tester, title: '会话标题', vm: vm);

    expect(find.text('会话标题'), findsOneWidget);
    expect(find.byKey(const ValueKey('pane-title')), findsOneWidget);
    final preset = tester.widget<Text>(
      find.byKey(const ValueKey('header-preset')),
    );
    expect(preset.data, 'PTC 模式');
    expect(find.byKey(const ValueKey('context-meter')), findsOneWidget);
    expect(find.text('45%'), findsOneWidget);
  });

  testWidgets('标题行:无 contextPressure 投影 → 只显标题 + preset(不留空壳)', (tester) async {
    final sessions = _FakeSessionView();
    final vm = _vmFor(sessions, preset: 'code');
    addTearDown(vm.dispose);
    await _pumpHeader(tester, title: '无环会话', vm: vm);

    expect(find.text('无环会话'), findsOneWidget);
    expect(find.byKey(const ValueKey('header-preset')), findsOneWidget);
    expect(find.byKey(const ValueKey('context-meter')), findsNothing);
  });

  testWidgets('标题行:未选会话保持「仅标题」形态', (tester) async {
    final sessions = _FakeSessionView();
    final vm = ChatViewModel(store: sessions, connection: null);
    addTearDown(vm.dispose);
    await _pumpHeader(tester, title: 'DshAPP', vm: vm);

    expect(find.text('DshAPP'), findsOneWidget);
    expect(find.byKey(const ValueKey('header-preset')), findsNothing);
    expect(find.byKey(const ValueKey('context-meter')), findsNothing);
  });

  testWidgets('R6:窄屏 AppBar 只留「更多」;popup 列出轨迹/多选行', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final sessions = _FakeSessionView();
    final vm = _vmFor(
      sessions,
      preset: 'code',
      events: [_msgEvent(1, 'user', '你好')],
      pressure: <String, dynamic>{'projectedTokens': 1000, 'contextWindow': 10000},
    );
    addTearDown(vm.dispose);
    final selection = MessageSelectionController();
    addTearDown(selection.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: ChatScreen(
          vm: vm,
          selection: selection,
          agentPresets: _FakePresetStore(),
        ),
      ),
    );
    await tester.pump();

    // 标题行:preset + 环随 AppBar 一起渲染(pane-title 仍只一份)。
    expect(find.byKey(const ValueKey('pane-title')), findsOneWidget);
    expect(find.byKey(const ValueKey('header-preset')), findsOneWidget);
    expect(find.byKey(const ValueKey('context-meter')), findsOneWidget);
    // R6:动作簇收成一个「更多」;轨迹不再常驻。
    expect(find.byIcon(Icons.timeline), findsNothing);
    expect(find.byKey(const ValueKey('session-actions-more')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('session-actions-more')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('session-action-trajectory')), findsOneWidget);
    expect(find.byKey(const ValueKey('session-action-select')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('session-action-team')),
      findsNothing,
      reason: 'team 域缺席 → 团队行不渲染',
    );

    // 多选行:pop 弹层后进入多选(操作条出现)。
    await tester.tap(find.byKey(const ValueKey('session-action-select')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(selection.active, isTrue);
    expect(find.byKey(const ValueKey('selection-bar')), findsOneWidget);
  });

  testWidgets('R6:团队行仅证据可见 —— ready 才出,徽标 = running 数', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final sessions = _FakeSessionView();
    final vm = _vmFor(sessions, preset: 'code', events: [_msgEvent(1, 'user', '你好')]);
    addTearDown(vm.dispose);

    // 先:missing/无证据 → 无团队行。
    final missing = _FakeTeam(const TeamSnapshot());
    await tester.pumpWidget(
      MaterialApp(home: ChatScreen(vm: vm, team: missing)),
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('session-actions-more')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('session-action-team')), findsNothing);
    await tester.tapAt(const Offset(200, 40));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // 再:ready + 1 running → 团队行带徽标。
    final ready = _FakeTeam(
      const TeamSnapshot(
        phase: TeamLoadPhase.ready,
        rootSessionId: 'r-s1',
        members: [
          TeamMember(
            id: 'm1',
            name: 'A',
            role: 'teammate',
            status: kMemberRunning,
          ),
        ],
      ),
    );
    await tester.pumpWidget(
      MaterialApp(home: ChatScreen(vm: vm, team: ready)),
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('session-actions-more')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('session-action-team')), findsOneWidget);
    expect(find.text(tr.team.teamTitle), findsOneWidget);
    expect(find.text('1'), findsWidgets, reason: 'running 徽标');
  });

  testWidgets('R4:多选操作条 —— 复制所选文本进剪贴板 + 自动退出多选', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final clipboard = _mockClipboard(tester);
    final sessions = _FakeSessionView();
    final vm = _vmFor(
      sessions,
      events: [_msgEvent(1, 'user', 'hello world')],
    );
    addTearDown(vm.dispose);
    final selection = MessageSelectionController();
    addTearDown(selection.dispose);

    await tester.pumpWidget(
      MaterialApp(home: ChatScreen(vm: vm, selection: selection)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.byKey(const ValueKey('selection-bar')),
      findsNothing,
      reason: '未进入多选:操作条不渲染',
    );

    selection.enter();
    await tester.pump();
    expect(find.byKey(const ValueKey('selection-bar')), findsOneWidget);
    selection.toggle(
      const ChatNodeUser(seq: 1, type: 'user/message', text: 'hello world'),
    );
    await tester.pump();
    expect(find.text(tr.chat.selectedCount(1)), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('selection-copy')));
    // 复制是异步的(Clipboard.setData)→ 多 pump 一帧让 SnackBar 上树。
    await tester.pump();
    await tester.pump();
    expect(clipboard, hasLength(1));
    expect(clipboard.single.method, 'Clipboard.setData');
    expect(
      (clipboard.single.arguments as Map<dynamic, dynamic>)['text'],
      'hello world',
    );
    expect(find.text(tr.chat.copySelectedDone(1)), findsOneWidget);
    expect(selection.active, isFalse, reason: '复制成功即退出多选');
    await tester.pump();
    expect(find.byKey(const ValueKey('selection-bar')), findsNothing);
  });

  testWidgets('R4:多选操作条 —— 空选择只提示不写剪贴板;取消退出', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final clipboard = _mockClipboard(tester);
    final sessions = _FakeSessionView();
    final vm = _vmFor(sessions, events: [_msgEvent(1, 'user', '你好')]);
    addTearDown(vm.dispose);
    final selection = MessageSelectionController();
    addTearDown(selection.dispose);

    await tester.pumpWidget(
      MaterialApp(home: ChatScreen(vm: vm, selection: selection)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    selection.enter();
    await tester.pump();
    expect(find.byKey(const ValueKey('selection-bar')), findsOneWidget);
    expect(find.text(tr.chat.selectedCount(0)), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('selection-copy')));
    await tester.pump();
    expect(find.text(tr.chat.copySelectedEmpty), findsOneWidget);
    expect(clipboard, isEmpty, reason: '无可复制内容:不写剪贴板');

    await tester.tap(find.byKey(const ValueKey('selection-cancel')));
    await tester.pump();
    expect(selection.active, isFalse);
    expect(find.byKey(const ValueKey('selection-bar')), findsNothing);
    expect(clipboard, isEmpty);
  });
}
