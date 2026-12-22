// TranscriptView — 工作步骤展示(dsh web ui-chat.transcriptView 四档对齐)
// 三层模型验收:整轮控件(折叠资格/终态标签依据/时长)+二级组+平铺;
// 策略表逐字对齐 web POLICIES;legacy 存档值映射。
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/event_nodes.dart';
import 'package:singleman/sessions/transcript_view.dart';

void main() {
  // ── 策略表(web POLICIES 逐字对齐)────────────────────────
  group('策略表', () {
    test('compact:全程收组、无实时明细、无定稿预览、提供整轮折叠', () {
      final p = TranscriptViewPolicy.of(TranscriptViewMode.compact);
      expect(p.foldCompletedTurns, isTrue);
      expect(p.stepGrouping, ProcessGrouping.collapsed);
      expect(p.liveProcessDetail, isFalse);
      expect(p.settledReasoningPreview, isFalse);
      expect(p.foldsWholeTurn, isTrue);
    });
    test('standard:全程收组、有实时明细、有定稿预览、提供整轮折叠', () {
      final p = TranscriptViewPolicy.of(TranscriptViewMode.standard);
      expect(p.stepGrouping, ProcessGrouping.collapsed);
      expect(p.liveProcessDetail, isTrue);
      expect(p.settledReasoningPreview, isTrue);
      expect(p.foldsWholeTurn, isTrue);
    });
    test('detailed:仅定稿轮收组、有实时明细、有定稿预览、提供整轮折叠', () {
      final p = TranscriptViewPolicy.of(TranscriptViewMode.detailed);
      expect(p.stepGrouping, ProcessGrouping.history);
      expect(p.liveProcessDetail, isTrue);
      expect(p.settledReasoningPreview, isTrue);
      expect(p.foldsWholeTurn, isTrue);
    });
    test('verbose:从不收组、不提供整轮折叠(仅状态抬头)', () {
      final p = TranscriptViewPolicy.of(TranscriptViewMode.verbose);
      expect(p.foldCompletedTurns, isFalse);
      expect(p.stepGrouping, ProcessGrouping.none);
      expect(p.liveProcessDetail, isFalse);
      expect(p.settledReasoningPreview, isTrue);
      expect(p.foldsWholeTurn, isFalse);
    });
    test('存档名映射:legacy normal/expanded 与未知值都读作 detailed', () {
      expect(transcriptViewModeOfName('normal'), TranscriptViewMode.detailed);
      expect(transcriptViewModeOfName('expanded'), TranscriptViewMode.detailed);
      expect(transcriptViewModeOfName('junk'), TranscriptViewMode.detailed);
      expect(transcriptViewModeOfName(null), TranscriptViewMode.detailed);
      expect(transcriptViewModeOfName('compact'), TranscriptViewMode.compact);
    });
  });

  // ── 节点脚手架 ────────────────────────────────────────────
  ChatNodeUser user(int seq, {bool steering = false}) => ChatNodeUser(
    seq: seq,
    type: 'user/message',
    text: '请求 $seq',
    steering: steering,
  );

  ChatNodeThink think(int seq, {bool streaming = false}) => ChatNodeThink(
    seq: seq,
    type: 'assistant/chunk/reasoning',
    text: '思考 $seq',
    streaming: streaming,
  );

  ChatNodeTool tool(int seq, {ToolStatus status = ToolStatus.success}) =>
      ChatNodeTool(
        seq: seq,
        type: 'tool/call',
        toolName: 'read',
        status: status,
      );

  ChatNodeAssistant reply(
    int seq, {
    bool turnEnd = false,
    bool streaming = false,
    double? runMs,
  }) => ChatNodeAssistant(
    seq: seq,
    type: 'assistant/message',
    text: '回复 $seq',
    turnEnd: turnEnd,
    streaming: streaming,
    runMs: runMs,
  );

  List<int> groupSeqs(ChatDisplayItem item) =>
      (item as ProcessGroupDisplayItem).members.map((m) => m.seq).toList();

  List<int> singleSeqs(List<ChatDisplayItem> items) => [
    for (final it in items.whereType<SingleNodeDisplayItem>()) it.node.seq,
  ];

  /// 已结束轮脚手架:用户 → 思考 → 工具 → 轮末回复(带耗时)。
  final settledTurn = <ChatNode>[
    user(1),
    think(2),
    tool(3),
    reply(4, turnEnd: true, runMs: 65000),
  ];

  TurnControlItem controlOf(List<ChatDisplayItem> items) =>
      items.whereType<TurnControlItem>().single;

  group('整轮控件与折叠(默认 detailed)', () {
    test('已闭合轮:控件行出现且可折叠;收起态过程隐藏、回复可见', () {
      final items = buildChatDisplayItems(
        settledTurn,
        TranscriptViewPolicy.of(TranscriptViewMode.detailed),
      );
      final control = controlOf(items);
      expect(control.interactive, isTrue);
      expect(control.anchorSeq, 2, reason: '锚点 = 首过程节点 seq');
      expect(control.analysis.durationMs, 65000);
      // 收起态(默认):过程节点不出现,输入/回复原位 —— 用户只看到结论。
      expect(singleSeqs(items), [1, 4]);
      expect(items.whereType<ProcessGroupDisplayItem>(), isEmpty);
    });

    test('展开(openTurnFolds 含锚点):二级组出现,输入/回复仍在原位', () {
      final policy = TranscriptViewPolicy.of(TranscriptViewMode.detailed);
      final items = buildChatDisplayItems(
        settledTurn,
        policy,
        openTurnFolds: {2},
      );
      final groups = items.whereType<ProcessGroupDisplayItem>().toList();
      expect(groups, hasLength(1));
      expect(groupSeqs(groups.single), [2, 3]);
      expect(singleSeqs(items), [1, 4]);
    });

    test('折叠范围含 todo/工作流/重试;重试拆二级组但同属折叠范围', () {
      final policy = TranscriptViewPolicy.of(TranscriptViewMode.detailed);
      final nodes = <ChatNode>[
        user(1),
        think(2),
        ChatNodeTodo(seq: 3, type: 'todo/write', items: const []),
        ChatNodeRetry(seq: 4, type: 'llm/retry'),
        tool(5),
        reply(6, turnEnd: true),
      ];
      final collapsed = buildChatDisplayItems(nodes, policy);
      expect(
        collapsed.whereType<ProcessGroupDisplayItem>(),
        isEmpty,
        reason: '收起态无组',
      );
      expect(singleSeqs(collapsed), [1, 6], reason: 'todo/重试同属折叠范围被隐藏');

      final expanded = buildChatDisplayItems(nodes, policy, openTurnFolds: {2});
      final groups = expanded.whereType<ProcessGroupDisplayItem>().toList();
      expect(groupSeqs(groups[0]), [2, 3], reason: '重试拆组:前段含 todo');
      expect(groupSeqs(groups[1]), [5]);
      expect(singleSeqs(expanded), [1, 4, 6], reason: '重试行展开态平铺可见');
    });

    test('verbose:控件显示但不可折叠,过程行平铺直显', () {
      final items = buildChatDisplayItems(
        settledTurn,
        TranscriptViewPolicy.of(TranscriptViewMode.verbose),
      );
      final control = controlOf(items);
      expect(control.interactive, isFalse);
      expect(singleSeqs(items), [1, 2, 3, 4], reason: '完全展开逐节点直显');
      expect(items.whereType<ProcessGroupDisplayItem>(), isEmpty);
    });

    test('纯问答窗口(无过程):无控件,逐节点平铺', () {
      final items = buildChatDisplayItems([
        user(1),
        reply(2),
      ], TranscriptViewPolicy.of(TranscriptViewMode.detailed));
      expect(items.whereType<TurnControlItem>(), isEmpty);
      expect(items, hasLength(2));
    });

    test('控件落位在开场输入之后(首个过程证据前),不跑用户消息上面', () {
      final items = buildChatDisplayItems(
        settledTurn,
        TranscriptViewPolicy.of(TranscriptViewMode.detailed),
      );
      // 期望顺序:user(1) → 控件(锚 2) → 回复(4);过程隐藏。
      expect(items, hasLength(3));
      expect(items[0], isA<SingleNodeDisplayItem>());
      expect((items[0] as SingleNodeDisplayItem).node.seq, 1);
      expect(items[1], isA<TurnControlItem>());
      expect((items[1] as TurnControlItem).anchorSeq, 2);
      expect(items[2], isA<SingleNodeDisplayItem>());
      expect((items[2] as SingleNodeDisplayItem).node.seq, 4);
    });

    test('普通上下文注入行不显示(所有模式);含工具记录的上下文保留', () {
      final policy = TranscriptViewPolicy.of(TranscriptViewMode.detailed);
      final nodes = <ChatNode>[
        user(1),
        ChatNodeContextRow(
          seq: 2,
          type: 'user/message',
          provenanceLabel: 'skill-invocation',
          text: '普通注入',
        ),
        ChatNodeContextRow(
          seq: 3,
          type: 'user/message',
          provenanceLabel: 'AGENTS.md',
          hasRecords: true,
          text: '携带记录',
        ),
        tool(4),
        reply(5, turnEnd: true),
      ];
      final items = buildChatDisplayItems(nodes, policy);
      final seqs = singleSeqs(items);
      expect(seqs, contains(3), reason: '含工具添加/移除记录的上下文可见');
      expect(seqs, isNot(contains(2)), reason: '普通注入行 web Chat 不显示');
      expect(seqs.first, 1, reason: '隐藏行不改变控件落位:user 仍在最前');
    });
  });

  group('折叠资格(web turnProcessAlwaysOpen / hasInterleavedInput)', () {
    test('处理失败轮(error 节点):控件显示但不可折叠,过程按组保留', () {
      final policy = TranscriptViewPolicy.of(TranscriptViewMode.detailed);
      final nodes = <ChatNode>[
        user(1),
        tool(2),
        ChatNodeError(seq: 3, type: 'turn/end', message: 'boom'),
      ];
      final items = buildChatDisplayItems(nodes, policy);
      final control = controlOf(items);
      expect(control.interactive, isFalse);
      expect(control.analysis.endKind, TurnEndKind.failed);
      expect(
        items.whereType<ProcessGroupDisplayItem>(),
        hasLength(1),
        reason: '过程内容保持,保留组级开合',
      );
    });

    test('用户停止轮(turn/end 提示 stop):已停止,不可折叠', () {
      final policy = TranscriptViewPolicy.of(TranscriptViewMode.detailed);
      final nodes = <ChatNode>[
        user(1),
        tool(2, status: ToolStatus.interrupted),
        ChatNodeNotice(seq: 3, type: 'turn/end', title: '已停止', icon: 'stop'),
      ];
      final items = buildChatDisplayItems(nodes, policy);
      final control = controlOf(items);
      expect(control.interactive, isFalse);
      expect(control.analysis.endKind, TurnEndKind.stopped);
    });

    test('max-tokens 轮(turn/end 提示 info)仍可折叠(web 同规)', () {
      final policy = TranscriptViewPolicy.of(TranscriptViewMode.detailed);
      final nodes = <ChatNode>[
        user(1),
        tool(2),
        ChatNodeNotice(seq: 3, type: 'turn/end', title: '达到上限', icon: 'info'),
      ];
      final items = buildChatDisplayItems(nodes, policy);
      expect(controlOf(items).interactive, isTrue);
    });

    test('过程证据后出现插话:不可整轮折叠,控件仅抬头', () {
      final policy = TranscriptViewPolicy.of(TranscriptViewMode.detailed);
      final nodes = <ChatNode>[
        user(1),
        think(2),
        user(3, steering: true),
        tool(4),
        reply(5, turnEnd: true),
      ];
      final items = buildChatDisplayItems(nodes, policy);
      final control = controlOf(items);
      expect(control.interactive, isFalse);
      expect(control.analysis.hasInterleavedInput, isTrue);
      final groups = items.whereType<ProcessGroupDisplayItem>().toList();
      expect(groups, hasLength(2), reason: '插话拆段,组级开合保留');
      expect(groupSeqs(groups[0]), [2]);
      expect(groupSeqs(groups[1]), [4]);
    });

    test('进行中轮:无控件', () {
      final items = buildChatDisplayItems([
        user(1),
        think(2, streaming: true),
      ], TranscriptViewPolicy.of(TranscriptViewMode.detailed));
      expect(items.whereType<TurnControlItem>(), isEmpty);
    });

    test('耗时下钳 1 秒(web max(1000, elapsed))', () {
      final analysis = analyzeTurnWindow([
        reply(1, turnEnd: true, runMs: 120),
      ], isLast: true);
      expect(analysis.durationMs, 1000);
    });
  });

  group('二级组规则', () {
    test('compact/standard:进行中轮也成组(live 组);detailed 进行中平铺', () {
      final nodes = <ChatNode>[user(1), think(2, streaming: true)];
      for (final mode in [
        TranscriptViewMode.compact,
        TranscriptViewMode.standard,
      ]) {
        final items = buildChatDisplayItems(
          nodes,
          TranscriptViewPolicy.of(mode),
        );
        final groups = items.whereType<ProcessGroupDisplayItem>().toList();
        expect(groups, hasLength(1), reason: 'mode=$mode');
        expect(groups.single.live, isTrue);
      }
      final detailed = buildChatDisplayItems(
        nodes,
        TranscriptViewPolicy.of(TranscriptViewMode.detailed),
      );
      expect(
        detailed.whereType<ProcessGroupDisplayItem>(),
        isEmpty,
        reason: 'detailed 运行中轮直接显示',
      );
    });

    test('阶段回复拆组:回复前后的过程段各自成组,阶段回复不参与折叠', () {
      final policy = TranscriptViewPolicy.of(TranscriptViewMode.detailed);
      final nodes = <ChatNode>[
        user(1),
        think(2),
        tool(3),
        reply(4),
        tool(5),
        reply(6, turnEnd: true),
      ];
      final items = buildChatDisplayItems(nodes, policy, openTurnFolds: {2});
      final groups = items.whereType<ProcessGroupDisplayItem>().toList();
      expect(groups, hasLength(2));
      expect(groupSeqs(groups[0]), [2, 3]);
      expect(groupSeqs(groups[1]), [5]);
      expect(
        items.whereType<SingleNodeDisplayItem>().any((s) => s.node.seq == 4),
        isTrue,
        reason: '阶段回复保持可见(web 全部回复默认)',
      );
    });

    test('组 key 锚定首成员 seq;成员保持原始顺序', () {
      final policy = TranscriptViewPolicy.of(TranscriptViewMode.detailed);
      final nodes = <ChatNode>[
        user(1),
        tool(2),
        think(3),
        reply(4, turnEnd: true),
      ];
      final items = buildChatDisplayItems(nodes, policy, openTurnFolds: {2});
      final group = items.whereType<ProcessGroupDisplayItem>().single;
      expect(group.firstSeq, 2);
      expect(group.keySeq, 2);
      expect(groupSeqs(group), [2, 3]);
    });

    test('空输入返回空列表', () {
      expect(
        buildChatDisplayItems(
          const [],
          TranscriptViewPolicy.of(TranscriptViewMode.detailed),
        ),
        isEmpty,
      );
    });
  });
}
