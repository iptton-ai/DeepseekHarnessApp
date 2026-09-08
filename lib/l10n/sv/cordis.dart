import 'package:singleman/l10n/sections/cordis.dart';

// cordis — svenska (sv) implementation (termer: insticksprogram, underagent,
// färdighet, mellaninlägg).
class CordisSv implements CordisL10n {
  const CordisSv();

  @override
  String get pluginsTitle => 'Insticksprogram';

  @override
  String runningCountShort(int count) => count == 1
      ? '1 kör'
      : '$count kör';

  @override
  String get pendingApprovalChip => 'Väntar på godkännande';

  @override
  String get approvalRunAction => 'Kör';

  @override
  String get approvalUpdateAction => 'Uppdatera';

  @override
  String approvalLine(String pluginId, String action) =>
      '$pluginId · $action begär godkännande';

  @override
  String get declineAction => 'Avvisa';

  @override
  String get trustAndApprove => 'Lita på och godkänn';

  @override
  String get approveAction => 'Godkänn';

  @override
  String headerCounts(int approvals, int running) =>
      '$approvals väntar · $running kör';

  @override
  String get refreshTooltip => 'Uppdatera';

  @override
  String get fetchFailedFallback => 'Kunde inte hämta';

  @override
  String get sectionThisSession => 'Denna session';

  @override
  String get sectionOtherSessions => 'Andra sessioner';

  @override
  String get sectionAllPlugins => 'Alla insticksprogram';

  @override
  String sessionOwnerLine(String shortId) => 'Session $shortId';

  @override
  String get emptyInventory =>
      'Inga dynamiska insticksprogram på den här värden';

  @override
  String get runAction => 'Kör';

  @override
  String get updateAction => 'Uppdatera';

  @override
  String get stopAction => 'Stoppa';

  @override
  String get removePluginTitle => 'Ta bort insticksprogram';

  @override
  String removePluginBody(String pluginId, int versionCount) {
    final versionWord =
        versionCount == 1 ? 'version' : 'versioner';
    return 'Tar bort $pluginId och alla $versionCount $versionWord. '
        'Detta går inte att ångra.';
  }

  @override
  String get removeAction => 'Ta bort';

  @override
  String get cancelAction => 'Avbryt';

  @override
  String approvalToast(String name) =>
      'Insticksprogrammet ”$name” begär godkännande';

  @override
  String get viewAction => 'Visa';

  @override
  String subagentsTotal(int count) =>
      count == 1 ? '1 underagent' : '$count underagenter';

  @override
  String subagentsRunning(int count, int running) =>
      '${count == 1 ? '1 underagent' : '$count underagenter'}, '
      '${running == 1 ? '1 kör' : '$running kör'}';

  @override
  String get catalogTitle => 'Underagenter';

  @override
  String get parentUnavailableBanner =>
      'Föräldrasessionen har avslutats; underagenter är skrivskyddade och kan inte fortsätta';

  @override
  String get refreshFailedNote =>
      'Katalogen kunde inte uppdateras — senast kända innehållet visas nedan';

  @override
  String get loadingSubagentsRow => 'Läser in underagenter…';

  @override
  String get emptySubagentsRow => 'Inga underagenter';

  @override
  String diagnosticLine(Object reason) => 'Diagnostik ($reason)';

  @override
  String get diagnosticUnavailableSubtitle =>
      'Underagenten är inte tillgänglig';

  @override
  String get modeContinuable => 'Kan återupptas';

  @override
  String get modeOneShot => 'Engångskörning';

  @override
  String get statusRunning => 'Kör';

  @override
  String get collapseBranchTooltip => 'Fäll ihop';

  @override
  String get expandBranchTooltip => 'Fäll ut undernivåer';

  @override
  String get sentToast => 'Skickat';

  @override
  String get interruptRequestedToast => 'Avbrott begärt';

  @override
  String get loadOlderButton => 'Läs in tidigare';

  @override
  String partialEventsError(String error) =>
      'Vissa händelser lästes inte in: $error';

  @override
  String get noEventsYet => 'Underagenten har inga händelser än';

  @override
  String get viewRawEventsButton => 'Visa råa händelser';

  @override
  String get rawEventsTitle => 'Råa händelser';

  @override
  String get closeTooltip => 'Stäng';

  @override
  String get emptyEventText => '(ingen text)';

  @override
  String truncatedEventText(int total) =>
      '…($total tecken totalt, förkortat)';

  @override
  String get roleUser => 'Användare';

  @override
  String get roleAssistant => 'Assistent';

  @override
  String get retryAction => 'Försök igen';

  @override
  String get composerRunningDisabled =>
      'Underagenten kör — inmatning är avstängd';

  @override
  String get interruptingLabel => 'Avbryter…';

  @override
  String get oneShotEndedNote =>
      'Engångskörning. Den har avslutats och kan inte fortsätta';

  @override
  String get parentGoneNote =>
      'Föräldrasessionen är inte tillgänglig; underagenten kan inte fortsätta';

  @override
  String get continueInputHint => 'Uppföljningsmeddelande…';

  @override
  String get sendAction => 'Skicka';

  @override
  String get menuTitleCommandsSkills => 'Kommandon och färdigheter';

  @override
  String get menuTitleAll => 'Kommandon, färdigheter och insticksprogram';

  @override
  String get searchCommandsSkillsHint =>
      'Sök kommandon eller färdigheter';

  @override
  String get searchAllHint =>
      'Sök kommandon, färdigheter eller insticksprogram';

  @override
  String loadFailedMessage(String? detail) =>
      'Kunde inte läsa in: ${detail ?? 'okänt fel'}';

  @override
  String get groupCommandsHeader => 'Kommandon';

  @override
  String get groupSkillsHeader => 'Färdigheter';

  @override
  String get groupPluginsHeader => 'Insticksprogram';

  @override
  String get emptyNoCommands =>
      'Inga kommandon eller färdigheter tillgängliga';

  @override
  String get emptyNoMatches => 'Inga träffar';

  @override
  String inputHintSuffix(String hint) => 'Indata: $hint';

  @override
  String get degradedAgentBusy =>
      'Sessionen erbjuder inga kommandon (underagentsession)';

  @override
  String get degradedCatalogPrefix =>
      'Kommandokatalogen kunde inte läsas in';

  @override
  String get approvalRespondFailed =>
      'Kunde inte behandla godkännandet. Försök igen';

  @override
  String get approvalCardTitle => 'Godkännandebegäran';

  @override
  String get processingLabel => 'Behandlar…';

  @override
  String get allowOnceAction => 'Tillåt en gång';

  @override
  String get questionFormTitle => 'Fråga från agenten';

  @override
  String get laterAction => 'Senare';

  @override
  String get submitAction => 'Skicka';

  @override
  String get customAnswerHint => 'Lägg till ett eget svar (valfritt)';

  @override
  String queueDockTitle(int count) => 'Köade meddelanden ($count)';

  @override
  String get removeItemTooltip => 'Ta bort';

  @override
  String get steerTooltip => 'Skicka som mellaninlägg';

  @override
  String get steerDisabledTooltip =>
      'Mellaninlägg går bara att skicka medan den kör';

  @override
  String get previewEmptyMessage => '(tomt meddelandeinnehåll)';

  @override
  String get previewNonTextMessage => '(meddelande som inte är text)';
  @override
  String get degradedSkills => 'Kunskapskatalogen kunde inte läsas in; endast kommandon';

}
