import 'package:singleman/l10n/sections/workspace.dart';

// 抽取批次填充:workspace 命名空间 en 实现(术语对齐 dsh web ui-workspace)。
class WorkspaceEn implements WorkspaceL10n {
  const WorkspaceEn();

  @override
  String get groupByWorkspace => 'By workspace';

  @override
  String get groupByFlat => 'In one list';

  @override
  String get orderByUpdated => 'Last updated';

  @override
  String get orderByManual => 'Manual order';

  @override
  String get newSession => 'New session';

  @override
  String get blankSessionTitle => 'New session';

  @override
  String get ungroupedTitle => 'Ungrouped';

  @override
  String sessionCountLabel(int count) => '$count sessions';

  @override
  String get newSessionInGroupTooltip => 'New session in this group';

  @override
  String get moreActionsTooltip => 'More actions';

  @override
  String get renameAction => 'Rename';

  @override
  String get forkHere => 'Fork here';

  @override
  String get archiveAction => 'Archive';

  @override
  String get deleteAction => 'Delete';

  @override
  String subagentsRunningTooltip(int count) =>
      '$count subagents running';

  @override
  String get collapse => 'Collapse';

  @override
  String expandRemaining(int count) => 'Show $count more';

  @override
  String get renameWorkspaceTitle => 'Rename workspace';

  @override
  String get renameSessionTitle => 'Rename session';

  @override
  String get newTitleHint => 'New title';

  @override
  String get okAction => 'OK';

  @override
  String get cancelAction => 'Cancel';

  @override
  String deleteWorkspaceTitle(String name) => 'Delete workspace "$name"?';

  @override
  String get deleteWorkspaceBody =>
      'Sessions in this workspace are not deleted; they move to Ungrouped.';

  @override
  String get loadingSessions => 'Loading sessions…';

  @override
  String get justNow => 'just now';

  @override
  String minutesAgo(int minutes) => '${minutes}m';

  @override
  String hoursAgo(int hours) => '${hours}h';

  @override
  String daysAgo(int days) => '${days}d';

  @override
  String monthsAgo(int months) => '${months}mo';

  @override
  String yearsAgo(int years) => '${years}y';

  @override
  String get jobsTitle => 'Background jobs';

  @override
  String jobsCount(int count) => 'Background jobs ($count)';

  @override
  String get noJobs => 'No background jobs';
  @override
  String get loadFailedSessions => 'Session list is unavailable right now';

}
