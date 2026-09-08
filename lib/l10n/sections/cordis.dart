// CordisL10n — cordis 命名空间文案契约(插件面板/子代理目录/
// 命令与技能菜单/审批·问答·队列交互卡)。
//
// zh 为产品发源语言(逐字保留原文);en 对齐 dsh web 词表
// (ui-subagent:one-shot/continuable/subagents running;commands:
// 命令/技能/插件分组;审批:approve/decline)。
abstract class CordisL10n {
  const CordisL10n();

  // ── 插件面板(cordis_panel.dart) ───────────────────────────────────────

  /// 「插件」入口行/轨道按钮/弹层标题共用。
  String get pluginsTitle;

  /// 入口行运行计数:`{count} 运行中`。
  String runningCountShort(int count);

  /// 审批卡「待审批」角标。
  String get pendingApprovalChip;

  /// 审批请求说明行的动作词:运行。
  String get approvalRunAction;

  /// 审批请求说明行的动作词:更新。
  String get approvalUpdateAction;

  /// 审批卡说明行:`{pluginId} · {action}请求批准`。
  String approvalLine(String pluginId, String action);

  /// 拒绝按钮(插件审批卡 + 工具审批卡共用)。
  String get declineAction;

  /// 信任并批准(approveFutureVersions)按钮。
  String get trustAndApprove;

  /// 批准按钮。
  String get approveAction;

  /// 弹层头部计数:`待审批 {approvals} · 运行中 {running}`。
  String headerCounts(int approvals, int running);

  /// 刷新按钮 tooltip。
  String get refreshTooltip;

  /// 降级态错误占位(error 为空时)。
  String get fetchFailedFallback;

  /// 分组标题:本会话。
  String get sectionThisSession;

  /// 分组标题:其他会话。
  String get sectionOtherSessions;

  /// 分组标题:全部插件(无当前会话上下文时)。
  String get sectionAllPlugins;

  /// 插件行归属会话说明:`会话 {shortId}`;shortId 为截断的会话 id 原值。
  String sessionOwnerLine(String shortId);

  /// 清单为空的空态文案。
  String get emptyInventory;

  /// 运行动作(tooltip 与 run/update 图标切换共用词汇表)。
  String get runAction;

  /// 更新动作(target ≠ current 时取代运行动作)。
  String get updateAction;

  /// 停止动作(插件行 + 子代理 composer 共用)。
  String get stopAction;

  /// 删除插件确认弹窗标题。
  String get removePluginTitle;

  /// 删除插件确认正文:`删除 {pluginId} 及其全部 {count} 个版本,不可恢复。`。
  String removePluginBody(String pluginId, int versionCount);

  /// 插件行删除 tooltip / 确认弹窗按钮。
  String get removeAction;

  /// 弹窗取消按钮。
  String get cancelAction;

  /// 新审批 SnackBar:`插件「{name}」请求批准`。
  String approvalToast(String name);

  /// SnackBar「查看」动作(打开面板)。
  String get viewAction;

  // ── 子代理目录(subagent_catalog.dart) ─────────────────────────────────

  /// 入口 tooltip:仅总数。web count.total。
  String subagentsTotal(int count);

  /// 入口 tooltip:总数 + running 数。web count.running。
  String subagentsRunning(int count, int running);

  /// 目录页 AppBar 标题。
  String get catalogTitle;

  /// 父会话不可用的顶部横幅。
  String get parentUnavailableBanner;

  /// 目录刷新失败的降级说明。
  String get refreshFailedNote;

  /// 目录装载中的占位行。
  String get loadingSubagentsRow;

  /// 目录为空的占位行。
  String get emptySubagentsRow;

  /// diagnostic 行标题:`诊断({reason})`;reason 为 wire 原值(Object),
  /// 按字符串化渲染、不翻译。
  String diagnosticLine(Object reason);

  /// diagnostic 行副标题。
  String get diagnosticUnavailableSubtitle;

  /// 行副标题模式词:可续聊(web continuable)。
  String get modeContinuable;

  /// 行副标题模式词:一次性(web one-shot)。
  String get modeOneShot;

  /// 行副标题状态词:运行中。
  String get statusRunning;

  /// 已展开分支的收起 tooltip。
  String get collapseBranchTooltip;

  /// 未展开分支的展开下级 tooltip。
  String get expandBranchTooltip;

  /// 续聊消息发送成功 toast。
  String get sentToast;

  /// 中断请求已发出 toast。
  String get interruptRequestedToast;

  /// 向上补历史按钮。
  String get loadOlderButton;

  /// 尾部加载错误:`部分事件未加载: {error}`。
  String partialEventsError(String error);

  /// transcript 为空的空态文案。
  String get noEventsYet;

  /// 无可渲染节点时的原始事件入口。
  String get viewRawEventsButton;

  /// 原始事件全屏弹层标题。
  String get rawEventsTitle;

  /// 关闭按钮 tooltip(原始事件弹层 + 命令菜单共用)。
  String get closeTooltip;

  /// 事件无文本内容的占位。
  String get emptyEventText;

  /// 超长事件截断标注:`…(共 {total} 字符,已截断)`。
  String truncatedEventText(int total);

  /// 原始事件角色:用户消息。
  String get roleUser;

  /// 原始事件角色:助手消息。
  String get roleAssistant;

  /// 重试按钮(transcript 错误面 + 命令菜单错误位共用)。
  String get retryAction;

  /// composer:运行中禁言说明。
  String get composerRunningDisabled;

  /// composer:中断进行中按钮文案。
  String get interruptingLabel;

  /// composer:一次性记录只读说明。
  String get oneShotEndedNote;

  /// composer:父会话不可用说明。
  String get parentGoneNote;

  /// composer:续聊输入占位。
  String get continueInputHint;

  /// composer 发送按钮。
  String get sendAction;

  // ── 命令与技能菜单(command_menu_sheet.dart) ───────────────────────────

  /// 菜单标题:命令与技能(无插件行时)。
  String get menuTitleCommandsSkills;

  /// 菜单标题:命令、技能与插件。
  String get menuTitleAll;

  /// 搜索占位:搜索命令或技能。
  String get searchCommandsSkillsHint;

  /// 搜索占位:搜索命令、技能或插件。
  String get searchAllHint;

  /// 目录整载失败错误行;[detail] 为底层错误文本(null = 未知错误)。
  String loadFailedMessage(String? detail);

  /// 分组标题:命令。
  String get groupCommandsHeader;

  /// 分组标题:技能。
  String get groupSkillsHeader;

  /// 分组标题:插件(@pluginId 引用组)。
  String get groupPluginsHeader;

  /// 空目录文案(搜索词为空)。
  String get emptyNoCommands;

  /// 无匹配项文案(有搜索词)。
  String get emptyNoMatches;

  /// 行副标题输入提示前缀:`输入: {hint}`。
  String inputHintSuffix(String hint);

  /// 降级横幅:agent-busy(子代理会话无命令目录)。
  String get degradedAgentBusy;

  /// 降级横幅前缀:`命令目录加载失败`(错误码由调用方拼接括注)。
  String get degradedCatalogPrefix;

  // ── 交互卡(interactor_widgets.dart) ───────────────────────────────────

  /// 审批应答失败的内联错误。
  String get approvalRespondFailed;

  /// 工具审批卡标题。
  String get approvalCardTitle;

  /// 应答进行中按钮文案。
  String get processingLabel;

  /// 允许一次按钮(allow)。
  String get allowOnceAction;

  /// 问答卡标题(代理提问)。
  String get questionFormTitle;

  /// 问答卡「稍后」dismiss 按钮。
  String get laterAction;

  /// 问答卡提交按钮。
  String get submitAction;

  /// 多选题自定义补充输入占位。
  String get customAnswerHint;

  /// 队列 Dock 标题:`排队消息({count})`。
  String queueDockTitle(int count);

  /// 队列项移除 tooltip。
  String get removeItemTooltip;

  /// 队列项插话发送 tooltip(running 可用)。
  String get steerTooltip;

  /// 队列项插话禁用 tooltip(非 running)。
  String get steerDisabledTooltip;

  /// 队列项预览:消息体缺失占位。
  String get previewEmptyMessage;

  /// 队列项预览:非文本消息占位。
  String get previewNonTextMessage;

  /// 命令菜单降级:技能目录拉取失败(命令可用,技能组缺席)。
  String get degradedSkills;
}
