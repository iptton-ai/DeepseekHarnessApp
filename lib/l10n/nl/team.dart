import 'package:singleman/l10n/sections/team.dart';

// team namespace, Nederlands.
class TeamNl implements TeamL10n {
  const TeamNl();

  @override
  String get teamTitle => 'Samenwerking tussen agenten';

  @override
  String get refreshTooltip => 'Team vernieuwen';

  @override
  String get errorFallback => 'Laden mislukt';

  @override
  String get retryAction => 'Opnieuw';

  @override
  String get sectionMembers => 'Leden';

  @override
  String get roleLead => 'Leider';

  @override
  String memberStatus(String status) => switch (status) {
    'running' => 'Lopend',
    'idle' => 'Vrij',
    'inactive' => 'Niet geladen',
    'provisioning' => 'Wordt voorbereid',
    'failed' => 'Mislukt',
    _ => status,
  };

  @override
  String get openTranscriptTooltip => 'Teammate-gesprek openen';

  @override
  String modelLine(String model) => 'Model $model';

  @override
  String get sectionTasks => 'Gedeelde taken';

  @override
  String get tasksEmpty => 'Nog geen gedeelde taken';

  @override
  String get unowned => 'Geen eigenaar';

  @override
  String taskOwnerLine(String name) => 'Eigenaar $name';

  @override
  String taskBlockedLine(int count) => 'Geblokkeerd door $count taak/taken';

  @override
  String get taskBlockedShort => 'Geblokkeerd door afhankelijkheden';

  @override
  String taskStatus(String status) => switch (status) {
    'pending' => 'Open',
    'in_progress' => 'Bezig',
    'completed' => 'Afgerond',
    _ => 'Afgerond',
  };

  @override
  String get newTaskAction => 'Nieuwe taak';

  @override
  String get subjectLabel => 'Titel';

  @override
  String get subjectRequired => 'Vul een titel in';

  @override
  String get descriptionLabel => 'Beschrijving';

  @override
  String get blockersLabel => 'Blokkerende taak-id’s (kommagescheiden)';

  @override
  String get scopesLabel => 'Schrijfbereiken (kommagescheiden)';

  @override
  String get createAction => 'Maken';

  @override
  String get cancelAction => 'Annuleren';

  @override
  String get claimAction => 'Claimen';

  @override
  String get releaseAction => 'Vrijgeven';

  @override
  String get completeAction => 'Afronden';

  @override
  String get reopenAction => 'Heropenen';

  @override
  String get editAction => 'Bewerken';

  @override
  String get deleteAction => 'Verwijderen';

  @override
  String get reassignAction => 'Opnieuw toewijzen';

  @override
  String get reassignTitle => 'Opnieuw toewijzen aan';

  @override
  String get unassignAction => 'Eigenaar verwijderen';

  @override
  String get editTaskTitle => 'Taak bewerken';

  @override
  String get saveAction => 'Opslaan';

  @override
  String get deleteTaskTitle => 'Taak verwijderen';

  @override
  String deleteTaskBody(String subject) => '„$subject” verwijderen?';

  @override
  String get conflictToast =>
      'Taak is door iemand anders bijgewerkt; opnieuw geladen';

  @override
  String get rejectedFallback => 'Actie geweigerd';

  // ── 模式开关(dsh 0.3.0;web client-ui-agent-team 0.3.0 词条对齐)──

  @override
  String get modeLabel => 'Samenwerking tussen agenten inschakelen';

  @override
  String get modeDescription =>
      'Coördineer werk en voortgang tussen agents via een gedeeld takenbord voor betere resultaten bij complexe taken, met overeenkomstig hogere tokenkosten.';

  @override
  String get modeOn => 'Aan';

  @override
  String get modeOff => 'Uit';

  @override
  String get disableTitle => 'Samenwerking tussen agenten uitschakelen?';

  @override
  String get disableDescription =>
      'Schakel je de samenwerking tussen agenten uit tijdens een gesprek, dan stoppen de gedeelde taakhulpmiddelen en de teamcoördinatie-instructies.';

  @override
  String get disableWarning =>
      'Uitschakelen kan het hergebruik van de cache beïnvloeden, het latere tokenverbruik en de kosten verhogen en de samenwerking aan de huidige taak verstoren.';

  @override
  String get disableConfirm => 'Uitschakelen';

  @override
  String get disabledHint =>
      'De samenwerking tussen agenten staat uit. Indien ingeschakeld coördineren agenten werk en voortgang via een gedeeld takenbord.';

  @override
  String modeSaveFailed(String message) =>
      'Kon niet bevestigen dat de instelling voor agentsamenwerking is opgeslagen. Probeer opnieuw: $message';

  @override
  String failureLine(String message) =>
      'Ongeldig persistent taakrecord: $message';
}
