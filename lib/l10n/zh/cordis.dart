import 'package:singleman/l10n/sections/cordis.dart';

// 抽取批次填充:cordis 命名空间 zh 实现(中文原文逐字搬移)。
class CordisZh implements CordisL10n {
  const CordisZh();

  @override
  String get pluginsTitle => '插件';

  @override
  String runningCountShort(int count) => '$count 运行中';

  @override
  String get pendingApprovalChip => '待审批';

  @override
  String get approvalRunAction => '运行';

  @override
  String get approvalUpdateAction => '更新';

  @override
  String approvalLine(String pluginId, String action) =>
      '$pluginId · $action请求批准';

  @override
  String get declineAction => '拒绝';

  @override
  String get trustAndApprove => '信任并批准';

  @override
  String get approveAction => '批准';

  @override
  String headerCounts(int approvals, int running) =>
      '待审批 $approvals · 运行中 $running';

  @override
  String get refreshTooltip => '刷新';

  @override
  String get fetchFailedFallback => '拉取失败';

  @override
  String get sectionThisSession => '本会话';

  @override
  String get sectionOtherSessions => '其他会话';

  @override
  String get sectionAllPlugins => '全部插件';

  @override
  String sessionOwnerLine(String shortId) => '会话 $shortId';

  @override
  String get emptyInventory => '主机上没有动态插件';

  @override
  String get runAction => '运行';

  @override
  String get updateAction => '更新';

  @override
  String get stopAction => '停止';

  @override
  String get removePluginTitle => '删除插件';

  @override
  String removePluginBody(String pluginId, int versionCount) =>
      '删除 $pluginId 及其全部 $versionCount 个版本,不可恢复。';

  @override
  String get removeAction => '删除';

  @override
  String get cancelAction => '取消';

  @override
  String approvalToast(String name) => '插件「$name」请求批准';

  @override
  String get viewAction => '查看';

  @override
  String subagentsTotal(int count) => '$count 个子代理';

  @override
  String subagentsRunning(int count, int running) =>
      '$count 个子代理,$running 个运行中';

  @override
  String get catalogTitle => '子代理';

  @override
  String get parentUnavailableBanner => '父会话已结束,子代理仅可查看,无法续聊';

  @override
  String get refreshFailedNote => '目录刷新失败,以下为上次内容';

  @override
  String get loadingSubagentsRow => '正在加载子代理…';

  @override
  String get emptySubagentsRow => '暂无子代理';

  @override
  String diagnosticLine(Object reason) => '诊断($reason)';

  @override
  String get diagnosticUnavailableSubtitle => '该子代理不可用';

  @override
  String get modeContinuable => '可续聊';

  @override
  String get modeOneShot => '一次性';

  @override
  String get statusRunning => '运行中';

  @override
  String get collapseBranchTooltip => '收起';

  @override
  String get expandBranchTooltip => '展开下级';

  @override
  String get sentToast => '已发送';

  @override
  String get interruptRequestedToast => '已请求中断';

  @override
  String get loadOlderButton => '加载更早';

  @override
  String partialEventsError(String error) => '部分事件未加载: $error';

  @override
  String get noEventsYet => '该子代理暂无事件';

  @override
  String get viewRawEventsButton => '查看原始事件';

  @override
  String get rawEventsTitle => '原始事件';

  @override
  String get closeTooltip => '关闭';

  @override
  String get emptyEventText => '(无文本内容)';

  @override
  String truncatedEventText(int total) => '…(共 $total 字符,已截断)';

  @override
  String get roleUser => '用户';

  @override
  String get roleAssistant => '助手';

  @override
  String get retryAction => '重试';

  @override
  String get composerRunningDisabled => '子代理运行中,输入已禁用';

  @override
  String get interruptingLabel => '中断中…';

  @override
  String get oneShotEndedNote => '一次性执行记录,已结束,不可续聊';

  @override
  String get parentGoneNote => '父会话不可用,无法续聊';

  @override
  String get continueInputHint => '续聊消息…';

  @override
  String get sendAction => '发送';

  @override
  String get menuTitleCommandsSkills => '命令与技能';

  @override
  String get menuTitleAll => '命令、技能与插件';

  @override
  String get searchCommandsSkillsHint => '搜索命令或技能';

  @override
  String get searchAllHint => '搜索命令、技能或插件';

  @override
  String loadFailedMessage(String? detail) =>
      '加载失败: ${detail ?? '未知错误'}';

  @override
  String get groupCommandsHeader => '命令';

  @override
  String get groupSkillsHeader => '技能';

  @override
  String get groupPluginsHeader => '插件';

  @override
  String get emptyNoCommands => '没有可用命令或技能';

  @override
  String get emptyNoMatches => '没有匹配项';

  @override
  String inputHintSuffix(String hint) => '输入: $hint';

  @override
  String get degradedAgentBusy => '该会话不提供命令(子代理会话)';

  @override
  String get degradedCatalogPrefix => '命令目录加载失败';

  @override
  String get approvalRespondFailed => '审批处理失败，请重试';

  @override
  String get approvalCardTitle => '审批请求';

  @override
  String get processingLabel => '处理中…';

  @override
  String get allowOnceAction => '允许一次';

  @override
  String get questionFormTitle => '代理提问';

  @override
  String get laterAction => '稍后';

  @override
  String get submitAction => '提交';

  @override
  String get customAnswerHint => '补充自定义内容(可选)';

  @override
  String queueDockTitle(int count) => '排队消息($count)';

  @override
  String get removeItemTooltip => '移除';

  @override
  String get steerTooltip => '插话发送';

  @override
  String get steerDisabledTooltip => '仅运行中可插话发送';

  @override
  String get previewEmptyMessage => '(无消息体)';

  @override
  String get previewNonTextMessage => '(非文本消息)';
  @override
  String get degradedSkills => '技能目录加载失败，仅显示命令';

}
