import 'package:singleman/l10n/sections/chat.dart';

// chat 命名空间 it 语言实现(术语沿用 dsh web 客户端词表;tu-form imperativo)。
class ChatIt implements ChatL10n {
  const ChatIt();

  // ── 审批/问答应答 ──
  @override
  String get approvalChannelUnavailable =>
      "Il canale di approvazione non è al momento disponibile";
  @override
  String get approvalLateProcessed =>
      "Questa approvazione è già stata elaborata (risposta in ritardo)";
  @override
  String get approvalRejectedFormat =>
      "Risposta di approvazione rifiutata: formato di risposta non valido";
  @override
  String approvalSendFailed(Object error) =>
      "Invio della risposta di approvazione non riuscito: $error";
  @override
  String get questionChannelUnavailable =>
      "Canale di interazione non disponibile";
  @override
  String answerIncomplete(String detail) => "Risposta incompleta: $detail";
  @override
  String get questionLateProcessed =>
      "Questa domanda è già stata elaborata (risposta in ritardo)";
  @override
  String get answerRejectedFormat =>
      "Risposta rifiutata: formato di risposta non valido";
  @override
  String answerSendFailed(Object error) =>
      "Invio della risposta non riuscito: $error";
  @override
  String get queueRemoveFailed =>
      "Rimozione non riuscita: questo messaggio potrebbe avere già avviato l'invio";
  @override
  String get steerApplyFailed =>
      "Anticipazione non riuscita: questo messaggio potrebbe avere già avviato l'invio";
  @override
  String get imagesNotSupported =>
      "Questa connessione non supporta l'invio di immagini";

  // ── 侧栏与标题栏动作 ──
  @override
  String get settingsTooltip => "Impostazioni";
  @override
  String get newSessionTooltip => "Nuova sessione";
  @override
  String get sessionListTooltip => "Elenco sessioni";
  @override
  String get expandSidebarTooltip => "Apri barra laterale";
  @override
  String get collapseSidebarTooltip => "Comprimi barra laterale";
  @override
  String get newSessionHereTooltip =>
      "Nuova sessione (area di lavoro corrente)";
  @override
  String get newWorkspaceTooltip => "Nuova area di lavoro";
  @override
  String get selectSessionFirst => "Seleziona prima una sessione";
  @override
  String get searchHint => "Cerca sessioni o aree di lavoro";
  @override
  String get closeSearchTooltip => "Chiudi ricerca";
  @override
  String get addWorkspaceTooltip => "Aggiungi area di lavoro";
  @override
  String orderModeTooltip(String modeLabel) => "Ordinamento: $modeLabel";
  @override
  String groupModeTooltip(String modeLabel) => "Raggruppamento: $modeLabel";

  // ── 远端内容搜索状态行 ──
  @override
  String get searchingStatus => "Ricerca…";
  @override
  String get remoteSearchUnavailable =>
      "Ricerca nei contenuti non disponibile; vengono mostrate solo le corrispondenze nei titoli";
  @override
  String searchResultLimit(int count) =>
      "Vengono mostrati solo i primi $count risultati";

  // ── 连接状态横幅与徽标 ──
  @override
  String disconnectReason(String reason) => "Disconnesso: $reason";
  @override
  String get connectionDownNotice =>
      "Connessione interrotta. Bozza salvata; invia di nuovo una volta ripristinata la connessione";
  @override
  String get connectionConnectingNotice =>
      "Connessione all'host in corso; la bozza resta modificabile";
  @override
  String get reconnectNow => "Riconnetti ora";
  @override
  String get phaseConnected => "Connesso";
  @override
  String get phaseConnecting => "Connessione";
  @override
  String get phaseDisconnected => "Disconnesso · nuovo tentativo";
  @override
  String connectedGeneration(int generation) =>
      "Connesso · generazione di connessione $generation";

  // ── 历史装载与会话分叉错误 ──
  @override
  String get historyLoadFailedTitle =>
      "Impossibile caricare la cronologia al momento";
  @override
  String get reloadAction => "Ricarica";
  @override
  String historyLoadFailed(Object error) =>
      "Caricamento della cronologia non riuscito: $error";
  @override
  String get historyLoadFailedPrefix =>
      "Caricamento della cronologia non riuscito:";
  @override
  String forkFailed(Object error) => "Creazione del ramo non riuscita: $error";

  // ── 会话行菜单与重命名对话框 ──
  @override
  String get renameAction => "Rinomina";
  @override
  String get forkHereAction => "Crea ramo qui";
  @override
  String get exportZipAction => "Esporta in ZIP";
  @override
  String get renameSessionTitle => "Rinomina sessione";
  @override
  String get newTitleHint => "Nuovo titolo";
  @override
  String get cancelAction => "Annulla";
  @override
  String get confirmAction => "OK";
  @override
  String get closeAction => "Chiudi";
  @override
  String get saveAction => "Salva";
  @override
  String get retryAction => "Riprova";
  @override
  String get brandSubtitle => "Postazione IA";

  // ── 主机切换 ──
  @override
  String get switchHostTooltip => "Cambia host";
  @override
  String get addHostPairAction => "Aggiungi host (abbina)";

  // ── 空态引导 ──
  @override
  String get emptyHeroImageLabel => "Illustrazione della postazione DshAPP";
  @override
  String get readyToStartTitle => "Pronto per iniziare?";
  @override
  String get emptyConversationGuide =>
      "Scegli una sessione o creane una dalla barra laterale.\n"
      "Descrivi un obiettivo, incolla codice o usa un comando /.";
  @override
  String get hintPillCode => "Collaborazione sul codice";
  @override
  String get hintPillIdeas => "Ordinare le idee";
  @override
  String get hintPillTasks => "Eseguire attività";
  @override
  String get emptyConversationFooter =>
      "Seleziona o crea una sessione per iniziare a chattare";
  @override
  String get noMatchingSessions => "Nessuna sessione corrispondente";
  @override
  String get tryAnotherKeyword => "Prova con altre parole chiave";
  @override
  String get noSessionsYet => "Ancora nessuna sessione";
  @override
  String get startWithPlusHint =>
      "Tocca + accanto a un'area di lavoro per iniziare una conversazione";

  // ── 工作区/工作模式/访问模式选择 ──
  @override
  String get ungroupedLabel => "Senza gruppo";
  @override
  String get switchWorkspaceTitle => "Cambia area di lavoro";
  @override
  String get workModeSheetTitle => "Modalità di lavoro";
  @override
  String get switchingNow => "Cambio in corso";
  @override
  String get noWorkModesAvailable => "Questo host non offre modalità di lavoro";
  @override
  String get defaultLabel => "Predefinito";
  @override
  String get standardModeLabel => "Standard";
  @override
  String get modelCommandDescription => "Cambia il modello per questa sessione";
  @override
  String presetCatalogLoadFailed(String detail) =>
      "Caricamento del catalogo dei preset non riuscito: $detail";
  @override
  String workModeSwitchFailed(Object error) => "Cambio non riuscito: $error";
  @override
  String accessSwitchFailed(Object error) => "Cambio non riuscito: $error";
  @override
  String get accessModeSheetTitle => "Modalità di accesso";
  @override
  String get permissionReadOnly => "Sola lettura";
  @override
  String get permissionWorkspaceWrite => "Scrittura nell'area di lavoro";
  @override
  String get permissionFullAccess => "Accesso completo";
  @override
  String get confirmFullAccessTitle => "Abilitare l'accesso completo?";
  @override
  String get fullAccessWarningBody =>
      "« Accesso completo » (danger-full-access) concede agli strumenti permessi "
      "illimitati sul file system e sull'esecuzione dei comandi.";
  @override
  String get riskAcceptContinue => "Ho capito il rischio, continuo";

  // ── goal 面板 dock 与标题栏 ──
  @override
  String get createGoalTitle => "Nuovo obiettivo";
  @override
  String get editGoalTitle => "Modifica obiettivo";
  @override
  String get objectiveHint => "Descrizione dell'obiettivo";
  @override
  String goalOperationFailed(Object error) =>
      "Azione sull'obiettivo non riuscita: $error";
  @override
  String get trajectoryTooltip => "Traiettoria";
  @override
  String get dismissErrorTooltip => "Ignora errore";
  @override
  String commandDirectoryNotReady(String name) =>
      "Catalogo comandi non ancora pronto; /$name non può ancora essere risolto, riprova tra poco";
  @override
  String commandExecuteFailed(Object error) => "Comando non riuscito: $error";

  // ── composer ──
  @override
  String get composerPlaceholder => "Scrivi un messaggio";
  @override
  String sendFailedFallback(Object error) => "Invio non riuscito: $error";
  @override
  String get commandsTooltip => "Comandi";
  @override
  String get addImageTooltip => "Aggiungi immagini";
  @override
  String get modelChipPlaceholder => "Modello";
  @override
  String get sendLabel => "Invia";
  @override
  String get stopLabel => "Ferma";

  // ── 节点流公共控件 ──
  @override
  String get scrollToBottomTooltip => "Vai in basso";
  @override
  String get loadEarlierLabel => "Carica precedenti";
  @override
  String get loadingEarlierLabel => "Caricamento…";

  // ── 用户/助手气泡 ──
  @override
  String get steeringBadge => "Anticipato";
  @override
  String get copyMessageTooltip => "Copia messaggio";
  @override
  String get generatingBadge => "Generazione";
  @override
  String get copiedTooltip => "Copiato";
  @override
  String get copyFullTextTooltip => "Copia tutto il testo";
  @override
  String get forkFromHereTooltip => "Crea una nuova sessione da questo punto";

  // ── think 折叠块 ──
  @override
  String get thinkingTitle => "Processo di riflessione";
  @override
  String get thinkingEllipsis => "Sta riflettendo…";
  @override
  String get thinkingBadge => "Sta riflettendo";
  @override
  String thinkTruncatedSuffix(int total) =>
      "…(troncato; $total caratteri in totale)";
  @override
  String get thinkFullTextTitle => "Testo completo della riflessione";
  @override
  String get viewFullThinkingLabel => "Visualizza tutta la riflessione";

  // ── scheda gruppo di processo e controllo turno (visualizzazione passaggi) ──
  @override
  String get processKindThinking => 'Ragionamento';

  @override
  String get processSummarySeparator => ', ';

  @override
  String processStepsCount(int count) =>
      count == 1 ? '1 passaggio' : '$count passaggi';

  @override
  String turnCompletedTook(String duration) => 'Completato in $duration';

  @override
  String get turnCompletedLabel => 'Completato';

  @override
  String get turnStoppedLabel => 'Interrotto';

  @override
  String get turnFailedLabel => 'Non riuscito';

  @override
  String turnDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds ~/ 60) % 60;
    final s = seconds % 60;
    final parts = <String>[
      if (h > 0) '$h h',
      if (seconds >= 60) '$m min',
      '$s s',
    ];
    return parts.join(' ');
  }

  // ── 工具卡 ──
  @override
  String toolErrorLine(Object error) => "Errore: $error";
  @override
  String get toolInputLabel => "Input";
  @override
  String get toolOutputLabel => "Output";
  @override
  String get clipboardCopiedToast => "Copiato negli appunti";
  @override
  String get copyButtonLabel => "Copia";
  @override
  String get viewFullscreenButtonLabel => "Vedi a schermo intero";
  @override
  String get copyAllTooltip => "Copia tutto";
  @override
  String get fullscreenCloseTooltip => "Chiudi";
  @override
  String toolHeaderLine(String toolName) => "Strumento: $toolName";
  @override
  String callIdLine(String callId) => "ID chiamata: $callId";
  @override
  String toolInputBlock(String input) => "\nInput:\n$input";
  @override
  String toolOutputBlock(String output) => "\nOutput:\n$output";
  @override
  String toolErrorBlock(String error) => "\nErrore:\n$error";
  @override
  String displayTruncatedSuffix(int total) =>
      "…(troncato; $total caratteri in totale — passa a schermo intero per il resto)";
  @override
  String get statusRunning => "In esecuzione";
  @override
  String get statusSuccess => "Riuscito";
  @override
  String get statusFailed => "Non riuscito";
  @override
  String get statusInterrupted => "Interrotto";
  @override
  String get toolNameTerminal => "Comando terminale";
  @override
  String get toolNameReadFile => "Leggi file";
  @override
  String get toolNameWriteFile => "Scrivi file";
  @override
  String get toolNameEditFile => "Modifica file";
  @override
  String get toolNameFindFiles => "Trova file";
  @override
  String get toolNameSearchContent => "Cerca nei contenuti";
  @override
  String get toolNameUpdateTodos => "Aggiorna elenco attività";
  @override
  String get toolNameWebSearch => "Ricerca web";
  @override
  String get toolNameRunCode => "Esegui codice";
  @override
  String get toolNameAskUser => "Farti una domanda";
  @override
  String get toolNameManageGoals => "Gestione obiettivi";
  @override
  String get toolNameInvokeSkill => "Richiamo skill";
  @override
  String get toolNameWorkflowCard => "Workflow";
  @override
  String get toolNameSubagent => "Sottoagente";
  @override
  String get codeCopyTooltip => "Copia codice";

  // ── todo 快照卡 ──
  @override
  String todoAllDone(int total) => total == 1
      ? "Piano completato (1 voce)"
      : "Piano completato ($total voci)";
  @override
  String todoProgress(int total, int done) =>
      "Piano: $total voci · completate: $done";

  // ── 压缩检查点行 ──
  @override
  String get compactionStartLabel => "Compattazione avviata";
  @override
  String get compactionEndLabel => "Compattazione completata";
  @override
  String get compactionSummaryLabel => "Riepilogo compattazione";
  @override
  String get compactionPruneLabel => "Pulizia di compattazione";
  @override
  String get compactionGenericLabel => "Compattazione";
  @override
  String compactionMessagesDetail(int count) =>
      count == 1 ? "1 messaggio compattato" : "$count messaggi compattati";

  // ── 重试/错误内联细行 ──
  @override
  String retryAttemptRange(int attempt, int maxRetries) =>
      "(tentativo $attempt/$maxRetries)";
  @override
  String retryAttemptSingle(int attempt) => "(tentativo $attempt)";
  @override
  String retryTitle(String attemptSuffix) => attemptSuffix.isEmpty
      ? "Nuovo tentativo"
      : "Nuovo tentativo $attemptSuffix";

  // ── 注入上下文行 ──
  @override
  String get contextRecallLabel => "Recupero di contesto";
  @override
  String get contextInjectLabel => "Iniezione di contesto";

  // ── 命令卡 ──
  @override
  String get commandCardTitle => "Comando";
  @override
  String get commandRunningStatus => "In esecuzione…";

  // ── workflow 运行卡 ──
  @override
  String get workflowCompletedStatus => "Completato";
  @override
  String get workflowCancelledStatus => "Annullato";
  @override
  String get workflowInterruptedStatus => "Interrotto";
  @override
  String get workflowMemberDone => "Fatto";
  @override
  String get workflowMemberCancelled => "Annullato";
  @override
  String workflowTitled(String name) => "Workflow · $name";
  @override
  String get workflowDefaultPhase => "Fase predefinita";
  @override
  String workflowPhaseHeader(String phase) => "Fase $phase";
  @override
  String unknownEventLine(String type) => "Evento sconosciuto: $type";

  // ── 消息反馈(feedback) ──
  @override
  String get feedbackLoadFailed => "Caricamento del feedback non riuscito";
  @override
  String noteTooLarge(int limit) =>
      "Nota troppo lunga (limite $limit caratteri, note-too-large)";
  @override
  String get ratingFailed => "Valutazione non riuscita";
  @override
  String get ratingWithdrawFailed => "Ritiro della valutazione non riuscito";
  @override
  String get rateBeforeNoteError => "Scegli 👍/👎 prima di salvare una nota";
  @override
  String get helpfulTooltip => "Utile";
  @override
  String get notHelpfulTooltip => "Non utile";
  @override
  String get noteTooltip => "Nota";
  @override
  String get feedbackNoteSheetTitle => "Nota feedback del messaggio";
  @override
  String get currentRatingPositive => "Valutazione attuale: 👍 Utile";
  @override
  String get currentRatingNegative => "Valutazione attuale: 👎 Non utile";
  @override
  String get noteFieldHint => "Nota aggiuntiva (facoltativa)";

  // ── goal 面板与技能菜单 ──
  @override
  String get goalPhaseActive => "In corso";
  @override
  String get goalPhasePaused => "In pausa";
  @override
  String get goalPhaseBlocked => "Bloccato";
  @override
  String get goalPhaseComplete => "Completato";
  @override
  String get goalPanelTitle => "Obiettivo";
  @override
  String goalRoundsStarted(int rounds) =>
      rounds == 1 ? "1 turno avviato" : "$rounds turni avviati";
  @override
  String get goalEditChip => "Modifica";
  @override
  String get goalPauseChip => "Pausa";
  @override
  String get goalResumeChip => "Riprendi";
  @override
  String get goalCompleteChip => "Completa";
  @override
  String get skillSheetHeader =>
      "Skill (/name viene inviato come prompt normale)";
  @override
  String skillCatalogLoadFailed(Object error) =>
      "Caricamento non riuscito: $error";

  // ── 图片附件视图与灯箱 ──
  @override
  String get viewFullImageSemantics => "Visualizza immagine a schermo intero";
  @override
  String viewImageSemantics(int index) => "Visualizza immagine $index";
  @override
  String get closePreviewSemantics => "Chiudi";
  @override
  String get imageRetryTapSemantics =>
      "Caricamento dell'immagine non riuscito; tocca per riprovare";
  @override
  String get retryLoadTooltip => "Riprova caricamento";

  // ── 会话行状态点 ──
  @override
  String get sessionDotIdle => "Stato sessione: inattiva";
  @override
  String get sessionDotRunning => "Stato sessione: in esecuzione";
  @override
  String get sessionDotUnread => "Stato sessione: messaggi non letti";
  @override
  String get sessionDotNeedsInput => "Stato sessione: in attesa di input";
  @override
  String get sessionDotError => "Stato sessione: errore";

  // ── markdown 内嵌图 ──
  @override
  String get markdownImageRetryPrompt =>
      "Caricamento dell'immagine non riuscito; tocca per riprovare";
  @override
  String get imageAltPlaceholder => "[Immagine]";

  // ── 链接外开 ──
  @override
  String get unsupportedLinkMessage =>
      "Questo tipo di link non può essere aperto";
  @override
  String get linkCopiedFallback =>
      "Impossibile aprire il link; indirizzo copiato";

  // ── 文件查看器 ──
  @override
  String fileLoadFailed(Object error) => 'Impossibile caricare il file: $error';
  @override
  String get fileEmptyLabel => 'File vuoto';
  @override
  String get fileCopyTooltip => 'Copia tutto';
  @override
  String get fileCopiedToast => 'Contenuto del file copiato';
  @override
  String get fileReloadTooltip => 'Ricarica';
  @override
  String get fileLoadEarlier => 'Carica precedenti';
  @override
  String get fileLoadMore => 'Carica altro';
  @override
  String get fileEofLabel => 'Fine del file';

  // ── 图片拾取 ──
  @override
  String imagePickerOpenFailed(Object error) =>
      "Impossibile aprire il selettore immagini: $error";

  // ── 草稿图缩略图栏 ──
  @override
  String get previewImageSemantics => "Anteprima immagine";

  // ── 产出文件行 ──
  @override
  String deliverablesMore(int more) => more == 1 ? "+ 1 file" : "+ $more file";
  // ── 一次性操作失败兜底(网络断开时的用户可见反馈)──
  @override
  String actionFailed(Object error) => 'Operazione non riuscita: $error';

  @override
  String loadOlderFailed(Object error) =>
      'Impossibile caricare i messaggi precedenti: $error';

  // ── 多选复制 ──
  @override
  String get selectMessagesTooltip => 'Seleziona messaggi';
  @override
  String selectedCount(int count) =>
      count == 1 ? '1 selezionato' : '$count selezionati';
  @override
  String get copySelectedTooltip => 'Copia selezione';
  @override
  String copySelectedDone(int count) =>
      count == 1 ? '1 messaggio copiato' : '$count messaggi copiati';
  @override
  String get copySelectedEmpty => 'Nessun contenuto da copiare';
  @override
  String get cancelSelectionTooltip => 'Esci dalla selezione';

  // ── 会话标题栏 ──
  @override
  String get sessionActionsTooltip => 'Altre azioni';

  // ── 上下文占用环 ──
  @override
  String contextUsedSemantics(int percent) =>
      'Contesto utilizzato al $percent%';
  @override
  String get contextDetailTitle => 'Utilizzo del contesto';
  @override
  String get contextSystemLabel => 'Prompt di sistema';
  @override
  String get contextToolsLabel => 'Strumenti';
  @override
  String get contextMessagesLabel => 'Messaggi';
  @override
  String contextFigures(String used, String total) => '~$used / $total';

  @override
  String get connectionHostOfflineNotice => "Host offline (computer in sospensione o dsh web arrestato), nuovo tentativo";

  @override
  String get connectionNetworkUnreachableNotice => "Impossibile raggiungere il gateway; controlla la rete";

  @override
  String get connectionDirectUnreachableNotice => "Connessione diretta LAN scaduta; verifica Wi-Fi o Tailscale";

  @override
  String get connectionLocalPluginMissingNotice => "Manca il plugin dsh-mobile nel DSH locale; installalo per connetterti";

  @override
  String get copyCommandAction => "Copia comando";

  @override
  String exportSucceeded(String path) => 'Esportato in $path';

  @override
  String get copyPathAction => 'Copia percorso';

  @override
  String get pendingSendQueued => 'In coda (verrà inviato alla riconnessione)';

  @override
  String get cancelPendingSend => 'Annulla';
}
