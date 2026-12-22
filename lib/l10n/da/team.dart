import 'package:singleman/l10n/sections/team.dart';

// team namespace, dansk.
class TeamDa implements TeamL10n {
  const TeamDa();

  @override
  String get teamTitle => 'Agentsamarbejde';

  @override
  String get refreshTooltip => 'Opdater team';

  @override
  String get errorFallback => 'Kunne ikke indlæse';

  @override
  String get retryAction => 'Prøv igen';

  @override
  String get sectionMembers => 'Medlemmer';

  @override
  String get roleLead => 'Leder';

  @override
  String memberStatus(String status) => switch (status) {
    'running' => 'Kører',
    'idle' => 'Ledig',
    'inactive' => 'Ikke indlæst',
    'provisioning' => 'Starter',
    'failed' => 'Fejlede',
    _ => status,
  };

  @override
  String get openTranscriptTooltip => 'Åbn teammedlemmets samtale';

  @override
  String modelLine(String model) => 'Model $model';

  @override
  String get sectionTasks => 'Delte opgaver';

  @override
  String get tasksEmpty => 'Ingen delte opgaver endnu';

  @override
  String get unowned => 'Uden ejer';

  @override
  String taskOwnerLine(String name) => 'Ejer $name';

  @override
  String taskBlockedLine(int count) => 'Blokeret af $count opgave(r)';

  @override
  String get taskBlockedShort => 'Blokeret af afhængigheder';

  @override
  String taskStatus(String status) => switch (status) {
    'pending' => 'Venter',
    'in_progress' => 'I gang',
    'completed' => 'Afsluttet',
    _ => 'Afsluttet',
  };

  @override
  String get newTaskAction => 'Ny opgave';

  @override
  String get subjectLabel => 'Titel';

  @override
  String get subjectRequired => 'Indtast en titel';

  @override
  String get descriptionLabel => 'Beskrivelse';

  @override
  String get blockersLabel => 'Blokerende opgave-id’er (kommasepareret)';

  @override
  String get scopesLabel => 'Skriveområder (kommasepareret)';

  @override
  String get createAction => 'Opret';

  @override
  String get cancelAction => 'Annuller';

  @override
  String get claimAction => 'Tag';

  @override
  String get releaseAction => 'Frigiv';

  @override
  String get completeAction => 'Fuldfør';

  @override
  String get reopenAction => 'Genåbn';

  @override
  String get editAction => 'Redigér';

  @override
  String get deleteAction => 'Slet';

  @override
  String get reassignAction => 'Omfordel';

  @override
  String get reassignTitle => 'Omfordel til';

  @override
  String get unassignAction => 'Fjern ejer';

  @override
  String get editTaskTitle => 'Redigér opgave';

  @override
  String get saveAction => 'Gem';

  @override
  String get deleteTaskTitle => 'Slet opgave';

  @override
  String deleteTaskBody(String subject) => 'Slet »$subject«?';

  @override
  String get conflictToast =>
      'Opgaven blev opdateret af en anden; indlæst igen';

  @override
  String get rejectedFallback => 'Handlingen blev afvist';

  // ── 模式开关(dsh 0.3.0;web client-ui-agent-team 0.3.0 词条对齐)──

  @override
  String get modeLabel => 'Aktivér agentsamarbejde';

  @override
  String get modeDescription =>
      'Koordinerer arbejde og fremdrift på tværs af agenter via et delt opgavebræt med bedre resultater på komplekse opgaver og tilsvarende højere tokenomkostninger.';

  @override
  String get modeOn => 'Til';

  @override
  String get modeOff => 'Fra';

  @override
  String get disableTitle => 'Deaktivér agentsamarbejde?';

  @override
  String get disableDescription =>
      'Hvis agentsamarbejde deaktiveres under en samtale, stoppes brugen af delte opgaveværktøjer og teamkoordinationsinstruktioner.';

  @override
  String get disableWarning =>
      'Deaktivering kan påvirke genbrug af cache, øge det efterfølgende tokenforbrug og omkostninger og påvirke samarbejdet om den aktuelle opgave.';

  @override
  String get disableConfirm => 'Deaktivér';

  @override
  String get disabledHint =>
      'Agentsamarbejdet er slået fra. Når det er slået til, koordinerer agenterne arbejde og fremdrift via et delt opgavebræt.';

  @override
  String modeSaveFailed(String message) =>
      'Kunne ikke bekræfte, at indstillingen for agentsamarbejde blev gemt. Prøv igen: $message';

  @override
  String failureLine(String message) => 'Ugyldig gemt opgavepost: $message';
}
