import 'package:singleman/l10n/sections/workspace.dart';

// 抽取批次填充:workspace 命名空间 zh 实现(中文原文逐字搬移)。
class WorkspaceZh implements WorkspaceL10n {
  const WorkspaceZh();

  @override
  String get groupByWorkspace => '按工作区';

  @override
  String get groupByFlat => '单列表';

  @override
  String get orderByUpdated => '最近更新';

  @override
  String get orderByManual => '手动排序';

  @override
  String get newSession => '新建会话';

  @override
  String get blankSessionTitle => '新会话';

  @override
  String get ungroupedTitle => '未分组';

  @override
  String sessionCountLabel(int count) => '$count 个会话';

  @override
  String get newSessionInGroupTooltip => '在本组新建会话';

  @override
  String get moreActionsTooltip => '更多操作';

  @override
  String get renameAction => '重命名';

  @override
  String get forkHere => '在此分叉';

  @override
  String get archiveAction => '归档';

  @override
  String get deleteAction => '删除';

  @override
  String subagentsRunningTooltip(int count) => '$count 个子代理运行中';

  @override
  String get collapse => '收起';

  @override
  String expandRemaining(int count) => '展开其余($count)';

  @override
  String get renameWorkspaceTitle => '重命名工作区';

  @override
  String get renameSessionTitle => '重命名会话';

  @override
  String get newTitleHint => '新标题';

  @override
  String get okAction => '确定';

  @override
  String get cancelAction => '取消';

  @override
  String deleteWorkspaceTitle(String name) => '删除工作区「$name」?';

  @override
  String get deleteWorkspaceBody => '工作区内的会话不会被删除,将移入未分组。';

  @override
  String get loadingSessions => '正在加载会话…';

  @override
  String get justNow => '刚刚';

  @override
  String minutesAgo(int minutes) => '$minutes分钟';

  @override
  String hoursAgo(int hours) => '$hours小时';

  @override
  String daysAgo(int days) => '$days天';

  @override
  String monthsAgo(int months) => '$months个月';

  @override
  String yearsAgo(int years) => '$years年';

  @override
  String get jobsTitle => '后台任务';

  @override
  String jobsCount(int count) => '后台任务($count)';

  @override
  String get noJobs => '无后台任务';
  @override
  String get loadFailedSessions => '会话列表暂时无法加载';

}
