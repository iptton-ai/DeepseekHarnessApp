import 'package:singleman/l10n/sections/workspace.dart';

// workspace — dansk (da) implementation (kompakte tidsintervaller, termer
// efter dsh web ui-workspace).
class WorkspaceDa implements WorkspaceL10n {
  const WorkspaceDa();

  @override
  String get groupByWorkspace => 'Efter arbejdsområde';

  @override
  String get groupByFlat => 'I én liste';

  @override
  String get orderByUpdated => 'Senest opdateret';

  @override
  String get orderByManual => 'Manuel rækkefølge';

  @override
  String get newSession => 'Ny session';

  @override
  String get blankSessionTitle => 'Ny session';

  @override
  String get ungroupedTitle => 'Ugrupperede';

  @override
  String sessionCountLabel(int count) =>
      count == 1 ? '1 session' : '$count sessioner';

  @override
  String get newSessionInGroupTooltip =>
      'Ny session i denne gruppe';

  @override
  String get moreActionsTooltip => 'Flere handlinger';

  @override
  String get renameAction => 'Omdøb';

  @override
  String get forkHere => 'Forgren her';

  @override
  String get archiveAction => 'Arkivér';

  @override
  String get deleteAction => 'Slet';

  @override
  String subagentsRunningTooltip(int count) => count == 1
      ? '1 underagent kører'
      : '$count underagenter kører';

  @override
  String get collapse => 'Fold sammen';

  @override
  String expandRemaining(int count) =>
      count == 1 ? 'Vis 1 mere' : 'Vis $count flere';

  @override
  String get renameWorkspaceTitle =>
      'Omdøb arbejdsområde';

  @override
  String get renameSessionTitle => 'Omdøb session';

  @override
  String get newTitleHint => 'Ny titel';

  @override
  String get okAction => 'OK';

  @override
  String get cancelAction => 'Annuller';

  @override
  String deleteWorkspaceTitle(String name) =>
      'Slet arbejdsområdet ”$name”?';

  @override
  String get deleteWorkspaceBody =>
      'Sessionerne i arbejdsområdet slettes ikke; de flyttes til Ugrupperede.';

  @override
  String get loadingSessions => 'Indlæser sessioner…';

  @override
  String get justNow => 'lige nu';

  @override
  String minutesAgo(int minutes) => '$minutes min';

  @override
  String hoursAgo(int hours) => '$hours t';

  @override
  String daysAgo(int days) => '$days d';

  @override
  String monthsAgo(int months) => '$months md.';

  @override
  String yearsAgo(int years) => '$years år';

  @override
  String get jobsTitle => 'Baggrundsjob';

  @override
  String jobsCount(int count) => 'Baggrundsjob ($count)';

  @override
  String get noJobs => 'Ingen baggrundsjob';
  @override
  String get loadFailedSessions => 'Sessionslisten er i øjeblikket utilgængelig';

}
