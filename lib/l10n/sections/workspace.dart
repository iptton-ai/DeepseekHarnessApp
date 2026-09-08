// WorkspaceL10n — workspace 命名空间文案契约(侧栏工作区树/会话行/
// 排序分组菜单/拖拽语义文案/任务队列弹层)。
//
// zh 为产品发源语言(逐字保留原文);en 对齐 dsh web ui-workspace 词表
// (groupBy/single list、order by/last updated、subagents running)。
abstract class WorkspaceL10n {
  const WorkspaceL10n();

  // ── 分组与排序(WorkspaceGroupMode/WorkspaceOrderMode 菜单词) ──────────

  /// 分组方式:按工作区。
  String get groupByWorkspace;

  /// 分组方式:单列表。
  String get groupByFlat;

  /// 排序方式:最近更新。
  String get orderByUpdated;

  /// 排序方式:手动排序。
  String get orderByManual;

  // ── 会话行 / 组头 ───────────────────────────────────────────────────────

  /// 新建会话动作(空态兜底按钮 + 组头菜单项)。
  String get newSession;

  /// blank 会话的显示名占位(web session.new)。
  String get blankSessionTitle;

  /// 组头未分组桶标题。
  String get ungroupedTitle;

  /// 组头会话计数:`{count} 个会话`。
  String sessionCountLabel(int count);

  /// 组头常显「+」tooltip:在本组新建会话。
  String get newSessionInGroupTooltip;

  /// 更多操作菜单按钮 tooltip。
  String get moreActionsTooltip;

  /// 重命名动作(工作区/会话菜单共用)。
  String get renameAction;

  /// 「在此分叉」动作。
  String get forkHere;

  /// 归档动作。
  String get archiveAction;

  /// 删除动作(组头菜单 + 删除确认按钮)。
  String get deleteAction;

  /// 运行中子代理徽标 tooltip:`{count} 个子代理运行中`。
  String subagentsRunningTooltip(int count);

  // ── 展开/收起 ───────────────────────────────────────────────────────────

  /// 收起已展开分组。
  String get collapse;

  /// 展开其余:`展开其余({count})`。
  String expandRemaining(int count);

  // ── 弹层对话框 ─────────────────────────────────────────────────────────

  /// 重命名工作区弹层标题。
  String get renameWorkspaceTitle;

  /// 重命名会话弹层标题。
  String get renameSessionTitle;

  /// 文本输入弹层的输入占位。
  String get newTitleHint;

  /// 文本输入弹层确认按钮。
  String get okAction;

  /// 文本输入弹层取消按钮(删除确认弹层共用)。
  String get cancelAction;

  /// 删除工作区确认标题:「删除工作区「{name}」?」。
  String deleteWorkspaceTitle(String name);

  /// 删除工作区确认正文(非破坏性说明)。
  String get deleteWorkspaceBody;

  // ── 加载与相对时间 ─────────────────────────────────────────────────────

  /// 会话列表装载中状态行。
  String get loadingSessions;

  /// 相对时间:<1 分钟。
  String get justNow;

  /// 相对时间:<1 小时(无「前」后缀,紧凑桶)。
  String minutesAgo(int minutes);

  /// 相对时间:<1 天。
  String hoursAgo(int hours);

  /// 相对时间:<30 天。
  String daysAgo(int days);

  /// 相对时间:<365 天。
  String monthsAgo(int months);

  /// 相对时间:≥1 年。
  String yearsAgo(int years);

  // ── 任务队列弹层(jobs_sheet.dart) ──────────────────────────────────────

  /// 会话头部后台任务触发器 tooltip。
  String get jobsTitle;

  /// 后台任务计数标题:`后台任务({count})`。
  String jobsCount(int count);

  /// 任务为空时的空态文案。
  String get noJobs;

  /// 断网且列表尚无数据时的错误态文案(配「立即重连」按钮;
  /// 代替误导性的无限加载转圈)。
  String get loadFailedSessions;
}
