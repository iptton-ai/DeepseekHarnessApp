import 'package:singleman/l10n/sections/cordis.dart';

// cordis — dansk (da) implementation (termer: plugin, underagent, færdighed,
// indspark).
class CordisDa implements CordisL10n {
  const CordisDa();

  @override
  String get pluginsTitle => 'Plugins';

  @override
  String runningCountShort(int count) =>
      count == 1 ? '1 kører' : '$count kører';

  @override
  String get pendingApprovalChip => 'Venter på godkendelse';

  @override
  String get approvalRunAction => 'Kør';

  @override
  String get approvalUpdateAction => 'Opdatér';

  @override
  String approvalLine(String pluginId, String action) =>
      '$pluginId · $action beder om godkendelse';

  @override
  String get declineAction => 'Afvis';

  @override
  String get trustAndApprove => 'Stol på og godkend';

  @override
  String get approveAction => 'Godkend';

  @override
  String headerCounts(int approvals, int running) =>
      '$approvals venter · $running kører';

  @override
  String get refreshTooltip => 'Opdater';

  @override
  String get fetchFailedFallback => 'Kunne ikke hente';

  @override
  String get sectionThisSession => 'Denne session';

  @override
  String get sectionOtherSessions => 'Andre sessioner';

  @override
  String get sectionAllPlugins => 'Alle plugins';

  @override
  String sessionOwnerLine(String shortId) => 'Session $shortId';

  @override
  String get emptyInventory =>
      'Ingen dynamiske plugins på denne vært';

  @override
  String get runAction => 'Kør';

  @override
  String get updateAction => 'Opdatér';

  @override
  String get stopAction => 'Stop';

  @override
  String get removePluginTitle => 'Fjern plugin';

  @override
  String removePluginBody(String pluginId, int versionCount) {
    final versionWord = versionCount == 1 ? 'version' : 'versioner';
    return 'Fjerner $pluginId og alle dens $versionCount $versionWord. '
        'Dette kan ikke fortrydes.';
  }

  @override
  String get removeAction => 'Fjern';

  @override
  String get cancelAction => 'Annuller';

  @override
  String approvalToast(String name) =>
      'Pluginnet ”$name” beder om godkendelse';

  @override
  String get viewAction => 'Vis';

  @override
  String subagentsTotal(int count) =>
      count == 1 ? '1 underagent' : '$count underagenter';

  @override
  String subagentsRunning(int count, int running) =>
      '${count == 1 ? '1 underagent' : '$count underagenter'}, '
      '${running == 1 ? '1 kører' : '$running kører'}';

  @override
  String get catalogTitle => 'Underagenter';

  @override
  String get parentUnavailableBanner =>
      'Overordnet session er afsluttet; underagenter er skrivebeskyttede '
      'og kan ikke fortsættes';

  @override
  String get refreshFailedNote =>
      'Katalogopdatering mislykkedes — sidst kendte indhold vises nedenfor';

  @override
  String get loadingSubagentsRow => 'Indlæser underagenter…';

  @override
  String get emptySubagentsRow => 'Ingen underagenter';

  @override
  String diagnosticLine(Object reason) => 'Diagnose ($reason)';

  @override
  String get diagnosticUnavailableSubtitle =>
      'Underagenten er utilgængelig';

  @override
  String get modeContinuable => 'Kan fortsættes';

  @override
  String get modeOneShot => 'Éngangs';

  @override
  String get statusRunning => 'Kører';

  @override
  String get collapseBranchTooltip => 'Fold sammen';

  @override
  String get expandBranchTooltip => 'Fold underniveau ud';

  @override
  String get sentToast => 'Sendt';

  @override
  String get interruptRequestedToast => 'Afbrydelse anmodet';

  @override
  String get loadOlderButton => 'Indlæs tidligere';

  @override
  String partialEventsError(String error) =>
      'Nogle hændelser blev ikke indlæst: $error';

  @override
  String get noEventsYet =>
      'Underagenten har ingen hændelser endnu';

  @override
  String get viewRawEventsButton => 'Vis rå hændelser';

  @override
  String get rawEventsTitle => 'Rå hændelser';

  @override
  String get closeTooltip => 'Luk';

  @override
  String get emptyEventText => '(ingen tekstindhold)';

  @override
  String truncatedEventText(int total) =>
      '…($total tegn i alt, forkortet)';

  @override
  String get roleUser => 'Bruger';

  @override
  String get roleAssistant => 'Assistent';

  @override
  String get retryAction => 'Prøv igen';

  @override
  String get composerRunningDisabled =>
      'Underagenten kører — input er deaktiveret';

  @override
  String get interruptingLabel => 'Afbryder…';

  @override
  String get oneShotEndedNote =>
      'Éngangskørsel. Den er afsluttet og kan ikke fortsætte';

  @override
  String get parentGoneNote =>
      'Overordnet session er utilgængelig; underagenten kan ikke fortsættes';

  @override
  String get continueInputHint => 'Opfølgningsbesked…';

  @override
  String get sendAction => 'Send';

  @override
  String get menuTitleCommandsSkills =>
      'Kommandoer og færdigheder';

  @override
  String get menuTitleAll =>
      'Kommandoer, færdigheder og plugins';

  @override
  String get searchCommandsSkillsHint =>
      'Søg i kommandoer eller færdigheder';

  @override
  String get searchAllHint =>
      'Søg i kommandoer, færdigheder eller plugins';

  @override
  String loadFailedMessage(String? detail) =>
      'Kunne ikke indlæse: ${detail ?? 'ukendt fejl'}';

  @override
  String get groupCommandsHeader => 'Kommandoer';

  @override
  String get groupSkillsHeader => 'Færdigheder';

  @override
  String get groupPluginsHeader => 'Plugins';

  @override
  String get emptyNoCommands =>
      'Ingen tilgængelige kommandoer eller færdigheder';

  @override
  String get emptyNoMatches => 'Ingen match';

  @override
  String inputHintSuffix(String hint) => 'Input: $hint';

  @override
  String get degradedAgentBusy =>
      'Sessionen tilbyder ingen kommandoer (underagentsession)';

  @override
  String get degradedCatalogPrefix =>
      'Kommandokataloget kunne ikke indlæses';

  @override
  String get approvalRespondFailed =>
      'Kunne ikke behandle godkendelsen. Prøv igen';

  @override
  String get approvalCardTitle => 'Godkendelsesanmodning';

  @override
  String get processingLabel => 'Behandler…';

  @override
  String get allowOnceAction => 'Tillad én gang';

  @override
  String get questionFormTitle => 'Agentens spørgsmål';

  @override
  String get laterAction => 'Senere';

  @override
  String get submitAction => 'Send';

  @override
  String get customAnswerHint =>
      'Tilføj et eget svar (valgfrit)';

  @override
  String queueDockTitle(int count) => 'Beskeder i kø ($count)';

  @override
  String get removeItemTooltip => 'Fjern';

  @override
  String get steerTooltip => 'Send som indspark';

  @override
  String get steerDisabledTooltip =>
      'Indspark kan kun sendes, mens den kører';

  @override
  String get previewEmptyMessage => '(tom beskedtekst)';

  @override
  String get previewNonTextMessage => '(ikke-tekstbesked)';
  @override
  String get degradedSkills => 'Kunne ikke indlæse færdighedskataloget; kun kommandoer';

}
