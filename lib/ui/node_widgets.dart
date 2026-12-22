// ChatNodeList — 会话流节点渲染(web 同款节点流的 Flutter 版)。
// 输入来自 sessions/event_nodes.dart 的 List[ChatNode],纯展示无业务逻辑。
// 移动纪律(硬性):触控行 ≥44dp、工具详情横向滚动 + 点击全屏 dialog、
// 气泡全文不截断;hover 语义全部改为常显按钮/常显触发行。
// 展示增强:
// - 自动跟底:新节点到达时,若用户本来就停在列表底部则平滑跟随;用户主动
//   滚离底部即停跟随(不打扰翻历史),右下角常显「回到底部」按钮。
// - 流式节点:assistant 直播气泡尾部呼吸光标;think 始终默认收起,直播中
//   标题行显示思考最后一行:先打字效果,满行后窗口锚定行尾向左滑动
//   (最右字符永远是最新字符)。
// - 工具卡:状态左缘色条 + 运行中旋转指示 + 常用工具图标词表 + 复制按钮。
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter/services.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:singleman/l10n/tr.dart';
import 'package:singleman/sessions/attachment_fetch.dart';
import 'package:singleman/sessions/event_nodes.dart';
import 'package:singleman/sessions/transcript_view.dart';
import 'package:singleman/sessions/ui_prefs_store.dart';
import 'package:singleman/ui/attachment_views.dart';
import 'package:singleman/ui/deliverables_row.dart';
import 'package:singleman/ui/link_launcher.dart';
import 'package:singleman/ui/markdown_image.dart';
import 'package:singleman/ui/message_selection.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

/// 常显触控高度下限(移动可用性硬性要求)。
const double kNodeTapHeight = 44;

/// 会话流节点列表:输入 [nodes],渲染整条消息流。
/// 折叠状态由各节点自持,节点以 sessionId + seq + type 稳定 key 挂载 ——
/// 列表前插/重排(加载更早历史)不会张冠李戴;会话切换也不会串用旧状态。
class ChatNodeList extends StatefulWidget {
  const ChatNodeList({
    super.key,
    required this.nodes,
    this.padding,
    this.sessionId,
    this.attachmentFetcher,
    this.onFork,
    this.onOpenSubagent,
    this.onOpenFile,
    this.hasOlder = false,
    this.loadingOlder = false,
    this.onLoadOlder,
    this.selection,
    this.transcriptPrefs,
  });
  final List<ChatNode> nodes;

  /// 多选控制器(R4):null = 零行为变化(不挂手势、不描边勾选)。
  /// 非空但未激活 = 同样零干预(长按全部留给气泡内文本选择;入口是工具栏
  /// 「更多 → 多选」的 [MessageSelectionController.enter])。激活后点按气泡
  /// 切换选中,可选中节点显示描边与右上角 ✓
  ///(key 前缀 'node-selected-' / 'node-check-' 后接 seq)。
  final MessageSelectionController? selection;

  /// 图片附件渲染(W2-C):会话 id + 共享 fetcher;缺席时图片引用不渲染。
  final String? sessionId;
  final AttachmentFetchView? attachmentFetcher;

  /// 是否还有更早历史:顶部「加载更早」按钮的显示门控
  ///(对齐 web ChatView 顶部手动按钮,非滚动自动触发)。
  final bool hasOlder;

  /// 加载进行中:按钮禁用 + 「加载中…」文案(防重入)。
  final bool loadingOlder;

  /// 点击「加载更早」:由调用方拉上一页并前插;列表侧负责锚定补偿。
  final Future<void> Function()? onLoadOlder;

  /// 消息操作区「分叉」回调(对齐 web MessageIconActions 的 branch):
  /// 参数 = 锚定消息 seq;缺席时分叉按钮不渲染(复制按钮始终可用)。
  final void Function(int seq)? onFork;

  /// workflow 运行卡成员行点击 → 打开对应子会话 transcript(A7/A10 联动)。
  final void Function(String childSessionId)? onOpenSubagent;

  /// 文件链接/产出文件 chip 点击 → 应用内文件查看器(2026-10-27):
  /// 参数 = 路径 + 可选行锚。缺席时 markdown 文件链接回落到外开拒绝
  /// 提示、deliverables chip 不可点(旧渲染行为)。
  final OpenFileLink? onOpenFile;

  /// 工作步骤展示偏好源(设备级;缺席 = 全局 [uiPrefsStore])。
  /// 测试注入本地 TranscriptViewPrefs 实现用,生产共享同一单例即时生效。
  final TranscriptViewPrefs? transcriptPrefs;
  final EdgeInsetsGeometry? padding;

  @override
  State<ChatNodeList> createState() => _ChatNodeListState();
}

class _ChatNodeListState extends State<ChatNodeList> {
  final _controller = ScrollController();
  int _lastCount = 0;
  int _lastBottomSeq = 0;

  /// 「加载更早」锚定补偿:点击时快照(session、当时头部 seq、
  /// maxScrollExtent、offset)。前插帧落地(nodes.first.seq 下降且
  /// session 未变)时按「保持距底距离」补偿 offset,视觉零跳动
  /// (web ChatView prepend 锚定的近似);否则作废(会话切换/尾部
  /// 追加/装载失败都不补偿)。
  String? _anchorSession;
  int? _anchorFirstSeq;
  double? _anchorExtent;
  double? _anchorOffset;

  /// 是否自动跟随底部。**只有真正贴底才保持 true**:
  /// 用户做过任何离开底部的滚动(拖拽或 fling)即置 false,并且
  /// **滚回最底端(≈0 误差)才恢复** —— 不再有「底部附近 120dp 就算
  /// 跟随」的宽判(旧版用户短 fling 惯性停在底部附近 → 跟随悄悄恢复
  /// → 下一个流式 delta 把用户拽回底部,表现为 fling 被「抢滚动」)。
  bool _follow = true;

  /// 用户拖拽进行中(此间绝不程序性抢滚动)。
  bool _userDrag = false;

  /// 是否越过「回到底部」按钮的出现阈值:离底部超过**半屏**
  /// (viewportDimension/2;用户诉求 —— 轻微上翻不弹按钮,翻远了才出现)。
  /// 与 [_follow] 独立:_follow 管「贴底自动跟随」(epsilon 级严判),
  /// 本阈值只管按钮可见性。
  bool _pastThreshold = false;

  /// 是否显示「回到底部」按钮:停跟随**且**已越过半屏阈值。
  bool get _showJumpButton => !_follow && _pastThreshold;

  /// 判定「真正贴底」的容差(px):浮点 + 内容增长时序上的极小空隙。
  static const double _kAtBottomEpsilon = 0.5;

  /// 工作步骤展示偏好源(widget 注入优先,生产共享全局单例)。
  TranscriptViewPrefs get _prefs => widget.transcriptPrefs ?? uiPrefsStore;

  /// 当前档策略(设置页切换后经 [_prefs] 通知即时重建)。
  TranscriptViewPolicy get _policy =>
      TranscriptViewPolicy.of(_prefs.transcriptView);

  /// 整轮控件用户展开集(锚点 = 首过程节点 seq;web turn-process open 同位)。
  /// 默认全收起(web 初始收起);跨重建保留用户选择,切会话清空。
  final Set<int> _openTurnFolds = <int>{};

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScrollTick);
    _prefs.addListener(_onPrefsChanged);
    _lastCount = widget.nodes.length;
    _lastBottomSeq = widget.nodes.isEmpty ? 0 : widget.nodes.last.seq;
    WidgetsBinding.instance.addPostFrameCallback((_) => _snapToEnd());
  }

  void _onPrefsChanged() {
    if (mounted) setState(() {});
  }

  void _onScrollTick() {
    if (!_controller.hasClients) return;
    final pos = _controller.position;
    final max = pos.maxScrollExtent;
    // 滚回**真正最底端** → 恢复跟随并撤按钮。仅此一处恢复入口;
    // 底部附近不算 —— 流式期间惯性停在阈值内也不许自动跟随复活。
    if (max - pos.pixels <= _kAtBottomEpsilon) {
      if (!_follow || _pastThreshold) {
        _follow = true;
        _pastThreshold = false;
        _refreshJumpButton();
      }
    }
    // 半屏阈值跨越:只在跨界时 setState(每 tick 重算但不重复刷新)。
    final viewport = pos.viewportDimension;
    final past = viewport > 0 && (max - pos.pixels) > viewport / 2;
    if (past != _pastThreshold) {
      _pastThreshold = past;
      _refreshJumpButton();
    }
  }

  void _refreshJumpButton() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(ChatNodeList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.nodes.isEmpty) {
      _lastCount = 0;
      _lastBottomSeq = 0;
      _clearAnchor();
      if (!_follow || _pastThreshold) {
        _follow = true;
        _pastThreshold = false;
        _refreshJumpButton();
      }
      return;
    }
    if (identical(widget.nodes, oldWidget.nodes) &&
        widget.sessionId == oldWidget.sessionId) {
      return;
    }
    // 会话切换:滚动上下文整体作废,回到贴底跟随态;整轮控件开合集
    // (seq 属于旧会话)一并作废。
    final sessionChanged = widget.sessionId != oldWidget.sessionId;
    if (sessionChanged && _openTurnFolds.isNotEmpty) {
      _openTurnFolds.clear();
    }
    if (sessionChanged && (!_follow || _pastThreshold)) {
      _follow = true;
      _pastThreshold = false;
      _refreshJumpButton();
    }
    // 锚定补偿触发判定:pending 快照存在 + 同会话 + 头部 seq 下降
    //= 更早页前插帧。此帧禁用贴底跟随 snap(补偿与 snap 互斥),
    // 下一帧起按距底距离收敛。
    var anchoring = false;
    final anchorSeq = _anchorFirstSeq;
    if (anchorSeq != null) {
      final sessionOk = _anchorSession == widget.sessionId;
      final prepended =
          sessionOk &&
          widget.nodes.isNotEmpty &&
          widget.nodes.first.seq < anchorSeq;
      if (prepended) {
        anchoring = true;
        final distance = (_anchorExtent! - _anchorOffset!).clamp(
          0.0,
          double.infinity,
        );
        _clearAnchor();
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _anchorScroll(distance, 6),
        );
      } else if (!sessionOk) {
        // 会话切换:快照作废,无残留补偿。
        _clearAnchor();
      }
    }
    final grew =
        widget.nodes.length > _lastCount ||
        widget.nodes.last.seq != _lastBottomSeq;
    _lastCount = widget.nodes.length;
    _lastBottomSeq = widget.nodes.last.seq;
    if ((grew || sessionChanged) && _follow && !_userDrag && !anchoring) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _snapToEnd());
    }
  }

  void _clearAnchor() {
    _anchorSession = null;
    _anchorFirstSeq = null;
    _anchorExtent = null;
    _anchorOffset = null;
  }

  /// 「加载更早」点击:快照锚定指标 → 交调用方拉页。前插帧由
  /// [didUpdateWidget] 识别并调度 [_anchorScroll];失败/空页无前插帧,
  /// 快照自然闲置(下次点击覆盖)。
  Future<void> _handleLoadOlder() async {
    final cb = widget.onLoadOlder;
    if (cb == null || widget.loadingOlder) return;
    if (_controller.hasClients) {
      _anchorSession = widget.sessionId;
      _anchorFirstSeq = widget.nodes.isEmpty ? null : widget.nodes.first.seq;
      _anchorExtent = _controller.position.maxScrollExtent;
      _anchorOffset = _controller.position.pixels;
    }
    try {
      await cb();
    } on Object {
      // 静默(对齐 web):无前插帧,锚定快照作废,按钮恢复可点。
      _clearAnchor();
    }
  }

  /// 锚定收敛:保持距底距离(= 点击时的 extent - offset)不变。
  /// ListView 惰性物化:一次 jumpTo 后 extent 可能继续长,需要逐帧
  /// 追;有界(passes)防活内容下无限追。用户拖拽即让位。
  void _anchorScroll(double distanceFromBottom, int passes) {
    if (!mounted || !_controller.hasClients || passes <= 0 || _userDrag) {
      return;
    }
    final pos = _controller.position;
    final target = (pos.maxScrollExtent - distanceFromBottom).clamp(
      0.0,
      pos.maxScrollExtent,
    );
    if ((target - pos.pixels).abs() <= _kAtBottomEpsilon) return;
    _controller.jumpTo(target);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _anchorScroll(distanceFromBottom, passes - 1),
    );
  }

  /// 贴底收敛。ListView 惰性构建:一次 jumpTo 后新条目才物化,
  /// maxScrollExtent 会继续长(一次跳不到真底部),需要逐帧追到收敛;
  /// 有界(passes)防活内容下无限追。中止条件三选一:用户拖拽 /
  /// 用户已滚离底部(跟随关闭——收敛循环绝不能把用户拽回来) /
  /// pass 耗尽。
  void _convergeToBottom(int passes) {
    if (!mounted ||
        !_controller.hasClients ||
        passes <= 0 ||
        _userDrag ||
        !_follow) {
      return;
    }
    final pos = _controller.position;
    if (pos.maxScrollExtent - pos.pixels <= _kAtBottomEpsilon) return;
    _controller.jumpTo(pos.maxScrollExtent);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _convergeToBottom(passes - 1),
    );
  }

  void _snapToEnd() => _convergeToBottom(48);

  Future<void> _animateToBottom() async {
    if (!mounted || !_controller.hasClients) return;
    _follow = true;
    _pastThreshold = false;
    _refreshJumpButton();
    await _controller.animateTo(
      _controller.position.maxScrollExtent,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
    // 动画落点后惰性物化可能又长出新空间,再收敛几帧。
    if (mounted) _convergeToBottom(12);
  }

  bool _onScrollNotification(ScrollNotification n) {
    // 拖拽起止:拖拽期间不程序性抢滚动。
    if (n is ScrollStartNotification && n.dragDetails != null) {
      _userDrag = true;
    } else if (n is ScrollEndNotification) {
      _userDrag = false;
    }
    // 用户朝更早内容方向滚 → 立即停跟随并亮出「回到底部」。
    final userUp =
        (n is UserScrollNotification &&
            n.direction == ScrollDirection.forward) ||
        (n is ScrollUpdateNotification &&
            n.dragDetails != null &&
            (n.scrollDelta ?? 0) < 0);
    if (userUp && _follow) {
      _follow = false;
      _refreshJumpButton();
    }
    return false;
  }

  @override
  void dispose() {
    _prefs.removeListener(_onPrefsChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.nodes.isEmpty) return const SizedBox.shrink();
    final selection = widget.selection;
    if (selection == null) return _buildList(context);
    // R4:选择态(是否激活 / 勾选集)变化必须重绘 —— 描边、右上角 ✓ 与
    // 「点按 = 切换」语义都随 [selection.active] 翻转。AnimatedBuilder 包住
    // 整个 Stack(而非复用同一个 widget 实例:identical 会被框架短路,不重绘);
    // 节点 ValueKey 稳定,展开态等本地 State 不丢。
    return AnimatedBuilder(
      animation: selection,
      builder: (context, _) => _buildList(context),
    );
  }

  Widget _buildList(BuildContext context) {
    // 工作步骤展示(transcript_view):三层模型 = 整轮控件(已闭合轮的
    // 「已完成，用时 X」行,收起时跳过全部过程条目)→ 二级组(连续 think/tool
    // 段)→ 单体正文。开合集由本 State 持有(跨重建保留,切会话清空)。
    final policy = _policy;
    final items = buildChatDisplayItems(
      widget.nodes,
      policy,
      openTurnFolds: _openTurnFolds,
    );
    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: _onScrollNotification,
          child: ListView.builder(
            controller: _controller,
            padding:
                widget.padding ?? const EdgeInsets.fromLTRB(12, 12, 12, 18),
            // 拖动列表即收键盘(iOS 标准交互;键盘挡屏实报)。
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            // 顶部「加载更早」行占 index 0(有更早历史且带回调时),
            // 节点整体下移一位(web ChatView 顶部手动按钮同款)。
            itemCount:
                items.length +
                (widget.hasOlder && widget.onLoadOlder != null ? 1 : 0),
            itemBuilder: (context, i) {
              if (widget.hasOlder && widget.onLoadOlder != null && i == 0) {
                return KeyedSubtree(
                  key: const ValueKey('load-older'),
                  child: _loadOlderButton(),
                );
              }
              final itemIndex = (widget.hasOlder && widget.onLoadOlder != null)
                  ? i - 1
                  : i;
              final item = items[itemIndex];
              final sid = widget.sessionId ?? 'no-session';
              switch (item) {
                case final TurnControlItem control:
                  return KeyedSubtree(
                    // 控件 key = 首过程节点 seq:同一轮内稳定,不随轮次增长变。
                    key: ValueKey('turn-control-$sid-${control.anchorSeq}'),
                    child: _TurnControlRow(
                      item: control,
                      open: _openTurnFolds.contains(control.anchorSeq),
                      onToggle: (open) => setState(() {
                        open
                            ? _openTurnFolds.add(control.anchorSeq)
                            : _openTurnFolds.remove(control.anchorSeq);
                      }),
                    ),
                  );
                case final ProcessGroupDisplayItem group:
                  return KeyedSubtree(
                    // 组 key = 首成员 seq:轮次进行中新工具追加不改 key,
                    // 用户展开态不丢;轮结束切组/平铺时状态重置(web 同规)。
                    key: ValueKey('node-group-$sid-${group.firstSeq}'),
                    child: _ProcessGroupCard(
                      group: group,
                      policy: policy,
                      buildMember: (context, node) =>
                          _nodeWidget(context, node),
                    ),
                  );
                case final SingleNodeDisplayItem single:
                  final node = single.node;
                  return KeyedSubtree(
                    key: ValueKey('node-$sid-${node.seq}-${node.type}'),
                    child: _nodeWidget(context, node),
                  );
              }
            },
          ),
        ),
        // 回到底部:仅在用户滚离底部(停跟随)时常显;点击平滑回底并恢复跟随。
        Positioned(
          right: 14,
          bottom: 14,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 160),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: ScaleTransition(scale: anim, child: child),
            ),
            child: _showJumpButton
                ? FloatingActionButton(
                    key: const ValueKey('scroll-to-bottom'),
                    tooltip: tr.chat.scrollToBottomTooltip,
                    onPressed: _animateToBottom,
                    elevation: 3,
                    child: const Icon(Icons.arrow_downward_rounded),
                  )
                : const SizedBox.shrink(
                    key: ValueKey('scroll-to-bottom-hidden'),
                  ),
          ),
        ),
      ],
    );
  }

  /// 顶部「加载更早」行(样式与轨迹页 _loadOlderButton 同款):
  /// 全宽 44dp OutlinedButton;loading 时禁用 + spinner + 「加载中…」。
  Widget _loadOlderButton() {
    final loading = widget.loadingOlder;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        height: 44,
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: loading ? null : _handleLoadOlder,
          icon: loading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.history, size: 18),
          label: Text(
            loading ? tr.chat.loadingEarlierLabel : tr.chat.loadEarlierLabel,
          ),
        ),
      ),
    );
  }

  /// 节点渲染入口(R4):可选中节点在多选激活后包一层「点按切换 + 描边」
  /// 壳。未激活(或 [selection] 为 null)时逐字沿用旧行为,不挂任何手势。
  Widget _nodeWidget(BuildContext context, ChatNode node) {
    final raw = _rawNodeWidget(context, node);
    final selection = widget.selection;
    if (selection == null) return raw;
    // 不可选中节点(内容空 / 思考工具等辅助内容未开关)不挂手势也不勾选,
    // 点按自然 no-op。
    if (!selection.canSelect(node)) return raw;
    return _SelectableNodeShell(selection: selection, node: node, child: raw);
  }

  Widget _rawNodeWidget(BuildContext context, ChatNode node) {
    final sid = widget.sessionId;
    final fetcher = (sid != null) ? widget.attachmentFetcher : null;
    // R3:多选激活时关掉气泡内的文本选择 —— 否则长按/点按会被内层
    // SelectableText 的选择手势吃掉,外面收不到 begin/toggle。
    final selectionActive = widget.selection?.active ?? false;
    return switch (node) {
      ChatNodeUser() => _UserBubble(
        text: node.text,
        images: node.images,
        sessionId: sid,
        fetcher: fetcher,
        steering: node.steering,
        time: node.time,
        selectable: !selectionActive,
      ),
      ChatNodeAssistant() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _AssistantBubble(
            text: node.text,
            images: node.images,
            sessionId: sid,
            fetcher: fetcher,
            streaming: node.streaming,
            selectable: !selectionActive,
            onOpenFile: widget.onOpenFile,
          ),
          // 消息操作区(对齐 web MessageIconActions):定稿后常显
          // 复制 + 分叉 + 时间戳(A2:web clock 语义的移动常显版)。
          // 反馈(👍/👎)不渲染 —— 2026-08-17 活体复验:本机 rc.6 web
          // bundle 不含 ui-message-feedback(master 默认装配才有),按
          // 「web 用户看不到的 Flutter 不多显示」保持不接线(RENDER-
          // PARITY-PLAN Q1 结论;升级 rc.7+ 后重验再挂 FeedbackActions)。
          if (!node.streaming)
            _AssistantActions(
              text: node.text,
              seq: node.seq,
              onFork: widget.onFork,
              time: node.time,
              runMs: node.runMs,
              ttftMs: node.ttftMs,
              tokensPerSecond: node.tokensPerSecond,
              // R2:分叉按钮只在轮末节点渲染(复制/时间照旧)。
              turnEnd: node.turnEnd,
            ),
        ],
      ),
      ChatNodeThink() => _ThinkBlock(
        text: node.text,
        streaming: node.streaming,
        selectable: !selectionActive,
      ),
      ChatNodeTool() => _ToolCard(node: node, sessionId: sid, fetcher: fetcher),
      ChatNodeTodo() => _TodoCard(node: node),
      ChatNodeCompaction() => _CompactionRow(node: node),
      ChatNodeContextRow() => _ContextRow(node: node),
      ChatNodeCommand() => _CommandCard(node: node),
      ChatNodeWorkflowRun() => _WorkflowRunCard(
        node: node,
        onOpenChild: widget.onOpenSubagent,
      ),
      ChatNodeDeliverables() => Padding(
        padding: const EdgeInsets.fromLTRB(4, 2, 4, 8),
        // 产出文件 chip → 文件查看器(无 onOpenFile 保持不可点)。
        child: ProducedFilesRow(
          paths: node.paths,
          onOpenFile: widget.onOpenFile == null
              ? null
              : (path) => widget.onOpenFile!(path, null),
        ),
      ),
      ChatNodeRetry() => _InlineNotice(
        icon: Icons.refresh,
        text: _retryText(node),
        color: Theme.of(context).colorScheme.outline,
      ),
      ChatNodeError() => _InlineNotice(
        icon: Icons.error_outline,
        text: node.message,
        color: Theme.of(context).colorScheme.error,
      ),
      ChatNodeNotice() => _NoticeRow(node: node),
      ChatNodeUnknown() => _UnknownRow(node: node),
    };
  }
}

/// R4 多选壳:**多选激活后**可选中气泡的点按(切换选中)+ 选中描边与
/// 右上角圆形 ✓。
///
/// **不挂任何长按手势**(R3 优先):气泡内的 SelectableText / markdown
/// SelectableText.rich 靠长按选中文本,外壳若抢占长按(哪怕是更短的
/// deadline)就会把「气泡内文本长按可选」永久废掉。多选入口在工具栏
/// 「更多 → 多选」([MessageSelectionController.enter]),不在气泡上。
/// 未激活时本壳直接返回 child —— 树上连手势都不存在,长按/点按行为与
/// 无多选时逐字一致(代码块复制、链接外开、工具卡展开全部照旧)。
///
/// **激活态换取「任意可选中节点都能点按勾选」**:内层包 [IgnorePointer],
/// 外壳用 [HitTestBehavior.opaque] 自己成为命中目标。代价是气泡内链接外开、
/// 代码块复制、工具卡展开、文本选择在多选态一并让位 —— 这是多选模式的
/// 预期语义(此态下点按唯一含义 = 勾选/取消勾选),exit() 退出后立即恢复。
/// 若不做这一步,think/tool/command 卡自身的 InkWell 会在手势竞技场里赢过
/// 外壳,辅助内容(设置里打开「可选思考与工具」)将永远点不到。
class _SelectableNodeShell extends StatelessWidget {
  const _SelectableNodeShell({
    required this.selection,
    required this.node,
    required this.child,
  });

  final MessageSelectionController selection;
  final ChatNode node;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // 未激活:零干预(长按全部留给气泡内部的文本选择)。
    if (!selection.active) return child;
    final selected = selection.isSelected(node);
    final colors = Theme.of(context).colorScheme;
    Widget content = child;
    if (selected) {
      content = Stack(
        clipBehavior: Clip.none,
        children: [
          child,
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                key: ValueKey('node-selected-${node.seq}'),
                decoration: BoxDecoration(
                  border: Border.all(color: colors.primary, width: 2),
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          Positioned(
            top: 2,
            right: 2,
            child: IgnorePointer(
              child: Container(
                key: ValueKey('node-check-${node.seq}'),
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: colors.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check, size: 13, color: colors.onPrimary),
              ),
            ),
          ),
        ],
      );
    }
    // 激活态点按 = 勾选/取消勾选:内层手势整体让位(IgnorePointer),
    // 外壳 opaque 自证可命中(内容不再参与 hit-test)。
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => selection.toggle(node),
      child: IgnorePointer(ignoring: true, child: content),
    );
  }
}

/// 用户气泡:右对齐,全文不截断,文本可选中复制。
/// [steering] = 运行中被接纳的插话(A6):头部「插话」徽标。
class _UserBubble extends StatelessWidget {
  const _UserBubble({
    required this.text,
    this.images,
    this.sessionId,
    this.fetcher,
    this.steering = false,
    this.time,
    this.selectable = true,
  });
  final String text;
  final List<ImageAttachmentRef>? images;
  final String? sessionId;
  final AttachmentFetchView? fetcher;
  final bool steering;
  final double? time;

  /// 文本是否可长按选择(R3):多选激活时置 false —— 否则内层
  /// SelectableText 会吃掉长按/点按手势,多选收不到 begin/toggle。
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final width = MediaQuery.of(context).size.width;
    return Align(
      alignment: Alignment.centerRight,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // 气泡本体:内容只剩正文/插话徽标/图片。
          Container(
            key: const ValueKey('user-bubble'),
            margin: const EdgeInsets.fromLTRB(40, 6, 4, 0),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            constraints: BoxConstraints(
              maxWidth: width > 900 ? 720 : width * 0.86,
            ),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(5),
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.primary.withValues(alpha: .08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (steering)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.alt_route_rounded,
                          size: 12,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          tr.chat.steeringBadge,
                          key: const ValueKey('steering-badge'),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: colors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (text.isNotEmpty)
                  selectable
                      ? SelectableText(
                          text,
                          style: TextStyle(
                            color: colors.onPrimaryContainer,
                            height: 1.4,
                          ),
                        )
                      : Text(
                          text,
                          style: TextStyle(
                            color: colors.onPrimaryContainer,
                            height: 1.4,
                          ),
                        ),
                if (images != null &&
                    images!.isNotEmpty &&
                    sessionId != null &&
                    fetcher != null)
                  MessageImages(
                    sessionId: sessionId!,
                    refs: images!,
                    fetcher: fetcher!,
                    alignment: WrapAlignment.end,
                  ),
              ],
            ),
          ),
          // R1:时间 + 一键复制**移出气泡**,整体右对齐,样式对齐 AI 气泡
          // 操作行(_AssistantActions):10px outline 色时间 + 44dp 触控
          // IconButton(icon size 16、outline 色、点击后 ✓ 800ms 反馈)。
          Padding(
            padding: const EdgeInsets.fromLTRB(40, 2, 4, 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (time != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Text(
                      formatNodeTime(time!),
                      key: const ValueKey('user-time'),
                      style: TextStyle(fontSize: 10, color: colors.outline),
                    ),
                  ),
                _UserCopyButton(text: text, color: colors.outline),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 用户气泡操作行的一键复制按钮(气泡外,✓ 反馈 800ms,与
/// _AssistantActions 同模式:44dp 触控、icon 16、outline 色)。
class _UserCopyButton extends StatefulWidget {
  const _UserCopyButton({required this.text, required this.color});
  final String text;
  final Color color;

  @override
  State<_UserCopyButton> createState() => _UserCopyButtonState();
}

class _UserCopyButtonState extends State<_UserCopyButton> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.text));
    if (!mounted) return;
    setState(() => _copied = true);
    Future<void>.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: kNodeTapHeight,
      height: kNodeTapHeight,
      child: IconButton(
        key: const ValueKey('user-copy'),
        tooltip: tr.chat.copyMessageTooltip,
        onPressed: _copy,
        iconSize: 16,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(
          width: kNodeTapHeight,
          height: kNodeTapHeight,
        ),
        icon: Icon(
          _copied ? Icons.check : Icons.content_copy,
          key: ValueKey(_copied ? 'user-copy-done' : 'user-copy-idle'),
          size: 16,
          color: _copied ? Theme.of(context).colorScheme.primary : widget.color,
        ),
      ),
    );
  }
}

/// 助手气泡:markdown 渲染(flutter_markdown),全文不截断。
/// [streaming] 时尾部渲染呼吸光标(直播中),反馈行挂起。
class _AssistantBubble extends StatelessWidget {
  const _AssistantBubble({
    required this.text,
    this.images,
    this.sessionId,
    this.fetcher,
    this.streaming = false,
    this.selectable = true,
    this.onOpenFile,
  });
  final String text;
  final List<ImageAttachmentRef>? images;
  final String? sessionId;
  final AttachmentFetchView? fetcher;
  final bool streaming;

  /// 文件链接(路径 destination)的查看器回调;null = 全部走外开白名单。
  final OpenFileLink? onOpenFile;

  /// 气泡内 markdown 文本是否可长按选择(R3):多选激活时置 false,
  /// 让长按/点按归多选手势(否则被 SelectableText 的选择手势吃掉)。
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final width = MediaQuery.of(context).size.width;
    return Container(
      margin: const EdgeInsets.fromLTRB(4, 6, 40, 6),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      constraints: BoxConstraints(maxWidth: width > 900 ? 760 : width * .9),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(5),
          topRight: Radius.circular(18),
          bottomLeft: Radius.circular(18),
          bottomRight: Radius.circular(18),
        ),
        border: Border.all(
          color: streaming
              ? colors.primary.withValues(alpha: .55)
              : colors.outlineVariant.withValues(alpha: .5),
          width: streaming ? 1.2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: .05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded, size: 16, color: colors.primary),
              const SizedBox(width: 6),
              Text(
                'DshAPP',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: colors.primary,
                ),
              ),
              const Spacer(),
              if (streaming) _LiveBadge(label: tr.chat.generatingBadge),
            ],
          ),
          const SizedBox(height: 4),
          if (text.isNotEmpty)
            MarkdownBody(
              // flutter_markdown 只在 data/styleSheet 变化时重解析 AST,
              // selectable 翻转不会重建已缓存的 SelectableText 子树 ——
              // 必须换 key 才能让「多选激活 → 正文退回不可选」真正生效
              // (否则 SelectableText 会持续吃掉点按/长按,多选切换不动)。
              key: ValueKey('assistant-md-$selectable'),
              data: streaming ? text + ' ▍' : text,
              // R3:长按选中文本(flutter_markdown 0.7.7 的 SelectableText.rich
              // 路径);多选激活时关闭,免与气泡 multi-select 手势打架。
              selectable: selectable,
              // 链接分发:文件 destination(路径 + #L 锚)进应用内查看器,
              // 其余外开(协议白名单 http/https/mailto;失败复制降级,
              // 镜像 web render.tsx sanitizeUrl)。
              onTapLink: (_, href, __) =>
                  openMarkdownLink(context, href, openFile: onOpenFile),
              // 内嵌图片(web renderImage 对应物):宿主 origin 重放经
              // ApiClient(远程手机形态唯一能取回 127.0.0.1 URL 的路),
              // 真外网直连;协议白名单外渲染 alt 占位。见 markdown_image.dart。
              imageBuilder: (uri, _, alt) =>
                  MarkdownHostImage(url: uri.toString(), alt: alt),
              // 代码块自定义渲染(web CodeBlock.tsx 等价):语言 banner +
              // 复制按钮,等宽横向滚动。
              builders: _markdownCodeBuilders,
              styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context))
                  .copyWith(
                    p: const TextStyle(fontSize: 14, height: 1.5),
                    codeblockDecoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
            )
          else if (streaming)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: _TypingDots(),
            ),
          if (images != null &&
              images!.isNotEmpty &&
              sessionId != null &&
              fetcher != null)
            MessageImages(
              sessionId: sessionId!,
              refs: images!,
              fetcher: fetcher!,
            ),
        ],
      ),
    );
  }
}

/// 「生成中」呼吸徽标(有限脉冲,避免常驻动画拖垮 pumpAndSettle)。
class _LiveBadge extends StatefulWidget {
  const _LiveBadge({required this.label});
  final String label;

  @override
  State<_LiveBadge> createState() => _LiveBadgeState();
}

class _LiveBadgeState extends State<_LiveBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return FadeTransition(
      opacity: Tween(begin: 1.0, end: .3).animate(_c),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: colors.primary.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bolt_rounded, size: 11, color: colors.primary),
            const SizedBox(width: 3),
            Text(
              widget.label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: colors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 三点打字指示(纯文本未到时占位)。
class _TypingDots extends StatelessWidget {
  const _TypingDots();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .7),
              shape: BoxShape.circle,
            ),
          ),
        ],
      ],
    );
  }
}

/// 定稿助手消息的操作行(对齐 web MessageIconActions):复制(全文进
/// 剪贴板,点击后图标短暂变 ✓ 反馈)+ 分叉(fork atSeq=消息 seq;
/// **仅轮末节点渲染** —— R2,turnEnd 为假或缺回调时不渲染分叉)。
/// 常显(移动纪律:hover-only 改常显);
/// 触控目标 ≥44dp 由 IconButton visualDensity 补足。
class _AssistantActions extends StatefulWidget {
  const _AssistantActions({
    required this.text,
    required this.seq,
    this.onFork,
    this.time,
    this.runMs,
    this.ttftMs,
    this.tokensPerSecond,
    this.turnEnd = false,
  });

  final String text;
  final int seq;
  final void Function(int seq)? onFork;

  /// 是否为本轮最后一条定稿助手消息(R2:分叉按钮的渲染门控)。
  final bool turnEnd;

  /// 消息时间戳(A2:web MessageIconActions 的 clock 常显化)。
  final double? time;

  /// 轮末指标(A2:web「Ran for/TTFT/tok-s」;仅完成轮的最后一条消息携带)。
  final double? runMs;
  final double? ttftMs;
  final double? tokensPerSecond;

  @override
  State<_AssistantActions> createState() => _AssistantActionsState();
}

class _AssistantActionsState extends State<_AssistantActions> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.text));
    if (!mounted) return;
    setState(() => _copied = true);
    // 800ms 后图标复原(足够看到反馈,不停留成永久状态)。
    Future<void>.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  /// 轮末指标文本:Ran for 45.2s · TTFT 800ms · 12.3 tok/s
  ///(任一缺席即省略对应段;全缺席不渲染本行)。
  String _metricsText() {
    final parts = <String>[
      if (widget.runMs != null) formatDurationMs(widget.runMs!),
      if (widget.ttftMs != null) 'TTFT ${widget.ttftMs!.round()}ms',
      if (widget.tokensPerSecond != null)
        widget.tokensPerSecond! >= 100
            ? '${widget.tokensPerSecond!.round()}/s'
            : '${(widget.tokensPerSecond! * 10).round() / 10} tok/s',
    ];
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onFork = widget.onFork;
    return Padding(
      padding: const EdgeInsets.only(left: 4, top: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.runMs != null) ...[
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Text(
                _metricsText(),
                key: const ValueKey('assistant-metrics'),
                style: TextStyle(
                  fontSize: 10,
                  color: theme.colorScheme.outline,
                ),
              ),
            ),
          ] else if (widget.time != null) ...[
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Text(
                formatNodeTime(widget.time!),
                key: const ValueKey('assistant-time'),
                style: TextStyle(
                  fontSize: 10,
                  color: theme.colorScheme.outline,
                ),
              ),
            ),
          ],
          IconButton(
            tooltip: _copied
                ? tr.chat.copiedTooltip
                : tr.chat.copyFullTextTooltip,
            constraints: const BoxConstraints.tightFor(
              width: kNodeTapHeight,
              height: kNodeTapHeight,
            ),
            padding: EdgeInsets.zero,
            onPressed: _copy,
            icon: Icon(
              _copied ? Icons.check : Icons.copy,
              size: 16,
              color: _copied
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outline,
            ),
          ),
          // R2:分叉按钮只在轮末节点渲染(复制与时间照旧)。
          if (onFork != null && widget.turnEnd)
            IconButton(
              tooltip: tr.chat.forkFromHereTooltip,
              constraints: const BoxConstraints.tightFor(
                width: kNodeTapHeight,
                height: kNodeTapHeight,
              ),
              padding: EdgeInsets.zero,
              onPressed: () => onFork(widget.seq),
              icon: Icon(
                Icons.call_split,
                size: 16,
                color: theme.colorScheme.outline,
              ),
            ),
        ],
      ),
    );
  }
}

/// think 折叠块:**始终默认收起**(直播中也不抢占滚动),整行 ≥44dp 可点,
/// 展开显示全文。直播(streaming)时标题行显示思考正文的最后一行
/// (过滤空行与首尾空白):未超宽 = 逐字追加的打字效果;超宽后窗口锚定
/// 行尾向左滑动(最右字符永远是最新字符);定稿后恢复常规「思考过程」标题。
/// 定稿推理预览(首行)不放在这里 —— 本 App 思考块多在「工作过程」组卡内,
/// 预览由组头承担(web settledReasoningPreview 的对应面;独立思考块保持
/// 「思考过程」标题,单行思考块收起态标题=全文的退化不值得)。
class _ThinkBlock extends StatefulWidget {
  const _ThinkBlock({
    required this.text,
    this.streaming = false,
    this.selectable = true,
  });
  final String text;
  final bool streaming;

  /// 展开态正文是否可长按选择(R3)。标题行不受影响(它就是开合手柄)。
  /// 多选激活时置 false(退回 Text),避免选择手势与多选手势互抢。
  final bool selectable;

  @override
  State<_ThinkBlock> createState() => _ThinkBlockState();
}

class _ThinkBlockState extends State<_ThinkBlock> {
  bool _userExpanded = false;

  /// 展开态展示上限(字符);超长思考全文走分块查看器。
  static const int _kThinkCap = 6000;
  bool get _truncated => widget.text.length > _kThinkCap;
  String get _cappedText => _truncated
      ? '${widget.text.substring(0, _kThinkCap)}\n${tr.chat.thinkTruncatedSuffix(widget.text.length)}'
      : widget.text;

  /// 收起态标题行文本:直播中 = 正文最后一个非空行(跑马灯滚动);
  /// 否则「思考过程」。只扫描末尾窗口:全文 split 是 O(n)/帧,
  /// 长思考(几十 KB)在高频重建下是明确的卡顿源。
  static const int _kHeadlineWindow = 800;
  String get _headline {
    if (!widget.streaming) return tr.chat.thinkingTitle;
    final t = widget.text;
    final window = t.length > _kHeadlineWindow
        ? t.substring(t.length - _kHeadlineWindow)
        : t;
    final lines = window.split('\n');
    for (var i = lines.length - 1; i >= 0; i--) {
      final s = lines[i].trim();
      if (s.isNotEmpty) return s;
    }
    return tr.chat.thinkingEllipsis;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final expanded = _userExpanded;
    final headline = _headline;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: widget.streaming
              ? theme.colorScheme.tertiary.withValues(alpha: .5)
              : theme.colorScheme.outlineVariant.withValues(alpha: .4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _userExpanded = !_userExpanded),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: kNodeTapHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Icon(
                      widget.streaming
                          ? Icons.psychology
                          : Icons.psychology_outlined,
                      size: 18,
                      color: theme.colorScheme.tertiary,
                    ),
                    const SizedBox(width: 8),
                    if (widget.streaming && !expanded)
                      // 直播标记小点:与滚动末行并存,提示仍在思考。
                      Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.tertiary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    Expanded(
                      child: widget.streaming
                          // 直播标题行:未超宽=打字效果;超宽=窗口锚定行尾
                          // 向左滑(最右字符永远是最新字符)。
                          ? RepaintBoundary(
                              child: _TailScrollText(
                                text: headline,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                  color: theme.colorScheme.tertiary,
                                ),
                              ),
                            )
                          : Text(
                              headline,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                    ),
                    if (widget.streaming && !expanded) ...[
                      Text(
                        tr.chat.thinkingBadge,
                        style: TextStyle(
                          fontSize: 11,
                          color: theme.colorScheme.tertiary.withValues(
                            alpha: .9,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Icon(
                      expanded ? Icons.expand_less : Icons.expand_more,
                      size: 18,
                      color: theme.colorScheme.outline,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (expanded) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
              // R3:展开正文一律 SelectableText(长按可选中复制,标题行照旧
              // 只做开合)。流式期改用 Text 的旧优化让位于「正文可选中」的
              // 交互要求;多选激活时(selectable=false)才退回 Text ——
              // 那时长按/点按必须归多选手势。
              child: widget.selectable
                  ? SelectableText(
                      _cappedText,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    )
                  : Text(
                      _cappedText,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
            ),
            if (_truncated)
              Padding(
                padding: const EdgeInsets.only(left: 12, bottom: 10),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => showChunkedTextDialog(
                      context,
                      title: tr.chat.thinkFullTextTitle,
                      text: widget.text,
                    ),
                    icon: const Icon(Icons.fullscreen, size: 15),
                    label: Text(
                      tr.chat.viewFullThinkingLabel,
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// 尾随滚动标题行(打字 → 满行后向左滑的走马灯):
/// 行内容未超宽时静止 —— 流式追加新字符即天然的「打字效果」;
/// 一旦超出可视宽,窗口**始终锚定行尾** —— 最右字符永远是最新字符,
/// 后续新字符到达时整行向左平滑滑出(指数趋近,远快近缓),
/// 用户在任何时刻都看得到正在生成的字符(终端式跟随,不是从头到尾
/// 的循环滚动 —— 那种方式下新字符要等整轮滚完才可见)。
/// 行切换(新行开头不同)时立即回到行首,重新开始打字。
/// 动画只驱动 Transform(Ticker 每帧小步更新 + RepaintBoundary 隔离),
/// 作用域仅本组件,与 15Hz 节流的文本更新互不放大。
class _TailScrollText extends StatefulWidget {
  const _TailScrollText({required this.text, required this.style});

  final String text;
  final TextStyle style;

  @override
  State<_TailScrollText> createState() => _TailScrollTextState();
}

class _TailScrollTextState extends State<_TailScrollText>
    with SingleTickerProviderStateMixin {
  // initState 立即创建(late final 惰性求值会让「从未滑过」的实例在
  // dispose 时才首次初始化,于已反激活 element 上查 TickerMode 而炸)。
  late final Ticker _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
  }

  double _dx = 0; // 当前水平位移(≤0;0 = 显示行首)。
  double _targetDx = 0;
  Duration _lastElapsed = Duration.zero;
  double _viewportWidth = 0;
  double _textWidth = -1;
  String? _measuredText;
  TextScaler? _measuredScaler;

  /// 指数趋近速率(1/s):每帧靠近剩余距离的固定比例 → 远时快、近时缓
  /// 的自然滑动;12/s 约百毫秒级到位,与流式追加节奏匹配不堆积。
  static const double _kApproach = 12;
  static const double _kSnap = 0.25; // 收敛阈值(px):小于即贴齐停表。

  void _onTick(Duration elapsed) {
    final dt = ((elapsed - _lastElapsed).inMicroseconds / 1e6).clamp(
      0.001,
      0.05,
    );
    _lastElapsed = elapsed;
    final gap = _targetDx - _dx;
    if (gap.abs() <= _kSnap) {
      _dx = _targetDx;
      _ticker.stop();
    } else {
      _dx += gap * (dt * _kApproach).clamp(0.0, 1.0);
    }
    setState(() {});
  }

  void _measure(TextScaler scaler) {
    if (_measuredText == widget.text && _measuredScaler == scaler) return;
    _measuredText = widget.text;
    _measuredScaler = scaler;
    final painter = TextPainter(
      text: TextSpan(text: widget.text, style: widget.style),
      textScaler: scaler,
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    _textWidth = painter.width;
    painter.dispose();
  }

  /// 重新计算锚点 = -(文本宽-视口宽)(下限 0);距离大则启动滑动。
  void _retarget() {
    final overflow = _textWidth - _viewportWidth;
    _targetDx = overflow > 0 ? -overflow : 0;
    if ((_targetDx - _dx).abs() > _kSnap) {
      if (!_ticker.isActive) {
        _lastElapsed = Duration.zero;
        _ticker.start();
      }
    } else {
      _dx = _targetDx;
      _ticker.stop();
    }
  }

  @override
  void didUpdateWidget(_TailScrollText old) {
    super.didUpdateWidget(old);
    _measure(_measuredScaler ?? TextScaler.noScaling);
    final grew = widget.text.startsWith(old.text);
    _retarget();
    if (!grew) {
      // 新行(开头不同):立刻静止在新锚点(通常行首 0)→ 重新「打字」。
      _dx = _targetDx;
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        _viewportWidth = constraints.maxWidth;
        _measure(scaler);
        _retarget(); // 幂等:文本/视口/缩放任一变化后重新锚定。
        return ClipRect(
          child: Transform.translate(
            offset: Offset(_dx, 0),
            child: Text(
              widget.text,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.visible,
              style: widget.style,
            ),
          ),
        );
      },
    );
  }
}

/// 整轮过程控件行(web TurnProcessNodeView 的 Flutter 版):已闭合轮的
/// 耗时/状态抬头。web 语义:正常完成=「已完成，用时 X」(≥1s,分秒不补零,
/// 满 60 分用小时);用户停止/崩溃=「已停止」;失败=「处理失败」。
/// [interactive] = 档位允许折叠且资格无损(点按开合,状态由列表侧持有);
/// 显示但不可点 = 状态抬头(已停止/处理失败/verbose 的不可收起抬头)。
/// 轻量行无卡片容器(web 同为文本按钮形态);触控行 ≥44dp。
class _TurnControlRow extends StatelessWidget {
  const _TurnControlRow({
    required this.item,
    required this.open,
    required this.onToggle,
  });

  final TurnControlItem item;
  final bool open;
  final ValueChanged<bool> onToggle;

  (IconData, String) _label() {
    final analysis = item.analysis;
    switch (analysis.endKind) {
      case TurnEndKind.failed:
        return (Icons.error_outline, tr.chat.turnFailedLabel);
      case TurnEndKind.stopped:
        return (Icons.stop_circle_outlined, tr.chat.turnStoppedLabel);
      case TurnEndKind.completed:
        final ms = analysis.durationMs;
        if (ms != null) {
          final totalSeconds = (ms / 1000).floor();
          return (
            Icons.task_alt,
            tr.chat.turnCompletedTook(tr.chat.turnDuration(totalSeconds)),
          );
        }
        return (Icons.task_alt, tr.chat.turnCompletedLabel);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, label) = _label();
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: item.interactive ? () => onToggle(!open) : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kNodeTapHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          child: Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: item.interactive
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outline,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  key: const ValueKey('turn-control-label'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: theme.colorScheme.onSurfaceVariant,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              if (item.interactive)
                Icon(
                  open ? Icons.expand_less : Icons.expand_more,
                  size: 18,
                  color: theme.colorScheme.outline,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 「工作过程」组卡(工作步骤展示批,web process group 的 Flutter 版):
/// 同一轮次窗口内连续的 think/tool 节点收进一张卡(web「从 read 换成 bash
/// 不拆组、阶段回复拆组」同规 —— 连续段由 transcript_view 切好,此处只渲染)。
/// - live(所属轮未结束):liveProcessDetail 开 → 标题跑马灯实时明细
///   (思考尾行/运行中工具名);关(compact)→ 静态活动文案;图标 = spinner。
/// - settled:标题「工作过程」+ 步数;settledReasoningPreview 开 → 第二行
///   推理预览首行(compact 关)。
/// 默认收起(web 组初始收起);展开 = 成员逐节点经 [buildMember] 渲染,
/// 工具卡展开/多选壳/链接外开等成员交互原样保留。
/// **只做折叠容器,不做整轮折叠**(web 另有「整轮控件」「收起时机」
/// 「收起后显示的回复」三个独立设置,本批不做)。
class _ProcessGroupCard extends StatefulWidget {
  const _ProcessGroupCard({
    required this.group,
    required this.policy,
    required this.buildMember,
  });

  final ProcessGroupDisplayItem group;
  final TranscriptViewPolicy policy;

  /// 成员渲染回调(宿主列表的 _nodeWidget:携带档位、多选壳、附件 fetcher
  /// 等宿主上下文 —— 卡自身只做折叠容器,不持有宿主依赖)。
  final Widget Function(BuildContext, ChatNode) buildMember;

  @override
  State<_ProcessGroupCard> createState() => _ProcessGroupCardState();
}

class _ProcessGroupCardState extends State<_ProcessGroupCard> {
  bool _expanded = false;

  /// 实时明细文本(仅 live 且 liveProcessDetail):末尾流式思考的最后一行,
  /// 其次运行中工具名;都缺席 = null(标题回落活动文案)。
  String? get _liveDetail {
    if (!widget.policy.liveProcessDetail) return null;
    final members = widget.group.members;
    for (final node in members.reversed) {
      if (node is ChatNodeThink && node.streaming) {
        final lines = node.text.split('\n');
        for (var i = lines.length - 1; i >= 0; i--) {
          final s = lines[i].trim();
          if (s.isNotEmpty) return s;
        }
      }
    }
    for (final node in members.reversed) {
      if (node is ChatNodeTool && node.status == ToolStatus.running) {
        return _toolLabel(node.toolName);
      }
    }
    return null;
  }

  /// 静态活动文案(live 且无明细 / compact):运行中工具名优先,否则
  /// 「思考中…」。web compact 用活动类别词表(正在读取文件…),App 简化为
  /// 工具名 + 思考中文案,活动语义等价、词条面少 14 语言 ×N 键。
  String get _liveActivity {
    for (final node in widget.group.members.reversed) {
      if (node is ChatNodeTool && node.status == ToolStatus.running) {
        return _toolLabel(node.toolName);
      }
    }
    return tr.chat.thinkingEllipsis;
  }

  /// 定稿组头类别摘要(web processTitle:按出现的活动类别组句,如
  /// 「思考、读取文件」):思考在前,工具按首次出现序去重;web 的
  /// 连接词/前缀折叠与 more 截断从简为顿号连接。
  String get _settledSummary {
    final parts = <String>[];
    var hasThink = false;
    final toolLabels = <String>[];
    for (final node in widget.group.members) {
      if (node is ChatNodeThink) {
        hasThink = true;
      } else if (node is ChatNodeTool) {
        final label = _toolKindLabel(node.toolName);
        if (!toolLabels.contains(label)) toolLabels.add(label);
      } else if (node is ChatNodeTodo) {
        final label = tr.chat.toolNameUpdateTodos;
        if (!toolLabels.contains(label)) toolLabels.add(label);
      } else if (node is ChatNodeWorkflowRun) {
        final label = tr.chat.toolNameSubagent;
        if (!toolLabels.contains(label)) toolLabels.add(label);
      }
    }
    if (hasThink) parts.add(tr.chat.processKindThinking);
    parts.addAll(toolLabels);
    return parts.join(tr.chat.processSummarySeparator);
  }

  @override
  Widget build(BuildContext context) {
    final group = widget.group;
    final theme = Theme.of(context);
    final live = group.live;
    final detail = live ? _liveDetail : null;
    final title = live ? (detail ?? _liveActivity) : _settledSummary;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: live
              ? theme.colorScheme.tertiary.withValues(alpha: .5)
              : theme.colorScheme.outlineVariant.withValues(alpha: .4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _expanded = !_expanded),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: kNodeTapHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    // live=spinner(同工具卡);定稿=步骤清单图标。
                    if (live)
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          valueColor: AlwaysStoppedAnimation(
                            theme.colorScheme.tertiary,
                          ),
                        ),
                      )
                    else
                      Icon(
                        Icons.format_list_numbered,
                        size: 18,
                        color: theme.colorScheme.outline,
                      ),
                    const SizedBox(width: 8),
                    if (live && !_expanded)
                      Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.tertiary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (live && detail != null && !_expanded)
                            // 实时明细跑马灯(与 think 直播标题同款几何)。
                            RepaintBoundary(
                              child: _TailScrollText(
                                text: detail,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                  color: theme.colorScheme.tertiary,
                                ),
                              ),
                            )
                          else
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: live
                                    ? theme.colorScheme.tertiary
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (!live) ...[
                      const SizedBox(width: 8),
                      Text(
                        tr.chat.processStepsCount(group.members.length),
                        style: TextStyle(
                          fontSize: 11,
                          color: theme.colorScheme.outline,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                    Icon(
                      _expanded ? Icons.expand_less : Icons.expand_more,
                      size: 18,
                      color: theme.colorScheme.outline,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.only(left: 4, right: 4, bottom: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final member in group.members)
                    widget.buildMember(context, member),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// 工具卡:状态色左缘条 + 图标 + 名称 + 摘要行;点击展开输入/输出详情
/// (等宽横向滚动),详情内常显「全屏查看」与「复制」按钮 → 全屏 dialog。
/// 状态色:运行/成功/失败/中断;运行中标题带旋转指示。
class _ToolCard extends StatefulWidget {
  const _ToolCard({required this.node, this.sessionId, this.fetcher});
  final ChatNodeTool node;
  final String? sessionId;
  final AttachmentFetchView? fetcher;

  @override
  State<_ToolCard> createState() => _ToolCardState();
}

class _ToolCardState extends State<_ToolCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final node = widget.node;
    final theme = Theme.of(context);
    final color = _statusColor(context, node.status);
    final running = node.status == ToolStatus.running;
    final imageRow =
        (node.images.isNotEmpty &&
            widget.sessionId != null &&
            widget.fetcher != null)
        ? MessageImages(
            sessionId: widget.sessionId!,
            refs: node.images,
            fetcher: widget.fetcher!,
          )
        : null;
    final card = Container(
      key: ValueKey('tool-card-${node.seq}'),
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: .4),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        // 左缘色条改 Stack 覆盖:IntrinsicHeight 的高度取自 intrinsic 计算,
        // 而横向滚动的等宽文本在 intrinsic 阶段按卡宽折行、实际布局却横向
        // 延展不折行 —— 两套高度不一致,展开态就出现大半空白。
        child: Stack(
          children: [
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: 3.5,
              child: Container(color: color.withValues(alpha: .85)),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 3.5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  InkWell(
                    onTap: () => setState(() => _expanded = !_expanded),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: kNodeTapHeight,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            if (running)
                              SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  valueColor: AlwaysStoppedAnimation(color),
                                ),
                              )
                            else
                              Icon(
                                _toolIcon(node.toolName),
                                size: 18,
                                color: color,
                              ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _toolLabel(node.toolName),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                  if (node.summary != null &&
                                      node.summary!.isNotEmpty)
                                    Text(
                                      node.summary!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: theme
                                            .colorScheme
                                            .onSurfaceVariant
                                            .withValues(alpha: .85),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (toolDurationText(node) != null)
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: Text(
                                  toolDurationText(node)!,
                                  key: const ValueKey('tool-duration'),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: theme.colorScheme.outline,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            _StatusBadge(status: node.status),
                            Icon(
                              _expanded ? Icons.expand_less : Icons.expand_more,
                              size: 18,
                              color: theme.colorScheme.outline,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (_expanded) ...[
                    Divider(
                      height: 1,
                      color: theme.colorScheme.outlineVariant.withValues(
                        alpha: .35,
                      ),
                    ),
                    _ToolDetail(node: node),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (imageRow == null) return card;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        card,
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 2, 4, 4),
          child: imageRow,
        ),
      ],
    );
  }
}

/// 工具详情:输入/输出(等宽、横向滚动)+ 复制/全屏查看按钮。
class _ToolDetail extends StatelessWidget {
  const _ToolDetail({required this.node});
  final ChatNodeTool node;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inputText = _formatValue(node.input);
    final outputText = _formatValue(node.output);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (node.error != null && node.error!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer.withValues(
                    alpha: .55,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  tr.chat.toolErrorLine(node.error!),
                  style: TextStyle(
                    color: theme.colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          if (inputText.isNotEmpty) ...[
            _detailLabel(context, tr.chat.toolInputLabel),
            _MonoScroll(text: inputText),
          ],
          if (outputText.isNotEmpty) ...[
            const SizedBox(height: 8),
            _detailLabel(context, tr.chat.toolOutputLabel),
            _MonoScroll(text: outputText),
          ],
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () {
                  Clipboard.setData(
                    ClipboardData(text: node.output?.toString() ?? outputText),
                  );
                  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                    SnackBar(
                      duration: const Duration(milliseconds: 1200),
                      content: Text(tr.chat.clipboardCopiedToast),
                    ),
                  );
                },
                icon: const Icon(Icons.copy, size: 16),
                label: Text(tr.chat.copyButtonLabel),
              ),
              TextButton.icon(
                // hover 语义改常显按钮:全屏 dialog(移动友好)。
                onPressed: () => _openFullscreen(context),
                icon: const Icon(Icons.fullscreen, size: 16),
                label: Text(tr.chat.viewFullscreenButtonLabel),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detailLabel(BuildContext context, String text) => Row(
    children: [
      Container(
        width: 3,
        height: 12,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: .6),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      const SizedBox(width: 6),
      Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
      ),
    ],
  );

  void _openFullscreen(BuildContext context) {
    // 分块虚拟化:巨型输出(百 KB 级)单个 SelectableText 会卡布局。
    showChunkedTextDialog(
      context,
      title: node.toolName,
      text: _fullscreenText(),
    );
  }

  String _fullscreenText() {
    final parts = <String>[tr.chat.toolHeaderLine(node.toolName)];
    if (node.callId != null) {
      parts.add(tr.chat.callIdLine(node.callId!));
    }
    final input = _formatValue(node.input);
    if (input.isNotEmpty) {
      parts.add(tr.chat.toolInputBlock(input));
    }
    final output = _formatValue(node.output);
    if (output.isNotEmpty) {
      parts.add(tr.chat.toolOutputBlock(output));
    }
    if (node.error != null && node.error!.isNotEmpty) {
      parts.add(tr.chat.toolErrorBlock(node.error!));
    }
    return parts.join('\n');
  }
}

/// 等宽 + 横向滚动块(宽内容不挤爆行)。
/// 展示截断:超过 [_kInlineCap] 字符只渲染首段(巨型工具输出的单个
/// SelectableText 布局会卡 UI);完整内容走全屏分块查看器。
class _MonoScroll extends StatelessWidget {
  const _MonoScroll({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final shown = _capForDisplay(text);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(6),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SelectableText(
          shown,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
        ),
      ),
    );
  }
}

/// 行内展示截断阈值(字符)。工具输出/原始 JSON 常见数十 KB,全量塞进
/// 单个 SelectableText 会同步布局卡帧;行内只给首段,全文走分块查看器。
const int _kInlineCap = 4000;

String _capForDisplay(String text) {
  if (text.length <= _kInlineCap) return text;
  return '${text.substring(0, _kInlineCap)}\n${tr.chat.displayTruncatedSuffix(text.length)}';
}

/// 分块文本查看器:按 [_kChunkChars] 切片进 ListView.builder,只构建可视块;
/// 巨型文本(百 KB 级工具输出/推理全文)也能流畅滚动。选择以块为单位。
class ChunkedTextViewer extends StatelessWidget {
  const ChunkedTextViewer({
    super.key,
    required this.text,
    this.mono = true,
    this.fontSize = 13,
  });
  final String text;
  final bool mono;
  final double fontSize;

  /// 单块字符数(块内单个 SelectableText,块间虚拟化)。
  static const int _kChunkChars = 6000;

  @override
  Widget build(BuildContext context) {
    final chunks = <String>[];
    for (var i = 0; i < text.length; i += _kChunkChars) {
      chunks.add(
        text.substring(
          i,
          (i + _kChunkChars) < text.length ? i + _kChunkChars : text.length,
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: chunks.length,
      itemBuilder: (context, i) => SelectableText(
        chunks[i],
        style: TextStyle(
          fontFamily: mono ? 'monospace' : null,
          fontSize: fontSize,
          height: 1.4,
        ),
      ),
    );
  }
}

/// 打开全屏分块查看器(工具详情/思考全文共用)。
void showChunkedTextDialog(
  BuildContext context, {
  required String title,
  required String text,
  String? copyLabel,
}) {
  showDialog<void>(
    context: context,
    builder: (context) => Dialog.fullscreen(
      child: Scaffold(
        appBar: AppBar(
          title: Text(title, overflow: TextOverflow.ellipsis),
          actions: [
            IconButton(
              tooltip: tr.chat.copyAllTooltip,
              onPressed: () {
                Clipboard.setData(ClipboardData(text: text));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    duration: const Duration(milliseconds: 1200),
                    content: Text(tr.chat.clipboardCopiedToast),
                  ),
                );
              },
              icon: const Icon(Icons.copy),
            ),
            IconButton(
              tooltip: tr.chat.fullscreenCloseTooltip,
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        body: ChunkedTextViewer(text: text),
      ),
    ),
  );
}

/// 状态徽标:色点 + 状态词(运行中/成功/失败/中断)。
class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final ToolStatus status;

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(context, status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(
            _statusLabel(status),
            style: TextStyle(fontSize: 11, color: color),
          ),
        ],
      ),
    );
  }
}

Color _statusColor(BuildContext context, ToolStatus status) {
  final scheme = Theme.of(context).colorScheme;
  return switch (status) {
    ToolStatus.running => scheme.primary,
    ToolStatus.success => Colors.green.shade700,
    ToolStatus.failed => scheme.error,
    ToolStatus.interrupted => Colors.orange.shade800,
  };
}

String _statusLabel(ToolStatus status) => switch (status) {
  ToolStatus.running => tr.chat.statusRunning,
  ToolStatus.success => tr.chat.statusSuccess,
  ToolStatus.failed => tr.chat.statusFailed,
  ToolStatus.interrupted => tr.chat.statusInterrupted,
};

/// 常用工具 → 人类可读名称。
/// 工具类目词(不带「· 原名」后缀;组摘要用 —— web 摘要按活动类别组句)。
String _toolKindLabel(String toolName) {
  final n = toolName.toLowerCase();
  return switch (n) {
    'bash' || 'shell' => tr.chat.toolNameTerminal,
    'read' => tr.chat.toolNameReadFile,
    'write' => tr.chat.toolNameWriteFile,
    'edit' => tr.chat.toolNameEditFile,
    'glob' => tr.chat.toolNameFindFiles,
    'grep' => tr.chat.toolNameSearchContent,
    'todo_write' || 'todo' => tr.chat.toolNameUpdateTodos,
    'web_search' || 'websearch' => tr.chat.toolNameWebSearch,
    'run_code' => tr.chat.toolNameRunCode,
    'ask_user_question' || 'ask' => tr.chat.toolNameAskUser,
    _ when n.contains('goal') => tr.chat.toolNameManageGoals,
    _ when n.contains('skill') => tr.chat.toolNameInvokeSkill,
    _ when n.contains('workflow') => tr.chat.toolNameWorkflowCard,
    _ when n.contains('subagent') || n.contains('agent') =>
      tr.chat.toolNameSubagent,
    _ => toolName,
  };
}

String _toolLabel(String toolName) {
  final mapped = _toolKindLabel(toolName);
  return mapped == toolName ? toolName : '$mapped · $toolName';
}

IconData _toolIcon(String toolName) {
  final n = toolName.toLowerCase();
  if (n.contains('bash') ||
      n.contains('shell') ||
      n.contains('exec') ||
      n.contains('sh')) {
    return Icons.terminal;
  }
  if (n.contains('todo') || n.contains('plan')) {
    return Icons.checklist;
  }
  if (n.contains('ask') || n.contains('question')) {
    return Icons.contact_support_outlined;
  }
  if (n.contains('goal')) {
    return Icons.flag_outlined;
  }
  if (n.contains('workflow')) {
    return Icons.account_tree_outlined;
  }
  if (n.contains('subagent') || n.contains('agent')) {
    return Icons.smart_toy_outlined;
  }
  if (n.contains('write') ||
      n.contains('edit') ||
      n.contains('file') ||
      n.contains('patch')) {
    return Icons.edit_document;
  }
  if (n.contains('search') ||
      n.contains('web') ||
      n.contains('browse') ||
      n.contains('fetch')) {
    return Icons.travel_explore;
  }
  if (n.contains('read') || n.contains('view') || n.contains('ls')) {
    return Icons.menu_book;
  }
  return Icons.construction;
}

/// todo 计划快照:进度条 + 状态计数 + 明细折叠。
class _TodoCard extends StatelessWidget {
  const _TodoCard({required this.node});
  final ChatNodeTodo node;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allDone = node.total > 0 && node.done == node.total;
    final progress = node.total == 0 ? 0.0 : node.done / node.total;
    final color = allDone ? Colors.green.shade700 : theme.colorScheme.primary;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: .4),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  allDone ? Icons.check_circle : Icons.checklist,
                  size: 18,
                  color: color,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    allDone
                        ? tr.chat.todoAllDone(node.total)
                        : tr.chat.todoProgress(node.total, node.done),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 4,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 压缩检查点:可展开行(默认收起),展开显示摘要/消息数。
class _CompactionRow extends StatefulWidget {
  const _CompactionRow({required this.node});
  final ChatNodeCompaction node;

  @override
  State<_CompactionRow> createState() => _CompactionRowState();
}

class _CompactionRowState extends State<_CompactionRow> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final node = widget.node;
    final kindLabel = switch (node.kind) {
      'start' => tr.chat.compactionStartLabel,
      'end' => tr.chat.compactionEndLabel,
      'summary' => tr.chat.compactionSummaryLabel,
      'prune' => tr.chat.compactionPruneLabel,
      _ => tr.chat.compactionGenericLabel,
    };
    final detail =
        node.summary ??
        (node.messages != null
            ? tr.chat.compactionMessagesDetail(node.messages!)
            : null);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow.withValues(alpha: .6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: .35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _expanded = !_expanded),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.compress,
                      size: 18,
                      color: theme.colorScheme.outline,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        detail == null ? kindLabel : '$kindLabel · $detail',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(
                      _expanded ? Icons.expand_less : Icons.expand_more,
                      size: 18,
                      color: theme.colorScheme.outline,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_expanded && node.summary != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: SelectableText(
                node.summary!,
                style: const TextStyle(fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }
}

/// 重试/错误的内联细行(非卡片,不占触控目标——纯信息)。
class _InlineNotice extends StatelessWidget {
  const _InlineNotice({
    required this.icon,
    required this.text,
    required this.color,
  });
  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 12, color: color, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}

String _retryText(ChatNodeRetry node) {
  final attempt = node.attempt == null
      ? ''
      : (node.maxRetries != null
            ? tr.chat.retryAttemptRange(node.attempt!, node.maxRetries!)
            : tr.chat.retryAttemptSingle(node.attempt!));
  final head = tr.chat.retryTitle(attempt);
  final reason = node.reason;
  return reason == null || reason.isEmpty ? head : '$head: $reason';
}

/// A2/A15 时间格式化:同日 HH:mm,跨日补日期(web use-calendar-day 语义)。
String formatNodeTime(double epochMs) {
  final dt = DateTime.fromMillisecondsSinceEpoch(epochMs.round());
  final now = DateTime.now();
  final hh = dt.hour.toString().padLeft(2, '0');
  final mm = dt.minute.toString().padLeft(2, '0');
  final sameDay =
      dt.year == now.year && dt.month == now.month && dt.day == now.day;
  if (sameDay) return '$hh:$mm';
  return '${dt.month}/${dt.day} $hh:$mm';
}

/// A4 工具耗时:call→result 墙钟;web formatDuration 同款(45.2s / 2m42s)。
String? toolDurationText(ChatNodeTool node) {
  final call = node.callTime;
  final end = node.resultTime;
  if (call == null || end == null || end <= call) return null;
  return formatDurationMs(end - call);
}

/// web StatsLine.formatDuration 的 Dart 版。
String formatDurationMs(double ms) {
  final s = ms / 1000;
  if (s < 60) return '${(s * 10).round() / 10}s';
  final whole = s.round();
  return '${whole ~/ 60}m${whole % 60}s';
}

/// A5 注入上下文行:左侧低调折叠行(web ContextInjectionRow 对齐)。
/// 头部 = 「上下文注入/召回」 + 生产者标签;展开显示正文(截断保护)。
class _ContextRow extends StatefulWidget {
  const _ContextRow({required this.node});
  final ChatNodeContextRow node;

  @override
  State<_ContextRow> createState() => _ContextRowState();
}

class _ContextRowState extends State<_ContextRow> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final node = widget.node;
    final title = node.recall
        ? tr.chat.contextRecallLabel
        : tr.chat.contextInjectLabel;
    final label = node.provenanceLabel;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => setState(() => _expanded = !_expanded),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: kNodeTapHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.browse_gallery_outlined,
                      size: 15,
                      color: theme.colorScheme.outline,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      title,
                      key: const ValueKey('context-row-title'),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (label != null && label.isNotEmpty) ...[
                      Text(
                        ' · ',
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.outline,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ] else
                      const Spacer(),
                    if (node.summary != null && node.summary!.isNotEmpty)
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 120),
                        child: Text(
                          node.summary!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          key: const ValueKey('context-row-summary'),
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.colorScheme.outline,
                          ),
                        ),
                      ),
                    Icon(
                      _expanded ? Icons.expand_less : Icons.expand_more,
                      size: 16,
                      color: theme.colorScheme.outline,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_expanded && node.text != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 2, 10, 8),
              child: _MonoScroll(text: _capForDisplay(node.text!)),
            ),
        ],
      ),
    );
  }
}

/// B1 命令卡(web CommandNode/GenericCommandCard 对齐):/cmd 执行痕迹。
class _CommandCard extends StatelessWidget {
  const _CommandCard({required this.node});
  final ChatNodeCommand node;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ok = node.done && node.outcomeKind == 'success';
    final failed = node.done && node.outcomeKind != null && !ok;
    final color = failed
        ? theme.colorScheme.error
        : ok
        ? Colors.green.shade700
        : theme.colorScheme.primary;
    final title = node.name == null
        ? tr.chat.commandCardTitle
        : '/${node.name!}';
    final detail = node.done
        ? (node.outcomeText ?? (node.outcomeKind ?? ''))
        : tr.chat.commandRunningStatus;
    return Container(
      key: ValueKey('command-card-${node.seq}'),
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow.withValues(alpha: .6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: .35),
        ),
      ),
      child: Row(
        children: [
          Icon(
            node.done
                ? (ok ? Icons.check_circle_outline : Icons.error_outline)
                : Icons.terminal,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              detail.isEmpty ? title : '$title · $detail',
              key: const ValueKey('command-card-title'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A7 workflow 运行卡:阶段分组 + 成员状态(web WorkflowRunCard 对齐)。
/// [onOpenChild] = 点击成员行打开子会话 transcript(A10 联动)。
class _WorkflowRunCard extends StatelessWidget {
  const _WorkflowRunCard({required this.node, this.onOpenChild});
  final ChatNodeWorkflowRun node;
  final void Function(String childId)? onOpenChild;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (node.status) {
      'completed' => Colors.green.shade700,
      'failed' => theme.colorScheme.error,
      'cancelled' || 'interrupted' => Colors.orange.shade800,
      _ => theme.colorScheme.primary,
    };
    final statusLabel = switch (node.status) {
      'running' => tr.chat.statusRunning,
      'completed' => tr.chat.workflowCompletedStatus,
      'failed' => tr.chat.statusFailed,
      'cancelled' => tr.chat.workflowCancelledStatus,
      _ => tr.chat.workflowInterruptedStatus,
    };
    return Container(
      key: ValueKey('workflow-card-${node.seq}'),
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: .4),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: 3.5,
              child: Container(color: color.withValues(alpha: .85)),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 3.5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: kNodeTapHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          if (node.status == 'running')
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                valueColor: AlwaysStoppedAnimation(color),
                              ),
                            )
                          else
                            Icon(
                              Icons.account_tree_outlined,
                              size: 16,
                              color: color,
                            ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              tr.chat.workflowTitled(node.name),
                              key: const ValueKey('workflow-card-title'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          Text(
                            statusLabel,
                            style: TextStyle(fontSize: 11, color: color),
                          ),
                        ],
                      ),
                    ),
                  ),
                  for (final phase in node.phases) ...[
                    Divider(
                      height: 1,
                      color: theme.colorScheme.outlineVariant.withValues(
                        alpha: .3,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 6, 12, 2),
                      child: Text(
                        phase.phase == null
                            ? tr.chat.workflowDefaultPhase
                            : tr.chat.workflowPhaseHeader(phase.phase!),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.outline,
                        ),
                      ),
                    ),
                    for (final m in phase.members)
                      InkWell(
                        onTap: onOpenChild == null || m.childId.isEmpty
                            ? null
                            : () => onOpenChild!(m.childId),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _workflowMemberIcon(m.status),
                                size: 14,
                                color: _workflowMemberColor(context, m.status),
                              ),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Text(
                                  m.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              Text(
                                _workflowMemberLabel(m.status),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: _workflowMemberColor(
                                    context,
                                    m.status,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                  const SizedBox(height: 6),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

IconData _workflowMemberIcon(String status) => switch (status) {
  'completed' => Icons.check_circle_outline,
  'failed' => Icons.error_outline,
  'cancelled' || 'interrupted' => Icons.remove_circle_outline,
  _ => Icons.smart_toy_outlined,
};

Color _workflowMemberColor(BuildContext context, String status) {
  final scheme = Theme.of(context).colorScheme;
  return switch (status) {
    'completed' => Colors.green.shade700,
    'failed' => scheme.error,
    'cancelled' || 'interrupted' => Colors.orange.shade800,
    _ => scheme.primary,
  };
}

String _workflowMemberLabel(String status) => switch (status) {
  'running' => tr.chat.statusRunning,
  'completed' => tr.chat.workflowMemberDone,
  'failed' => tr.chat.statusFailed,
  'cancelled' => tr.chat.workflowMemberCancelled,
  _ => tr.chat.statusInterrupted,
};

class _NoticeRow extends StatelessWidget {
  const _NoticeRow({required this.node});
  final ChatNodeNotice node;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Container(
        constraints: const BoxConstraints(minHeight: kNodeTapHeight),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest.withValues(alpha: .58),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: colors.outlineVariant.withValues(alpha: .38),
          ),
        ),
        child: Row(
          children: [
            Icon(_noticeIcon(node.icon), size: 17, color: colors.primary),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                node.detail == null || node.detail!.isEmpty
                    ? node.title
                    : '${node.title} · ${node.detail}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.check_circle_outline, size: 15, color: colors.tertiary),
          ],
        ),
      ),
    );
  }
}

IconData _noticeIcon(String icon) => switch (icon) {
  'shield' => Icons.shield_outlined,
  'lock' => Icons.lock_outline,
  'approval' => Icons.verified_outlined,
  'sparkle' => Icons.auto_awesome_outlined,
  'terminal' => Icons.terminal,
  'check' => Icons.check_circle_outline,
  'inbox' => Icons.inbox_outlined,
  'target' => Icons.track_changes_outlined,
  'plan' => Icons.edit_note_outlined,
  'schedule' => Icons.schedule_outlined,
  'workflow' => Icons.account_tree_outlined,
  'agents' => Icons.smart_toy_outlined,
  'stop' => Icons.stop_circle_outlined,
  'warning' => Icons.warning_amber_outlined,
  _ => Icons.info_outline,
};

/// 未知类型兜底:类型名 + 原始 data 折叠展示。
class _UnknownRow extends StatefulWidget {
  const _UnknownRow({required this.node});
  final ChatNodeUnknown node;

  @override
  State<_UnknownRow> createState() => _UnknownRowState();
}

class _UnknownRowState extends State<_UnknownRow> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: .4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _expanded = !_expanded),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: kNodeTapHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.help_outline,
                      size: 18,
                      color: theme.colorScheme.outline,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tr.chat.unknownEventLine(widget.node.type),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                    Icon(
                      _expanded ? Icons.expand_less : Icons.expand_more,
                      size: 18,
                      color: theme.colorScheme.outline,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: _MonoScroll(text: _formatValue(widget.node.data)),
            ),
        ],
      ),
    );
  }
}

/// 值 → 可读文本(Map/List 走缩进 JSON,标量直出)。
String _formatValue(dynamic v) {
  if (v == null) return '';
  if (v is String) return v;
  if (v is num || v is bool) return v.toString();
  try {
    return const JsonEncoder.withIndent('  ').convert(v);
  } catch (_) {
    return v.toString();
  }
}

/// markdown code block(fence)的自定义渲染注册表:语言 banner(等宽
/// 小字)+ 复制按钮(对齐 web ui-primitives CodeBlock.tsx:26-73)。
/// markdown 包把 fence 解析为 tag 'pre',language 藏在
/// element.attributes['class'] = 'language-<lang>'。
final Map<String, MarkdownElementBuilder> _markdownCodeBuilders = {
  'pre': _PreWithCopyBuilder(),
};

class _PreWithCopyBuilder extends MarkdownElementBuilder {
  @override
  bool isBlockElement() => true;

  /// pre 的文本子节点:吞掉交给 visitElementAfterWithContext 统一渲染
  ///(返回占位空盒;flutter_markdown 对有 builder 的 tag 走
  /// visitText→默认 inline 断言路径会炸,必须覆写)。
  @override
  Widget? visitText(md.Text text, TextStyle? preferredStyle) {
    return const SizedBox.shrink();
  }

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    // fence AST:pre > code(class=language-<lang>) > Text(尾部带 \n)。
    // 无语言 fence:code 无 class。
    final child = element.children?.firstOrNull;
    final klass = child is md.Element ? child.attributes['class'] : null;
    final lang = klass != null && klass.startsWith('language-')
        ? klass.substring('language-'.length)
        : null;
    final code = element.textContent.trimRight();
    if (code.isEmpty) return const SizedBox.shrink();
    return _CodeBlockWithCopy(language: lang, code: code);
  }
}

/// 代码块:banner(语言标签 + 复制按钮)+ 等宽横向滚动体。
/// 复制反馈沿用 _AssistantActions 的 ✓ 800ms 模式。
class _CodeBlockWithCopy extends StatefulWidget {
  const _CodeBlockWithCopy({required this.code, this.language});
  final String code;
  final String? language;

  @override
  State<_CodeBlockWithCopy> createState() => _CodeBlockWithCopyState();
}

class _CodeBlockWithCopyState extends State<_CodeBlockWithCopy> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    if (!mounted) return;
    setState(() => _copied = true);
    Future<void>.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final lang = widget.language;
    return Container(
      key: const ValueKey('markdown-code-block'),
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 4, 2, 2),
            child: Row(
              children: [
                if (lang != null && lang.isNotEmpty)
                  Text(
                    lang,
                    key: const ValueKey('code-block-lang'),
                    style: TextStyle(
                      fontSize: 11,
                      fontFamily: 'monospace',
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                const Spacer(),
                SizedBox(
                  width: kNodeTapHeight,
                  height: kNodeTapHeight,
                  child: IconButton(
                    key: const ValueKey('code-block-copy'),
                    tooltip: tr.chat.codeCopyTooltip,
                    onPressed: _copy,
                    iconSize: 15,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: kNodeTapHeight,
                      height: kNodeTapHeight,
                    ),
                    icon: Icon(
                      _copied ? Icons.check : Icons.content_copy,
                      key: ValueKey(
                        _copied ? 'code-copy-done' : 'code-copy-idle',
                      ),
                      size: 15,
                      color: _copied ? colors.primary : colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
            child: Text(
              widget.code,
              style: TextStyle(
                fontSize: 13,
                fontFamily: 'monospace',
                height: 1.45,
                color: colors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
