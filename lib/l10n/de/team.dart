import 'package:singleman/l10n/sections/team.dart';

// team namespace, Deutsch.
class TeamDe implements TeamL10n {
  const TeamDe();

  @override
  String get teamTitle => 'Zusammenarbeit von Agenten';

  @override
  String get refreshTooltip => 'Team aktualisieren';

  @override
  String get errorFallback => 'Laden fehlgeschlagen';

  @override
  String get retryAction => 'Wiederholen';

  @override
  String get sectionMembers => 'Mitglieder';

  @override
  String get roleLead => 'Leitung';

  @override
  String memberStatus(String status) => switch (status) {
    'running' => 'Läuft',
    'idle' => 'Frei',
    'inactive' => 'Inaktiv',
    'provisioning' => 'Startet',
    'failed' => 'Fehlgeschlagen',
    _ => status,
  };

  @override
  String get openTranscriptTooltip => 'Teammate-Unterhaltung öffnen';

  @override
  String modelLine(String model) => 'Modell $model';

  @override
  String get sectionTasks => 'Gemeinsame Aufgaben';

  @override
  String get tasksEmpty => 'Noch keine gemeinsamen Aufgaben';

  @override
  String get unowned => 'Nicht zugewiesen';

  @override
  String taskOwnerLine(String name) => 'Verantwortlich: $name';

  @override
  String taskBlockedLine(int count) => 'Durch $count Aufgabe(n) blockiert';

  @override
  String get taskBlockedShort => 'Durch Abhängigkeiten blockiert';

  @override
  String taskStatus(String status) => switch (status) {
    'pending' => 'Offen',
    'in_progress' => 'In Bearbeitung',
    'completed' => 'Abgeschlossen',
    _ => 'Abgeschlossen',
  };

  @override
  String get newTaskAction => 'Neue Aufgabe';

  @override
  String get subjectLabel => 'Titel';

  @override
  String get subjectRequired => 'Bitte einen Titel eingeben';

  @override
  String get descriptionLabel => 'Beschreibung';

  @override
  String get blockersLabel => 'Blockierende Task-IDs (kommagetrennt)';

  @override
  String get scopesLabel => 'Schreibbereiche (kommagetrennt)';

  @override
  String get createAction => 'Erstellen';

  @override
  String get cancelAction => 'Abbrechen';

  @override
  String get claimAction => 'Übernehmen';

  @override
  String get releaseAction => 'Freigeben';

  @override
  String get completeAction => 'Abschließen';

  @override
  String get reopenAction => 'Wieder öffnen';

  @override
  String get editAction => 'Bearbeiten';

  @override
  String get deleteAction => 'Löschen';

  @override
  String get reassignAction => 'Neu zuweisen';

  @override
  String get reassignTitle => 'Neu zuweisen an';

  @override
  String get unassignAction => 'Zuweisung aufheben';

  @override
  String get editTaskTitle => 'Aufgabe bearbeiten';

  @override
  String get saveAction => 'Speichern';

  @override
  String get deleteTaskTitle => 'Aufgabe löschen';

  @override
  String deleteTaskBody(String subject) => '„$subject" löschen?';

  @override
  String get conflictToast =>
      'Aufgabe wurde anderweitig aktualisiert; neu geladen';

  @override
  String get rejectedFallback => 'Aktion abgelehnt';

  // ── 模式开关(dsh 0.3.0;web client-ui-agent-team 0.3.0 词条对齐)──

  @override
  String get modeLabel => 'Zusammenarbeit von Agenten aktivieren';

  @override
  String get modeDescription =>
      'Koordiniert Arbeit und Fortschritt mehrerer Agenten über ein gemeinsames Aufgabenboard – bessere Ergebnisse bei komplexen Aufgaben, entsprechend höhere Token-Kosten.';

  @override
  String get modeOn => 'Ein';

  @override
  String get modeOff => 'Aus';

  @override
  String get disableTitle => 'Zusammenarbeit von Agenten deaktivieren?';

  @override
  String get disableDescription =>
      'Wenn Sie die Agentenzusammenarbeit während einer Unterhaltung deaktivieren, werden gemeinsame Aufgabentools und Koordinationsanweisungen für das Team nicht mehr verwendet.';

  @override
  String get disableWarning =>
      'Das Deaktivieren kann die Cache-Wiederverwendung beeinträchtigen, den späteren Tokenverbrauch und die Kosten erhöhen und die Zusammenarbeit an der aktuellen Aufgabe stören.';

  @override
  String get disableConfirm => 'Deaktivieren';

  @override
  String get disabledHint =>
      'Die Agentenzusammenarbeit ist aus. Wenn aktiviert, koordinieren Agenten Arbeit und Fortschritt über ein gemeinsames Aufgabenboard.';

  @override
  String modeSaveFailed(String message) =>
      'Die Einstellung für Agentenzusammenarbeit konnte nicht als gespeichert bestätigt werden. Erneut versuchen: $message';

  @override
  String failureLine(String message) =>
      'Ungültiger persistenter Aufgabeneintrag: $message';
}
