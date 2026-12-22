import 'package:singleman/l10n/sections/settings.dart';

// settings 命名空间 it 语言实现(协议词 provider/danger-full-access 与
// 命令样例原样保留;简单复数分支,不引 ICU)。
class SettingsIt implements SettingsL10n {
  const SettingsIt();

  @override
  String get language => "Lingua";

  @override
  String get settingsTitle => "Impostazioni";

  @override
  String get refreshing => "Aggiornamento…";

  @override
  String get refreshTooltip => "Aggiorna";

  @override
  String get sectionSession => "Sessione";

  @override
  String get sectionConnection => "Connessione";

  @override
  String get sectionAppearance => "Aspetto";

  @override
  String get sectionProviders => "Provider di modelli";

  @override
  String get sectionGeneral => "Generali";

  @override
  String get noProviders => "Nessun provider disponibile";

  @override
  String reloadFailed(String detail) => "Aggiornamento non riuscito: $detail";

  @override
  String operationFailed(String detail) => "Operazione non riuscita: $detail";

  @override
  String get conflictReloaded =>
      "Configurazione modificata altrove; ricaricata l'ultima versione";

  @override
  String get pickModel => "Scelta del modello";

  @override
  String get pickModelSubtitle =>
      "Scegli modello e impegno di ragionamento per la sessione corrente";

  @override
  String get startPairing => "Avvia abbinamento";

  @override
  String get startPairingSubtitle =>
      "Genera un codice di abbinamento con un computer che esegue DSH";

  @override
  String get addHost => "Aggiungi host (abbina)";

  @override
  String get addHostSubtitle =>
      "Genera un codice di abbinamento con un altro computer che esegue DSH";

  @override
  String get deviceNameTitle => "Nome di questo dispositivo";

  @override
  String deviceNameWithValue(String value) =>
      "Nome di questo dispositivo · $value";

  @override
  String get deviceNameSubtitle =>
      "Nome del dispositivo mostrato al computer durante l'abbinamento";

  @override
  String get connected => "Connesso";

  @override
  String connectedWith(String machine) => "Connesso · $machine";

  @override
  String get connectedSessionsAvailable => "Connesso · sessioni disponibili";

  @override
  String get disconnected => "Non connesso";

  @override
  String disconnectedWith(String machine) => "$machine · disconnesso";

  @override
  String get reconnectingLost => "Connessione persa, riconnessione automatica";

  @override
  String get dshOnline => "Servizio DSH online, sessioni disponibili";

  @override
  String get tapToSwitchHost => "Tocca per passare a questo host";

  @override
  String get reconnect => "Riconnetti";

  @override
  String get removeHost => "Elimina host";

  @override
  String removeHostActiveBody(String name) =>
      "Le credenziali di abbinamento di « $name » saranno rimosse; la connessione "
      "corrente passerà a un altro host abbinato. Operazione irreversibile.";

  @override
  String removeHostInactiveBody(String name) =>
      "Le credenziali di abbinamento di « $name » saranno rimosse. Operazione "
      "irreversibile.";

  @override
  String get delete => "Elimina";

  @override
  String get cancel => "Annulla";

  @override
  String get routableBadge => "Instradabile";

  @override
  String get notConfigured => "Non configurato";

  @override
  String get customBadge => "Personalizzato";

  @override
  String get defaultPermissionPreset => "Preset permessi predefinito";

  @override
  String permissionUpdatedTo(String preset) =>
      "Permessi predefiniti aggiornati a $preset";

  @override
  String get notSet => "Non impostato";

  @override
  String get dangerConfirmTitle => "Conferma del rischio: accesso completo";

  @override
  String get dangerConfirmBody =>
      "« Accesso completo » (danger-full-access) concede agli strumenti permessi "
      "illimitati sul file system e sull'esecuzione dei comandi, interessando "
      "tutte le sessioni create in seguito. Conferma di comprendere e accettare "
      "questo rischio.";

  @override
  String get dangerConfirmAccept => "Ho capito il rischio, continuo";

  @override
  String get apiKeyRequired => "Inserisci una chiave API";

  @override
  String get credentialRefMissing =>
      "Questo provider non ha un riferimento di credenziali associato; impossibile "
      "scrivere la chiave";

  @override
  String get keySaved => "Chiave salvata";

  @override
  String get invalidBaseUrl => "Inserisci un indirizzo HTTP o HTTPS valido";

  @override
  String get baseUrlSaved => "URL di base salvato";

  @override
  String get modelsUpdated => "Elenco dei modelli aggiornato";

  @override
  String get deleteProvider => "Elimina provider";

  @override
  String deleteProviderBody(String name, String? credentialRef) {
    final refNote = credentialRef != null
        ? ", insieme al riferimento di credenziali associato $credentialRef"
        : "";
    return "La configurazione di « $name » sarà eliminata$refNote. Operazione "
        "irreversibile.";
  }

  @override
  String get deleted => "Eliminato";

  @override
  String get apiKeyLabel => "Chiave API";

  @override
  String get configuredBadge => "Configurato";

  @override
  String get apiKeyHint =>
      "Inserisci una chiave per sostituirla (sola scrittura, mai mostrata in chiaro)";

  @override
  String get showKeyTooltip => "Mostra chiave";

  @override
  String get hideKeyTooltip => "Nascondi chiave";

  @override
  String get saving => "Salvataggio…";

  @override
  String get saveKey => "Salva chiave";

  @override
  String get baseUrlLabel => "URL di base";

  @override
  String get saveBaseUrl => "Salva URL di base";

  @override
  String get modelsLabel => "Modelli";

  @override
  String get noModels => "Ancora nessun modello";

  @override
  String get discovering => "Recupero…";

  @override
  String get discoverModelsAction => "Recupera i modelli disponibili";

  @override
  String discoverFailed(String detail) => "Recupero non riuscito: $detail";

  @override
  String get discoveredEmpty =>
      "Richiesta riuscita, ma non è stato trovato alcun modello utilizzabile";

  @override
  String get availableModelsLabel =>
      "Modelli disponibili (spunta, poi applica)";

  @override
  String get applying => "Applicazione…";

  @override
  String get applySelectedModels => "Applica i modelli selezionati";

  @override
  String get deleting => "Eliminazione…";

  @override
  String get providerKeyConfigured => "Chiave configurata";

  @override
  String get credentialsMissing => "Credenziali mancanti";

  @override
  String get credentialsNoRef => "Nessun riferimento di credenziali";

  @override
  String get semanticCredentialsConfigured => "Credenziali configurate";

  @override
  String get semanticCredentialsNone => "Nessuna credenziale configurata";

  @override
  String get readOnlyNotice =>
      "La configurazione attuale è in sola lettura; puoi consultarla ma non "
      "salvarla o eliminarla.";

  @override
  String get privilegeNote =>
      "Provider di modelli e configurazioni generali sono disponibili solo in "
      "modalità desktop locale (loopback) o remota autenticata";

  @override
  String get retry => "Riprova";

  @override
  String get connectHostTitle => "Connetti a un host DSH";

  @override
  String get connectLanHelper =>
      "Gli host LAN richiedono dsh web --host <IP> --trusted-host <authority>";

  @override
  String get connectAction => "Connetti";

  @override
  String get privilegeHiddenNote =>
      "Questa funzione è disponibile solo in connessione desktop locale (loopback)";

  @override
  String loadFailed(String error) => "Caricamento non riuscito: $error";

  @override
  String get unroutableWarning =>
      "Il provider attuale non è instradabile: gli invii restituiranno "
      "model-unavailable";

  @override
  String get reasoningEffortLabel => "Impegno di ragionamento";

  @override
  String get selectModel => "Scegli modello";

  @override
  String get apply => "Applica";

  @override
  String get deviceNameInvalid =>
      "Il nome non può essere vuoto né « localhost » (1-32 caratteri)";

  @override
  String get deviceNameFieldLabel => "Nome dispositivo";

  @override
  String get deviceNameHint => "es. iPhone-Studio o Android-Pixel8";

  @override
  String get save => "Salva";

  @override
  String get themeSaveFailedRestored =>
      "Salvataggio del tema non riuscito; ripristinata la scelta precedente";

  @override
  String get themeLight => "Chiaro";

  @override
  String get themeDark => "Scuro";

  @override
  String get themeSystem => "Sistema";

  @override
  String themeSegmentSemantics(String label) => "Tema $label";

  @override
  String get welcomeEyebrow => "La tua postazione IA";

  @override
  String get welcomeTitle => "Benvenuto in DshAPP";

  @override
  String get welcomeBody =>
      "DshAPP è il client Flutter della GUI desktop dsh, nelle forme desktop e "
      "mobile. Il desktop offre tutte le funzioni di area di lavoro e "
      "impostazioni; il mobile è ottimizzato per il tocco, con le azioni "
      "quotidiane a portata di dito — entrambe le forme condividono le stesse "
      "sessioni e la stessa configurazione.";

  @override
  List<String> get welcomeTags => const [
    "Desktop + mobile",
    "Sessioni sincronizzate",
    "Ottimizzato per il tocco",
  ];

  @override
  String get connectStepEyebrow => "Connessioni chiare e controllate";

  @override
  String get connectStepTitle => "Modalità di connessione";

  @override
  String get connectStepBody =>
      "Le connessioni locali (loopback) o remote autenticate sbloccano tutte le "
      "impostazioni, con credenziali e configurazione dei modelli. Le "
      "connessioni LAN non autenticate mantengono le funzioni principali — "
      "chat, approvazioni e coda — mentre i pannelli privilegiati si nascondono "
      "automaticamente. Assicurati di fidarti dell'host prima di connetterti.";

  @override
  List<String> get connectStepTags => const [
    "Loopback · Tutte le funzioni",
    "Remoto autenticato · Tutte le funzioni",
    "LAN · Funzioni principali",
  ];

  @override
  String get readyEyebrow => "Tutto pronto";

  @override
  String get readyTitle => "Inizia";

  @override
  String get readyBody =>
      "Crea o scegli una sessione per iniziare a chattare; cambia area di lavoro "
      "dalla barra laterale e raggiungi le Impostazioni in fondo alla barra "
      "laterale per regolare aspetto, connessioni e modelli quando vuoi. Buon "
      "lavoro!";

  @override
  List<String> get readyTags => const [
    "Scegli una sessione",
    "Cambia area di lavoro",
    "Regola quando vuoi",
  ];

  @override
  String get onboardingBack => "Indietro";

  @override
  String get onboardingNext => "Avanti";

  @override
  String get onboardingFinish => "Fatto";

  @override
  String get attentionTitle => "Richiede la tua attenzione";

  @override
  String get attentionEmpty => "Niente in sospeso";

  @override
  String get attendLater => "Più tardi";

  @override
  String get awaitingApprovalAndAnswer =>
      "In attesa di approvazione e risposta";

  @override
  String get awaitingApproval => "In attesa di approvazione";

  @override
  String get awaitingAnswer => "In attesa di risposta";

  @override
  String get todoPanelTitle => "Attività";

  @override
  String todoDone(int n) => "$n completate";

  @override
  String todoInProgress(int n) => "$n in corso";

  @override
  String todoPending(int n) => "$n in attesa";

  @override
  String get todoSummaryEmpty => "0 voci";

  @override
  String statsTurnsSteps(int turns, int steps) =>
      "${_count(turns, 'turno', 'turni')} · ${_count(steps, 'passo', 'passi')}";

  @override
  String statsLlmDuration(String duration) => "LLM $duration";

  @override
  String statsToolDuration(String duration) => "Strumenti $duration";

  @override
  String statsTtftMean(String duration) => "TTFT media $duration";

  @override
  String statsCacheHit(int percent) => "Hit della cache $percent%";

  @override
  String statsTokensIO(String input, String output) =>
      "Input $input · Output $output";

  @override
  String get chooseDirectory => "Scegli directory";

  @override
  String get closeTooltip => "Chiudi";

  @override
  String get homeCrumb => "Home";

  @override
  String get showHiddenEntries => "Mostra elementi nascosti";

  @override
  String get folderNameHint => "Nome della nuova cartella";

  @override
  String get createFolder => "Crea";

  @override
  String get chooseThisDirectory => "Scegli questa directory";

  @override
  String get directoryEmpty => "Questa directory è vuota";

  /// `1 turno` / `3 turni` — plurale semplice.
  static String _count(int n, String singular, String plural) =>
      n == 1 ? '$n $singular' : '$n $plural';
  // ---- 消息多选 ----
  @override
  String get selectAuxiliaryTitle => 'Includi riflessione e strumenti';
  @override
  String get selectAuxiliarySubtitle =>
      'Se attivo, la selezione può includere il processo di riflessione e il testo delle chiamate agli strumenti';

  // ---- visualizzazione passaggi di lavoro ----
  @override
  String get transcriptViewTitle => 'Dettagli del lavoro';

  @override
  String get transcriptViewSubtitle =>
      'Scegli quanti dettagli mostrare per le chiamate agli strumenti';

  @override
  String get transcriptModeCompact => 'Compatto';

  @override
  String get transcriptModeStandard => 'Standard';

  @override
  String get transcriptModeDetailed => 'Dettagliato';

  @override
  String get transcriptModeVerbose => 'Tutto espanso';
}
