import 'package:singleman/l10n/sections/chat.dart';

// 抽取批次填充:chat 命名空间 zh 实现(文案为应用源文件原样搬移)。
class ChatZh implements ChatL10n {
  const ChatZh();

  // ── 审批/问答应答 ──
  @override
  String get approvalChannelUnavailable => '审批通道当前不可用';
  @override
  String get approvalLateProcessed => '该审批已被处理(回复过期)';
  @override
  String get approvalRejectedFormat => '审批应答被拒绝: 响应格式问题';
  @override
  String approvalSendFailed(Object error) => '审批应答发送失败: $error';
  @override
  String get questionChannelUnavailable => '交互通道不可用';
  @override
  String answerIncomplete(String detail) => '应答不完整: $detail';
  @override
  String get questionLateProcessed => '该问题已被处理(回复过期)';
  @override
  String get answerRejectedFormat => '应答被拒绝: 响应格式问题';
  @override
  String answerSendFailed(Object error) => '应答发送失败: $error';
  @override
  String get queueRemoveFailed => '移除失败: 这条消息可能已开始发送';
  @override
  String get steerApplyFailed => '插话失败: 这条消息可能已开始发送';
  @override
  String get imagesNotSupported => '当前连接不支持发送图片';

  // ── 侧栏与标题栏动作 ──
  @override
  String get settingsTooltip => '设置';
  @override
  String get newSessionTooltip => '新建会话';
  @override
  String get sessionListTooltip => '会话列表';
  @override
  String get expandSidebarTooltip => '展开侧栏';
  @override
  String get collapseSidebarTooltip => '收起侧栏';
  @override
  String get newSessionHereTooltip => '新建会话(当前工作区)';
  @override
  String get newWorkspaceTooltip => '新建工作区';
  @override
  String get selectSessionFirst => '请先选择一个会话';
  @override
  String get searchHint => '搜索会话或工作区';
  @override
  String get closeSearchTooltip => '关闭搜索';
  @override
  String get addWorkspaceTooltip => '添加工作区';
  @override
  String orderModeTooltip(String modeLabel) => '排序方式:$modeLabel';
  @override
  String groupModeTooltip(String modeLabel) => '分组方式:$modeLabel';

  // ── 远端内容搜索状态行 ──
  @override
  String get searchingStatus => '搜索中…';
  @override
  String get remoteSearchUnavailable => '内容搜索不可用,仅显示标题匹配';
  @override
  String searchResultLimit(int count) => '仅显示前 $count 条';

  // ── 连接状态横幅与徽标 ──
  @override
  String disconnectReason(String reason) => '断线原因: $reason';
  @override
  String get connectionDownNotice => '连接已中断，草稿已保存；恢复后即可发送';
  @override
  String get connectionConnectingNotice => '正在连接主机，仍可继续编辑草稿';
  @override
  String get reconnectNow => '立即重连';
  @override
  String get phaseConnected => '已连接';
  @override
  String get phaseConnecting => '连接中';
  @override
  String get phaseDisconnected => '已断开 · 重试中';
  @override
  String connectedGeneration(int generation) => '已连接 · 第 $generation 代连接';

  // ── 历史装载与会话分叉错误 ──
  @override
  String get historyLoadFailedTitle => '历史消息暂时无法加载';
  @override
  String get reloadAction => '重新加载';
  @override
  String historyLoadFailed(Object error) => '历史消息加载失败: $error';
  @override
  String get historyLoadFailedPrefix => '历史消息加载失败:';
  @override
  String forkFailed(Object error) => '分叉失败: $error';

  // ── 会话行菜单与重命名对话框 ──
  @override
  String get renameAction => '重命名';
  @override
  String get forkHereAction => '在此分叉';
  @override
  String get exportZipAction => '导出 ZIP';
  @override
  String get renameSessionTitle => '重命名会话';
  @override
  String get newTitleHint => '新标题';
  @override
  String get cancelAction => '取消';
  @override
  String get confirmAction => '确定';
  @override
  String get closeAction => '关闭';
  @override
  String get saveAction => '保存';
  @override
  String get retryAction => '重试';
  @override
  String get brandSubtitle => 'AI 工作台';

  // ── 主机切换 ──
  @override
  String get switchHostTooltip => '切换主机';
  @override
  String get addHostPairAction => '添加主机(配对)';

  // ── 空态引导 ──
  @override
  String get emptyHeroImageLabel => 'DshAPP 智能工作台插画';
  @override
  String get readyToStartTitle => '准备好开始了吗？';
  @override
  String get emptyConversationGuide =>
      '选择一个会话，或从侧栏创建新的对话。\n你可以直接描述目标、粘贴代码，或使用 / 命令。';
  @override
  String get hintPillCode => '代码协作';
  @override
  String get hintPillIdeas => '想法梳理';
  @override
  String get hintPillTasks => '任务执行';
  @override
  String get emptyConversationFooter => '选择或创建一个会话开始对话';
  @override
  String get noMatchingSessions => '没有找到匹配会话';
  @override
  String get tryAnotherKeyword => '换个关键词试试';
  @override
  String get noSessionsYet => '还没有会话';
  @override
  String get startWithPlusHint => '点工作区旁的 + 开始新的对话';

  // ── 工作区/工作模式/访问模式选择 ──
  @override
  String get ungroupedLabel => '未分组';
  @override
  String get switchWorkspaceTitle => '切换工作区';
  @override
  String get workModeSheetTitle => '工作模式';
  @override
  String get switchingNow => '正在切换';
  @override
  String get noWorkModesAvailable => '当前主机没有可用的工作模式';
  @override
  String get defaultLabel => '默认';
  @override
  String get standardModeLabel => '标准';
  @override
  String get modelCommandDescription => '切换此会话的模型';
  @override
  String presetCatalogLoadFailed(String detail) => '预设目录加载失败: $detail';
  @override
  String workModeSwitchFailed(Object error) => '切换失败：$error';
  @override
  String accessSwitchFailed(Object error) => '切换失败: $error';
  @override
  String get accessModeSheetTitle => '访问模式';
  @override
  String get permissionReadOnly => '只读';
  @override
  String get permissionWorkspaceWrite => '工作区可写';
  @override
  String get permissionFullAccess => '完全访问';
  @override
  String get confirmFullAccessTitle => '确认启用完全访问?';
  @override
  String get fullAccessWarningBody =>
      '「完全访问」(danger-full-access)将授予工具不受限的文件系统与命令执行权限。';
  @override
  String get riskAcceptContinue => '我已了解风险,继续';

  // ── goal 面板 dock 与标题栏 ──
  @override
  String get createGoalTitle => '新建目标';
  @override
  String get editGoalTitle => '编辑目标';
  @override
  String get objectiveHint => '目标描述';
  @override
  String goalOperationFailed(Object error) => '目标操作失败: $error';
  @override
  String get trajectoryTooltip => '轨迹';
  @override
  String get dismissErrorTooltip => '关闭错误提示';
  @override
  String commandDirectoryNotReady(String name) => '命令目录未就绪,无法判断 /$name;请稍后重试';
  @override
  String commandExecuteFailed(Object error) => '命令执行失败: $error';

  // ── composer ──
  @override
  String get composerPlaceholder => '输入消息';
  @override
  String sendFailedFallback(Object error) => '发送失败: $error';
  @override
  String get commandsTooltip => '命令';
  @override
  String get addImageTooltip => '添加图片';
  @override
  String get modelChipPlaceholder => '模型';
  @override
  String get sendLabel => '发送';
  @override
  String get stopLabel => '停止';

  // ── 节点流公共控件 ──
  @override
  String get scrollToBottomTooltip => '滚动到底部';
  @override
  String get loadEarlierLabel => '加载更早';
  @override
  String get loadingEarlierLabel => '加载中…';

  // ── 用户/助手气泡 ──
  @override
  String get steeringBadge => '插话';
  @override
  String get copyMessageTooltip => '复制消息';
  @override
  String get generatingBadge => '生成中';
  @override
  String get copiedTooltip => '已复制';
  @override
  String get copyFullTextTooltip => '复制全文';
  @override
  String get forkFromHereTooltip => '从此处分叉新会话';

  // ── think 折叠块 ──
  @override
  String get thinkingTitle => '思考过程';
  @override
  String get thinkingEllipsis => '思考中…';
  @override
  String get thinkingBadge => '思考中';
  @override
  String thinkTruncatedSuffix(int total) => '…(共 $total 字符,已截断)';
  @override
  String get thinkFullTextTitle => '思考全文';
  @override
  String get viewFullThinkingLabel => '全屏查看完整思考';

  // ── 工作过程组卡与整轮控件(工作步骤展示) ──
  @override
  String get processKindThinking => '思考';

  @override
  String get processSummarySeparator => '、';

  @override
  String processStepsCount(int count) => '$count 步';

  @override
  String turnCompletedTook(String duration) => '已完成，用时 $duration';

  @override
  String get turnCompletedLabel => '已完成';

  @override
  String get turnStoppedLabel => '已停止';

  @override
  String get turnFailedLabel => '处理失败';

  @override
  String turnDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds ~/ 60) % 60;
    final s = seconds % 60;
    final parts = <String>[if (h > 0) '$h小时', if (seconds >= 60) '$m分', '$s秒'];
    return parts.join();
  }

  // ── 工具卡 ──
  @override
  String toolErrorLine(Object error) => '错误: $error';
  @override
  String get toolInputLabel => '输入';
  @override
  String get toolOutputLabel => '输出';
  @override
  String get clipboardCopiedToast => '已复制到剪贴板';
  @override
  String get copyButtonLabel => '复制';
  @override
  String get viewFullscreenButtonLabel => '全屏查看';
  @override
  String get copyAllTooltip => '复制全部';
  @override
  String get fullscreenCloseTooltip => '关闭';
  @override
  String toolHeaderLine(String toolName) => '工具: $toolName';
  @override
  String callIdLine(String callId) => '调用号: $callId';
  @override
  String toolInputBlock(String input) => '\n输入:\n$input';
  @override
  String toolOutputBlock(String output) => '\n输出:\n$output';
  @override
  String toolErrorBlock(String error) => '\n错误:\n$error';
  @override
  String displayTruncatedSuffix(int total) =>
      '…(共 $total 字符,已截断 —— 「全屏查看」看完整内容)';
  @override
  String get statusRunning => '运行中';
  @override
  String get statusSuccess => '成功';
  @override
  String get statusFailed => '失败';
  @override
  String get statusInterrupted => '中断';
  @override
  String get toolNameTerminal => '终端命令';
  @override
  String get toolNameReadFile => '读取文件';
  @override
  String get toolNameWriteFile => '写入文件';
  @override
  String get toolNameEditFile => '编辑文件';
  @override
  String get toolNameFindFiles => '查找文件';
  @override
  String get toolNameSearchContent => '搜索内容';
  @override
  String get toolNameUpdateTodos => '更新任务清单';
  @override
  String get toolNameWebSearch => '联网搜索';
  @override
  String get toolNameRunCode => '运行代码';
  @override
  String get toolNameAskUser => '向你提问';
  @override
  String get toolNameManageGoals => '目标管理';
  @override
  String get toolNameInvokeSkill => '技能调用';
  @override
  String get toolNameWorkflowCard => '工作流';
  @override
  String get toolNameSubagent => '子代理';
  @override
  String get codeCopyTooltip => '复制代码';

  // ── todo 快照卡 ──
  @override
  String todoAllDone(int total) => '计划已全部完成($total 项)';
  @override
  String todoProgress(int total, int done) => '计划 $total 项 · 完成 $done 项';

  // ── 压缩检查点行 ──
  @override
  String get compactionStartLabel => '压缩开始';
  @override
  String get compactionEndLabel => '压缩结束';
  @override
  String get compactionSummaryLabel => '压缩摘要';
  @override
  String get compactionPruneLabel => '压缩清理';
  @override
  String get compactionGenericLabel => '压缩';
  @override
  String compactionMessagesDetail(int count) => '压缩 $count 条消息';

  // ── 重试/错误内联细行 ──
  @override
  String retryAttemptRange(int attempt, int maxRetries) =>
      '(第 $attempt/$maxRetries 次)';
  @override
  String retryAttemptSingle(int attempt) => '(第 $attempt 次)';
  @override
  String retryTitle(String attemptSuffix) => '重试$attemptSuffix';

  // ── 注入上下文行 ──
  @override
  String get contextRecallLabel => '上下文召回';
  @override
  String get contextInjectLabel => '上下文注入';

  // ── 命令卡 ──
  @override
  String get commandCardTitle => '命令';
  @override
  String get commandRunningStatus => '执行中…';

  // ── workflow 运行卡 ──
  @override
  String get workflowCompletedStatus => '已完成';
  @override
  String get workflowCancelledStatus => '已取消';
  @override
  String get workflowInterruptedStatus => '已中断';
  @override
  String get workflowMemberDone => '完成';
  @override
  String get workflowMemberCancelled => '取消';
  @override
  String workflowTitled(String name) => '工作流 · $name';
  @override
  String get workflowDefaultPhase => '默认阶段';
  @override
  String workflowPhaseHeader(String phase) => '阶段 $phase';
  @override
  String unknownEventLine(String type) => '未知事件: $type';

  // ── 消息反馈(feedback) ──
  @override
  String get feedbackLoadFailed => '反馈加载失败';
  @override
  String noteTooLarge(int limit) => '备注过长(上限 $limit 字符,note-too-large)';
  @override
  String get ratingFailed => '评分失败';
  @override
  String get ratingWithdrawFailed => '撤回失败';
  @override
  String get rateBeforeNoteError => '请先选择 👍/👎 评分再保存备注';
  @override
  String get helpfulTooltip => '有帮助';
  @override
  String get notHelpfulTooltip => '没帮助';
  @override
  String get noteTooltip => '备注';
  @override
  String get feedbackNoteSheetTitle => '消息反馈备注';
  @override
  String get currentRatingPositive => '当前评分: 👍 有帮助';
  @override
  String get currentRatingNegative => '当前评分: 👎 没帮助';
  @override
  String get noteFieldHint => '补充备注(可选)';

  // ── goal 面板与技能菜单 ──
  @override
  String get goalPhaseActive => '进行中';
  @override
  String get goalPhasePaused => '已暂停';
  @override
  String get goalPhaseBlocked => '受阻';
  @override
  String get goalPhaseComplete => '已完成';
  @override
  String get goalPanelTitle => '目标';
  @override
  String goalRoundsStarted(int rounds) => '已续 $rounds 轮';
  @override
  String get goalEditChip => '编辑';
  @override
  String get goalPauseChip => '暂停';
  @override
  String get goalResumeChip => '恢复';
  @override
  String get goalCompleteChip => '完成';
  @override
  String get skillSheetHeader => '技能(/name 即普通 prompt)';
  @override
  String skillCatalogLoadFailed(Object error) => '加载失败: $error';

  // ── 图片附件视图与灯箱 ──
  @override
  String get viewFullImageSemantics => '查看大图';
  @override
  String viewImageSemantics(int index) => '查看图片 $index';
  @override
  String get closePreviewSemantics => '关闭';
  @override
  String get imageRetryTapSemantics => '图片加载失败,重试';
  @override
  String get retryLoadTooltip => '重试加载';

  // ── 会话行状态点 ──
  @override
  String get sessionDotIdle => '会话状态：空闲';
  @override
  String get sessionDotRunning => '会话状态：运行中';
  @override
  String get sessionDotUnread => '会话状态：有未读消息';
  @override
  String get sessionDotNeedsInput => '会话状态：等待输入';
  @override
  String get sessionDotError => '会话状态：错误';

  // ── markdown 内嵌图 ──
  @override
  String get markdownImageRetryPrompt => '图片加载失败,点按重试';
  @override
  String get imageAltPlaceholder => '[图片]';

  // ── 链接外开 ──
  @override
  String get unsupportedLinkMessage => '不支持打开此类链接';
  @override
  String get linkCopiedFallback => '无法打开链接,已复制地址';

  // ── 文件查看器 ──
  @override
  String fileLoadFailed(Object error) => '文件加载失败：$error';
  @override
  String get fileEmptyLabel => '空文件';
  @override
  String get fileCopyTooltip => '复制全文';
  @override
  String get fileCopiedToast => '已复制文件内容';
  @override
  String get fileReloadTooltip => '刷新';
  @override
  String get fileLoadEarlier => '加载更早';
  @override
  String get fileLoadMore => '加载更多';
  @override
  String get fileEofLabel => '已到文件末尾';

  // ── 图片拾取 ──
  @override
  String imagePickerOpenFailed(Object error) => '无法打开图片选择器: $error';

  // ── 草稿图缩略图栏 ──
  @override
  String get previewImageSemantics => '预览图片';

  // ── 产出文件行 ──
  @override
  String deliverablesMore(int more) => '+$more 个文件';
  // ── 一次性操作失败兜底(网络断开时的用户可见反馈)──
  @override
  String actionFailed(Object error) => '操作失败：$error';

  @override
  String loadOlderFailed(Object error) => '加载更早消息失败：$error';

  // ── 多选复制 ──
  @override
  String get selectMessagesTooltip => '多选';
  @override
  String selectedCount(int count) => '已选 $count 条';
  @override
  String get copySelectedTooltip => '复制所选';
  @override
  String copySelectedDone(int count) => '已复制 $count 条';
  @override
  String get copySelectedEmpty => '所选内容为空';
  @override
  String get cancelSelectionTooltip => '退出多选';

  // ── 会话标题栏 ──
  @override
  String get sessionActionsTooltip => '更多操作';

  // ── 上下文占用环 ──
  @override
  String contextUsedSemantics(int percent) => '上下文已用 $percent%';
  @override
  String get contextDetailTitle => '上下文占用';
  @override
  String get contextSystemLabel => '系统提示';
  @override
  String get contextToolsLabel => '工具';
  @override
  String get contextMessagesLabel => '对话';
  @override
  String contextFigures(String used, String total) => '~$used / $total';

  @override
  String get connectionHostOfflineNotice => "电脑端离线（Mac 可能已休眠或未启动 dsh web），正在自动重连";

  @override
  String get connectionNetworkUnreachableNotice => "无法连接网关，请检查手机网络后重试";

  @override
  String get connectionDirectUnreachableNotice => "局域网直连超时，请确认与电脑在同一 Wi-Fi 或 Tailscale";

  @override
  String get connectionLocalPluginMissingNotice => "本机 DSH 缺少 dsh-mobile 插件，安装后即可连接";

  @override
  String get copyCommandAction => "复制命令";

  @override
  String exportSucceeded(String path) => '已导出至 $path';

  @override
  String get copyPathAction => '复制路径';

  @override
  String get pendingSendQueued => '待发送（恢复后自动发出）';

  @override
  String get cancelPendingSend => '撤销';
}
