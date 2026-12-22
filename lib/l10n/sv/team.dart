import 'package:singleman/l10n/sections/team.dart';

// team namespace, svenska.
class TeamSv implements TeamL10n {
  const TeamSv();

  @override
  String get teamTitle => 'Agentsamarbete';

  @override
  String get refreshTooltip => 'Uppdatera team';

  @override
  String get errorFallback => 'Det gick inte att läsa in';

  @override
  String get retryAction => 'Försök igen';

  @override
  String get sectionMembers => 'Medlemmar';

  @override
  String get roleLead => 'Ledare';

  @override
  String memberStatus(String status) => switch (status) {
    'running' => 'Körs',
    'idle' => 'Ledig',
    'inactive' => 'Inte lädd',
    'provisioning' => 'Startar',
    'failed' => 'Misslyckades',
    _ => status,
  };

  @override
  String get openTranscriptTooltip => 'Öppna teammedlemmens konversation';

  @override
  String modelLine(String model) => 'Modell $model';

  @override
  String get sectionTasks => 'Delade uppgifter';

  @override
  String get tasksEmpty => 'Inga delade uppgifter ännu';

  @override
  String get unowned => 'Utan ägare';

  @override
  String taskOwnerLine(String name) => 'Ägare $name';

  @override
  String taskBlockedLine(int count) => 'Blockerad av $count uppgift/uppgifter';

  @override
  String get taskBlockedShort => 'Blockerad av beroenden';

  @override
  String taskStatus(String status) => switch (status) {
    'pending' => 'Väntar',
    'in_progress' => 'Pågår',
    'completed' => 'Avklarad',
    _ => 'Avklarad',
  };

  @override
  String get newTaskAction => 'Ny uppgift';

  @override
  String get subjectLabel => 'Titel';

  @override
  String get subjectRequired => 'Ange en titel';

  @override
  String get descriptionLabel => 'Beskrivning';

  @override
  String get blockersLabel => 'Blockerande uppgifts-id (kommaseparerade)';

  @override
  String get scopesLabel => 'Skrivomfång (kommaseparerade)';

  @override
  String get createAction => 'Skapa';

  @override
  String get cancelAction => 'Avbryt';

  @override
  String get claimAction => 'Ta över';

  @override
  String get releaseAction => 'Frigör';

  @override
  String get completeAction => 'Slutför';

  @override
  String get reopenAction => 'Öppna igen';

  @override
  String get editAction => 'Redigera';

  @override
  String get deleteAction => 'Ta bort';

  @override
  String get reassignAction => 'Omtilldela';

  @override
  String get reassignTitle => 'Omtilldela till';

  @override
  String get unassignAction => 'Ta bort ägare';

  @override
  String get editTaskTitle => 'Redigera uppgift';

  @override
  String get saveAction => 'Spara';

  @override
  String get deleteTaskTitle => 'Ta bort uppgift';

  @override
  String deleteTaskBody(String subject) => 'Ta bort ”$subject”?';

  @override
  String get conflictToast =>
      'Uppgiften uppdaterades av någon annan; lästes in igen';

  @override
  String get rejectedFallback => 'Åtgärden nekades';

  // ── 模式开关(dsh 0.3.0;web client-ui-agent-team 0.3.0 词条对齐)──

  @override
  String get modeLabel => 'Aktivera agentsamarbete';

  @override
  String get modeDescription =>
      'Samordnar arbete och framsteg mellan flera agenter via en gemensam uppgiftstavla för bättre resultat i komplexa uppgifter, med motsvarande högre tokenkostnader.';

  @override
  String get modeOn => 'På';

  @override
  String get modeOff => 'Av';

  @override
  String get disableTitle => 'Inaktivera agentsamarbete?';

  @override
  String get disableDescription =>
      'Om du inaktiverar agentsamarbete under en konversation slutar gemensamma uppgiftsverktyg och teamkoordineringsinstruktioner att användas.';

  @override
  String get disableWarning =>
      'Inaktivering kan påverka cacheåteranvändning, öka efterföljande tokenanvändning och kostnader samt påverka samarbetet kring den aktuella uppgiften.';

  @override
  String get disableConfirm => 'Inaktivera';

  @override
  String get disabledHint =>
      'Agentsamarbetet är av. När det är på samordnar agenterna arbete och framsteg via en gemensam uppgiftstavla.';

  @override
  String modeSaveFailed(String message) =>
      'Det gick inte att bekräfta att inställningen för agentsamarbete sparades. Försök igen: $message';

  @override
  String failureLine(String message) => 'Ogiltig sparad uppgiftspost: $message';
}
