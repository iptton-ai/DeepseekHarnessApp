import 'package:singleman/l10n/sections/chat.dart';

// chat — dansk (da) implementation (zh er semantisk kilde; ordvalg efter
// dsh web-ordlisten: Annuller/Kopieret/Prøv igen/Slet/Gem).
class ChatDa implements ChatL10n {
  const ChatDa();

  // ── 审批/问答应答 ──
  @override
  String get approvalChannelUnavailable =>
      'Godkendelseskanalen er ikke tilgængelig';
  @override
  String get approvalLateProcessed =>
      'Denne godkendelse er allerede behandlet (svar kom for sent)';
  @override
  String get approvalRejectedFormat =>
      'Godkendelsessvar afvist: ugyldigt svarformat';
  @override
  String approvalSendFailed(Object error) =>
      'Kunne ikke sende godkendelsessvar: $error';
  @override
  String get questionChannelUnavailable =>
      'Interaktionskanalen er ikke tilgængelig';
  @override
  String answerIncomplete(String detail) => 'Svaret er ufuldstændigt: $detail';
  @override
  String get questionLateProcessed =>
      'Dette spørgsmål er allerede behandlet (svar kom for sent)';
  @override
  String get answerRejectedFormat => 'Svar afvist: ugyldigt svarformat';
  @override
  String answerSendFailed(Object error) => 'Kunne ikke sende svar: $error';
  @override
  String get queueRemoveFailed =>
      'Kunne ikke fjerne den: beskeden er muligvis ved at blive sendt';
  @override
  String get steerApplyFailed =>
      'Indspark mislykkedes: beskeden er muligvis ved at blive sendt';
  @override
  String get imagesNotSupported =>
      'Denne forbindelse understøtter ikke afsendelse af billeder';

  // ── 侧栏与标题栏动作 ──
  @override
  String get settingsTooltip => 'Indstillinger';
  @override
  String get newSessionTooltip => 'Ny session';
  @override
  String get sessionListTooltip => 'Sessionslisten';
  @override
  String get expandSidebarTooltip => 'Fold sidebjælken ud';
  @override
  String get collapseSidebarTooltip => 'Fold sidebjælken sammen';
  @override
  String get newSessionHereTooltip => 'Ny session (nuværende arbejdsområde)';
  @override
  String get newWorkspaceTooltip => 'Nyt arbejdsområde';
  @override
  String get selectSessionFirst => 'Vælg først en session';
  @override
  String get searchHint => 'Søg i sessioner eller arbejdsområder';
  @override
  String get closeSearchTooltip => 'Luk søgning';
  @override
  String get addWorkspaceTooltip => 'Tilføj arbejdsområde';
  @override
  String orderModeTooltip(String modeLabel) => 'Sortering: $modeLabel';
  @override
  String groupModeTooltip(String modeLabel) => 'Gruppering: $modeLabel';

  // ── 远端内容搜索状态行 ──
  @override
  String get searchingStatus => 'Søger…';
  @override
  String get remoteSearchUnavailable =>
      'Indholdssøgning er ikke tilgængelig; viser kun titeltræffere';
  @override
  String searchResultLimit(int count) =>
      count == 1 ? 'Viser kun 1 træffer' : 'Viser de første $count træffere';

  // ── 连接状态横幅与徽标 ──
  @override
  String disconnectReason(String reason) => 'Afbrudt: $reason';
  @override
  String get connectionDownNotice =>
      'Forbindelsen mistet. Udkastet er gemt; send igen, når forbindelsen er tilbage';
  @override
  String get connectionConnectingNotice =>
      'Forbinder til værten; du kan stadig redigere udkastet';
  @override
  String get reconnectNow => 'Genopret forbindelse nu';
  @override
  String get phaseConnected => 'Forbundet';
  @override
  String get phaseConnecting => 'Forbinder';
  @override
  String get phaseDisconnected => 'Afbrudt · prøver igen';
  @override
  String connectedGeneration(int generation) =>
      'Forbundet · forbindelsesgeneration $generation';

  // ── 历史装载与会话分叉错误 ──
  @override
  String get historyLoadFailedTitle => 'Historikken kan ikke indlæses lige nu';
  @override
  String get reloadAction => 'Indlæs igen';
  @override
  String historyLoadFailed(Object error) =>
      'Kunne ikke indlæse historikken: $error';
  @override
  String get historyLoadFailedPrefix => 'Kunne ikke indlæse historikken:';
  @override
  String forkFailed(Object error) => 'Forgrening mislykkedes: $error';

  // ── 会话行菜单与重命名对话框 ──
  @override
  String get renameAction => 'Omdøb';
  @override
  String get forkHereAction => 'Forgren her';
  @override
  String get exportZipAction => 'Eksportér ZIP';
  @override
  String get renameSessionTitle => 'Omdøb session';
  @override
  String get newTitleHint => 'Ny titel';
  @override
  String get cancelAction => 'Annuller';
  @override
  String get confirmAction => 'OK';
  @override
  String get closeAction => 'Luk';
  @override
  String get saveAction => 'Gem';
  @override
  String get retryAction => 'Prøv igen';
  @override
  String get brandSubtitle => 'AI-værksted';

  // ── 主机切换 ──
  @override
  String get switchHostTooltip => 'Skift vært';
  @override
  String get addHostPairAction => 'Tilføj vært (parring)';

  // ── 空态引导 ──
  @override
  String get emptyHeroImageLabel => 'Illustration af DshAPP-værkstedet';
  @override
  String get readyToStartTitle => 'Klar til at komme i gang?';
  @override
  String get emptyConversationGuide =>
      'Vælg en session, eller opret en fra sidebjælken.\n'
      'Beskriv et mål, indsæt kode, eller brug en /-kommando.';
  @override
  String get hintPillCode => 'Kodesamarbejde';
  @override
  String get hintPillIdeas => 'Strukturér idéer';
  @override
  String get hintPillTasks => 'Udfør opgaver';
  @override
  String get emptyConversationFooter =>
      'Vælg eller opret en session for at begynde at chatte';
  @override
  String get noMatchingSessions => 'Ingen matchende sessioner';
  @override
  String get tryAnotherKeyword => 'Prøv andre søgeord';
  @override
  String get noSessionsYet => 'Ingen sessioner endnu';
  @override
  String get startWithPlusHint =>
      'Tryk på + ved siden af et arbejdsområde for at starte en samtale';

  // ── 工作区/工作模式/访问模式选择 ──
  @override
  String get ungroupedLabel => 'Ugrupperede';
  @override
  String get switchWorkspaceTitle => 'Skift arbejdsområde';
  @override
  String get workModeSheetTitle => 'Arbejdstilstand';
  @override
  String get switchingNow => 'Skifter';
  @override
  String get noWorkModesAvailable =>
      'Ingen arbejdstilstande tilgængelige på denne vært';
  @override
  String get defaultLabel => 'Standard';
  @override
  String get standardModeLabel => 'Standardtilstand';
  @override
  String get modelCommandDescription => 'Skift model for denne session';
  @override
  String presetCatalogLoadFailed(String detail) =>
      'Kunne ikke indlæse preset-kataloget: $detail';
  @override
  String workModeSwitchFailed(Object error) => 'Skift mislykkedes: $error';
  @override
  String accessSwitchFailed(Object error) => 'Skift mislykkedes: $error';
  @override
  String get accessModeSheetTitle => 'Adgangstilstand';
  @override
  String get permissionReadOnly => 'Skrivebeskyttet';
  @override
  String get permissionWorkspaceWrite => 'Skriveadgang til arbejdsområde';
  @override
  String get permissionFullAccess => 'Fuld adgang';
  @override
  String get confirmFullAccessTitle => 'Aktiver fuld adgang?';
  @override
  String get fullAccessWarningBody =>
      '”Fuld adgang” (danger-full-access) giver værktøjerne ubegrænset '
      'adgang til filsystemet og kommandoudførelse.';
  @override
  String get riskAcceptContinue => 'Jeg forstår risikoen, fortsæt';

  // ── goal 面板 dock 与标题栏 ──
  @override
  String get createGoalTitle => 'Nyt mål';
  @override
  String get editGoalTitle => 'Redigér mål';
  @override
  String get objectiveHint => 'Målbeskrivelse';
  @override
  String goalOperationFailed(Object error) => 'Målhandling mislykkedes: $error';
  @override
  String get trajectoryTooltip => 'Forløb';
  @override
  String get dismissErrorTooltip => 'Afvis fejl';
  @override
  String commandDirectoryNotReady(String name) =>
      'Kommandokataloget er ikke klar; kan ikke afgøre /$name endnu, prøv igen om lidt';
  @override
  String commandExecuteFailed(Object error) => 'Kommandoen mislykkedes: $error';

  // ── composer ──
  @override
  String get composerPlaceholder => 'Skriv en besked';
  @override
  String sendFailedFallback(Object error) => 'Kunne ikke sende: $error';
  @override
  String get commandsTooltip => 'Kommandoer';
  @override
  String get addImageTooltip => 'Tilføj billeder';
  @override
  String get modelChipPlaceholder => 'Model';
  @override
  String get sendLabel => 'Send';
  @override
  String get stopLabel => 'Stop';

  // ── 节点流公共控件 ──
  @override
  String get scrollToBottomTooltip => 'Rul til bunden';
  @override
  String get loadEarlierLabel => 'Indlæs tidligere';
  @override
  String get loadingEarlierLabel => 'Indlæser…';

  // ── 用户/助手气泡 ──
  @override
  String get steeringBadge => 'Indspark';
  @override
  String get copyMessageTooltip => 'Kopiér besked';
  @override
  String get generatingBadge => 'Genererer';
  @override
  String get copiedTooltip => 'Kopieret';
  @override
  String get copyFullTextTooltip => 'Kopiér hele teksten';
  @override
  String get forkFromHereTooltip => 'Forgren en ny session herfra';

  // ── think 折叠块 ──
  @override
  String get thinkingTitle => 'Tankeproces';
  @override
  String get thinkingEllipsis => 'Tænker…';
  @override
  String get thinkingBadge => 'Tænker';
  @override
  String thinkTruncatedSuffix(int total) => '…($total tegn i alt, forkortet)';
  @override
  String get thinkFullTextTitle => 'Hele tankeprocessen';
  @override
  String get viewFullThinkingLabel => 'Vis hele tankeprocessen';

  // ── procesgruppekort & turstyring (arbejdstrin-visning) ──
  @override
  String get processKindThinking => 'Tænkning';

  @override
  String get processSummarySeparator => ', ';

  @override
  String processStepsCount(int count) => '$count trin';

  @override
  String turnCompletedTook(String duration) => 'Færdig på $duration';

  @override
  String get turnCompletedLabel => 'Færdig';

  @override
  String get turnStoppedLabel => 'Stoppet';

  @override
  String get turnFailedLabel => 'Mislykkedes';

  @override
  String turnDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds ~/ 60) % 60;
    final s = seconds % 60;
    final parts = <String>[
      if (h > 0) '$h t',
      if (seconds >= 60) '$m min',
      '$s s',
    ];
    return parts.join(' ');
  }

  // ── 工具卡 ──
  @override
  String toolErrorLine(Object error) => 'Fejl: $error';
  @override
  String get toolInputLabel => 'Input';
  @override
  String get toolOutputLabel => 'Output';
  @override
  String get clipboardCopiedToast => 'Kopieret til udklipsholder';
  @override
  String get copyButtonLabel => 'Kopiér';
  @override
  String get viewFullscreenButtonLabel => 'Vis fuld skærm';
  @override
  String get copyAllTooltip => 'Kopiér alt';
  @override
  String get fullscreenCloseTooltip => 'Luk';
  @override
  String toolHeaderLine(String toolName) => 'Værktøj: $toolName';
  @override
  String callIdLine(String callId) => 'Kald-ID: $callId';
  @override
  String toolInputBlock(String input) => '\nInput:\n$input';
  @override
  String toolOutputBlock(String output) => '\nOutput:\n$output';
  @override
  String toolErrorBlock(String error) => '\nFejl:\n$error';
  @override
  String displayTruncatedSuffix(int total) =>
      '…($total tegn i alt, forkortet — se fuld skærm for resten)';
  @override
  String get statusRunning => 'Kører';
  @override
  String get statusSuccess => 'Lykkedes';
  @override
  String get statusFailed => 'Mislykkedes';
  @override
  String get statusInterrupted => 'Afbrudt';
  @override
  String get toolNameTerminal => 'Terminalkommando';
  @override
  String get toolNameReadFile => 'Læs fil';
  @override
  String get toolNameWriteFile => 'Skriv fil';
  @override
  String get toolNameEditFile => 'Redigér fil';
  @override
  String get toolNameFindFiles => 'Find filer';
  @override
  String get toolNameSearchContent => 'Søg i indhold';
  @override
  String get toolNameUpdateTodos => 'Opdatér opgaveliste';
  @override
  String get toolNameWebSearch => 'Websøgning';
  @override
  String get toolNameRunCode => 'Kør kode';
  @override
  String get toolNameAskUser => 'Stil dig et spørgsmål';
  @override
  String get toolNameManageGoals => 'Måladministration';
  @override
  String get toolNameInvokeSkill => 'Kald færdighed';
  @override
  String get toolNameWorkflowCard => 'Workflow';
  @override
  String get toolNameSubagent => 'Underagent';
  @override
  String get codeCopyTooltip => 'Kopiér kode';

  // ── todo 快照卡 ──
  @override
  String todoAllDone(int total) => total == 1
      ? 'Planen er gennemført (1 punkt)'
      : 'Planen er gennemført ($total punkter)';
  @override
  String todoProgress(int total, int done) =>
      'Plan: $total ${total == 1 ? 'punkt' : 'punkter'} · gennemførte: $done';

  // ── 压缩检查点行 ──
  @override
  String get compactionStartLabel => 'Komprimering startet';
  @override
  String get compactionEndLabel => 'Komprimering afsluttet';
  @override
  String get compactionSummaryLabel => 'Komprimeringsoversigt';
  @override
  String get compactionPruneLabel => 'Komprimeringsoprydning';
  @override
  String get compactionGenericLabel => 'Komprimering';
  @override
  String compactionMessagesDetail(int count) =>
      count == 1 ? 'Komprimerede 1 besked' : 'Komprimerede $count beskeder';

  // ── 重试/错误内联细行 ──
  @override
  String retryAttemptRange(int attempt, int maxRetries) =>
      '(forsøg $attempt/$maxRetries)';
  @override
  String retryAttemptSingle(int attempt) => '(forsøg $attempt)';
  @override
  String retryTitle(String attemptSuffix) =>
      attemptSuffix.isEmpty ? 'Prøv igen' : 'Prøv igen $attemptSuffix';

  // ── 注入上下文行 ──
  @override
  String get contextRecallLabel => 'Kontekstgenfinding';
  @override
  String get contextInjectLabel => 'Kontekstinjektion';

  // ── 命令卡 ──
  @override
  String get commandCardTitle => 'Kommando';
  @override
  String get commandRunningStatus => 'Udfører…';

  // ── workflow 运行卡 ──
  @override
  String get workflowCompletedStatus => 'Gennemført';
  @override
  String get workflowCancelledStatus => 'Annulleret';
  @override
  String get workflowInterruptedStatus => 'Afbrudt';
  @override
  String get workflowMemberDone => 'Færdig';
  @override
  String get workflowMemberCancelled => 'Annulleret';
  @override
  String workflowTitled(String name) => 'Workflow · $name';
  @override
  String get workflowDefaultPhase => 'Standardfase';
  @override
  String workflowPhaseHeader(String phase) => 'Fase $phase';
  @override
  String unknownEventLine(String type) => 'Ukendt hændelse: $type';

  // ── 消息反馈(feedback) ──
  @override
  String get feedbackLoadFailed => 'Kunne ikke indlæse feedback';
  @override
  String noteTooLarge(int limit) =>
      'Bemærkningen er for lang (grænsen er $limit tegn, note-too-large)';
  @override
  String get ratingFailed => 'Kunne ikke vurdere';
  @override
  String get ratingWithdrawFailed => 'Kunne ikke trække vurderingen tilbage';
  @override
  String get rateBeforeNoteError => 'Vælg 👍/👎, før du gemmer bemærkningen';
  @override
  String get helpfulTooltip => 'Hjælpsomt';
  @override
  String get notHelpfulTooltip => 'Ikke hjælpsomt';
  @override
  String get noteTooltip => 'Bemærkning';
  @override
  String get feedbackNoteSheetTitle => 'Feedback-bemærkning til beskeden';
  @override
  String get currentRatingPositive => 'Nuværende vurdering: 👍 Hjælpsomt';
  @override
  String get currentRatingNegative => 'Nuværende vurdering: 👎 Ikke hjælpsomt';
  @override
  String get noteFieldHint => 'Supplerende bemærkning (valgfri)';

  // ── goal 面板与技能菜单 ──
  @override
  String get goalPhaseActive => 'Aktiv';
  @override
  String get goalPhasePaused => 'Sat på pause';
  @override
  String get goalPhaseBlocked => 'Blokeret';
  @override
  String get goalPhaseComplete => 'Gennemført';
  @override
  String get goalPanelTitle => 'Mål';
  @override
  String goalRoundsStarted(int rounds) =>
      rounds == 1 ? 'Har kørt 1 runde' : 'Har kørt $rounds runder';
  @override
  String get goalEditChip => 'Redigér';
  @override
  String get goalPauseChip => 'Pause';
  @override
  String get goalResumeChip => 'Genoptag';
  @override
  String get goalCompleteChip => 'Gennemfør';
  @override
  String get skillSheetHeader =>
      'Færdigheder (/name sendes som almindelig prompt)';
  @override
  String skillCatalogLoadFailed(Object error) => 'Kunne ikke indlæse: $error';

  // ── 图片附件视图与灯箱 ──
  @override
  String get viewFullImageSemantics => 'Vis billedet i fuld størrelse';
  @override
  String viewImageSemantics(int index) => 'Vis billede $index';
  @override
  String get closePreviewSemantics => 'Luk';
  @override
  String get imageRetryTapSemantics =>
      'Billedet kunne ikke indlæses; tryk for at prøve igen';
  @override
  String get retryLoadTooltip => 'Prøv at indlæse igen';

  // ── 会话行状态点 ──
  @override
  String get sessionDotIdle => 'Sessionsstatus: inaktiv';
  @override
  String get sessionDotRunning => 'Sessionsstatus: kører';
  @override
  String get sessionDotUnread => 'Sessionsstatus: ulæste beskeder';
  @override
  String get sessionDotNeedsInput => 'Sessionsstatus: venter på input';
  @override
  String get sessionDotError => 'Sessionsstatus: fejl';

  // ── markdown 内嵌图 ──
  @override
  String get markdownImageRetryPrompt =>
      'Billedet kunne ikke indlæses; tryk for at prøve igen';
  @override
  String get imageAltPlaceholder => '[Billede]';

  // ── 链接外开 ──
  @override
  String get unsupportedLinkMessage => 'Denne type link kan ikke åbnes';
  @override
  String get linkCopiedFallback =>
      'Kunne ikke åbne linket; adressen er kopieret';

  // ── 文件查看器 ──
  @override
  String fileLoadFailed(Object error) => 'Kunne ikke indlæse filen: $error';
  @override
  String get fileEmptyLabel => 'Tom fil';
  @override
  String get fileCopyTooltip => 'Kopiér alt';
  @override
  String get fileCopiedToast => 'Filindholdet er kopieret';
  @override
  String get fileReloadTooltip => 'Indlæs igen';
  @override
  String get fileLoadEarlier => 'Indlæs tidligere';
  @override
  String get fileLoadMore => 'Indlæs mere';
  @override
  String get fileEofLabel => 'Slut på filen';

  // ── 图片拾取 ──
  @override
  String imagePickerOpenFailed(Object error) =>
      'Kunne ikke åbne billedvælgeren: $error';

  // ── 草稿图缩略图栏 ──
  @override
  String get previewImageSemantics => 'Forhåndsvisning af billede';

  // ── 产出文件行 ──
  @override
  String deliverablesMore(int more) => more == 1 ? '+1 fil' : '+$more filer';
  // ── 一次性操作失败兜底(网络断开时的用户可见反馈)──
  @override
  String actionFailed(Object error) => 'Handlingen mislykkedes: $error';

  @override
  String loadOlderFailed(Object error) =>
      'Kunne ikke indlæse tidligere meddelelser: $error';

  // ── 多选复制 ──
  @override
  String get selectMessagesTooltip => 'Vælg beskeder';
  @override
  String selectedCount(int count) => '$count valgt';
  @override
  String get copySelectedTooltip => 'Kopiér valgte';
  @override
  String copySelectedDone(int count) =>
      count == 1 ? 'Kopierede 1 besked' : 'Kopierede $count beskeder';
  @override
  String get copySelectedEmpty => 'Intet at kopiere';
  @override
  String get cancelSelectionTooltip => 'Afslut valg';

  // ── 会话标题栏 ──
  @override
  String get sessionActionsTooltip => 'Flere handlinger';

  // ── 上下文占用环 ──
  @override
  String contextUsedSemantics(int percent) => 'Kontekst $percent % brugt';
  @override
  String get contextDetailTitle => 'Kontekstforbrug';
  @override
  String get contextSystemLabel => 'Systemprompt';
  @override
  String get contextToolsLabel => 'Værktøjer';
  @override
  String get contextMessagesLabel => 'Beskeder';
  @override
  String contextFigures(String used, String total) => '~$used / $total';

  @override
  String get connectionHostOfflineNotice => "Værten er offline (computeren sover eller dsh web er stoppet), prøver igen";

  @override
  String get connectionNetworkUnreachableNotice => "Kan ikke nå gatewayen; tjek din netværksforbindelse";

  @override
  String get connectionDirectUnreachableNotice => "Direkte LAN-forbindelse fik timeout; tjek Wi-Fi eller Tailscale";

  @override
  String get connectionLocalPluginMissingNotice => "Lokal DSH mangler plugin'et dsh-mobile; installér det for at forbinde";

  @override
  String get copyCommandAction => "Kopiér kommando";

  @override
  String exportSucceeded(String path) => 'Eksporteret til $path';

  @override
  String get copyPathAction => 'Kopiér sti';

  @override
  String get pendingSendQueued => 'I kø (sendes når forbindelsen er tilbage)';

  @override
  String get cancelPendingSend => 'Fortryd';
}
