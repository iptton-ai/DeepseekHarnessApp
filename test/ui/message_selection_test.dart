// MessageSelectionController 与 ChatNodeList 多选渲染层验收(R4)+ 选择文本
// 合成(selectableTextOf / composeSelectionText)。
//
// 契约冻结在 lib/ui/message_selection.dart:controller 只持选择态,
// 勾选/描边渲染在 node_widgets。这里既测纯域行为,也用真实 longPress / tap
// 驱动 widget 层的 controller —— 气泡内 SelectableText / SelectionArea 也注册
// 了长按手势,「长按进多选」必须实测跑通(手势竞技场回归)。
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/event_nodes.dart';
import 'package:singleman/sessions/ui_prefs_store.dart';
import 'package:singleman/ui/message_selection.dart';
import 'package:singleman/ui/node_widgets.dart';

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(
    body: Center(child: SizedBox(width: 360, height: 640, child: child)),
  ),
);

ChatNodeUser _user(int seq, String text) =>
    ChatNodeUser(seq: seq, type: 'user/message', text: text);

ChatNodeAssistant _assistant(int seq, String text) => ChatNodeAssistant(
  seq: seq,
  type: 'assistant/message',
  text: text,
  turnEnd: true,
);

ChatNodeThink _think(int seq, String text) =>
    ChatNodeThink(seq: seq, type: 'assistant/reasoning', text: text);

/// 内存版 UiPrefsStore:widget 测试在 fake-async zone 里跑不了真文件 IO
/// (await 永不完成),这里只覆盖偏好 getter + 通知。
class _FakePrefs extends UiPrefsStore {
  _FakePrefs(this._aux);
  bool _aux;
  @override
  bool get selectAuxiliary => _aux;
  void flip(bool value) {
    _aux = value;
    notifyListeners();
  }
}

/// 气泡内 SelectableText 是否处于「已选中文本」态(长按后 EditableText 的
/// selection 不再折叠)—— 长按文本选择是否真的生效的稳定信号。
bool _hasTextSelection(WidgetTester tester) => tester
    .widgetList<EditableText>(find.byType(EditableText))
    .any((e) => !e.controller.selection.isCollapsed);

/// 多选激活态内容被 IgnorePointer 包住 → tester.tap(finder) 会报「未命中
/// 目标」警告;改用中心点直接点击(opaque 外壳命中照旧,语义等价)。
Future<void> _tapAtCenter(WidgetTester tester, Finder finder) =>
    tester.tapAt(tester.getCenter(finder, warnIfMissed: false));

ChatNodeTool _tool(int seq) => ChatNodeTool(
  seq: seq,
  type: 'tool/call',
  toolName: 'bash',
  input: <String, dynamic>{'cmd': 'ls -la'},
  output: 'ok',
  status: ToolStatus.success,
);

void main() {
  // -------------------------------------------------------------------------
  // 选择文本合成
  // -------------------------------------------------------------------------
  group('选择文本合成', () {
    test('selectableTextOf:用户/助手恒可选,think/tool 由 includeAuxiliary 门控', () {
      expect(selectableTextOf(_user(1, '甲'), includeAuxiliary: false), '甲');
      expect(selectableTextOf(_assistant(2, '乙'), includeAuxiliary: false), '乙');
      expect(selectableTextOf(_think(3, '思'), includeAuxiliary: false), isNull);
      expect(selectableTextOf(_think(3, '思'), includeAuxiliary: true), '思');
      expect(selectableTextOf(_tool(4), includeAuxiliary: false), isNull);
      expect(
        selectableTextOf(_tool(4), includeAuxiliary: true),
        contains('bash'),
      );
      // 空白正文不算可选中(避免勾中一个复制不到的气泡)。
      expect(
        selectableTextOf(
          const ChatNodeUser(seq: 5, type: 'user/message', text: '   '),
          includeAuxiliary: false,
        ),
        isNull,
      );
      // 未知/未支持的节点类型不可选。
      expect(
        selectableTextOf(
          const ChatNodeUnknown(seq: 6, type: 'mystery/x', data: {'a': 1}),
          includeAuxiliary: true,
        ),
        isNull,
      );
    });

    test('composeSelectionText:按节点顺序拼接、空行分隔、跳过未选/不可选', () {
      final nodes = <ChatNode>[
        _user(1, '甲'),
        _think(2, '思'),
        _assistant(3, '乙'),
      ];
      final keys = <String>{
        nodeSelectionKey(nodes[0]),
        nodeSelectionKey(nodes[2]),
      };
      // 顺序 = 节点顺序,与选择先后无关。
      expect(
        composeSelectionText(nodes, keys, includeAuxiliary: false),
        '甲\n\n乙',
      );
      final reversed = <String>{
        nodeSelectionKey(nodes[2]),
        nodeSelectionKey(nodes[0]),
      };
      expect(
        composeSelectionText(nodes, reversed, includeAuxiliary: false),
        '甲\n\n乙',
      );
      // 辅助内容未开关:勾了 think 也拼不出东西(且不会拼出错位空行)。
      expect(
        composeSelectionText(
          nodes,
          <String>{nodeSelectionKey(nodes[1])},
          includeAuxiliary: false,
        ),
        '',
      );
      expect(
        composeSelectionText(
          nodes,
          <String>{nodeSelectionKey(nodes[1])},
          includeAuxiliary: true,
        ),
        '思',
      );
      // 空选择集 → 空串。
      expect(
        composeSelectionText(nodes, const <String>{}, includeAuxiliary: true),
        '',
      );
      // 全选(含辅助)→ 三段依序空行分隔。
      expect(
        composeSelectionText(
          nodes,
          nodes.map(nodeSelectionKey).toSet(),
          includeAuxiliary: true,
        ),
        '甲\n\n思\n\n乙',
      );
    });

    test('tool 文本提取:名称 + input/output(map 走缩进 JSON)+ error', () {
      final tool = ChatNodeTool(
        seq: 1,
        type: 'tool/call',
        toolName: 'bash',
        input: <String, dynamic>{'cmd': 'ls'},
        output: 'done',
        error: 'warn',
        status: ToolStatus.success,
      );
      expect(
        selectableTextOf(tool, includeAuxiliary: true),
        'bash\n{\n  "cmd": "ls"\n}\ndone\nwarn',
      );
      // List input 同样缩进 JSON;数字输出 toString。
      final listTool = ChatNodeTool(
        seq: 2,
        type: 'tool/call',
        toolName: 'x',
        input: <dynamic>[1, 2],
        output: 42,
        status: ToolStatus.success,
      );
      expect(
        selectableTextOf(listTool, includeAuxiliary: true),
        'x\n[\n  1,\n  2\n]\n42',
      );
      // 只有名称也没有 error 时不留尾随换行。
      final bare = ChatNodeTool(
        seq: 3,
        type: 'tool/call',
        toolName: 'noop',
        status: ToolStatus.success,
      );
      expect(selectableTextOf(bare, includeAuxiliary: true), 'noop');
    });
  });

  // -------------------------------------------------------------------------
  // controller 行为
  // -------------------------------------------------------------------------
  group('controller 行为', () {
    test('begin:进入多选并只选中该节点;不可选中节点 no-op', () {
      final c = MessageSelectionController();
      addTearDown(c.dispose);
      final user = _user(1, '甲');
      expect(c.active, isFalse);
      expect(c.count, 0);
      expect(c.selectedKeys, isEmpty);
      c.begin(user);
      expect(c.active, isTrue);
      expect(c.count, 1);
      expect(c.isSelected(user), isTrue);
      expect(c.selectedKeys, <String>{nodeSelectionKey(user)});
      expect(c.canSelect(user), isTrue);
      // 长按不可选中节点(空白正文)= 不进入多选。
      final blank = const ChatNodeUser(seq: 2, type: 'user/message', text: ' ');
      c.exit();
      c.begin(blank);
      expect(c.active, isFalse);
      expect(c.count, 0);
      expect(c.canSelect(blank), isFalse);
    });

    test('begin 重置既有选择(长按语义 = 只选这一个)', () {
      final c = MessageSelectionController();
      addTearDown(c.dispose);
      final a = _user(1, '甲');
      final b = _user(2, '乙');
      c.begin(a);
      c.toggle(b);
      expect(c.count, 2);
      c.begin(b);
      expect(c.count, 1);
      expect(c.isSelected(a), isFalse);
      expect(c.isSelected(b), isTrue);
    });

    test('toggle 仅在激活态生效;重复 toggle 取消;clear/exit 语义', () {
      final c = MessageSelectionController();
      addTearDown(c.dispose);
      final a = _user(1, '甲');
      final b = _assistant(2, '乙');
      c.toggle(a); // 未激活 → no-op
      expect(c.active, isFalse);
      expect(c.count, 0);
      c.enter();
      expect(c.active, isTrue);
      expect(c.count, 0);
      c.toggle(a);
      c.toggle(b);
      expect(c.count, 2);
      expect(c.selectedKeys, <String>{
        nodeSelectionKey(a),
        nodeSelectionKey(b),
      });
      c.toggle(b);
      expect(c.count, 1);
      expect(c.isSelected(b), isFalse);
      c.clear(); // 保持多选模式,只清选择
      expect(c.active, isTrue);
      expect(c.count, 0);
      c.enter(); // 已激活:no-op
      expect(c.active, isTrue);
      c.exit();
      expect(c.active, isFalse);
      expect(c.count, 0);
    });

    test('辅助内容开关:think/tool 可选中性随之翻转,关闭时摘掉已选项', () async {
      final dir = await Directory.systemTemp.createTemp('sel-prefs');
      addTearDown(() => dir.delete(recursive: true));
      final prefs = UiPrefsStore(overridePath: '${dir.path}/ui-prefs.json');
      await prefs.setSelectAuxiliary(true);
      final c = MessageSelectionController(prefs: prefs);
      addTearDown(c.dispose);
      final think = _think(3, '思');
      expect(c.includeAuxiliary, isTrue);
      expect(c.canSelect(think), isTrue);
      c.begin(think);
      expect(c.count, 1);
      // 关掉开关:已勾中的辅助项被摘除(避免「勾着却复制不到」)。
      await prefs.setSelectAuxiliary(false);
      expect(c.includeAuxiliary, isFalse);
      expect(c.canSelect(think), isFalse);
      expect(c.count, 0);
      expect(c.active, isTrue); // 多选模式本身保留
    });

    test('缺 prefs 时 includeAuxiliary 恒 false(辅助内容不可选)', () {
      final c = MessageSelectionController();
      addTearDown(c.dispose);
      expect(c.includeAuxiliary, isFalse);
      expect(c.canSelect(_think(1, '思')), isFalse);
      expect(c.canSelect(_user(2, '甲')), isTrue);
    });
  });

  // -------------------------------------------------------------------------
  // 多选渲染层
  // -------------------------------------------------------------------------
  group('多选渲染层', () {
    testWidgets('selection 为 null:零行为变化(长按不产生勾选/描边)', (tester) async {
      final nodes = <ChatNode>[_user(1, '普通气泡')];
      await tester.pumpWidget(_wrap(ChatNodeList(nodes: nodes)));
      await tester.longPress(find.text('普通气泡'));
      await tester.pump();
      // 长按只做文本选择(气泡内 SelectableText 的原有语义),不产生勾选。
      expect(_hasTextSelection(tester), isTrue);
      expect(find.byKey(const ValueKey('node-check-1')), findsNothing);
      expect(find.byKey(const ValueKey('node-selected-1')), findsNothing);
      expect(find.text('普通气泡'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 900));
    });

    testWidgets('未激活时点按不进入多选(点按语义仍归气泡内部)', (tester) async {
      final selection = MessageSelectionController();
      addTearDown(selection.dispose);
      final user = _user(1, '点我看结果');
      await tester.pumpWidget(
        _wrap(ChatNodeList(nodes: <ChatNode>[user], selection: selection)),
      );
      await tester.tap(find.text('点我看结果'));
      await tester.pump();
      expect(selection.active, isFalse);
      expect(selection.count, 0);
      expect(find.byKey(const ValueKey('node-check-1')), findsNothing);
    });

    testWidgets('长按气泡正文进入文本选择(R3),且不改动多选态(R4 无长按入口)', (tester) async {
      final selection = MessageSelectionController();
      addTearDown(selection.dispose);
      final reply = _assistant(1, '可以被长按选中的正文');
      await tester.pumpWidget(
        _wrap(ChatNodeList(nodes: <ChatNode>[reply], selection: selection)),
      );
      expect(find.byType(SelectableText), findsOneWidget);
      expect(_hasTextSelection(tester), isFalse);
      // 气泡外壳不挂任何长按识别器 → 长按落回 markdown 的 SelectableText。
      await tester.longPress(find.text('可以被长按选中的正文'));
      await tester.pump();
      expect(_hasTextSelection(tester), isTrue); // 真的选中了文本
      expect(selection.active, isFalse); // 且没有进入多选
      expect(selection.count, 0);
      expect(find.byKey(const ValueKey('node-check-1')), findsNothing);
      expect(find.byKey(const ValueKey('node-selected-1')), findsNothing);
      await tester.pump(const Duration(milliseconds: 900));
    });

    testWidgets('未激活的长按不改 selection(回归:外壳不得抢占长按)', (tester) async {
      final selection = MessageSelectionController();
      addTearDown(selection.dispose);
      final user = _user(1, '第一条');
      final reply = _assistant(2, '第二条');
      await tester.pumpWidget(
        _wrap(
          ChatNodeList(nodes: <ChatNode>[user, reply], selection: selection),
        ),
      );
      for (final f in <Finder>[find.text('第一条'), find.text('第二条')]) {
        await tester.longPress(f);
        await tester.pump();
        expect(selection.active, isFalse);
        expect(selection.count, 0);
        expect(find.byKey(const ValueKey('node-check-1')), findsNothing);
        expect(find.byKey(const ValueKey('node-check-2')), findsNothing);
      }
      await tester.pump(const Duration(milliseconds: 900));
    });

    testWidgets('工具栏 enter() 后点按气泡勾选 / 追加 / 取消', (tester) async {
      final selection = MessageSelectionController();
      addTearDown(selection.dispose);
      final user = _user(1, '第一条');
      final reply = _assistant(2, '第二条');
      await tester.pumpWidget(
        _wrap(
          ChatNodeList(nodes: <ChatNode>[user, reply], selection: selection),
        ),
      );
      // 多选入口 = 工具栏「更多 → 多选」(MessageSelectionController.enter),
      // 气泡上不再有长按入口。
      selection.enter();
      await tester.pump();
      expect(selection.active, isTrue);
      expect(selection.count, 0);
      // 点按第一个气泡 → 勾选(描边 + 右上角圆形 ✓)。
      await _tapAtCenter(tester, find.text('第一条'));
      await tester.pump();
      expect(selection.count, 1);
      expect(selection.isSelected(user), isTrue);
      expect(find.byKey(const ValueKey('node-selected-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('node-check-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('node-check-2')), findsNothing);
      // 点按第二个气泡 → 追加选中。
      await _tapAtCenter(tester, find.text('第二条'));
      await tester.pump();
      expect(selection.count, 2);
      expect(selection.isSelected(reply), isTrue);
      expect(find.byKey(const ValueKey('node-check-2')), findsOneWidget);
      // 再点一次 → 取消该气泡。
      await _tapAtCenter(tester, find.text('第二条'));
      await tester.pump();
      expect(selection.count, 1);
      expect(selection.isSelected(reply), isFalse);
      expect(find.byKey(const ValueKey('node-check-2')), findsNothing);
      expect(find.byKey(const ValueKey('node-check-1')), findsOneWidget);
      // 多选激活时正文退回不可选:点按语义唯一(勾选),不给文本选择搅局。
      expect(find.byType(SelectableText), findsNothing);
    });

    testWidgets('不可选中节点(think 未开关)无勾选且长按/点按不改变选择态', (tester) async {
      final selection = MessageSelectionController();
      addTearDown(selection.dispose);
      final think = _think(3, '思考正文');
      await tester.pumpWidget(
        _wrap(ChatNodeList(nodes: <ChatNode>[think], selection: selection)),
      );
      // 点按仍是原本的开合手柄语义(未被多选吞掉)。
      await tester.tap(find.text('思考过程'));
      await tester.pump();
      expect(find.text('思考正文'), findsOneWidget);
      expect(selection.active, isFalse);
      // 长按(不可选中):不进多选、无勾选 —— 手势仍归标题行自己。
      await tester.longPress(find.text('思考过程'));
      await tester.pump();
      expect(selection.active, isFalse);
      expect(selection.count, 0);
      expect(find.byKey(const ValueKey('node-check-3')), findsNothing);
      expect(find.byKey(const ValueKey('node-selected-3')), findsNothing);
    });

    testWidgets('辅助开关打开:enter() 后点按 think / tool 卡真正勾选与取消', (tester) async {
      // 真实 UiPrefsStore(临时文件):真文件 IO 必须在 runAsync 里跑 ——
      // testWidgets 的 fake-async zone 里 await 真 IO 永不完成。
      final selection = await tester.runAsync(() async {
        final dir = await Directory.systemTemp.createTemp('sel-aux');
        addTearDown(() => dir.deleteSync(recursive: true));
        final store = UiPrefsStore(overridePath: '${dir.path}/ui-prefs.json');
        await store.setSelectAuxiliary(true);
        return MessageSelectionController(prefs: store);
      });
      addTearDown(selection!.dispose);
      final think = _think(4, '思考正文');
      final tool = _tool(5);
      await tester.pumpWidget(
        _wrap(
          ChatNodeList(nodes: <ChatNode>[think, tool], selection: selection),
        ),
      );
      expect(selection.canSelect(think), isTrue);
      expect(selection.canSelect(tool), isTrue);
      selection.enter();
      await tester.pump();
      // think:点标题行 → 勾选(卡片自身 InkWell 在多选态让位给外壳)。
      await _tapAtCenter(tester, find.text('思考过程'));
      await tester.pump();
      expect(selection.count, 1);
      expect(selection.isSelected(think), isTrue);
      expect(find.byKey(const ValueKey('node-selected-4')), findsOneWidget);
      expect(find.byKey(const ValueKey('node-check-4')), findsOneWidget);
      // 再点一次 → 取消勾选。
      await _tapAtCenter(tester, find.text('思考过程'));
      await tester.pump();
      expect(selection.count, 0);
      expect(find.byKey(const ValueKey('node-check-4')), findsNothing);
      expect(find.byKey(const ValueKey('node-selected-4')), findsNothing);
      // tool:点工具卡标题 → 勾选。
      await _tapAtCenter(tester, find.text('终端命令 · bash'));
      await tester.pump();
      expect(selection.count, 1);
      expect(selection.isSelected(tool), isTrue);
      expect(find.byKey(const ValueKey('node-check-5')), findsOneWidget);
    });

    testWidgets('退出多选后内层交互恢复(工具卡可展开)', (tester) async {
      // 工具卡要先「可选中」(辅助开关打开)才有多选壳可退出。
      final prefs = _FakePrefs(true);
      final selection = MessageSelectionController(prefs: prefs);
      addTearDown(selection.dispose);
      final tool = _tool(7);
      await tester.pumpWidget(
        _wrap(ChatNodeList(nodes: <ChatNode>[tool], selection: selection)),
      );
      selection.enter();
      await tester.pump();
      // 多选态:点卡 = 勾选,内层 InkWell 让位 → 不展开详情。
      await _tapAtCenter(tester, find.text('终端命令 · bash'));
      await tester.pump();
      expect(selection.isSelected(tool), isTrue);
      expect(find.text('输入'), findsNothing);
      // 退出多选 → 内层交互恢复,点标题行照旧展开。
      selection.exit();
      await tester.pump();
      await tester.tap(find.text('终端命令 · bash'));
      await tester.pump();
      expect(find.text('输入'), findsOneWidget);
      expect(find.text('输出'), findsOneWidget);
    });

    testWidgets('辅助开关关闭:think/tool 不可选,点按不改 count', (tester) async {
      final prefs = _FakePrefs(false);
      final selection = MessageSelectionController(prefs: prefs);
      addTearDown(selection.dispose);
      final think = _think(8, '思考正文');
      final tool = _tool(9);
      await tester.pumpWidget(
        _wrap(
          ChatNodeList(nodes: <ChatNode>[think, tool], selection: selection),
        ),
      );
      expect(selection.canSelect(think), isFalse);
      expect(selection.canSelect(tool), isFalse);
      selection.enter();
      await tester.pump();
      // 不可选中 → 不包外壳:点按落回卡片自身语义(think 展开),不入多选。
      await tester.tap(find.text('思考过程'));
      await tester.pump();
      expect(find.text('思考正文'), findsOneWidget);
      expect(selection.count, 0);
      expect(find.byKey(const ValueKey('node-check-8')), findsNothing);
      await tester.tap(find.text('终端命令 · bash'));
      await tester.pump();
      expect(selection.count, 0);
      expect(find.byKey(const ValueKey('node-check-9')), findsNothing);
    });
  });
}
