import 'package:singleman/l10n/sections/chat.dart';

// nl 语言实现:chat 命名空间(引号统一 “ ”;steer 译为 bijsturen;
// fork 译为 afsplitsen)。
class ChatNl implements ChatL10n {
  const ChatNl();

  // ── 审批/问答应答 ──
  @override
  String get approvalChannelUnavailable =>
      'Goedkeuringskanaal is niet beschikbaar';
  @override
  String get approvalLateProcessed =>
      'Deze goedkeuring is al behandeld (antwoord kwam te laat)';
  @override
  String get approvalRejectedFormat =>
      'Goedkeuringsantwoord geweigerd: ongeldig antwoordformaat';
  @override
  String approvalSendFailed(Object error) =>
      'Kon het goedkeuringsantwoord niet versturen: $error';
  @override
  String get questionChannelUnavailable => 'Interactiekanaal niet beschikbaar';
  @override
  String answerIncomplete(String detail) => 'Antwoord onvolledig: $detail';
  @override
  String get questionLateProcessed =>
      'Deze vraag is al behandeld (antwoord kwam te laat)';
  @override
  String get answerRejectedFormat =>
      'Antwoord geweigerd: ongeldig antwoordformaat';
  @override
  String answerSendFailed(Object error) =>
      'Kon het antwoord niet versturen: $error';
  @override
  String get queueRemoveFailed =>
      'Verwijderen mislukt: dit bericht wordt mogelijk al verzonden';
  @override
  String get steerApplyFailed =>
      'Bijsturen mislukt: dit bericht wordt mogelijk al verzonden';
  @override
  String get imagesNotSupported =>
      'Verzenden van afbeeldingen wordt op deze verbinding niet ondersteund';

  // ── 侧栏与标题栏动作 ──
  @override
  String get settingsTooltip => 'Instellingen';
  @override
  String get newSessionTooltip => 'Nieuwe sessie';
  @override
  String get sessionListTooltip => 'Sessiellijst';
  @override
  String get expandSidebarTooltip => 'Zijbalk uitklappen';
  @override
  String get collapseSidebarTooltip => 'Zijbalk inklappen';
  @override
  String get newSessionHereTooltip => 'Nieuwe sessie (huidige werkruimte)';
  @override
  String get newWorkspaceTooltip => 'Nieuwe werkruimte';
  @override
  String get selectSessionFirst => 'Selecteer eerst een sessie';
  @override
  String get searchHint => 'Sessies of werkruimten zoeken';
  @override
  String get closeSearchTooltip => 'Zoeken sluiten';
  @override
  String get addWorkspaceTooltip => 'Werkruimte toevoegen';
  @override
  String orderModeTooltip(String modeLabel) => 'Sortering: $modeLabel';
  @override
  String groupModeTooltip(String modeLabel) => 'Groepering: $modeLabel';

  // ── 远端内容搜索状态行 ──
  @override
  String get searchingStatus => 'Bezig met zoeken…';
  @override
  String get remoteSearchUnavailable =>
      'Inhoud zoeken niet beschikbaar; alleen overeenkomsten in de titel';
  @override
  String searchResultLimit(int count) => count == 1
      ? 'Er wordt alleen het eerste resultaat getoond'
      : 'Er worden alleen de eerste $count resultaten getoond';

  // ── 连接状态横幅与徽标 ──
  @override
  String disconnectReason(String reason) => 'Verbroken: $reason';
  @override
  String get connectionDownNotice =>
      'Verbinding verbroken. Concept bewaard; verzend opnieuw zodra er weer verbinding is';
  @override
  String get connectionConnectingNotice =>
      'Verbinding maken met de host; u kunt het concept blijven bewerken';
  @override
  String get reconnectNow => 'Nu opnieuw verbinden';
  @override
  String get phaseConnected => 'Verbonden';
  @override
  String get phaseConnecting => 'Verbinden';
  @override
  String get phaseDisconnected => 'Verbroken · nieuwe poging loopt';
  @override
  String connectedGeneration(int generation) =>
      'Verbonden · verbindinggeneratie $generation';

  // ── 历史装载与会话分叉错误 ──
  @override
  String get historyLoadFailedTitle =>
      'Geschiedenis kan nu niet worden geladen';
  @override
  String get reloadAction => 'Opnieuw laden';
  @override
  String historyLoadFailed(Object error) =>
      'Geschiedenis laden mislukt: $error';
  @override
  String get historyLoadFailedPrefix => 'Geschiedenis laden mislukt:';
  @override
  String forkFailed(Object error) => 'Afsplitsen mislukt: $error';

  // ── 会话行菜单与重命名对话框 ──
  @override
  String get renameAction => 'Naam wijzigen';
  @override
  String get forkHereAction => 'Hier afsplitsen';
  @override
  String get exportZipAction => 'ZIP exporteren';
  @override
  String get renameSessionTitle => 'Sessienaam wijzigen';
  @override
  String get newTitleHint => 'Nieuwe titel';
  @override
  String get cancelAction => 'Annuleren';
  @override
  String get confirmAction => 'OK';
  @override
  String get closeAction => 'Sluiten';
  @override
  String get saveAction => 'Opslaan';
  @override
  String get retryAction => 'Opnieuw';
  @override
  String get brandSubtitle => 'AI-werkbank';

  // ── 主机切换 ──
  @override
  String get switchHostTooltip => 'Van host wisselen';
  @override
  String get addHostPairAction => 'Host toevoegen (koppelen)';

  // ── 空态引导 ──
  @override
  String get emptyHeroImageLabel => 'Illustratie van de DshAPP-werkbank';
  @override
  String get readyToStartTitle => 'Klaar om te beginnen?';
  @override
  String get emptyConversationGuide =>
      'Kies een sessie of maak er een aan via de zijbalk.\n'
      'Beschrijf een doel, plak code of gebruik een /-commando.';
  @override
  String get hintPillCode => 'Samenwerken aan code';
  @override
  String get hintPillIdeas => 'Ideeën ordenen';
  @override
  String get hintPillTasks => 'Taken uitvoeren';
  @override
  String get emptyConversationFooter =>
      'Selecteer of maak een sessie om het gesprek te beginnen';
  @override
  String get noMatchingSessions => 'Geen overeenkomende sessies';
  @override
  String get tryAnotherKeyword => 'Probeer andere zoekwoorden';
  @override
  String get noSessionsYet => 'Nog geen sessies';
  @override
  String get startWithPlusHint =>
      'Tik op de + naast een werkruimte om een gesprek te starten';

  // ── 工作区/工作模式/访问模式选择 ──
  @override
  String get ungroupedLabel => 'Zonder groep';
  @override
  String get switchWorkspaceTitle => 'Werkruimte wisselen';
  @override
  String get workModeSheetTitle => 'Werkmodus';
  @override
  String get switchingNow => 'Bezig met wisselen';
  @override
  String get noWorkModesAvailable => 'Geen werkmodi beschikbaar op deze host';
  @override
  String get defaultLabel => 'Standaard';
  @override
  String get standardModeLabel => 'Normaal';
  @override
  String get modelCommandDescription => 'Model voor deze sessie wisselen';
  @override
  String presetCatalogLoadFailed(String detail) =>
      'Presetcatalogus laden mislukt: $detail';
  @override
  String workModeSwitchFailed(Object error) => 'Wisselen mislukt: $error';
  @override
  String accessSwitchFailed(Object error) => 'Wisselen mislukt: $error';
  @override
  String get accessModeSheetTitle => 'Toegangsmodus';
  @override
  String get permissionReadOnly => 'Alleen-lezen';
  @override
  String get permissionWorkspaceWrite => 'Schrijven in werkruimte';
  @override
  String get permissionFullAccess => 'Volledige toegang';
  @override
  String get confirmFullAccessTitle => 'Volledige toegang inschakelen?';
  @override
  String get fullAccessWarningBody =>
      '“Volledige toegang” (danger-full-access) geeft hulpmiddelen onbeperkte '
      'machtigingen voor het bestandssysteem en het uitvoeren van opdrachten.';
  @override
  String get riskAcceptContinue => 'Ik begrijp het risico, doorgaan';

  // ── goal 面板 dock 与标题栏 ──
  @override
  String get createGoalTitle => 'Nieuw doel';
  @override
  String get editGoalTitle => 'Doel bewerken';
  @override
  String get objectiveHint => 'Omschrijving van het doel';
  @override
  String goalOperationFailed(Object error) => 'Doelactie mislukt: $error';
  @override
  String get trajectoryTooltip => 'Traject';
  @override
  String get dismissErrorTooltip => 'Foutmelding sluiten';
  @override
  String commandDirectoryNotReady(String name) =>
      'Commandocatalogus nog niet gereed; kan /$name niet interpreteren, '
      'probeer het zo dadelijk opnieuw';
  @override
  String commandExecuteFailed(Object error) =>
      'Uitvoeren van opdracht mislukt: $error';

  // ── composer ──
  @override
  String get composerPlaceholder => 'Typ een bericht';
  @override
  String sendFailedFallback(Object error) => 'Verzenden mislukt: $error';
  @override
  String get commandsTooltip => 'Opdrachten';
  @override
  String get addImageTooltip => 'Afbeeldingen toevoegen';
  @override
  String get modelChipPlaceholder => 'Model';
  @override
  String get sendLabel => 'Verzenden';
  @override
  String get stopLabel => 'Stoppen';

  // ── 节点流公共控件 ──
  @override
  String get scrollToBottomTooltip => 'Naar onderen scrollen';
  @override
  String get loadEarlierLabel => 'Eerder laden';
  @override
  String get loadingEarlierLabel => 'Laden…';

  // ── 用户/助手气泡 ──
  @override
  String get steeringBadge => 'Bijsturing';
  @override
  String get copyMessageTooltip => 'Bericht kopiëren';
  @override
  String get generatingBadge => 'Genereren';
  @override
  String get copiedTooltip => 'Gekopieerd';
  @override
  String get copyFullTextTooltip => 'Alle tekst kopiëren';
  @override
  String get forkFromHereTooltip => 'Vanaf hier een nieuwe sessie afsplitsen';

  // ── think 折叠块 ──
  @override
  String get thinkingTitle => 'Denkproces';
  @override
  String get thinkingEllipsis => 'Denken…';
  @override
  String get thinkingBadge => 'Denken';
  @override
  String thinkTruncatedSuffix(int total) =>
      '…(afgekapt; in totaal $total tekens)';
  @override
  String get thinkFullTextTitle => 'Volledige denktekst';
  @override
  String get viewFullThinkingLabel => 'Volledig denkproces bekijken';

  // ── procesgroepkaart & turnbesturing (werkstappenweergave) ──
  @override
  String get processKindThinking => 'Denkproces';

  @override
  String get processSummarySeparator => ', ';

  @override
  String processStepsCount(int count) =>
      count == 1 ? '1 stap' : '$count stappen';

  @override
  String turnCompletedTook(String duration) => 'Voltooid in $duration';

  @override
  String get turnCompletedLabel => 'Voltooid';

  @override
  String get turnStoppedLabel => 'Gestopt';

  @override
  String get turnFailedLabel => 'Mislukt';

  @override
  String turnDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds ~/ 60) % 60;
    final s = seconds % 60;
    final parts = <String>[
      if (h > 0) '$h u',
      if (seconds >= 60) '$m min',
      '$s s',
    ];
    return parts.join(' ');
  }

  // ── 工具卡 ──
  @override
  String toolErrorLine(Object error) => 'Fout: $error';
  @override
  String get toolInputLabel => 'Invoer';
  @override
  String get toolOutputLabel => 'Uitvoer';
  @override
  String get clipboardCopiedToast => 'Gekopieerd naar het klembord';
  @override
  String get copyButtonLabel => 'Kopiëren';
  @override
  String get viewFullscreenButtonLabel => 'Op volledig scherm bekijken';
  @override
  String get copyAllTooltip => 'Alles kopiëren';
  @override
  String get fullscreenCloseTooltip => 'Sluiten';
  @override
  String toolHeaderLine(String toolName) => 'Hulpmiddel: $toolName';
  @override
  String callIdLine(String callId) => 'Aanroep-id: $callId';
  @override
  String toolInputBlock(String input) => '\nInvoer:\n$input';
  @override
  String toolOutputBlock(String output) => '\nUitvoer:\n$output';
  @override
  String toolErrorBlock(String error) => '\nFout:\n$error';
  @override
  String displayTruncatedSuffix(int total) =>
      '…(afgekapt; in totaal $total tekens — bekijk op volledig scherm voor de rest)';
  @override
  String get statusRunning => 'Wordt uitgevoerd';
  @override
  String get statusSuccess => 'Geslaagd';
  @override
  String get statusFailed => 'Mislukt';
  @override
  String get statusInterrupted => 'Onderbroken';
  @override
  String get toolNameTerminal => 'Terminalopdracht';
  @override
  String get toolNameReadFile => 'Bestand lezen';
  @override
  String get toolNameWriteFile => 'Bestand schrijven';
  @override
  String get toolNameEditFile => 'Bestand bewerken';
  @override
  String get toolNameFindFiles => 'Bestanden zoeken';
  @override
  String get toolNameSearchContent => 'Inhoud zoeken';
  @override
  String get toolNameUpdateTodos => 'Takenlijst bijwerken';
  @override
  String get toolNameWebSearch => 'Webzoeken';
  @override
  String get toolNameRunCode => 'Code uitvoeren';
  @override
  String get toolNameAskUser => 'U een vraag stellen';
  @override
  String get toolNameManageGoals => 'Doelen beheren';
  @override
  String get toolNameInvokeSkill => 'Vaardigheid aanroepen';
  @override
  String get toolNameWorkflowCard => 'Workflow';
  @override
  String get toolNameSubagent => 'Subagent';
  @override
  String get codeCopyTooltip => 'Code kopiëren';

  // ── todo 快照卡 ──
  @override
  String todoAllDone(int total) =>
      'Plan voltooid ($total ${total == 1 ? 'taak' : 'taken'})';
  @override
  String todoProgress(int total, int done) =>
      'Plan: $total ${total == 1 ? 'taak' : 'taken'} · voltooid: $done';

  // ── 压缩检查点行 ──
  @override
  String get compactionStartLabel => 'Comprimeren gestart';
  @override
  String get compactionEndLabel => 'Comprimeren afgerond';
  @override
  String get compactionSummaryLabel => 'Comprimeersamenvatting';
  @override
  String get compactionPruneLabel => 'Comprimeren: opschonen';
  @override
  String get compactionGenericLabel => 'Comprimeren';
  @override
  String compactionMessagesDetail(int count) =>
      count == 1 ? '1 bericht gecomprimeerd' : '$count berichten gecomprimeerd';

  // ── 重试/错误内联细行 ──
  @override
  String retryAttemptRange(int attempt, int maxRetries) =>
      '(poging $attempt/$maxRetries)';
  @override
  String retryAttemptSingle(int attempt) => '(poging $attempt)';
  @override
  String retryTitle(String attemptSuffix) =>
      attemptSuffix.isEmpty ? 'Opnieuw' : 'Opnieuw $attemptSuffix';

  // ── 注入上下文行 ──
  @override
  String get contextRecallLabel => 'Context ophalen';
  @override
  String get contextInjectLabel => 'Context injecteren';

  // ── 命令卡 ──
  @override
  String get commandCardTitle => 'Opdracht';
  @override
  String get commandRunningStatus => 'Wordt uitgevoerd…';

  // ── workflow 运行卡 ──
  @override
  String get workflowCompletedStatus => 'Voltooid';
  @override
  String get workflowCancelledStatus => 'Geannuleerd';
  @override
  String get workflowInterruptedStatus => 'Onderbroken';
  @override
  String get workflowMemberDone => 'Gereed';
  @override
  String get workflowMemberCancelled => 'Geannuleerd';
  @override
  String workflowTitled(String name) => 'Workflow · $name';
  @override
  String get workflowDefaultPhase => 'Standaardfase';
  @override
  String workflowPhaseHeader(String phase) => 'Fase $phase';
  @override
  String unknownEventLine(String type) => 'Onbekende gebeurtenis: $type';

  // ── 消息反馈(feedback) ──
  @override
  String get feedbackLoadFailed => 'Feedback laden mislukt';
  @override
  String noteTooLarge(int limit) =>
      'Notitie te lang (limiet is $limit tekens, note-too-large)';
  @override
  String get ratingFailed => 'Beoordeling mislukt';
  @override
  String get ratingWithdrawFailed => 'Terugtrekken van beoordeling mislukt';
  @override
  String get rateBeforeNoteError =>
      'Kies eerst 👍/👎 voordat u een notitie opslaat';
  @override
  String get helpfulTooltip => 'Behulpzaam';
  @override
  String get notHelpfulTooltip => 'Niet behulpzaam';
  @override
  String get noteTooltip => 'Notitie';
  @override
  String get feedbackNoteSheetTitle => 'Notitie bij berichtfeedback';
  @override
  String get currentRatingPositive => 'Huidige beoordeling: 👍 Behulpzaam';
  @override
  String get currentRatingNegative => 'Huidige beoordeling: 👎 Niet behulpzaam';
  @override
  String get noteFieldHint => 'Extra notitie (optioneel)';

  // ── goal 面板与技能菜单 ──
  @override
  String get goalPhaseActive => 'Bezig';
  @override
  String get goalPhasePaused => 'Gepauzeerd';
  @override
  String get goalPhaseBlocked => 'Geblokkeerd';
  @override
  String get goalPhaseComplete => 'Voltooid';
  @override
  String get goalPanelTitle => 'Doel';
  @override
  String goalRoundsStarted(int rounds) =>
      '$rounds ${rounds == 1 ? 'ronde' : 'ronden'} gestart';
  @override
  String get goalEditChip => 'Bewerken';
  @override
  String get goalPauseChip => 'Pauzeren';
  @override
  String get goalResumeChip => 'Hervatten';
  @override
  String get goalCompleteChip => 'Voltooien';
  @override
  String get skillSheetHeader =>
      'Vaardigheden (/name wordt als gewone prompt verzonden)';
  @override
  String skillCatalogLoadFailed(Object error) => 'Laden mislukt: $error';

  // ── 图片附件视图与灯箱 ──
  @override
  String get viewFullImageSemantics => 'Volledige afbeelding bekijken';
  @override
  String viewImageSemantics(int index) => 'Afbeelding $index bekijken';
  @override
  String get closePreviewSemantics => 'Sluiten';
  @override
  String get imageRetryTapSemantics =>
      'Afbeelding kon niet laden; tik om opnieuw te proberen';
  @override
  String get retryLoadTooltip => 'Opnieuw laden';

  // ── 会话行状态点 ──
  @override
  String get sessionDotIdle => 'Sessiestatus: inactief';
  @override
  String get sessionDotRunning => 'Sessiestatus: wordt uitgevoerd';
  @override
  String get sessionDotUnread => 'Sessiestatus: ongelezen berichten';
  @override
  String get sessionDotNeedsInput => 'Sessiestatus: wacht op invoer';
  @override
  String get sessionDotError => 'Sessiestatus: fout';

  // ── markdown 内嵌图 ──
  @override
  String get markdownImageRetryPrompt =>
      'Afbeelding kon niet laden; tik om opnieuw te proberen';
  @override
  String get imageAltPlaceholder => '[Afbeelding]';

  // ── 链接外开 ──
  @override
  String get unsupportedLinkMessage =>
      'Dit type koppeling kan niet worden geopend';
  @override
  String get linkCopiedFallback =>
      'Kan de koppeling niet openen; adres gekopieerd';

  // ── 文件查看器 ──
  @override
  String fileLoadFailed(Object error) => 'Bestand laden mislukt: $error';
  @override
  String get fileEmptyLabel => 'Leeg bestand';
  @override
  String get fileCopyTooltip => 'Alles kopiëren';
  @override
  String get fileCopiedToast => 'Bestandsinhoud gekopieerd';
  @override
  String get fileReloadTooltip => 'Opnieuw laden';
  @override
  String get fileLoadEarlier => 'Eerder laden';
  @override
  String get fileLoadMore => 'Meer laden';
  @override
  String get fileEofLabel => 'Einde van bestand';

  // ── 图片拾取 ──
  @override
  String imagePickerOpenFailed(Object error) =>
      'Kan de afbeeldingenkiezer niet openen: $error';

  // ── 草稿图缩略图栏 ──
  @override
  String get previewImageSemantics => 'Voorvertoning van afbeelding';

  // ── 产出文件行 ──
  @override
  String deliverablesMore(int more) => '+$more bestanden';
  // ── 一次性操作失败兜底(网络断开时的用户可见反馈)──
  @override
  String actionFailed(Object error) => 'Bewerking mislukt: $error';

  @override
  String loadOlderFailed(Object error) =>
      'Eerdere berichten laden mislukt: $error';

  // ── 多选复制 ──
  @override
  String get selectMessagesTooltip => 'Berichten selecteren';
  @override
  String selectedCount(int count) => '$count geselecteerd';
  @override
  String get copySelectedTooltip => 'Selectie kopiëren';
  @override
  String copySelectedDone(int count) =>
      count == 1 ? '1 bericht gekopieerd' : '$count berichten gekopieerd';
  @override
  String get copySelectedEmpty => 'Niets om te kopiëren';
  @override
  String get cancelSelectionTooltip => 'Selectie beëindigen';

  // ── 会话标题栏 ──
  @override
  String get sessionActionsTooltip => 'Meer acties';

  // ── 上下文占用环 ──
  @override
  String contextUsedSemantics(int percent) => 'Context $percent% gebruikt';
  @override
  String get contextDetailTitle => 'Contextgebruik';
  @override
  String get contextSystemLabel => 'Systeemprompt';
  @override
  String get contextToolsLabel => 'Hulpmiddelen';
  @override
  String get contextMessagesLabel => 'Berichten';
  @override
  String contextFigures(String used, String total) => '~$used / $total';

  @override
  String get connectionHostOfflineNotice => "Host is offline (computer slaapt mogelijk of dsh web is gestopt), opnieuw proberen";

  @override
  String get connectionNetworkUnreachableNotice => "Kan gateway niet bereiken; controleer je netwerkverbinding";

  @override
  String get connectionDirectUnreachableNotice => "Directe LAN-verbinding verlopen; controleer Wi-Fi of Tailscale";

  @override
  String get connectionLocalPluginMissingNotice => "Lokale DSH mist de dsh-mobile plugin; installeer deze om te verbinden";

  @override
  String get copyCommandAction => "Opdracht kopiëren";

  @override
  String exportSucceeded(String path) => 'Geëxporteerd naar $path';

  @override
  String get copyPathAction => 'Pad kopiëren';

  @override
  String get pendingSendQueued => 'In wachtrij (wordt verzonden na herstel)';

  @override
  String get cancelPendingSend => 'Ongedaan maken';
}
