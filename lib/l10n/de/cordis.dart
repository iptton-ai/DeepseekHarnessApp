import 'package:singleman/l10n/sections/cordis.dart';

// cordis 命名空间 de 语言实现(术语对齐 dsh web ui-subagent / ui-commands 词表)。
class CordisDe implements CordisL10n {
  const CordisDe();

  @override
  String get pluginsTitle => 'Plugins';

  @override
  String runningCountShort(int count) =>
      count == 1 ? '1 läuft' : '$count laufen';

  @override
  String get pendingApprovalChip => 'Ausstehend';

  @override
  String get approvalRunAction => 'Ausführen';

  @override
  String get approvalUpdateAction => 'Aktualisieren';

  @override
  String approvalLine(String pluginId, String action) =>
      '$pluginId · $action — Genehmigung ausstehend';

  @override
  String get declineAction => 'Ablehnen';

  @override
  String get trustAndApprove => 'Vertrauen und genehmigen';

  @override
  String get approveAction => 'Genehmigen';

  @override
  String headerCounts(int approvals, int running) =>
      '$approvals ausstehend · $running laufend';

  @override
  String get refreshTooltip => 'Neu laden';

  @override
  String get fetchFailedFallback => 'Abrufen fehlgeschlagen';

  @override
  String get sectionThisSession => 'Diese Sitzung';

  @override
  String get sectionOtherSessions => 'Andere Sitzungen';

  @override
  String get sectionAllPlugins => 'Alle Plugins';

  @override
  String sessionOwnerLine(String shortId) => 'Sitzung $shortId';

  @override
  String get emptyInventory =>
      'Keine dynamischen Plugins auf diesem Host';

  @override
  String get runAction => 'Ausführen';

  @override
  String get updateAction => 'Aktualisieren';

  @override
  String get stopAction => 'Stopp';

  @override
  String get removePluginTitle => 'Plugin entfernen';

  @override
  String removePluginBody(String pluginId, int versionCount) =>
      'Entfernt $pluginId und alle $versionCount Versionen. Dies lässt sich nicht rückgängig machen.';

  @override
  String get removeAction => 'Entfernen';

  @override
  String get cancelAction => 'Abbrechen';

  @override
  String approvalToast(String name) =>
      'Plugin „$name“ fordert eine Genehmigung an';

  @override
  String get viewAction => 'Ansehen';

  @override
  String subagentsTotal(int count) => count == 1
      ? '1 Subagent'
      : '$count Subagenten';

  @override
  String subagentsRunning(int count, int running) =>
      count == 1
          ? '1 Subagent, $running läuft'
          : '$count Subagenten, $running laufen';

  @override
  String get catalogTitle => 'Subagenten';

  @override
  String get parentUnavailableBanner =>
      'Übergeordnete Sitzung ist beendet; Subagenten sind schreibgeschützt '
          'und lassen sich nicht fortführen';

  @override
  String get refreshFailedNote =>
      'Katalogaktualisierung fehlgeschlagen — unten steht der letzte bekannte Stand';

  @override
  String get loadingSubagentsRow => 'Subagenten werden geladen…';

  @override
  String get emptySubagentsRow => 'Keine Subagenten';

  @override
  String diagnosticLine(Object reason) => 'Diagnose ($reason)';

  @override
  String get diagnosticUnavailableSubtitle =>
      'Dieser Subagent ist nicht verfügbar';

  @override
  String get modeContinuable => 'Fortführbar';

  @override
  String get modeOneShot => 'Einmalig';

  @override
  String get statusRunning => 'Läuft';

  @override
  String get collapseBranchTooltip => 'Einklappen';

  @override
  String get expandBranchTooltip => 'Untergeordnete ausklappen';

  @override
  String get sentToast => 'Gesendet';

  @override
  String get interruptRequestedToast =>
      'Unterbrechung angefordert';

  @override
  String get loadOlderButton => 'Ältere laden';

  @override
  String partialEventsError(String error) =>
      'Einige Ereignisse wurden nicht geladen: $error';

  @override
  String get noEventsYet =>
      'Dieser Subagent hat noch keine Ereignisse';

  @override
  String get viewRawEventsButton => 'Rohereignisse ansehen';

  @override
  String get rawEventsTitle => 'Rohereignisse';

  @override
  String get closeTooltip => 'Schließen';

  @override
  String get emptyEventText => '(kein Textinhalt)';

  @override
  String truncatedEventText(int total) =>
      '…(gekürzt; insgesamt $total Zeichen)';

  @override
  String get roleUser => 'Benutzer';

  @override
  String get roleAssistant => 'Assistent';

  @override
  String get retryAction => 'Wiederholen';

  @override
  String get composerRunningDisabled =>
      'Subagent läuft — Eingabe ist deaktiviert';

  @override
  String get interruptingLabel => 'Wird unterbrochen…';

  @override
  String get oneShotEndedNote =>
      'Aufzeichnung einer einmaligen Ausführung. Sie ist beendet und lässt '
          'sich nicht fortführen';

  @override
  String get parentGoneNote =>
      'Übergeordnete Sitzung nicht verfügbar; dieser Subagent lässt sich '
          'nicht fortführen';

  @override
  String get continueInputHint => 'Folgenachricht…';

  @override
  String get sendAction => 'Senden';

  @override
  String get menuTitleCommandsSkills => 'Befehle & Skills';

  @override
  String get menuTitleAll => 'Befehle, Skills & Plugins';

  @override
  String get searchCommandsSkillsHint =>
      'Befehle oder Skills suchen';

  @override
  String get searchAllHint =>
      'Befehle, Skills oder Plugins suchen';

  @override
  String loadFailedMessage(String? detail) =>
      'Laden fehlgeschlagen: ${detail ?? 'unbekannter Fehler'}';

  @override
  String get groupCommandsHeader => 'Befehle';

  @override
  String get groupSkillsHeader => 'Skills';

  @override
  String get groupPluginsHeader => 'Plugins';

  @override
  String get emptyNoCommands =>
      'Keine Befehle oder Skills verfügbar';

  @override
  String get emptyNoMatches => 'Keine Treffer';

  @override
  String inputHintSuffix(String hint) => 'Eingabe: $hint';

  @override
  String get degradedAgentBusy =>
      'Diese Sitzung stellt keine Befehle bereit (Subagent-Sitzung)';

  @override
  String get degradedCatalogPrefix =>
      'Befehlskatalog konnte nicht geladen werden';

  @override
  String get approvalRespondFailed =>
      'Genehmigung konnte nicht verarbeitet werden. Bitte erneut versuchen';

  @override
  String get approvalCardTitle => 'Genehmigungsanfrage';

  @override
  String get processingLabel => 'Wird verarbeitet…';

  @override
  String get allowOnceAction => 'Einmal erlauben';

  @override
  String get questionFormTitle => 'Frage des Agenten';

  @override
  String get laterAction => 'Später';

  @override
  String get submitAction => 'Senden';

  @override
  String get customAnswerHint =>
      'Eigene Antwort ergänzen (optional)';

  @override
  String queueDockTitle(int count) =>
      'Wartende Nachrichten ($count)';

  @override
  String get removeItemTooltip => 'Entfernen';

  @override
  String get steerTooltip => 'Einschieben';

  @override
  String get steerDisabledTooltip =>
      'Einschieben ist nur während der Ausführung möglich';

  @override
  String get previewEmptyMessage => '(leerer Nachrichteninhalt)';

  @override
  String get previewNonTextMessage => '(Nicht-Text-Nachricht)';
  @override
  String get degradedSkills => 'Fähigkeitskatalog konnte nicht geladen werden; nur Befehle';

}
