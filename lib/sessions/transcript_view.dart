// TranscriptView — 工作步骤展示(dsh web `ui-chat.transcriptView` 四档对齐)。
//
// 三层显隐模型(对齐 web conversation-nodes/turn-process*.ts,2026-10 源码核对):
//   整轮控件 TurnProcessNodeView —— 已闭合轮把跨组的全部过程收进一行
//   「已完成，用时 X」;阶段回复与最终答案不参与折叠;简洁/标准/详细默认
//   收起,完全展开保留抬头但不可收起。
//   二级组 process groups —— 同一轮内**连续**的 think/tool 段(阶段回复/
//   插话/非过程行拆组,「read 换 bash 不拆组」),整轮展开后按组头显示。
//   单体正文 —— 思考/工具卡始终手动展开。
//
// 不可整轮折叠(web turnProcessAlwaysOpen / hasInterleavedInput):
// 轮未闭合、已停止(aborted/interrupted)、处理失败(error)、过程证据后
// 出现插话 —— 控件仍显示状态标签但不提供折叠,过程按二级组/平铺规则展示。
//
// 策略表(web POLICIES 逐字):compact 全程收组+无实时明细+无定稿预览;
// standard 全程收组+有明细+有预览;detailed 仅定稿轮收组(进行中平铺);
// verbose 从不收组。legacy 存档值 normal/expanded 读作 detailed。
// 文档/测试里不写真实主机名 —— 本文件无外部字符串。
import 'package:flutter/foundation.dart';

import 'event_nodes.dart';

/// 工作步骤展示偏好的只读订阅面([UiPrefsStore] 实现;测试可注入本地实现)。
abstract class TranscriptViewPrefs extends ChangeNotifier {
  TranscriptViewMode get transcriptView;
}

/// 工作步骤展示模式(web 档位名原样)。
enum TranscriptViewMode { compact, standard, detailed, verbose }

/// 由存档名解析模式:未知/legacy(normal/expanded)/空 → [TranscriptViewMode.detailed]。
TranscriptViewMode transcriptViewModeOfName(String? name) {
  for (final mode in TranscriptViewMode.values) {
    if (mode.name == name) return mode;
  }
  return TranscriptViewMode.detailed;
}

/// 过程组折叠策略(web stepGrouping 同名):
/// - collapsed:全程成组(含进行中的轮),组默认收起;
/// - history  :仅已闭合轮成组,进行中轮平铺;
/// - none     :从不成组。
enum ProcessGrouping { collapsed, history, none }

/// 单档渲染策略(字段与 web presentation policy 同名同义)。
class TranscriptViewPolicy {
  const TranscriptViewPolicy({
    required this.mode,
    required this.foldCompletedTurns,
    required this.stepGrouping,
    required this.liveProcessDetail,
    required this.settledReasoningPreview,
  });

  final TranscriptViewMode mode;

  /// 已闭合轮次是否允许折叠(verbose=false:历史过程行保持直显,仅抬头)。
  final bool foldCompletedTurns;

  /// 二级组的切分方式(见 [ProcessGrouping])。
  final ProcessGrouping stepGrouping;

  /// 进行中组头是否显示实时明细(思考尾行/工具摘要)。
  final bool liveProcessDetail;

  /// 定稿后是否保留推理预览(组头/思考块标题的摘要行)。
  final bool settledReasoningPreview;

  /// 本档是否提供整轮折叠(compact/standard/detailed;verbose 仅抬头)。
  bool get foldsWholeTurn => foldCompletedTurns;

  static TranscriptViewPolicy of(TranscriptViewMode mode) =>
      _policies[mode] ?? _policies[TranscriptViewMode.detailed]!;

  static const _policies = <TranscriptViewMode, TranscriptViewPolicy>{
    TranscriptViewMode.compact: TranscriptViewPolicy(
      mode: TranscriptViewMode.compact,
      foldCompletedTurns: true,
      stepGrouping: ProcessGrouping.collapsed,
      liveProcessDetail: false,
      settledReasoningPreview: false,
    ),
    TranscriptViewMode.standard: TranscriptViewPolicy(
      mode: TranscriptViewMode.standard,
      foldCompletedTurns: true,
      stepGrouping: ProcessGrouping.collapsed,
      liveProcessDetail: true,
      settledReasoningPreview: true,
    ),
    TranscriptViewMode.detailed: TranscriptViewPolicy(
      mode: TranscriptViewMode.detailed,
      foldCompletedTurns: true,
      stepGrouping: ProcessGrouping.history,
      liveProcessDetail: true,
      settledReasoningPreview: true,
    ),
    TranscriptViewMode.verbose: TranscriptViewPolicy(
      mode: TranscriptViewMode.verbose,
      foldCompletedTurns: false,
      stepGrouping: ProcessGrouping.none,
      liveProcessDetail: false,
      settledReasoningPreview: true,
    ),
  };
}

/// 轮终态分类(整轮控件标签与可折叠性的依据;web turn.end.data.reason)。
enum TurnEndKind {
  /// 正常完成/阻塞:显示用时,允许折叠(max-tokens 归此类,web 折叠该轮)。
  completed,

  /// 用户停止/宿主崩溃孤儿:显示「已停止」,不可折叠。
  stopped,

  /// 结构化失败:显示「处理失败」,不可折叠。
  failed,
}

/// 单轮窗口的结构分析(纯数据;UI 据此装配整轮控件/二级组/平铺)。
class TurnWindowAnalysis {
  const TurnWindowAnalysis({
    required this.settled,
    required this.hasProcess,
    required this.endKind,
    required this.hasInterleavedInput,
    required this.durationMs,
  });

  /// 轮已闭合:含 turnEnd 助手消息,或含 turn/end 提示节点(被停止/失败轮
  /// 没有定稿回复,靠提示节点判定);非末窗一律已闭合(历史)。
  final bool settled;

  /// 有过程证据(思考/工具/todo/工作流/重试)。
  final bool hasProcess;

  /// 轮终态分类。
  final TurnEndKind endKind;

  /// 过程证据之后出现插话(web hasInterleavedInput):不可整轮折叠,
  /// 保留二级组各自开合。
  final bool hasInterleavedInput;

  /// 轮级耗时(轮末助手 runMs,epoch ms;null = 不显示)。
  final double? durationMs;

  /// 整轮折叠资格(web canCollapse):已闭合 && 正常终态 && 无过程后插话
  /// && 有过程内容。
  bool get foldable =>
      settled &&
      endKind == TurnEndKind.completed &&
      !hasInterleavedInput &&
      hasProcess;

  /// 控件是否显示(轮已闭合且有过程;web:turn-process 控件轮闭合才渲染)。
  bool get showsControl => settled && hasProcess;
}

/// 会话流的展示条目。
sealed class ChatDisplayItem {
  const ChatDisplayItem();

  /// 列表 ValueKey 锚点(稳定性:组/控件用首过程节点 seq,轮次增长不重挂)。
  int get keySeq;
}

class SingleNodeDisplayItem extends ChatDisplayItem {
  const SingleNodeDisplayItem(this.node);
  final ChatNode node;

  @override
  int get keySeq => node.seq;
}

/// 二级过程组:同一轮窗口内连续的过程节点(保持原始顺序)。
class ProcessGroupDisplayItem extends ChatDisplayItem {
  const ProcessGroupDisplayItem({required this.members, required this.live})
    : assert(members.length > 0);

  final List<ChatNode> members;

  /// 所属轮次是否仍在进行(组头实时标题/活动态的依据)。
  final bool live;

  int get firstSeq => members.first.seq;

  @override
  int get keySeq => firstSeq;
}

/// 整轮过程控件行(web TurnProcessNodeView):已闭合轮的耗时/状态抬头。
/// [interactive] = 档位允许折叠且本轮无停止/失败/插话资格损伤;开合状态
/// 由列表侧持有(键 = [anchorSeq]),收起时列表侧跳过过程条目。
class TurnControlItem extends ChatDisplayItem {
  const TurnControlItem({
    required this.anchorSeq,
    required this.analysis,
    required this.interactive,
  });

  /// 锚点 = 窗口首个过程节点 seq(web controlAnchorSeq 语义位)。
  final int anchorSeq;
  final TurnWindowAnalysis analysis;
  final bool interactive;

  @override
  int get keySeq => anchorSeq;
}

/// 把平铺节点流折叠为展示条目(纯函数,UI 与测试共用)。
///
/// [openTurnFolds] = 用户展开的整轮控件锚点集(列表侧持有,跨重建保留)。
/// 轮次窗口 = 相邻两条非插话用户消息之间;有过程的窗口按三层模型装配,
/// 无过程窗口(纯问答)逐节点平铺(与旧渲染逐节点等价,键不变)。
List<ChatDisplayItem> buildChatDisplayItems(
  List<ChatNode> nodes,
  TranscriptViewPolicy policy, {
  Set<int> openTurnFolds = const <int>{},
}) {
  final windows = _splitWindows(nodes);
  final items = <ChatDisplayItem>[];
  for (var w = 0; w < windows.length; w++) {
    final window = windows[w];
    final analysis = analyzeTurnWindow(window, isLast: w == windows.length - 1);
    final processSeqs = <int>[
      for (final n in window)
        if (_isProcessNode(n)) n.seq,
    ];
    if (processSeqs.isEmpty) {
      // 纯问答窗口:无过程可管理,逐节点平铺(键与旧行为一致)。
      for (final node in window) {
        if (_hideNode(node)) continue;
        items.add(SingleNodeDisplayItem(node));
      }
      continue;
    }
    final controlSeq = processSeqs.first;
    final showControl = analysis.showsControl;
    final interactive =
        showControl && policy.foldsWholeTurn && analysis.foldable;
    final foldActive = interactive && !openTurnFolds.contains(controlSeq);
    // 整轮控件位于该轮所有起始输入之后(web:首个过程证据前的连续输入为
    // 开场)—— 在**首个过程节点处**落位;放窗口头会跑到用户消息上面。
    var controlEmitted = false;
    void emitControl() {
      if (!showControl || controlEmitted) return;
      controlEmitted = true;
      items.add(
        TurnControlItem(
          anchorSeq: controlSeq,
          analysis: analysis,
          interactive: interactive,
        ),
      );
    }

    _emitWindowContent(
      items,
      window,
      policy,
      windowSettled: analysis.settled,
      hideProcess: foldActive,
      beforeProcessNode: emitControl,
    );
  }
  return items;
}

/// 窗口内容装配:过程按二级组/平铺规则展开([hideProcess] = 整轮收起,
/// 过程节点整体跳过);非过程节点保持原位;[beforeProcessNode] 在首个过程
/// 节点前回调一次(整轮控件落位)。
void _emitWindowContent(
  List<ChatDisplayItem> items,
  List<ChatNode> window,
  TranscriptViewPolicy policy, {
  required bool windowSettled,
  required bool hideProcess,
  void Function()? beforeProcessNode,
}) {
  final grouping = policy.stepGrouping;
  final groupIt =
      grouping == ProcessGrouping.collapsed ||
      (grouping == ProcessGrouping.history && windowSettled);
  var run = <ChatNode>[];
  void flush() {
    if (run.isEmpty) return;
    if (groupIt) {
      items.add(
        ProcessGroupDisplayItem(
          members: List.unmodifiable(run),
          live: !windowSettled,
        ),
      );
    } else {
      for (final node in run) {
        items.add(SingleNodeDisplayItem(node));
      }
    }
    run = <ChatNode>[];
  }

  for (final node in window) {
    if (_isProcessNode(node)) {
      beforeProcessNode?.call();
      if (hideProcess) continue;
      // 重试行是过程证据但拆开二级组(web:process 位置分隔分组,整轮折叠
      // 仍包含它)——它自身平铺单行,前后过程段各自成组。
      if (node is ChatNodeRetry) {
        flush();
        items.add(SingleNodeDisplayItem(node));
        continue;
      }
      run.add(node);
    } else {
      if (_hideNode(node)) continue;
      flush();
      items.add(SingleNodeDisplayItem(node));
    }
  }
  flush();
}

/// 过程证据(整轮折叠范围;web processEvidence = assistant 可见事件 +
/// tool/call|result + llm/retry;App 节点面 = 思考/工具/todo/工作流/重试)。
bool _isProcessNode(ChatNode node) =>
    node is ChatNodeThink ||
    node is ChatNodeTool ||
    node is ChatNodeTodo ||
    node is ChatNodeWorkflowRun ||
    node is ChatNodeRetry;

/// 不显示的节点(web「Chat 隐藏的行」):普通上下文注入/召回在所有展示
/// 模式下都不显示;携带工具添加/移除记录的上下文(agent-instructions 且
/// changes 非空)保持可见。
bool _hideNode(ChatNode node) => node is ChatNodeContextRow && !node.hasRecords;

/// 按非插话用户消息切窗;插话(steering)属于其出现处的运行轮,不开新窗。
List<List<ChatNode>> _splitWindows(List<ChatNode> nodes) {
  final windows = <List<ChatNode>>[];
  var current = <ChatNode>[];
  for (final node in nodes) {
    if (node is ChatNodeUser && !node.steering) {
      if (current.isNotEmpty) windows.add(current);
      current = <ChatNode>[node];
    } else {
      current.add(node);
    }
  }
  if (current.isNotEmpty) windows.add(current);
  return windows;
}

/// 单轮窗口分析。已闭合判定:非末窗恒已闭合(历史);末窗看 turnEnd 助手
/// 消息或 turn/end 提示节点(被停止/失败轮常无定稿回复,靠提示节点闭合)。
TurnWindowAnalysis analyzeTurnWindow(
  List<ChatNode> window, {
  required bool isLast,
}) {
  var settled = !isLast;
  var hasProcess = false;
  var hasInterleavedInput = false;
  var endKind = TurnEndKind.completed;
  double? durationMs;
  var processSeen = false;
  for (final node in window) {
    if (_isProcessNode(node)) {
      hasProcess = true;
      processSeen = true;
    } else if (node is ChatNodeUser && node.steering && processSeen) {
      hasInterleavedInput = true;
    }
    if (node is ChatNodeError) {
      endKind = TurnEndKind.failed;
      settled = true;
    } else if (node is ChatNodeNotice && node.type == 'turn/end') {
      // 轮末提示节点(与 event_nodes 的 turn/end 分支同源):max-tokens(info)
      // 归正常完成(web 折叠该轮);aborted(stop)/interrupted(warning)
      // 判已停止;forked 不产生提示节点(不占位),无需处理。
      settled = true;
      if (node.icon != 'info') endKind = TurnEndKind.stopped;
    } else if (node is ChatNodeAssistant &&
        node.turnEnd &&
        endKind == TurnEndKind.completed) {
      settled = true;
      final runMs = node.runMs;
      if (runMs != null && durationMs == null) {
        // web:elapsed = max(1000, end-start),展示粒度到秒;取轮末值。
        durationMs = runMs < 1000 ? 1000 : runMs;
      }
    }
  }
  return TurnWindowAnalysis(
    settled: settled,
    hasProcess: hasProcess,
    endKind: endKind,
    hasInterleavedInput: hasInterleavedInput,
    durationMs: durationMs,
  );
}
