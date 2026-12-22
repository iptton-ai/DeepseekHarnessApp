// 独立复核(test/ui/verify_r6_test.dart · teammate "verify" 产出)——
// R3 × R4 手势仲裁回归(设计裁决:R3「长按可选」优先)。
//
// 需求 3 = 「气泡内文本长按可选」,需求 4 = 「对话多选」。早期实现把多选入口
// 做成气泡上的长按(400ms < 系统 kLongPressTimeout 500ms),手势竞技场里先
// accept 者胜 → 长按稳定归多选,而可选正文在多选态还会被换成不可选 Text,
// 于是「长按选文本」永远不可达(本文件 A/B 对照即当时的机器证据)。
// 裁决:R3 优先 —— 气泡上不挂任何抢长按的识别器,多选入口收进标题栏
// 「更多 → 多选」(MessageSelectionController.enter()),长按归还给文本选择。
//
// 现钉住的回归(A/B 同子树对照,唯一变量 = 是否注入多选控制器):
//   A) selection != null(真机形态)→ 长按仍进入正文选择,且 selection 不被改动;
//   B) selection == null → 同一次长按同样进入正文选择(两者一致 = 无抢占);
// 另含:多选态不得破坏 markdown 链接外开、R6「更多」弹层轨迹行真开、
// R4 多选态辅助卡可点选 + 退出后内层交互恢复。
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/event_nodes.dart';
import 'package:singleman/sessions/session_store.dart';
import 'package:singleman/sessions/ui_prefs_store.dart';
import 'package:singleman/ui/chat_screen.dart';
import 'package:singleman/ui/chat_view_model.dart';
import 'package:singleman/ui/trajectory_page.dart';
import 'package:singleman/wire/generated/wire_generated.dart';
import 'package:singleman/ui/link_launcher.dart';
import 'package:singleman/ui/message_selection.dart';
import 'package:singleman/ui/node_widgets.dart';

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(
    body: Center(child: SizedBox(width: 360, height: 640, child: child)),
  ),
);

/// 内存版偏好(真 UiPrefsStore 走文件 IO,在 testWidgets 的 fake-async
/// zone 里永不完成 —— 直接用内存子类绕开)。
class _FakePrefs extends UiPrefsStore {
  _FakePrefs({bool selectAuxiliary = false})
    : _selectAuxiliary = selectAuxiliary;

  bool _selectAuxiliary;

  @override
  bool get selectAuxiliary => _selectAuxiliary;

  @override
  Future<void> setSelectAuxiliary(bool value) async {
    if (_selectAuxiliary == value) return;
    _selectAuxiliary = value;
    notifyListeners();
  }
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

List<ChatNode> _nodes() => const <ChatNode>[
  ChatNodeAssistant(
    seq: 1,
    type: 'assistant/message',
    text: '这段正文应当可以被长按选中',
    turnEnd: true,
  ),
];

/// 取当前树上唯一 SelectableText 内部 EditableText 的选择区间(无则 null)。
TextSelection? _editableSelection(WidgetTester tester) {
  final finder = find.byType(EditableText);
  if (finder.evaluate().isEmpty) return null;
  return tester.widget<EditableText>(finder.first).controller.selection;
}

void main() {
  // 诉求 3(R3)= 气泡内文本长按可选;诉求 4(R4)= 能进入多选。
  // 复核结论:若多选入口也用长按且 deadline 缩短到 400ms,R3 会被 R4
  // 永久抢占(2026-09-30 09:44 树:node_widgets.dart 旧版 _SelectableNodeShell
  // 挂 400ms LongPressGestureRecognizer,长按只进多选、正文选择从不开始)。
  // 修复后(09:49 树:_SelectableNodeShell 未激活时直接返回 child,
  // 多选入口只留「更多 → 多选」菜单行)本用例成立:长按归正文选择。
  testWidgets('R3:注入多选控制器后,长按助手气泡仍能选中正文(不被多选抢占)', (
    tester,
  ) async {
    final selection = MessageSelectionController();
    addTearDown(selection.dispose);
    await tester.pumpWidget(
      _wrap(ChatNodeList(nodes: _nodes(), selection: selection)),
    );
    expect(find.byType(EditableText), findsWidgets, reason: '初始正文可选');

    await tester.longPress(find.text('这段正文应当可以被长按选中'));
    await tester.pump();

    expect(
      selection.active,
      isFalse,
      reason: 'R3:长按不得被多选手势吞掉(多选入口 = 「更多」菜单行)',
    );
    final sel = _editableSelection(tester);
    expect(sel, isNotNull, reason: 'R3:长按必须真的开始正文选择');
    expect(sel!.isCollapsed, isFalse, reason: 'R3:应产生非折叠选区');
  });

  testWidgets('对照:不注入多选控制器时,同一次长按能开始正文选择', (tester) async {
    await tester.pumpWidget(_wrap(ChatNodeList(nodes: _nodes())));
    expect(find.byType(EditableText), findsWidgets);

    await tester.longPress(find.text('这段正文应当可以被长按选中'));
    await tester.pump();

    final sel = _editableSelection(tester);
    expect(find.byType(EditableText), findsWidgets, reason: '正文仍可选');
    expect(
      sel,
      isNotNull,
      reason: '对照分支:无多选壳时 SelectableText 拿得到长按',
    );
    expect(
      sel!.isCollapsed,
      isFalse,
      reason: '长按应在正文里产生非折叠选区(即诉求 3 的「长按可选」)',
    );
  });

  testWidgets('R3 约束:selectable:true 不得破坏 markdown 链接外开(真实点按)', (
    tester,
  ) async {
    final launched = <String>[];
    final original = urlLauncherImpl;
    urlLauncherImpl = (url) async {
      launched.add(url);
      return true;
    };
    addTearDown(() => urlLauncherImpl = original);

    await tester.pumpWidget(
      _wrap(
        ChatNodeList(
          nodes: const <ChatNode>[
            ChatNodeAssistant(
              seq: 1,
              type: 'assistant/message',
              text: '[官网](https://example.com/docs)',
              turnEnd: true,
            ),
          ],
        ),
      ),
    );
    await tester.pump();

    // 正文可选(selectable=true 路径)时,真实点按链接仍需外开。
    await tester.tap(find.textContaining('官网', findRichText: true));
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      launched,
      <String>['https://example.com/docs'],
      reason: 'selectable:true 的 SelectableText.rich 必须保留 TextSpan recognizer',
    );
  });

  testWidgets('R6:「更多」弹层的轨迹行不是空壳 —— 点击真的推入轨迹页', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final sessions = _FakeSessionView();
    sessions.logFor('s1').append(
      SessionEvent(
        type: 'user/message',
        seq: 1,
        time: 1786760000000,
        data: <String, dynamic>{
          'id': 'm-1',
          'role': 'user',
          'content': <Map<String, dynamic>>[
            <String, dynamic>{'type': 'text', 'text': '你好'},
          ],
        },
      ),
    );
    sessions.emit(<SessionSummary>[
      const SessionSummary(
        sessionId: 's1',
        updatedAt: 1786760000000,
        running: false,
        blank: false,
      ),
    ]);
    final vm = ChatViewModel(store: sessions, connection: null);
    addTearDown(vm.dispose);
    final selection = MessageSelectionController();
    addTearDown(selection.dispose);

    await tester.pumpWidget(
      MaterialApp(home: ChatScreen(vm: vm, selection: selection)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.byKey(const ValueKey('session-actions-more')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.byKey(const ValueKey('session-action-trajectory')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('session-action-trajectory')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      find.byType(TrajectoryPage),
      findsOneWidget,
      reason: '弹层行必须真的打开面板,而不是只弹空壳',
    );
  });

  testWidgets('R4 反例:多选激活时辅助卡(think)可点按勾选;退出后内层交互恢复', (
    tester,
  ) async {
    final prefs = _FakePrefs(selectAuxiliary: true);
    final selection = MessageSelectionController(prefs: prefs);
    addTearDown(selection.dispose);

    final nodes = <ChatNode>[
      ChatNodeThink(seq: 3, type: 'assistant/reasoning', text: '深度思考正文'),
    ];
    await tester.pumpWidget(
      _wrap(ChatNodeList(nodes: nodes, selection: selection)),
    );
    selection.enter();
    await tester.pump();

    // 多选激活:点辅助卡 = 勾选(不得被卡自身 InkWell 吃掉)。
    // 激活态内层 InkWell 被 IgnorePointer 摘掉、命中落在外壳 opaque 层,
    // 故 Text 自身必然 warnIfMissed —— 显式关掉(这正是 rev9 的修复语义)。
    await tester.tap(find.text('思考过程'), warnIfMissed: false);
    await tester.pump();
    expect(
      selection.isSelected(nodes.first),
      isTrue,
      reason: 'R4:辅助内容开关打开后,think 卡在多选态必须能勾选',
    );
    expect(find.byKey(const ValueKey('node-check-3')), findsOneWidget);

    // 退出多选:卡自身开合交互恢复。
    selection.exit();
    await tester.pump();
    expect(find.text('深度思考正文'), findsNothing);
    await tester.tap(find.text('思考过程'));
    await tester.pump();
    expect(
      find.text('深度思考正文'),
      findsOneWidget,
      reason: 'R4:退出多选后辅助卡内层交互(展开)必须恢复',
    );
  });
}



