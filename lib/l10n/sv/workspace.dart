import 'package:singleman/l10n/sections/workspace.dart';

// workspace — svenska (sv) implementation (kompakta tidsintervall, termer
// enligt dsh web ui-workspace).
class WorkspaceSv implements WorkspaceL10n {
  const WorkspaceSv();

  @override
  String get groupByWorkspace => 'Per arbetsyta';

  @override
  String get groupByFlat => 'I en lista';

  @override
  String get orderByUpdated => 'Senast uppdaterad';

  @override
  String get orderByManual => 'Manuell ordning';

  @override
  String get newSession => 'Ny session';

  @override
  String get blankSessionTitle => 'Ny session';

  @override
  String get ungroupedTitle => 'Ogrupperade';

  @override
  String sessionCountLabel(int count) =>
      count == 1 ? '1 session' : '$count sessioner';

  @override
  String get newSessionInGroupTooltip => 'Ny session i den här gruppen';

  @override
  String get moreActionsTooltip => 'Fler åtgärder';

  @override
  String get renameAction => 'Byt namn';

  @override
  String get forkHere => 'Förgrena här';

  @override
  String get archiveAction => 'Arkivera';

  @override
  String get deleteAction => 'Ta bort';

  @override
  String subagentsRunningTooltip(int count) => count == 1
      ? '1 underagent kör'
      : '$count underagenter kör';

  @override
  String get collapse => 'Fäll ihop';

  @override
  String expandRemaining(int count) =>
      count == 1 ? 'Visa 1 till' : 'Visa $count till';

  @override
  String get renameWorkspaceTitle => 'Byt namn på arbetsyta';

  @override
  String get renameSessionTitle => 'Byt namn på session';

  @override
  String get newTitleHint => 'Ny titel';

  @override
  String get okAction => 'OK';

  @override
  String get cancelAction => 'Avbryt';

  @override
  String deleteWorkspaceTitle(String name) =>
      'Ta bort arbetsytan ”$name”?';

  @override
  String get deleteWorkspaceBody =>
      'Sessionerna i arbetsytan tas inte bort; de flyttas till Ogrupperade.';

  @override
  String get loadingSessions => 'Läser in sessioner…';

  @override
  String get justNow => 'just nu';

  @override
  String minutesAgo(int minutes) => '$minutes min';

  @override
  String hoursAgo(int hours) => '$hours h';

  @override
  String daysAgo(int days) => '$days d';

  @override
  String monthsAgo(int months) => '$months mån';

  @override
  String yearsAgo(int years) => '$years år';

  @override
  String get jobsTitle => 'Bakgrundsjobb';

  @override
  String jobsCount(int count) => 'Bakgrundsjobb ($count)';

  @override
  String get noJobs => 'Inga bakgrundsjobb';
  @override
  String get loadFailedSessions => 'Sessionslistan är inte tillgänglig just nu';

}
