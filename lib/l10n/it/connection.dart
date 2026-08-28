import 'package:singleman/l10n/sections/connection.dart';

// connection 命名空间 it 语言实现(错误码括号保留,便于对照协议排查)。
class ConnectionIt implements ConnectionL10n {
  const ConnectionIt();

  @override
  String get cordisAwaitingApproval => "In attesa di approvazione";

  @override
  String get cordisStarting => "Avvio";

  @override
  String get cordisRunning => "In esecuzione";

  @override
  String get cordisClientPending => "In attesa del client web";

  @override
  String get cordisStopped => "Fermato";

  @override
  String get cordisFailed => "Non riuscito";

  @override
  String get approvalNotPending =>
      "Questa richiesta di approvazione non è più in attesa";

  @override
  String get approvalAlreadyResolved =>
      "Questa richiesta di approvazione è già stata elaborata";

  @override
  String get pluginMissingFromInventory =>
      "Il plugin non è nell'inventario (potrebbe essere stato eliminato)";

  @override
  String get pluginNoRunnableVersion =>
      "Questo plugin non ha una versione eseguibile";

  @override
  String get malformedActionResponse => "Formato di risposta inatteso";

  @override
  String get noRunningInstance => "Nessuna istanza in esecuzione";

  @override
  String actionFailedReason(String reason) => "Non riuscito ($reason)";

  @override
  String get actionFailedFallback => "Azione non riuscita";

  @override
  String get actionTimedOut => "Timeout dell'azione";

  @override
  String get fetchTimedOut => "Timeout del recupero";

  @override
  String transportFailed(String detail) =>
      "Trasporto non riuscito: $detail";

  @override
  String get presetStandardName => "Modalità standard";

  @override
  String get presetStandardDescription =>
      "Agente di sviluppo completo, con modifica dei file, shell, ricerca in "
          "file e web, skill, pianificazione, obiettivi, sottoagenti e flussi "
          "di lavoro.";

  @override
  String get presetCodeName => "Modalità PTC";

  @override
  String get presetCodeDescription =>
      "Tutte le capacità della modalità standard, con gli strumenti esposti "
          "tramite il Code Mode SDK così che il modello possa combinare "
          "operazioni multi-passo in un unico programma TypeScript.";

  @override
  String get presetMinimalName => "Modalità minimale";

  @override
  String get presetMinimalDescription =>
      "Agente di sviluppo con soli due strumenti: bash persistente e "
          "str_replace_editor.";

  @override
  String get presetCordisName => "Modalità Creator";

  @override
  String get presetCordisDescription =>
      "Pensato per creare preset personalizzati dell'agente, con tutte le "
          "capacità della modalità standard più ispezione del runtime, "
          "sperimentazione dei plugin e guida alla scrittura dei preset.";

  @override
  String get presetErrInvalid =>
      "Impossibile caricare questa modalità sull'host (agent-preset-invalid)";

  @override
  String get presetErrLocked =>
      "Sessione già avviata; la modalità di lavoro è bloccata "
          "(agent-preset-locked)";

  @override
  String get presetErrNotFound =>
      "Questa modalità non esiste; il catalogo potrebbe essere cambiato "
          "(agent-preset-not-found)";

  @override
  String get presetErrConflict =>
      "La sessione è vincolata a un'altra modalità di lavoro "
          "(agent-preset-conflict)";

  @override
  String get presetErrReadOnly =>
      "Questa modalità non supporta questa operazione "
          "(agent-preset-read-only)";

  @override
  String get presetErrBusy =>
      "La sessione è occupata; riprova tra poco (agent-busy)";

  @override
  String get presetErrSessionNotFound =>
      "Sessione inesistente o eliminata (session-not-found)";

  @override
  String get presetSwitchFailedFallback => "Cambio non riuscito";

  @override
  String presetSwitchFailedCode(String code) =>
      "Cambio non riuscito ($code)";

  @override
  String get presetStaleMountHint =>
      "Il file di composizione di questa modalità è cambiato mentre l'host era "
          "in esecuzione (spesso dopo un aggiornamento di dsh senza riavvio); le "
          "versioni nuova e vecchia vanno in conflitto e riprovare non serve — "
          "riavvia l'host dsh per risolvere";

  @override
  String hostUnreachable(String reason) => "Host irraggiungibile: $reason";

  @override
  String get dirListTimeout =>
      "Timeout durante il caricamento della directory";

  @override
  String get dirListFailedFallback =>
      "Caricamento della directory non riuscito";

  @override
  String get dirUnreadableFallback =>
      "Directory illeggibile (senza permessi o non è una cartella)";

  @override
  String get pickerModeBrowse =>
      "L'host usa il suo selettore nativo; la navigazione remota delle "
          "directory non è disponibile";

  @override
  String get pathInvalidFallback => "Percorso non valido";

  @override
  String dirListFailedAt(String path, String base) =>
      "Impossibile leggere « $path »: $base";

  @override
  String get dirExistsFallback =>
      "Esiste già una cartella con questo nome";

  @override
  String get dirCreateFailedFallback =>
      "Creazione della cartella non riuscita";

  @override
  String get pickerModeOperate =>
      "L'host usa il suo selettore nativo; le operazioni remote sulle "
          "directory non sono disponibili";

  @override
  String get folderNameInvalidFallback => "Nome cartella non valido";

  @override
  String subagentDiagnosticTitle(String reason) =>
      "Diagnostica ($reason)";

  @override
  String get subagentNotFound =>
      "Il sottoagente non esiste o è scaduto";

  @override
  String get subagentParentUnavailable =>
      "Sessione padre non disponibile; impossibile operare su questo sottoagente";

  @override
  String get subagentNotResumable =>
      "Questo sottoagente non può essere ripreso (una tantum o già concluso)";

  @override
  String get subagentUnauthorized =>
      "Nessun accesso a questo sottoagente";

  @override
  String get subagentDeliveryUnavailable =>
      "Consegna dei messaggi al sottoagente temporaneamente non disponibile; "
          "riprova tra poco";

  @override
  String get subagentCatalogDiagnostic =>
      "Il catalogo dei sottoagenti presenta problemi di diagnostica; alcune "
          "righe non sono utilizzabili";

  @override
  String opFailedTyped(String type) =>
      "Operazione non riuscita ($type)";

  @override
  String requestTimeoutDetail(String detail) =>
      "Timeout della richiesta: $detail";

  @override
  String opFailedDetail(String detail) =>
      "Operazione non riuscita: $detail";

  @override
  String unreachable(String authority, String detail) =>
      "Impossibile connettersi a $authority: $detail";

  @override
  String connectionInterrupted(String detail) =>
      "Connessione interrotta: $detail";

  @override
  String tlsHandshakeFailed(String detail) =>
      "Handshake TLS non riuscito: $detail";

  @override
  String get gatewayResponseNotJson =>
      "La risposta del gateway non è JSON";

  @override
  String get gatewayMissingToken =>
      "Nella risposta del gateway manca un token";

  @override
  String get wrongPassword => "Password non corretta";

  @override
  String get passwordLoginDisabled =>
      "L'accesso con password è disattivato su questo gateway; usa "
          "l'abbinamento";

  @override
  String get tooManyAttempts =>
      "Troppi tentativi; riprova più tardi";

  @override
  String gatewayHttpError(int status) =>
      "Errore del gateway (HTTP $status)";

  @override
  String get gatewayNotJsonObject =>
      "La risposta del gateway non è un oggetto JSON";

  @override
  String get pairCodeConflictRetry =>
      "Conflitto nella generazione del codice di abbinamento; riprova";

  @override
  String unknownCommandName(String name) => "Comando sconosciuto /$name";

  @override
  String commandDirectoryNotReady(String name) =>
      "Catalogo comandi non ancora pronto; esecuzione di /$name rifiutata";

  @override
  String commandExecuteFailed(String detail) =>
      "Esecuzione del comando non riuscita: $detail";

  @override
  String get commandExecuteTimeout =>
      "Timeout nell'esecuzione del comando";

  @override
  String get ratingStale =>
      "La valutazione non è aggiornata; riprova";

  @override
  String noteTooLarge(int maxBytes) =>
      "Nota troppo lunga (limite $maxBytes caratteri)";

  @override
  String get feedbackReadTimeout =>
      "Timeout durante la lettura del feedback";

  @override
  String get ratingSubmitTimeout =>
      "Timeout durante l'invio della valutazione";

  @override
  String get ratingWithdrawTimeout =>
      "Timeout durante il ritiro della valutazione";

  @override
  String imageCountExceeded(int count, int max) =>
      "Troppe immagini ($count > $max)";

  @override
  String mediaTypeUnsupported(String mediaType) =>
      "Tipo di supporto non supportato: $mediaType";

  @override
  String imageTooLarge(int bytes, int max) =>
      "Immagine troppo grande ($bytes > $max byte)";

  @override
  String pixelsExceeded(int pixels, int max) =>
      "Budget di pixel superato ($pixels > $max)";

  @override
  String messageImageBytesExceeded(int total, int max) =>
      "Totale byte delle immagini del messaggio superato ($total > $max)";
}
