import 'package:singleman/l10n/sections/workspace.dart';

// nl 语言实现:workspace 命名空间(werkruimte;相对时间用紧凑桶:
// min/u/d/mnd/j)。
class WorkspaceNl implements WorkspaceL10n {
  const WorkspaceNl();

  @override
  String get groupByWorkspace => 'Per werkruimte';

  @override
  String get groupByFlat => 'In één lijst';

  @override
  String get orderByUpdated => 'Laatst bijgewerkt';

  @override
  String get orderByManual => 'Handmatige volgorde';

  @override
  String get newSession => 'Nieuwe sessie';

  @override
  String get blankSessionTitle => 'Nieuwe sessie';

  @override
  String get ungroupedTitle => 'Zonder groep';

  @override
  String sessionCountLabel(int count) =>
      '$count ${count == 1 ? 'sessie' : 'sessies'}';

  @override
  String get newSessionInGroupTooltip =>
      'Nieuwe sessie in deze groep';

  @override
  String get moreActionsTooltip => 'Meer acties';

  @override
  String get renameAction => 'Naam wijzigen';

  @override
  String get forkHere => 'Hier afsplitsen';

  @override
  String get archiveAction => 'Archiveren';

  @override
  String get deleteAction => 'Verwijderen';

  @override
  String subagentsRunningTooltip(int count) =>
      count == 1 ? '$count subagent actief' : '$count subagents actief';

  @override
  String get collapse => 'Inklappen';

  @override
  String expandRemaining(int count) => '$count meer tonen';

  @override
  String get renameWorkspaceTitle => 'Werkruimtenaam wijzigen';

  @override
  String get renameSessionTitle => 'Sessienaam wijzigen';

  @override
  String get newTitleHint => 'Nieuwe titel';

  @override
  String get okAction => 'OK';

  @override
  String get cancelAction => 'Annuleren';

  @override
  String deleteWorkspaceTitle(String name) =>
      'Werkruimte “$name” verwijderen?';

  @override
  String get deleteWorkspaceBody =>
      'Sessies in deze werkruimte worden niet verwijderd; ze gaan naar “Zonder groep”.';

  @override
  String get loadingSessions => 'Sessies laden…';

  @override
  String get justNow => 'net nu';

  @override
  String minutesAgo(int minutes) => '$minutes min';

  @override
  String hoursAgo(int hours) => '$hours u';

  @override
  String daysAgo(int days) => '$days d';

  @override
  String monthsAgo(int months) => months == 1 ? '1 mnd' : '$months mnd';

  @override
  String yearsAgo(int years) => years == 1 ? '1 j' : '$years j';

  @override
  String get jobsTitle => 'Achtergrondtaken';

  @override
  String jobsCount(int count) => 'Achtergrondtaken ($count)';

  @override
  String get noJobs => 'Geen achtergrondtaken';
  @override
  String get loadFailedSessions => 'Sessielijst is momenteel niet beschikbaar';

}
