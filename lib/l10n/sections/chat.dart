// ChatL10n — chat 命名空间文案契约。
//
// 覆盖面:聊天主界面与节点流(users/agent 气泡、工具卡、think/todo/
// compaction/workflow 卡、代码块复制 banner)、composer、反馈/goal 卡、
// 图片附件视图与灯箱、会话行状态点、markdown 内嵌图占位、链接外开
// 反馈、图片拾取错误,以及 VM 层拼装的历史装载/分叉错误横幅文案。
abstract class ChatL10n {
  const ChatL10n();

  // ── 审批/问答应答(交互通道)────────────────────────────────

  /// 审批通道缺席时抛出的错误描述(StateError 消息,卡片内联展示)。
  String get approvalChannelUnavailable;

  /// 审批已被处理(本地回包晚于服务端判定)。
  String get approvalLateProcessed;

  /// 审批应答被拒绝(响应格式问题)。
  String get approvalRejectedFormat;

  /// 审批应答发送失败,带底层异常原文。
  String approvalSendFailed(Object error);

  /// 问答通道缺席时的内联错误。
  String get questionChannelUnavailable;

  /// 问答校验不完整,带校验器返回的缺失说明。
  String answerIncomplete(String detail);

  /// 该问题已被处理(本地回包晚于服务端判定)。
  String get questionLateProcessed;

  /// 问答应答被拒绝(响应格式问题)。
  String get answerRejectedFormat;

  /// 问答应答发送失败,带底层异常原文。
  String answerSendFailed(Object error);

  /// 队列项移除失败的竞态兜底(该项可能已开始发送)。
  String get queueRemoveFailed;

  /// 插话失败的竞态兜底(该消息可能已开始发送)。
  String get steerApplyFailed;

  /// 当前连接不支持发送图片(ChatSenderBinding.imageSender 缺席)。
  String get imagesNotSupported;

  // ── 侧栏与标题栏动作 ────────────────────────────────────────

  /// 设置入口 tooltip。
  String get settingsTooltip;

  /// 新建会话 tooltip。
  String get newSessionTooltip;

  /// 打开会话列表(窄屏抽屉)tooltip。
  String get sessionListTooltip;

  /// 折叠轨道「展开侧栏」tooltip。
  String get expandSidebarTooltip;

  /// 「收起侧栏」tooltip(宽屏折叠钮与窄屏抽屉右上角共用)。
  String get collapseSidebarTooltip;

  /// 在当前选中会话的工作区新建会话 tooltip(折叠轨道)。
  String get newSessionHereTooltip;

  /// 新建工作区 tooltip。
  String get newWorkspaceTooltip;

  /// 未选会话时点模型选择等按会话寻址入口的可感知提示。
  String get selectSessionFirst;

  /// 侧栏搜索框占位与打开搜索按钮共用文案。
  String get searchHint;

  /// 收起搜索输入框 tooltip。
  String get closeSearchTooltip;

  /// 添加工作区 tooltip。
  String get addWorkspaceTooltip;

  /// 排序方式按钮 tooltip,带当前模式名([modeLabel] 由排序枚举提供方渲染)。
  String orderModeTooltip(String modeLabel);

  /// 分组方式按钮 tooltip,带当前模式名([modeLabel] 由分组枚举提供方渲染)。
  String groupModeTooltip(String modeLabel);

  // ── 远端内容搜索状态行 ──────────────────────────────────────

  /// 远端内容搜索进行中。
  String get searchingStatus;

  /// 远端内容搜索不可用,退化为仅标题匹配。
  String get remoteSearchUnavailable;

  /// 远端命中超出返回上限,仅展示前 [count] 条。
  String searchResultLimit(int count);

  // ── 连接状态横幅与徽标 ──────────────────────────────────────

  /// 断线原因行,带原始原因文本([reason] 超长截断由调用方处理)。
  String disconnectReason(String reason);

  /// 连接中断但草稿已保存的输入区提示。
  String get connectionDownNotice;

  /// 电脑端离线(503 host-offline)诊断提示。
  String get connectionHostOfflineNotice;

  /// 网关/网络不可达诊断提示。
  String get connectionNetworkUnreachableNotice;

  /// 局域网/Tailscale 直连超时诊断提示。
  String get connectionDirectUnreachableNotice;

  /// 本机 DSH 缺少 dsh-mobile 插件(loopback 401)诊断提示。
  String get connectionLocalPluginMissingNotice;

  /// 复制插件安装命令按钮。
  String get copyCommandAction;

  /// 会话导出成功提示:`已导出至 {path}`。
  String exportSucceeded(String path);

  /// 复制文件路径按钮。
  String get copyPathAction;

  /// 离线待发送排队提示。
  String get pendingSendQueued;

  /// 撤销待发送消息按钮。
  String get cancelPendingSend;

  /// 正在连接主机、仍可编辑草稿的输入区提示。
  String get connectionConnectingNotice;

  /// 输入区「立即重连」按钮。
  String get reconnectNow;

  /// 连接徽标 ready 态标签(诊断代数收进 tooltip)。
  String get phaseConnected;

  /// 连接徽标 connecting 态标签。
  String get phaseConnecting;

  /// 连接徽标 down 态标签。
  String get phaseDisconnected;

  /// ready 徽标 tooltip:已连接并显示第 [generation] 代连接。
  String connectedGeneration(int generation);

  // ── 历史装载与会话分叉错误 ──────────────────────────────────

  /// 历史首屏装载失败空态标题。
  String get historyLoadFailedTitle;

  /// 空态「重新加载」按钮。
  String get reloadAction;

  /// VM 历史装载失败的错误横幅全文。
  String historyLoadFailed(Object error);

  /// 错误横幅是否可重试的前缀判定串(与 [historyLoadFailed] 同源同拍)。
  String get historyLoadFailedPrefix;

  /// 会话分叉失败的错误横幅全文。
  String forkFailed(Object error);

  // ── 会话行菜单与重命名对话框 ────────────────────────────────

  /// 会话操作菜单「重命名」。
  String get renameAction;

  /// 会话操作菜单「在此分叉」。
  String get forkHereAction;

  /// 会话操作菜单「导出 ZIP」。
  String get exportZipAction;

  /// 重命名对话框标题。
  String get renameSessionTitle;

  /// 重命名对话框新标题占位。
  String get newTitleHint;

  /// 取消按钮(各对话框/表单共用短词)。
  String get cancelAction;

  /// 确定按钮(各对话框共用短词)。
  String get confirmAction;

  /// 关闭(图标 tooltip 共用短词)。
  String get closeAction;

  /// 保存按钮。
  String get saveAction;

  /// 重试按钮/图标。
  String get retryAction;

  /// 无主机簿时侧栏头部的静态副标题。
  String get brandSubtitle;

  // ── 主机切换 ────────────────────────────────────────────────

  /// 侧栏头部主机下拉 tooltip。
  String get switchHostTooltip;

  /// 主机下拉菜单「添加主机(配对)」项。
  String get addHostPairAction;

  // ── 空态引导 ────────────────────────────────────────────────

  /// 空会话主视觉插画的语义标签。
  String get emptyHeroImageLabel;

  /// 空会话 hero 标题。
  String get readyToStartTitle;

  /// 空会话 hero 引导正文(含换行的两段式说明)。
  String get emptyConversationGuide;

  /// 空会话提示胶囊:代码协作。
  String get hintPillCode;

  /// 空会话提示胶囊:想法梳理。
  String get hintPillIdeas;

  /// 空会话提示胶囊:任务执行。
  String get hintPillTasks;

  /// 空会话底部补充引导。
  String get emptyConversationFooter;

  /// 侧栏扁平列表空态(有查询词):没有匹配会话。
  String get noMatchingSessions;

  /// 侧栏扁平列表空态(有查询词):换个关键词试试。
  String get tryAnotherKeyword;

  /// 侧栏扁平列表空态(无会话):还没有会话。
  String get noSessionsYet;

  /// 侧栏扁平列表空态(无会话):从组头「+」开始的引导。
  String get startWithPlusHint;

  // ── 工作区/工作模式/访问模式选择 ────────────────────────────

  /// 未分组桶的固定标签(行菜单标题与会话归属显示共用)。
  String get ungroupedLabel;

  /// 工作区切换 bottom sheet 标题。
  String get switchWorkspaceTitle;

  /// 工作模式选择 sheet 标题。
  String get workModeSheetTitle;

  /// 选择进行中(关闭钮禁用)的 tooltip。
  String get switchingNow;

  /// 当前主机没有可用的工作模式(sheet 空态)。
  String get noWorkModesAvailable;

  /// 「默认」短词(默认预设徽标与权限 default 档共用)。
  String get defaultLabel;

  /// 兜底工作模式名(chip 显示用)。
  String get standardModeLabel;

  /// 命令菜单里客户端注册 /model 行的描述。
  String get modelCommandDescription;

  /// 预设目录拉取失败 toast,带错误摘要。
  String presetCatalogLoadFailed(String detail);

  /// 工作模式切换失败(非业务异常路径,保留异常原文便于排查)。
  String workModeSwitchFailed(Object error);

  /// 权限档切换失败 toast(命令通道异常,保留异常原文)。
  String accessSwitchFailed(Object error);

  /// 访问模式(权限档)sheet 标题。
  String get accessModeSheetTitle;

  /// 权限档 read-only 的显示名。
  String get permissionReadOnly;

  /// 权限档 workspace-write 的显示名。
  String get permissionWorkspaceWrite;

  /// 权限档 danger-full-access 的显示名。
  String get permissionFullAccess;

  /// 启用完全访问前的风险确认对话框标题。
  String get confirmFullAccessTitle;

  /// 风险确认对话框正文(danger-full-access 说明)。
  String get fullAccessWarningBody;

  /// 风险确认的继续按钮。
  String get riskAcceptContinue;

  // ── goal 面板 dock ──────────────────────────────────────────

  /// 新建目标(对话框标题与面板 ActionChip 共用)。
  String get createGoalTitle;

  /// 编辑目标对话框标题。
  String get editGoalTitle;

  /// 目标描述输入框占位。
  String get objectiveHint;

  /// goal 动作(create/edit/pause/resume/complete)失败 toast。
  String goalOperationFailed(Object error);

  /// 标题栏轨迹入口 tooltip。
  String get trajectoryTooltip;

  /// 错误横幅关闭按钮 tooltip。
  String get dismissErrorTooltip;

  /// 斜杠命令目录未就绪、无法仲裁命令行的 composer 内联错误。
  String commandDirectoryNotReady(String name);

  /// 裸命令直接执行失败的 toast。
  String commandExecuteFailed(Object error);

  // ── composer ────────────────────────────────────────────────

  /// composer 占位文本(调用方未传 hintText 时的缺省)。
  String get composerPlaceholder;

  /// 发送失败且无法归类为业务错误的兜底内联错误(直出异常原文)。
  String sendFailedFallback(Object error);

  /// composer 工具行 terminal 按钮(命令与技能菜单)tooltip。
  String get commandsTooltip;

  /// composer 工具行添加图片按钮 tooltip。
  String get addImageTooltip;

  /// 模型名未装载时模型 chip 的占位名。
  String get modelChipPlaceholder;

  /// 发送按钮文案与收窄后的 Tooltip。
  String get sendLabel;

  /// 停止按钮 Tooltip。
  String get stopLabel;

  // ── 节点流公共控件 ──────────────────────────────────────────

  /// 右下角「滚动到底部」悬浮按钮 tooltip。
  String get scrollToBottomTooltip;

  /// 顶部「加载更早」按钮文案(空闲态)。
  String get loadEarlierLabel;

  /// 「加载更早」进行中的按钮文案。
  String get loadingEarlierLabel;

  // ── 用户/助手气泡 ───────────────────────────────────────────

  /// 运行中被接纳插话的头像角标。
  String get steeringBadge;

  /// 用户气泡一键复制 tooltip。
  String get copyMessageTooltip;

  /// 助手气泡流式「生成中」徽标。
  String get generatingBadge;

  /// 复制完成的瞬时 tooltip。
  String get copiedTooltip;

  /// 助手消息复制全文 tooltip。
  String get copyFullTextTooltip;

  /// 助手消息「从此处分叉新会话」tooltip。
  String get forkFromHereTooltip;

  // ── think 折叠块 ────────────────────────────────────────────

  /// 定稿后 think 块标题。
  String get thinkingTitle;

  /// 直播中取不到尾行时的 think 标题。
  String get thinkingEllipsis;

  /// 直播中标题行右侧「思考中」标记。
  String get thinkingBadge;

  /// 展开区超长截断尾注([total] 为完整字符数;前导换行由调用方拼接)。
  String thinkTruncatedSuffix(int total);

  /// 思考全文分块查看器标题。
  String get thinkFullTextTitle;

  /// 「全屏查看完整思考」按钮。
  String get viewFullThinkingLabel;

  // ── 工作过程组卡与整轮控件(工作步骤展示) ──────────────────

  /// 二级组定稿摘要里的思考类目词(与工具名顿号连接,如「思考、读取文件」)。
  String get processKindThinking;

  /// 组摘要类目间的连接符(本语言习惯的顿号/逗号)。
  String get processSummarySeparator;

  /// 定稿过程组步数徽标([count] = 组内思考/工具节点数;按本语言复数)。
  String processStepsCount(int count);

  /// 整轮控件:正常完成且有时长(web「已完成，用时 X」)。
  String turnCompletedTook(String duration);

  /// 整轮控件:正常完成但无时长(起点/结束时间缺失)。
  String get turnCompletedLabel;

  /// 整轮控件:用户停止/宿主崩溃孤儿(不可折叠)。
  String get turnStoppedLabel;

  /// 整轮控件:结构化失败(不可折叠)。
  String get turnFailedLabel;

  /// 整轮控件耗时文案([seconds] = 秒;时>0 才带时,总秒≥60 才带分,
  /// 秒恒显、不补零 —— web formatRunDuration 同规)。
  String turnDuration(int seconds);

  // ── 工具卡 ──────────────────────────────────────────────────

  /// 工具卡展开详情的错误行,带宿主回传错误原文。
  String toolErrorLine(Object error);

  /// 详情区「输入」小节标题。
  String get toolInputLabel;

  /// 详情区「输出」小节标题。
  String get toolOutputLabel;

  /// 复制成功的 SnackBar 文案(工具卡与全屏查看器共用)。
  String get clipboardCopiedToast;

  /// 详情区「复制」按钮。
  String get copyButtonLabel;

  /// 详情区「全屏查看」按钮。
  String get viewFullscreenButtonLabel;

  /// 全屏查看器 AppBar 复制全部 tooltip。
  String get copyAllTooltip;

  /// 全屏查看器关闭 tooltip。
  String get fullscreenCloseTooltip;

  /// 全屏查看首行「工具: <名称>」。
  String toolHeaderLine(String toolName);

  /// 全屏查看「调用号: 」行([callId] 接在冒号后)。
  String callIdLine(String callId);

  /// 全屏查看输入段(前导换行与「输入:」标题在串内)。
  String toolInputBlock(String input);

  /// 全屏查看输出段(前导换行与「输出:」标题在串内)。
  String toolOutputBlock(String output);

  /// 全屏查看错误段(前导换行与「错误:」标题在串内)。
  String toolErrorBlock(String error);

  /// 行内超长展示的截断尾注([total] 为完整字符数;前导换行由调用方拼接)。
  String displayTruncatedSuffix(int total);

  /// 工具状态徽标:运行中。
  String get statusRunning;

  /// 工具状态徽标:成功。
  String get statusSuccess;

  /// 工具状态徽标:失败。
  String get statusFailed;

  /// 工具状态徽标:中断(也用于 workflow 成员态)。
  String get statusInterrupted;

  /// 常用工具人读名:终端命令类(bash/shell)。
  String get toolNameTerminal;

  /// 常用工具人读名:读取文件。
  String get toolNameReadFile;

  /// 常用工具人读名:写入文件。
  String get toolNameWriteFile;

  /// 常用工具人读名:编辑文件。
  String get toolNameEditFile;

  /// 常用工具人读名:按名查找文件(glob)。
  String get toolNameFindFiles;

  /// 常用工具人读名:内容搜索(grep)。
  String get toolNameSearchContent;

  /// 常用工具人读名:更新任务清单(todo_write)。
  String get toolNameUpdateTodos;

  /// 常用工具人读名:联网搜索。
  String get toolNameWebSearch;

  /// 常用工具人读名:运行代码。
  String get toolNameRunCode;

  /// 常用工具人读名:向用户提问。
  String get toolNameAskUser;

  /// 常用工具人读名:目标管理(名称含 goal 的工具兜底)。
  String get toolNameManageGoals;

  /// 常用工具人读名:技能调用(名称含 skill 的工具兜底)。
  String get toolNameInvokeSkill;

  /// 常用工具人读名:工作流(名称含 workflow 的工具兜底)。
  String get toolNameWorkflowCard;

  /// 常用工具人读名:子代理(名称含 agent/subagent 的工具兜底)。
  String get toolNameSubagent;

  /// markdown 代码块复制按钮 tooltip(fence 语言标签本身不翻译)。
  String get codeCopyTooltip;

  // ── todo 快照卡 ─────────────────────────────────────────────

  /// todo 全部完成标题,[total] 为计划总项数。
  String todoAllDone(int total);

  /// todo 进行中标题:[done]/[total] 完成计数。
  String todoProgress(int total, int done);

  // ── 压缩检查点行 ────────────────────────────────────────────

  /// compaction kind=start 标签。
  String get compactionStartLabel;

  /// compaction kind=end 标签。
  String get compactionEndLabel;

  /// compaction kind=summary 标签。
  String get compactionSummaryLabel;

  /// compaction kind=prune 标签。
  String get compactionPruneLabel;

  /// 未知 compaction kind 的通用标签。
  String get compactionGenericLabel;

  /// 压缩明细:压缩 [count] 条消息。
  String compactionMessagesDetail(int count);

  // ── 重试/错误内联细行 ───────────────────────────────────────

  /// 重试行次数后缀:maxRetries 已知。
  String retryAttemptRange(int attempt, int maxRetries);

  /// 重试行次数后缀:仅当前次数已知。
  String retryAttemptSingle(int attempt);

  /// 重试行标题,接次数后缀([attemptSuffix] 为空则无尾巴;空格策略归实现)。
  String retryTitle(String attemptSuffix);

  // ── 注入上下文行 ────────────────────────────────────────────

  /// 上下文召回(recall=true)标题。
  String get contextRecallLabel;

  /// 上下文注入标题。
  String get contextInjectLabel;

  // ── 命令卡 ──────────────────────────────────────────────────

  /// 命令卡无命令名时的标题。
  String get commandCardTitle;

  /// 命令卡未完成时的状态词。
  String get commandRunningStatus;

  // ── workflow 运行卡 ─────────────────────────────────────────

  /// workflow 状态:已完成。
  String get workflowCompletedStatus;

  /// workflow 状态:已取消。
  String get workflowCancelledStatus;

  /// workflow 状态:已中断(未知状态的兜底)。
  String get workflowInterruptedStatus;

  /// workflow 成员状态:完成。
  String get workflowMemberDone;

  /// workflow 成员状态:取消。
  String get workflowMemberCancelled;

  /// 卡片标题「工作流 · <名称>」。
  String workflowTitled(String name);

  /// 未分组阶段的阶段行标签。
  String get workflowDefaultPhase;

  /// 编号阶段行标签([phase] 来自协议原样字符串)。
  String workflowPhaseHeader(String phase);

  /// 未知事件兜底行的「未知事件: <类型>」。
  String unknownEventLine(String type);

  // ── 消息反馈(feedback) ──────────────────────────────────────

  /// 反馈列表装载失败的内联错误。
  String get feedbackLoadFailed;

  /// 备注过长(超过字节上限)的错误,带 [limit] 上限值;保留业务码字样。
  String noteTooLarge(int limit);

  /// 评分写入失败兜底(无服务端 message 时)。
  String get ratingFailed;

  /// 撤回评分失败兜底(无服务端 message 时)。
  String get ratingWithdrawFailed;

  /// 未评分先保存备注的内联提示。
  String get rateBeforeNoteError;

  /// 👍 tooltip。
  String get helpfulTooltip;

  /// 👎 tooltip。
  String get notHelpfulTooltip;

  /// 备注 tooltip。
  String get noteTooltip;

  /// 备注编辑 sheet 标题。
  String get feedbackNoteSheetTitle;

  /// sheet 内当前评分为 👍 的说明行。
  String get currentRatingPositive;

  /// sheet 内当前评分为 👎 的说明行。
  String get currentRatingNegative;

  /// 备注输入框占位。
  String get noteFieldHint;

  // ── goal 面板与技能菜单(goal_skill_widgets) ────────────────

  /// goal 阶段 active 标签。
  String get goalPhaseActive;

  /// goal 阶段 paused 标签。
  String get goalPhasePaused;

  /// goal 阶段 blocked 标签。
  String get goalPhaseBlocked;

  /// goal 阶段 complete 标签。
  String get goalPhaseComplete;

  /// goal 面板标题。
  String get goalPanelTitle;

  /// 已启动轮次徽标([rounds] = roundsStarted)。
  String goalRoundsStarted(int rounds);

  /// 面板「编辑」chip(区别于编辑目标对话框标题)。
  String get goalEditChip;

  /// 面板「暂停」chip。
  String get goalPauseChip;

  /// 面板「恢复」chip。
  String get goalResumeChip;

  /// 面板「完成」chip。
  String get goalCompleteChip;

  /// 技能快照 sheet 头部说明。
  String get skillSheetHeader;

  /// 技能目录拉取失败说明,带异常原文。
  String skillCatalogLoadFailed(Object error);

  // ── 图片附件视图与灯箱 ──────────────────────────────────────

  /// 单图「查看大图」语义标签。
  String get viewFullImageSemantics;

  /// 多图网格第 [index](1 起)张的语义标签。
  String viewImageSemantics(int index);

  /// 灯箱/预览关闭按钮语义。
  String get closePreviewSemantics;

  /// 图片加载失败的「点按重试」语义标签。
  String get imageRetryTapSemantics;

  /// 网格方块内紧凑重试按钮 tooltip。
  String get retryLoadTooltip;

  // ── 会话行状态点 ────────────────────────────────────────────

  /// 状态点语义:空闲。
  String get sessionDotIdle;

  /// 状态点语义:运行中。
  String get sessionDotRunning;

  /// 状态点语义:有未读消息。
  String get sessionDotUnread;

  /// 状态点语义:等待输入。
  String get sessionDotNeedsInput;

  /// 状态点语义:错误。
  String get sessionDotError;

  // ── markdown 内嵌图 ─────────────────────────────────────────

  /// markdown 图加载失败的点按重试提示(Semantics 与可见文本共用)。
  String get markdownImageRetryPrompt;

  /// 加载失败降级时无 alt 的占位文本。
  String get imageAltPlaceholder;

  // ── 链接外开(link_launcher) ────────────────────────────────

  /// 协议白名单外的链接拒绝提示。
  String get unsupportedLinkMessage;

  /// 外开失败复制降级提示。
  String get linkCopiedFallback;

  // ── 文件查看器(file_viewer_page) ───────────────────────────

  /// 文件加载失败(内联错误态正文,带底层异常原文;重试按钮复用 retryAction)。
  String fileLoadFailed(Object error);

  /// 空文件占位。
  String get fileEmptyLabel;

  /// 复制已加载内容(tooltip)。
  String get fileCopyTooltip;

  /// 复制成功 toast。
  String get fileCopiedToast;

  /// 刷新(tooltip)。
  String get fileReloadTooltip;

  /// 顶部「加载更早」按钮(锚点行之前的内容)。
  String get fileLoadEarlier;

  /// 底部「加载更多」按钮。
  String get fileLoadMore;

  /// 已到文件末尾提示。
  String get fileEofLabel;

  // ── 图片拾取(image_intake) ──────────────────────────────────

  /// 系统图片选择器拉起失败的包装异常消息,带平台异常原文。
  String imagePickerOpenFailed(Object error);

  // ── 草稿图缩略图栏(attachment_rail) ────────────────────────

  /// 缩略图「预览图片」语义标签。
  String get previewImageSemantics;

  // ── 产出文件行(deliverables_row) ───────────────────────────

  /// 剩余计数 chip(布局测量依赖其宽度,文案改动会改变截断点,属正常)。
  String deliverablesMore(int more);

  // ── 一次性操作失败兜底(网络断开/宿主拒绝时的用户可见反馈)──

  /// 通用一次性操作失败(新建会话/重命名/归档/导出/切模型/取消/排序落盘
  /// 等),带底层异常原文;SnackBar 呈现,通常配「重试」动作。
  String actionFailed(Object error);

  /// 「加载更早」失败横幅(区别于首屏装载失败;按钮恢复可点即重试入口)。
  String loadOlderFailed(Object error);

  // ── 多选复制(消息气泡多选 → 复制文本,message_selection) ──────

  /// 会话工具栏「多选」入口 tooltip / 菜单项文案。
  String get selectMessagesTooltip;

  /// 多选操作条计数:「已选 {count} 条」。
  String selectedCount(int count);

  /// 多选操作条「复制」tooltip。
  String get copySelectedTooltip;

  /// 复制成功 SnackBar:「已复制 {count} 条」。
  String copySelectedDone(int count);

  /// 无任何可复制内容时的提示。
  String get copySelectedEmpty;

  /// 多选操作条「取消」tooltip(退出多选)。
  String get cancelSelectionTooltip;

  // ── 会话标题栏(preset + 上下文环 + 动作簇折叠) ─────────────

  /// 折叠后标题栏动作入口 tooltip(「更多」)。
  String get sessionActionsTooltip;

  // ── 上下文占用环(context_meter;宿主 contextPressure 投影) ────

  /// 环语义/tooltip:「上下文已用 {percent}%」。
  String contextUsedSemantics(int percent);

  /// 明细面板标题「上下文占用」。
  String get contextDetailTitle;

  /// 明细面板分组:系统提示。
  String get contextSystemLabel;

  /// 明细面板分组:工具。
  String get contextToolsLabel;

  /// 明细面板分组:对话。
  String get contextMessagesLabel;

  /// 明细面板用量行:已用 / 上限(值已预格式化)。
  String contextFigures(String used, String total);
}
