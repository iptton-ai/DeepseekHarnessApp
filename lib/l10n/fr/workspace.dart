import 'package:singleman/l10n/sections/workspace.dart';

// workspace 命名空间 fr 语言实现(术语对齐 dsh web ui-workspace 词表)。
class WorkspaceFr implements WorkspaceL10n {
  const WorkspaceFr();

  @override
  String get groupByWorkspace => "Par espace de travail";

  @override
  String get groupByFlat => "Dans une seule liste";

  @override
  String get orderByUpdated => "Dernière mise à jour";

  @override
  String get orderByManual => "Ordre manuel";

  @override
  String get newSession => "Nouvelle session";

  @override
  String get blankSessionTitle => "Nouvelle session";

  @override
  String get ungroupedTitle => "Sans groupe";

  @override
  String sessionCountLabel(int count) =>
      count == 1 ? "1 session" : "$count sessions";

  @override
  String get newSessionInGroupTooltip =>
      "Nouvelle session dans ce groupe";

  @override
  String get moreActionsTooltip => "Plus d'actions";

  @override
  String get renameAction => "Renommer";

  @override
  String get forkHere => "Dupliquer ici";

  @override
  String get archiveAction => "Archiver";

  @override
  String get deleteAction => "Supprimer";

  @override
  String subagentsRunningTooltip(int count) => count == 1
      ? "1 sous-agent en cours"
      : "$count sous-agents en cours";

  @override
  String get collapse => "Réduire";

  @override
  String expandRemaining(int count) =>
      "Afficher $count autres";

  @override
  String get renameWorkspaceTitle =>
      "Renommer l'espace de travail";

  @override
  String get renameSessionTitle => "Renommer la session";

  @override
  String get newTitleHint => "Nouveau titre";

  @override
  String get okAction => "OK";

  @override
  String get cancelAction => "Annuler";

  @override
  String deleteWorkspaceTitle(String name) =>
      "Supprimer l'espace de travail « $name »?";

  @override
  String get deleteWorkspaceBody =>
      "Les sessions de cet espace de travail ne sont pas supprimées; elles "
          "passent en Sans groupe.";

  @override
  String get loadingSessions => "Chargement des sessions…";

  @override
  String get justNow => "à l'instant";

  @override
  String minutesAgo(int minutes) => "$minutes min";

  @override
  String hoursAgo(int hours) => "$hours h";

  @override
  String daysAgo(int days) => "$days j";

  @override
  String monthsAgo(int months) => "$months mois";

  @override
  String yearsAgo(int years) => years == 1 ? "1 an" : "$years ans";

  // ── 任务队列弹层 ──

  @override
  String get jobsTitle => "Tâches en arrière-plan";

  @override
  String jobsCount(int count) => "Tâches en arrière-plan ($count)";

  @override
  String get noJobs => "Aucune tâche en arrière-plan";
  @override
  String get loadFailedSessions => 'La liste des sessions est momentanément indisponible';

}
