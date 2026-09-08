import 'package:singleman/l10n/sections/cordis.dart';

// nl 语言实现:cordis 命名空间(plug-ins 为荷兰语标准拼写;协议词
// @pluginId、/name 样例原样保留;引号统一 “ ”)。
class CordisNl implements CordisL10n {
  const CordisNl();

  @override
  String get pluginsTitle => 'Plug-ins';

  @override
  String runningCountShort(int count) => '$count actief';

  @override
  String get pendingApprovalChip => 'Goedkeuring in behandeling';

  @override
  String get approvalRunAction => 'Uitvoeren';

  @override
  String get approvalUpdateAction => 'Bijwerken';

  @override
  String approvalLine(String pluginId, String action) =>
      '$pluginId · $action vraagt om goedkeuring';

  @override
  String get declineAction => 'Weigeren';

  @override
  String get trustAndApprove => 'Vertrouwen en goedkeuren';

  @override
  String get approveAction => 'Goedkeuren';

  @override
  String headerCounts(int approvals, int running) =>
      '$approvals in behandeling · $running actief';

  @override
  String get refreshTooltip => 'Vernieuwen';

  @override
  String get fetchFailedFallback => 'Ophalen mislukt';

  @override
  String get sectionThisSession => 'Deze sessie';

  @override
  String get sectionOtherSessions => 'Andere sessies';

  @override
  String get sectionAllPlugins => 'Alle plug-ins';

  @override
  String sessionOwnerLine(String shortId) => 'Sessie $shortId';

  @override
  String get emptyInventory =>
      'Geen dynamische plug-ins op deze host';

  @override
  String get runAction => 'Uitvoeren';

  @override
  String get updateAction => 'Bijwerken';

  @override
  String get stopAction => 'Stoppen';

  @override
  String get removePluginTitle => 'Plug-in verwijderen';

  @override
  String removePluginBody(String pluginId, int versionCount) =>
      'Verwijdert $pluginId en alle '
          '${versionCount == 1 ? '1 versie' : '$versionCount versies'} ervan. '
          'Dit kan niet ongedaan worden gemaakt.';

  @override
  String get removeAction => 'Verwijderen';

  @override
  String get cancelAction => 'Annuleren';

  @override
  String approvalToast(String name) =>
      'Plug-in “$name” vraagt om goedkeuring';

  @override
  String get viewAction => 'Bekijken';

  @override
  String subagentsTotal(int count) =>
      count == 1 ? '$count subagent' : '$count subagents';

  @override
  String subagentsRunning(int count, int running) =>
      '${count == 1 ? '$count subagent' : '$count subagents'}, $running actief';

  @override
  String get catalogTitle => 'Subagents';

  @override
  String get parentUnavailableBanner =>
      'De hoofdsessie is beëindigd; subagents zijn alleen-lezen en kunnen niet verder';

  @override
  String get refreshFailedNote =>
      'Catalogus vernieuwen mislukt — hieronder de laatste bekende inhoud';

  @override
  String get loadingSubagentsRow => 'Subagents laden…';

  @override
  String get emptySubagentsRow => 'Geen subagents';

  @override
  String diagnosticLine(Object reason) => 'Diagnose ($reason)';

  @override
  String get diagnosticUnavailableSubtitle =>
      'Deze subagent is niet beschikbaar';

  @override
  String get modeContinuable => 'Hervatbaar';

  @override
  String get modeOneShot => 'Eenmalig';

  @override
  String get statusRunning => 'Actief';

  @override
  String get collapseBranchTooltip => 'Inklappen';

  @override
  String get expandBranchTooltip => 'Onderliggende uitklappen';

  @override
  String get sentToast => 'Verzonden';

  @override
  String get interruptRequestedToast => 'Onderbreking aangevraagd';

  @override
  String get loadOlderButton => 'Eerder laden';

  @override
  String partialEventsError(String error) =>
      'Sommige gebeurtenissen zijn niet geladen: $error';

  @override
  String get noEventsYet =>
      'Deze subagent heeft nog geen gebeurtenissen';

  @override
  String get viewRawEventsButton => 'Ruwe gebeurtenissen bekijken';

  @override
  String get rawEventsTitle => 'Ruwe gebeurtenissen';

  @override
  String get closeTooltip => 'Sluiten';

  @override
  String get emptyEventText => '(geen tekstinhoud)';

  @override
  String truncatedEventText(int total) =>
      '…(afgekapt; in totaal $total tekens)';

  @override
  String get roleUser => 'Gebruiker';

  @override
  String get roleAssistant => 'Assistent';

  @override
  String get retryAction => 'Opnieuw';

  @override
  String get composerRunningDisabled =>
      'De subagent is actief — invoer is uitgeschakeld';

  @override
  String get interruptingLabel => 'Bezig met onderbreken…';

  @override
  String get oneShotEndedNote =>
      'Een eenmalige registratie; deze is afgerond en kan niet worden voortgezet';

  @override
  String get parentGoneNote =>
      'Hoofdsessie niet beschikbaar; deze subagent kan niet worden voortgezet';

  @override
  String get continueInputHint => 'Vervolgbericht…';

  @override
  String get sendAction => 'Verzenden';

  @override
  String get menuTitleCommandsSkills => 'Opdrachten en vaardigheden';

  @override
  String get menuTitleAll => 'Opdrachten, vaardigheden en plug-ins';

  @override
  String get searchCommandsSkillsHint =>
      'Opdrachten of vaardigheden zoeken';

  @override
  String get searchAllHint =>
      'Opdrachten, vaardigheden of plug-ins zoeken';

  @override
  String loadFailedMessage(String? detail) =>
      'Laden mislukt: ${detail ?? 'onbekende fout'}';

  @override
  String get groupCommandsHeader => 'Opdrachten';

  @override
  String get groupSkillsHeader => 'Vaardigheden';

  @override
  String get groupPluginsHeader => 'Plug-ins';

  @override
  String get emptyNoCommands =>
      'Geen opdrachten of vaardigheden beschikbaar';

  @override
  String get emptyNoMatches => 'Geen overeenkomsten';

  @override
  String inputHintSuffix(String hint) => 'Invoer: $hint';

  @override
  String get degradedAgentBusy =>
      'Deze sessie biedt geen opdrachten (subagentsessie)';

  @override
  String get degradedCatalogPrefix =>
      'Commandocatalogus laden mislukt';

  @override
  String get approvalRespondFailed =>
      'Goedkeuring verwerken mislukt. Probeer het opnieuw';

  @override
  String get approvalCardTitle => 'Goedkeuringsverzoek';

  @override
  String get processingLabel => 'Bezig…';

  @override
  String get allowOnceAction => 'Eén keer toestaan';

  @override
  String get questionFormTitle => 'Vraag van de agent';

  @override
  String get laterAction => 'Later';

  @override
  String get submitAction => 'Indienen';

  @override
  String get customAnswerHint =>
      'Eigen antwoord toevoegen (optioneel)';

  @override
  String queueDockTitle(int count) =>
      'Berichten in wachtrij ($count)';

  @override
  String get removeItemTooltip => 'Verwijderen';

  @override
  String get steerTooltip => 'Als bijsturing verzenden';

  @override
  String get steerDisabledTooltip =>
      'Bijsturen is alleen mogelijk tijdens het uitvoeren';

  @override
  String get previewEmptyMessage => '(lege berichttekst)';

  @override
  String get previewNonTextMessage => '(niet-tekstueel bericht)';
  @override
  String get degradedSkills => 'Vaardighedencatalogus kon niet laden; alleen opdrachten';

}
