import 'package:singleman/l10n/sections/workspace.dart';

// workspace 命名空间 it 语言实现(术语对齐 dsh web ui-workspace 词表)。
class WorkspaceIt implements WorkspaceL10n {
  const WorkspaceIt();

  @override
  String get groupByWorkspace => "Per area di lavoro";

  @override
  String get groupByFlat => "In un unico elenco";

  @override
  String get orderByUpdated => "Ultimo aggiornamento";

  @override
  String get orderByManual => "Ordine manuale";

  @override
  String get newSession => "Nuova sessione";

  @override
  String get blankSessionTitle => "Nuova sessione";

  @override
  String get ungroupedTitle => "Senza gruppo";

  @override
  String sessionCountLabel(int count) =>
      count == 1 ? "1 sessione" : "$count sessioni";

  @override
  String get newSessionInGroupTooltip =>
      "Nuova sessione in questo gruppo";

  @override
  String get moreActionsTooltip => "Altre azioni";

  @override
  String get renameAction => "Rinomina";

  @override
  String get forkHere => "Crea ramo qui";

  @override
  String get archiveAction => "Archivia";

  @override
  String get deleteAction => "Elimina";

  @override
  String subagentsRunningTooltip(int count) => count == 1
      ? "1 sottoagente in esecuzione"
      : "$count sottoagenti in esecuzione";

  @override
  String get collapse => "Comprimi";

  @override
  String expandRemaining(int count) =>
      "Mostra altri $count";

  @override
  String get renameWorkspaceTitle =>
      "Rinomina area di lavoro";

  @override
  String get renameSessionTitle => "Rinomina sessione";

  @override
  String get newTitleHint => "Nuovo titolo";

  @override
  String get okAction => "OK";

  @override
  String get cancelAction => "Annulla";

  @override
  String deleteWorkspaceTitle(String name) =>
      "Eliminare l'area di lavoro « $name »?";

  @override
  String get deleteWorkspaceBody =>
      "Le sessioni di questa area di lavoro non vengono eliminate; passeranno a "
          "Senza gruppo.";

  @override
  String get loadingSessions =>
      "Caricamento delle sessioni…";

  @override
  String get justNow => "proprio ora";

  @override
  String minutesAgo(int minutes) => "$minutes min";

  @override
  String hoursAgo(int hours) => "$hours h";

  @override
  String daysAgo(int days) => "$days g";

  @override
  String monthsAgo(int months) => "$months m";

  @override
  String yearsAgo(int years) => "$years a";

  // ── 任务队列弹层 ──

  @override
  String get jobsTitle => "Lavori in background";

  @override
  String jobsCount(int count) => "Lavori in background ($count)";

  @override
  String get noJobs => "Nessun lavoro in background";
  @override
  String get loadFailedSessions => 'L’elenco delle sessioni è temporaneamente non disponibile';

}
