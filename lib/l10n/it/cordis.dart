import 'package:singleman/l10n/sections/cordis.dart';

// cordis 命名空间 it 语言实现(术语对齐 dsh web ui-subagent / ui-commands 词表)。
class CordisIt implements CordisL10n {
  const CordisIt();

  @override
  String get pluginsTitle => "Plugin";

  @override
  String runningCountShort(int count) => "$count in esecuzione";

  @override
  String get pendingApprovalChip => "Da approvare";

  @override
  String get approvalRunAction => "Esegui";

  @override
  String get approvalUpdateAction => "Aggiorna";

  @override
  String approvalLine(String pluginId, String action) =>
      "$pluginId · $action — approvazione richiesta";

  @override
  String get declineAction => "Rifiuta";

  @override
  String get trustAndApprove => "Fidati e approva";

  @override
  String get approveAction => "Approva";

  @override
  String headerCounts(int approvals, int running) =>
      "$approvals da approvare · $running in esecuzione";

  @override
  String get refreshTooltip => "Aggiorna";

  @override
  String get fetchFailedFallback => "Recupero non riuscito";

  @override
  String get sectionThisSession => "Questa sessione";

  @override
  String get sectionOtherSessions => "Altre sessioni";

  @override
  String get sectionAllPlugins => "Tutti i plugin";

  @override
  String sessionOwnerLine(String shortId) => "Sessione $shortId";

  @override
  String get emptyInventory =>
      "Nessun plugin dinamico su questo host";

  @override
  String get runAction => "Esegui";

  @override
  String get updateAction => "Aggiorna";

  @override
  String get stopAction => "Ferma";

  @override
  String get removePluginTitle => "Elimina plugin";

  @override
  String removePluginBody(String pluginId, int versionCount) =>
      "Elimina $pluginId e tutte le sue $versionCount versioni. Operazione irreversibile.";

  @override
  String get removeAction => "Elimina";

  @override
  String get cancelAction => "Annulla";

  @override
  String approvalToast(String name) =>
      "Il plugin « $name » richiede l'approvazione";

  @override
  String get viewAction => "Visualizza";

  @override
  String subagentsTotal(int count) => count == 1
      ? "1 sottoagente"
      : "$count sottoagenti";

  @override
  String subagentsRunning(int count, int running) => count == 1
      ? "1 sottoagente, $running in esecuzione"
      : "$count sottoagenti, $running in esecuzione";

  @override
  String get catalogTitle => "Sottoagenti";

  @override
  String get parentUnavailableBanner =>
      "La sessione padre è terminata; i sottoagenti sono in sola lettura e "
          "non possono continuare";

  @override
  String get refreshFailedNote =>
      "Aggiornamento del catalogo non riuscito — di seguito l'ultimo contenuto noto";

  @override
  String get loadingSubagentsRow => "Caricamento dei sottoagenti…";

  @override
  String get emptySubagentsRow => "Nessun sottoagente";

  @override
  String diagnosticLine(Object reason) => "Diagnostica ($reason)";

  @override
  String get diagnosticUnavailableSubtitle =>
      "Questo sottoagente non è disponibile";

  @override
  String get modeContinuable => "Riprendibile";

  @override
  String get modeOneShot => "Una tantum";

  @override
  String get statusRunning => "In esecuzione";

  @override
  String get collapseBranchTooltip => "Comprimi";

  @override
  String get expandBranchTooltip => "Espandi inferiori";

  @override
  String get sentToast => "Inviato";

  @override
  String get interruptRequestedToast =>
      "Interruzione richiesta";

  @override
  String get loadOlderButton => "Carica precedenti";

  @override
  String partialEventsError(String error) =>
      "Alcuni eventi non sono stati caricati: $error";

  @override
  String get noEventsYet =>
      "Questo sottoagente non ha ancora eventi";

  @override
  String get viewRawEventsButton => "Visualizza eventi grezzi";

  @override
  String get rawEventsTitle => "Eventi grezzi";

  @override
  String get closeTooltip => "Chiudi";

  @override
  String get emptyEventText => "(nessun contenuto testuale)";

  @override
  String truncatedEventText(int total) =>
      "…(troncato; $total caratteri in totale)";

  @override
  String get roleUser => "Utente";

  @override
  String get roleAssistant => "Assistente";

  @override
  String get retryAction => "Riprova";

  @override
  String get composerRunningDisabled =>
      "Sottoagente in esecuzione — input disabilitato";

  @override
  String get interruptingLabel => "Interruzione in corso…";

  @override
  String get oneShotEndedNote =>
      "Registrazione di un'esecuzione una tantum. Conclusa, non può "
          "continuare";

  @override
  String get parentGoneNote =>
      "Sessione padre non disponibile; impossibile continuare questo sottoagente";

  @override
  String get continueInputHint => "Messaggio di proseguimento…";

  @override
  String get sendAction => "Invia";

  @override
  String get menuTitleCommandsSkills => "Comandi e skill";

  @override
  String get menuTitleAll => "Comandi, skill e plugin";

  @override
  String get searchCommandsSkillsHint =>
      "Cerca comandi o skill";

  @override
  String get searchAllHint => "Cerca comandi, skill o plugin";

  @override
  String loadFailedMessage(String? detail) =>
      "Caricamento non riuscito: ${detail ?? 'errore sconosciuto'}";

  @override
  String get groupCommandsHeader => "Comandi";

  @override
  String get groupSkillsHeader => "Skill";

  @override
  String get groupPluginsHeader => "Plugin";

  @override
  String get emptyNoCommands =>
      "Nessun comando o skill disponibile";

  @override
  String get emptyNoMatches => "Nessuna corrispondenza";

  @override
  String inputHintSuffix(String hint) => "Input: $hint";

  @override
  String get degradedAgentBusy =>
      "Questa sessione non fornisce comandi (sessione sottoagente)";

  @override
  String get degradedCatalogPrefix =>
      "Caricamento del catalogo comandi non riuscito";

  @override
  String get approvalRespondFailed =>
      "Elaborazione dell'approvazione non riuscita. Riprova";

  @override
  String get approvalCardTitle => "Richiesta di approvazione";

  @override
  String get processingLabel => "Elaborazione…";

  @override
  String get allowOnceAction => "Consenti una volta";

  @override
  String get questionFormTitle => "Domanda dell'agente";

  @override
  String get laterAction => "Più tardi";

  @override
  String get submitAction => "Invia";

  @override
  String get customAnswerHint =>
      "Aggiungi una risposta personalizzata (facoltativo)";

  @override
  String queueDockTitle(int count) => "Messaggi in coda ($count)";

  @override
  String get removeItemTooltip => "Rimuovi";

  @override
  String get steerTooltip => "Anticipa";

  @override
  String get steerDisabledTooltip =>
      "L'anticipazione è disponibile solo mentre l'agente è in esecuzione";

  @override
  String get previewEmptyMessage => "(corpo del messaggio vuoto)";

  @override
  String get previewNonTextMessage => "(messaggio non testuale)";
  @override
  String get degradedSkills => 'Impossibile caricare il catalogo delle competenze; solo comandi';

}
