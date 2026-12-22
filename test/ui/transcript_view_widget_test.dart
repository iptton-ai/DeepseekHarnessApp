// ChatNodeList 工作步骤展示(transcript_view)widget 验收:整轮控件
// 「已完成，用时 X」、收起只看结论、展开出二级组、四档差异。
// 偏好源注入本地 fake(不碰真 HOME/全局单例)。
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/event_nodes.dart';
import 'package:singleman/sessions/transcript_view.dart';
import 'package:singleman/ui/node_widgets.dart';

/// 本地偏好 fake:测试内直接改 mode 并广播(模拟设置页切换即时生效)。
class _FakePrefs extends ChangeNotifier implements TranscriptViewPrefs {
  _FakePrefs(this._mode);
  TranscriptViewMode _mode;
  @override
  TranscriptViewMode get transcriptView => _mode;

  void set(TranscriptViewMode mode) {
    _mode = mode;
    notifyListeners();
  }
}

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(
    body: Center(child: SizedBox(width: 360, height: 640, child: child)),
  ),
);

/// 已结束轮:用户 → 思考 → 工具 → 轮末回复(耗时 65s)。
List<ChatNode> settledTurn() => <ChatNode>[
  ChatNodeUser(seq: 1, type: 'user/message', text: '帮我读一下'),
  ChatNodeThink(
    seq: 2,
    type: 'assistant/chunk/reasoning',
    text: '先看目录结构\n再读文件内容',
  ),
  ChatNodeTool(
    seq: 3,
    type: 'tool/call',
    toolName: 'read',
    status: ToolStatus.success,
  ),
  ChatNodeAssistant(
    seq: 4,
    type: 'assistant/message',
    text: '读完了',
    turnEnd: true,
    runMs: 65000,
  ),
];

void main() {
  testWidgets('detailed(默认档):收起态只见输入+「已完成，用时」+结论', (tester) async {
    final prefs = _FakePrefs(TranscriptViewMode.detailed);
    await tester.pumpWidget(
      _wrap(ChatNodeList(nodes: settledTurn(), transcriptPrefs: prefs)),
    );
    // 整轮控件:耗时 65s → 「已完成，用时 1分5秒」。
    expect(find.text('已完成，用时 1分5秒'), findsOneWidget);
    // 控件在用户消息**下方**(web:整轮控件位于该轮起始输入之后)。
    expect(
      tester.getTopLeft(find.text('帮我读一下')).dy,
      lessThan(tester.getTopLeft(find.text('已完成，用时 1分5秒')).dy),
    );
    // 过程(思考/工具)全部收起不可见;结论可见。
    expect(find.byKey(const ValueKey('tool-card-3')), findsNothing);
    expect(find.text('思考过程'), findsNothing);
    expect(find.text('读完了'), findsOneWidget);
    // 点控件展开:二级组卡出现(类别摘要),组正文初始收起。
    await tester.tap(find.text('已完成，用时 1分5秒'));
    await tester.pump();
    expect(find.text('思考、读取文件'), findsOneWidget);
    expect(find.text('2 步'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('tool-card-3')),
      findsNothing,
      reason: '组正文初始收起',
    );
    await tester.tap(find.text('思考、读取文件'));
    await tester.pump();
    expect(find.byKey(const ValueKey('tool-card-3')), findsOneWidget);
  });

  testWidgets('再次点控件收回:组与过程重新隐藏(web 手动开合)', (tester) async {
    final prefs = _FakePrefs(TranscriptViewMode.detailed);
    await tester.pumpWidget(
      _wrap(ChatNodeList(nodes: settledTurn(), transcriptPrefs: prefs)),
    );
    await tester.tap(find.text('已完成，用时 1分5秒'));
    await tester.pump();
    expect(find.text('思考、读取文件'), findsOneWidget);
    await tester.tap(find.text('已完成，用时 1分5秒'));
    await tester.pump();
    expect(find.text('思考、读取文件'), findsNothing);
    expect(find.byKey(const ValueKey('tool-card-3')), findsNothing);
    expect(find.text('读完了'), findsOneWidget, reason: '回复不参与折叠');
  });

  testWidgets('verbose(完全展开):控件为不可点抬头,过程行直显', (tester) async {
    final prefs = _FakePrefs(TranscriptViewMode.verbose);
    await tester.pumpWidget(
      _wrap(ChatNodeList(nodes: settledTurn(), transcriptPrefs: prefs)),
    );
    expect(find.text('已完成，用时 1分5秒'), findsOneWidget);
    expect(find.text('思考过程'), findsOneWidget);
    expect(find.byKey(const ValueKey('tool-card-3')), findsOneWidget);
  });

  testWidgets('用户停止轮:控件显示「已停止」且不可点,过程保留可见', (tester) async {
    final prefs = _FakePrefs(TranscriptViewMode.detailed);
    final nodes = <ChatNode>[
      ChatNodeUser(seq: 1, type: 'user/message', text: '停一下前跑个工具'),
      ChatNodeTool(
        seq: 2,
        type: 'tool/call',
        toolName: 'bash',
        status: ToolStatus.interrupted,
      ),
      const ChatNodeNotice(
        seq: 3,
        type: 'turn/end',
        title: '已停止',
        icon: 'stop',
      ),
    ];
    await tester.pumpWidget(
      _wrap(ChatNodeList(nodes: nodes, transcriptPrefs: prefs)),
    );
    // 整轮控件显示「已停止」;轮末提示行(同文案)并存,用 key 定位控件标签。
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('turn-control-label')))
          .data,
      '已停止',
    );
    // 不可整轮折叠,但过程仍按二级组呈现(组级开合保留,web 同规):
    // 组头 = 类别摘要,展开组才见工具卡。
    await tester.tap(find.text('终端命令'));
    await tester.pump();
    expect(find.byKey(const ValueKey('tool-card-2')), findsOneWidget);
  });

  testWidgets('compact:进行中轮收进组卡,组头只有活动文案无实时明细', (tester) async {
    final prefs = _FakePrefs(TranscriptViewMode.compact);
    final nodes = <ChatNode>[
      ChatNodeUser(seq: 1, type: 'user/message', text: '开始吧'),
      ChatNodeThink(
        seq: 2,
        type: 'assistant/chunk/reasoning',
        text: '正在推理的最后一行',
        streaming: true,
      ),
    ];
    await tester.pumpWidget(
      _wrap(ChatNodeList(nodes: nodes, transcriptPrefs: prefs)),
    );
    // 进行中:无整轮控件,二级组头 = 静态活动文案(liveProcessDetail=false)。
    expect(find.textContaining('已完成'), findsNothing);
    expect(find.text('思考中…'), findsOneWidget);
    expect(find.text('正在推理的最后一行'), findsNothing);
    await tester.tap(find.text('思考中…'));
    await tester.pump();
    expect(find.text('正在推理的最后一行'), findsOneWidget);
  });

  testWidgets('standard:进行中轮收组且组头跑马灯显示实时明细', (tester) async {
    final prefs = _FakePrefs(TranscriptViewMode.standard);
    final nodes = <ChatNode>[
      ChatNodeUser(seq: 1, type: 'user/message', text: '开始吧'),
      ChatNodeThink(
        seq: 2,
        type: 'assistant/chunk/reasoning',
        text: '正在推理的最后一行',
        streaming: true,
      ),
    ];
    await tester.pumpWidget(
      _wrap(ChatNodeList(nodes: nodes, transcriptPrefs: prefs)),
    );
    expect(find.text('正在推理的最后一行'), findsOneWidget);
    expect(find.text('思考中…'), findsNothing);
  });

  testWidgets('detailed:进行中轮平铺(流式 think 块直显,不成组无控件)', (tester) async {
    final prefs = _FakePrefs(TranscriptViewMode.detailed);
    final nodes = <ChatNode>[
      ChatNodeUser(seq: 1, type: 'user/message', text: '开始吧'),
      ChatNodeThink(
        seq: 2,
        type: 'assistant/chunk/reasoning',
        text: '正在推理的最后一行',
        streaming: true,
      ),
    ];
    await tester.pumpWidget(
      _wrap(ChatNodeList(nodes: nodes, transcriptPrefs: prefs)),
    );
    expect(find.text('正在推理的最后一行'), findsOneWidget);
    expect(find.textContaining('已完成'), findsNothing);
  });

  testWidgets('轮闭合瞬间:进行中平铺自动转为收起控件(初始收起)', (tester) async {
    final prefs = _FakePrefs(TranscriptViewMode.detailed);
    final live = <ChatNode>[
      ChatNodeUser(seq: 1, type: 'user/message', text: '开始吧'),
      ChatNodeThink(
        seq: 2,
        type: 'assistant/chunk/reasoning',
        text: '推理中',
        streaming: true,
      ),
    ];
    await tester.pumpWidget(
      _wrap(ChatNodeList(nodes: live, transcriptPrefs: prefs)),
    );
    expect(find.text('推理中'), findsOneWidget);
    // 轮闭合:同会话节点流推进(vm 新列表)→ 控件出现、过程收起。
    final settled = <ChatNode>[
      ChatNodeUser(seq: 1, type: 'user/message', text: '开始吧'),
      ChatNodeThink(seq: 2, type: 'assistant/chunk/reasoning', text: '推理中'),
      ChatNodeAssistant(
        seq: 3,
        type: 'assistant/message',
        text: '做完了',
        turnEnd: true,
        runMs: 1200,
      ),
    ];
    await tester.pumpWidget(
      _wrap(ChatNodeList(nodes: settled, transcriptPrefs: prefs)),
    );
    await tester.pump();
    expect(find.text('已完成，用时 1秒'), findsOneWidget);
    expect(find.text('推理中'), findsNothing);
    expect(find.text('做完了'), findsOneWidget);
  });
}
