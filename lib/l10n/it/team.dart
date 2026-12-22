import 'package:singleman/l10n/sections/team.dart';

// team namespace, italiano.
class TeamIt implements TeamL10n {
  const TeamIt();

  @override
  String get teamTitle => 'Collaborazione tra agenti';

  @override
  String get refreshTooltip => 'Aggiorna team';

  @override
  String get errorFallback => 'Caricamento non riuscito';

  @override
  String get retryAction => 'Riprova';

  @override
  String get sectionMembers => 'Membri';

  @override
  String get roleLead => 'Coordinatore';

  @override
  String memberStatus(String status) => switch (status) {
    'running' => 'In esecuzione',
    'idle' => 'Libero',
    'inactive' => 'Non caricato',
    'provisioning' => 'Avvio',
    'failed' => 'Non riuscito',
    _ => status,
  };

  @override
  String get openTranscriptTooltip => 'Apri conversazione del membro';

  @override
  String modelLine(String model) => 'Modello $model';

  @override
  String get sectionTasks => 'Attività condivise';

  @override
  String get tasksEmpty => 'Nessuna attività condivisa';

  @override
  String get unowned => 'Non assegnato';

  @override
  String taskOwnerLine(String name) => 'Responsabile $name';

  @override
  String taskBlockedLine(int count) => 'Bloccata da $count attività';

  @override
  String get taskBlockedShort => 'Bloccata da dipendenze';

  @override
  String taskStatus(String status) => switch (status) {
    'pending' => 'Da fare',
    'in_progress' => 'In corso',
    'completed' => 'Completata',
    _ => 'Completata',
  };

  @override
  String get newTaskAction => 'Nuova attività';

  @override
  String get subjectLabel => 'Titolo';

  @override
  String get subjectRequired => 'Inserisci un titolo';

  @override
  String get descriptionLabel => 'Descrizione';

  @override
  String get blockersLabel => 'ID attività bloccanti (separati da virgole)';

  @override
  String get scopesLabel => 'Ambiti di scrittura (separati da virgole)';

  @override
  String get createAction => 'Crea';

  @override
  String get cancelAction => 'Annulla';

  @override
  String get claimAction => 'Prendi in carico';

  @override
  String get releaseAction => 'Rilascia';

  @override
  String get completeAction => 'Completa';

  @override
  String get reopenAction => 'Riapri';

  @override
  String get editAction => 'Modifica';

  @override
  String get deleteAction => 'Elimina';

  @override
  String get reassignAction => 'Riassegna';

  @override
  String get reassignTitle => 'Riassegna a';

  @override
  String get unassignAction => 'Rimuovi responsabile';

  @override
  String get editTaskTitle => 'Modifica attività';

  @override
  String get saveAction => 'Salva';

  @override
  String get deleteTaskTitle => 'Elimina attività';

  @override
  String deleteTaskBody(String subject) => 'Eliminare «$subject»?';

  @override
  String get conflictToast => 'Attività aggiornata da altri; ricaricata';

  @override
  String get rejectedFallback => 'Azione rifiutata';

  // ── 模式开关(dsh 0.3.0;web client-ui-agent-team 0.3.0 词条对齐)──

  @override
  String get modeLabel => 'Attiva la collaborazione tra agenti';

  @override
  String get modeDescription =>
      'Coordina il lavoro e l\'avanzamento di più agenti con una lavagna attività condivisa per risultati migliori sulle attività complesse, con costi in token proporzionalmente più alti.';

  @override
  String get modeOn => 'Attivo';

  @override
  String get modeOff => 'Disattivo';

  @override
  String get disableTitle => 'Disattivare la collaborazione tra agenti?';

  @override
  String get disableDescription =>
      'Disattivare la collaborazione tra agenti durante una conversazione interrompe l\'uso degli strumenti attività condivisi e delle istruzioni di coordinamento del team.';

  @override
  String get disableWarning =>
      'La disattivazione può influire sul riutilizzo della cache, aumentare l\'utilizzo e i costi dei token successivi e influire sulla collaborazione sull\'attività corrente.';

  @override
  String get disableConfirm => 'Disattiva';

  @override
  String get disabledHint =>
      'La collaborazione tra agenti è disattivata. Una volta attivata, gli agenti coordinano il lavoro e l\'avanzamento tramite una lavagna attività condivisa.';

  @override
  String modeSaveFailed(String message) =>
      'Impossibile confermare il salvataggio dell\'impostazione di collaborazione tra agenti. Riprova: $message';

  @override
  String failureLine(String message) =>
      'Record attività persistente non valido: $message';
}
