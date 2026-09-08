import 'package:singleman/l10n/sections/workspace.dart';

// workspace 命名空间 de 语言实现(术语对齐 dsh web ui-workspace 词表)。
class WorkspaceDe implements WorkspaceL10n {
  const WorkspaceDe();

  @override
  String get groupByWorkspace => 'Nach Arbeitsbereich';

  @override
  String get groupByFlat => 'In einer Liste';

  @override
  String get orderByUpdated => 'Zuletzt aktualisiert';

  @override
  String get orderByManual => 'Manuell sortiert';

  @override
  String get newSession => 'Neue Sitzung';

  @override
  String get blankSessionTitle => 'Neue Sitzung';

  @override
  String get ungroupedTitle => 'Nicht gruppiert';

  @override
  String sessionCountLabel(int count) =>
      count == 1 ? '1 Sitzung' : '$count Sitzungen';

  @override
  String get newSessionInGroupTooltip =>
      'Neue Sitzung in dieser Gruppe';

  @override
  String get moreActionsTooltip => 'Weitere Aktionen';

  @override
  String get renameAction => 'Umbenennen';

  @override
  String get forkHere => 'Hier abspalten';

  @override
  String get archiveAction => 'Archivieren';

  @override
  String get deleteAction => 'Löschen';

  @override
  String subagentsRunningTooltip(int count) => count == 1
      ? '1 Subagent läuft'
      : '$count Subagenten laufen';

  @override
  String get collapse => 'Einklappen';

  @override
  String expandRemaining(int count) =>
      '$count weitere anzeigen';

  @override
  String get renameWorkspaceTitle => 'Arbeitsbereich umbenennen';

  @override
  String get renameSessionTitle => 'Sitzung umbenennen';

  @override
  String get newTitleHint => 'Neuer Titel';

  @override
  String get okAction => 'OK';

  @override
  String get cancelAction => 'Abbrechen';

  @override
  String deleteWorkspaceTitle(String name) =>
      'Arbeitsbereich „$name“ löschen?';

  @override
  String get deleteWorkspaceBody =>
      'Sitzungen in diesem Arbeitsbereich werden nicht gelöscht; sie wechseln '
          'zu Nicht gruppiert.';

  @override
  String get loadingSessions => 'Sitzungen werden geladen…';

  @override
  String get justNow => 'gerade eben';

  @override
  String minutesAgo(int minutes) => '$minutes Min.';

  @override
  String hoursAgo(int hours) => '$hours Std.';

  @override
  String daysAgo(int days) => '$days T.';

  @override
  String monthsAgo(int months) => '$months Mon.';

  @override
  String yearsAgo(int years) => '$years J.';

  // ── 任务队列弹层 ──

  @override
  String get jobsTitle => 'Hintergrundjobs';

  @override
  String jobsCount(int count) => 'Hintergrundjobs ($count)';

  @override
  String get noJobs => 'Keine Hintergrundjobs';
  @override
  String get loadFailedSessions => 'Sitzungsliste ist derzeit nicht verfügbar';

}
