import 'package:singleman/l10n/sections/chat.dart';

// chat — svenska (sv) implementation (sv som semantisk källa; ordval enligt
// dsh web-ordlistan: Avbryt/Kopierat/Försök igen/Ta bort/Spara).
class ChatSv implements ChatL10n {
  const ChatSv();

  // ── 审批/问答应答 ──
  @override
  String get approvalChannelUnavailable =>
      'Godkännandekanalen är inte tillgänglig';
  @override
  String get approvalLateProcessed =>
      'Detta godkännande har redan hanterats (svar kom för sent)';
  @override
  String get approvalRejectedFormat =>
      'Godkännandesvar avvisades: felaktigt svarsformat';
  @override
  String approvalSendFailed(Object error) =>
      'Kunde inte skicka godkännandesvar: $error';
  @override
  String get questionChannelUnavailable =>
      'Interaktionskanalen är inte tillgänglig';
  @override
  String answerIncomplete(String detail) => 'Svaret är ofullständigt: $detail';
  @override
  String get questionLateProcessed =>
      'Denna fråga har redan hanterats (svar kom för sent)';
  @override
  String get answerRejectedFormat => 'Svaret avvisades: felaktigt svarsformat';
  @override
  String answerSendFailed(Object error) => 'Kunde inte skicka svar: $error';
  @override
  String get queueRemoveFailed =>
      'Kunde inte ta bort den: meddelandet kan ha börjat skickas';
  @override
  String get steerApplyFailed =>
      'Mellaninlägget misslyckades: meddelandet kan ha börjat skickas';
  @override
  String get imagesNotSupported =>
      'Den här anslutningen stöder inte att skicka bilder';

  // ── 侧栏与标题栏动作 ──
  @override
  String get settingsTooltip => 'Inställningar';
  @override
  String get newSessionTooltip => 'Ny session';
  @override
  String get sessionListTooltip => 'Sessionslistan';
  @override
  String get expandSidebarTooltip => 'Fäll ut sidofältet';
  @override
  String get collapseSidebarTooltip => 'Fäll ihop sidofältet';
  @override
  String get newSessionHereTooltip => 'Ny session (aktuell arbetsyta)';
  @override
  String get newWorkspaceTooltip => 'Ny arbetsyta';
  @override
  String get selectSessionFirst => 'Välj en session först';
  @override
  String get searchHint => 'Sök sessioner eller arbetsytor';
  @override
  String get closeSearchTooltip => 'Stäng sökning';
  @override
  String get addWorkspaceTooltip => 'Lägg till arbetsyta';
  @override
  String orderModeTooltip(String modeLabel) => 'Sortering: $modeLabel';
  @override
  String groupModeTooltip(String modeLabel) => 'Gruppering: $modeLabel';

  // ── 远端内容搜索状态行 ──
  @override
  String get searchingStatus => 'Söker…';
  @override
  String get remoteSearchUnavailable =>
      'Innehållssökning är inte tillgänglig; visar bara titelträffar';
  @override
  String searchResultLimit(int count) =>
      count == 1 ? 'Visar endast 1 träff' : 'Visar de första $count träffarna';

  // ── 连接状态横幅与徽标 ──
  @override
  String disconnectReason(String reason) => 'Frånkopplad: $reason';
  @override
  String get connectionDownNotice =>
      'Anslutningen bröts. Utkastet är sparat; skicka igen när uppkopplingen är tillbaka';
  @override
  String get connectionConnectingNotice =>
      'Ansluter till värden; du kan fortsätta redigera utkastet';
  @override
  String get reconnectNow => 'Anslut igen nu';
  @override
  String get phaseConnected => 'Ansluten';
  @override
  String get phaseConnecting => 'Ansluter';
  @override
  String get phaseDisconnected => 'Frånkopplad · försöker igen';
  @override
  String connectedGeneration(int generation) =>
      'Ansluten · anslutningsgeneration $generation';

  // ── 历史装载与会话分叉错误 ──
  @override
  String get historyLoadFailedTitle => 'Historiken kan inte läsas in just nu';
  @override
  String get reloadAction => 'Läs in igen';
  @override
  String historyLoadFailed(Object error) =>
      'Kunde inte läsa in historiken: $error';
  @override
  String get historyLoadFailedPrefix => 'Kunde inte läsa in historiken:';
  @override
  String forkFailed(Object error) => 'Förgrening misslyckades: $error';

  // ── 会话行菜单与重命名对话框 ──
  @override
  String get renameAction => 'Byt namn';
  @override
  String get forkHereAction => 'Förgrena här';
  @override
  String get exportZipAction => 'Exportera ZIP';
  @override
  String get renameSessionTitle => 'Byt namn på session';
  @override
  String get newTitleHint => 'Ny titel';
  @override
  String get cancelAction => 'Avbryt';
  @override
  String get confirmAction => 'OK';
  @override
  String get closeAction => 'Stäng';
  @override
  String get saveAction => 'Spara';
  @override
  String get retryAction => 'Försök igen';
  @override
  String get brandSubtitle => 'AI-arbetsbänk';

  // ── 主机切换 ──
  @override
  String get switchHostTooltip => 'Byt värd';
  @override
  String get addHostPairAction => 'Lägg till värd (parkoppling)';

  // ── 空态引导 ──
  @override
  String get emptyHeroImageLabel => 'Illustration av DshAPP-arbetsbänken';
  @override
  String get readyToStartTitle => 'Redo att sätta igång?';
  @override
  String get emptyConversationGuide =>
      'Välj en session eller skapa en från sidofältet.\n'
      'Beskriv ett mål, klistra in kod eller använd ett /-kommando.';
  @override
  String get hintPillCode => 'Kodsamarbete';
  @override
  String get hintPillIdeas => 'Ordna idéer';
  @override
  String get hintPillTasks => 'Utföra uppgifter';
  @override
  String get emptyConversationFooter =>
      'Välj eller skapa en session för att börja chatta';
  @override
  String get noMatchingSessions => 'Inga matchande sessioner';
  @override
  String get tryAnotherKeyword => 'Testa andra sökord';
  @override
  String get noSessionsYet => 'Inga sessioner än';
  @override
  String get startWithPlusHint =>
      'Tryck på + bredvid en arbetsyta för att starta en konversation';

  // ── 工作区/工作模式/访问模式选择 ──
  @override
  String get ungroupedLabel => 'Ogrupperade';
  @override
  String get switchWorkspaceTitle => 'Byt arbetsyta';
  @override
  String get workModeSheetTitle => 'Arbetsläge';
  @override
  String get switchingNow => 'Växlar';
  @override
  String get noWorkModesAvailable =>
      'Inga arbetslägen tillgängliga på den här värden';
  @override
  String get defaultLabel => 'Standard';
  @override
  String get standardModeLabel => 'Standardläge';
  @override
  String get modelCommandDescription => 'Byt modell för den här sessionen';
  @override
  String presetCatalogLoadFailed(String detail) =>
      'Kunde inte läsa in förinställningskatalogen: $detail';
  @override
  String workModeSwitchFailed(Object error) => 'Växling misslyckades: $error';
  @override
  String accessSwitchFailed(Object error) => 'Växling misslyckades: $error';
  @override
  String get accessModeSheetTitle => 'Åtkomstläge';
  @override
  String get permissionReadOnly => 'Skrivskyddat';
  @override
  String get permissionWorkspaceWrite => 'Arbetsyteskrivning';
  @override
  String get permissionFullAccess => 'Fullständig åtkomst';
  @override
  String get confirmFullAccessTitle => 'Aktivera fullständig åtkomst?';
  @override
  String get fullAccessWarningBody =>
      '”Fullständig åtkomst” (danger-full-access) ger verktygen obegränsad '
      'behörighet till filsystemet och kommandokörning.';
  @override
  String get riskAcceptContinue => 'Jag förstår risken, fortsätt';

  // ── goal 面板 dock 与标题栏 ──
  @override
  String get createGoalTitle => 'Nytt mål';
  @override
  String get editGoalTitle => 'Redigera mål';
  @override
  String get objectiveHint => 'Beskrivning av målet';
  @override
  String goalOperationFailed(Object error) =>
      'Målåtgärden misslyckades: $error';
  @override
  String get trajectoryTooltip => 'Spår';
  @override
  String get dismissErrorTooltip => 'Dölj fel';
  @override
  String commandDirectoryNotReady(String name) =>
      'Kommandokatalogen är inte redo; kan inte avgöra /$name ännu, försök igen strax';
  @override
  String commandExecuteFailed(Object error) => 'Kommandot misslyckades: $error';

  // ── composer ──
  @override
  String get composerPlaceholder => 'Skriv ett meddelande';
  @override
  String sendFailedFallback(Object error) => 'Kunde inte skicka: $error';
  @override
  String get commandsTooltip => 'Kommandon';
  @override
  String get addImageTooltip => 'Lägg till bilder';
  @override
  String get modelChipPlaceholder => 'Modell';
  @override
  String get sendLabel => 'Skicka';
  @override
  String get stopLabel => 'Stoppa';

  // ── 节点流公共控件 ──
  @override
  String get scrollToBottomTooltip => 'Rulla till nederkanten';
  @override
  String get loadEarlierLabel => 'Läs in tidigare';
  @override
  String get loadingEarlierLabel => 'Läser in…';

  // ── 用户/助手气泡 ──
  @override
  String get steeringBadge => 'Mellaninlägg';
  @override
  String get copyMessageTooltip => 'Kopiera meddelande';
  @override
  String get generatingBadge => 'Genererar';
  @override
  String get copiedTooltip => 'Kopierat';
  @override
  String get copyFullTextTooltip => 'Kopiera all text';
  @override
  String get forkFromHereTooltip => 'Förgrena en ny session härifrån';

  // ── think 折叠块 ──
  @override
  String get thinkingTitle => 'Tankeprocess';
  @override
  String get thinkingEllipsis => 'Tänker…';
  @override
  String get thinkingBadge => 'Tänker';
  @override
  String thinkTruncatedSuffix(int total) =>
      '…($total tecken totalt, förkortat)';
  @override
  String get thinkFullTextTitle => 'Hela tankeprocessen';
  @override
  String get viewFullThinkingLabel => 'Visa hela tankeprocessen';

  // ── processgruppkort & turkontroll (arbetsstegsvy) ──
  @override
  String get processKindThinking => 'Analyserande';

  @override
  String get processSummarySeparator => ', ';

  @override
  String processStepsCount(int count) => '$count steg';

  @override
  String turnCompletedTook(String duration) => 'Slutfört på $duration';

  @override
  String get turnCompletedLabel => 'Slutfört';

  @override
  String get turnStoppedLabel => 'Stoppad';

  @override
  String get turnFailedLabel => 'Misslyckades';

  @override
  String turnDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds ~/ 60) % 60;
    final s = seconds % 60;
    final parts = <String>[
      if (h > 0) '$h tim',
      if (seconds >= 60) '$m min',
      '$s s',
    ];
    return parts.join(' ');
  }

  // ── 工具卡 ──
  @override
  String toolErrorLine(Object error) => 'Fel: $error';
  @override
  String get toolInputLabel => 'Indata';
  @override
  String get toolOutputLabel => 'Utdata';
  @override
  String get clipboardCopiedToast => 'Kopierat till urklipp';
  @override
  String get copyButtonLabel => 'Kopiera';
  @override
  String get viewFullscreenButtonLabel => 'Visa helskärm';
  @override
  String get copyAllTooltip => 'Kopiera allt';
  @override
  String get fullscreenCloseTooltip => 'Stäng';
  @override
  String toolHeaderLine(String toolName) => 'Verktyg: $toolName';
  @override
  String callIdLine(String callId) => 'Anrops-ID: $callId';
  @override
  String toolInputBlock(String input) => '\nIndata:\n$input';
  @override
  String toolOutputBlock(String output) => '\nUtdata:\n$output';
  @override
  String toolErrorBlock(String error) => '\nFel:\n$error';
  @override
  String displayTruncatedSuffix(int total) =>
      '…($total tecken totalt, förkortat — visa helskärm för resten)';
  @override
  String get statusRunning => 'Kör';
  @override
  String get statusSuccess => 'Lyckades';
  @override
  String get statusFailed => 'Misslyckades';
  @override
  String get statusInterrupted => 'Avbruten';
  @override
  String get toolNameTerminal => 'Terminalkommando';
  @override
  String get toolNameReadFile => 'Läs fil';
  @override
  String get toolNameWriteFile => 'Skriv fil';
  @override
  String get toolNameEditFile => 'Redigera fil';
  @override
  String get toolNameFindFiles => 'Hitta filer';
  @override
  String get toolNameSearchContent => 'Sök i innehåll';
  @override
  String get toolNameUpdateTodos => 'Uppdatera uppgiftslista';
  @override
  String get toolNameWebSearch => 'Websökning';
  @override
  String get toolNameRunCode => 'Kör kod';
  @override
  String get toolNameAskUser => 'Ställ dig en fråga';
  @override
  String get toolNameManageGoals => 'Målhantering';
  @override
  String get toolNameInvokeSkill => 'Anropa färdighet';
  @override
  String get toolNameWorkflowCard => 'Arbetsflöde';
  @override
  String get toolNameSubagent => 'Underagent';
  @override
  String get codeCopyTooltip => 'Kopiera kod';

  // ── todo 快照卡 ──
  @override
  String todoAllDone(int total) => total == 1
      ? 'Planen är klar (1 punkt)'
      : 'Planen är klar ($total punkter)';
  @override
  String todoProgress(int total, int done) =>
      'Plan: $total ${total == 1 ? 'punkt' : 'punkter'} · klara: $done';

  // ── 压缩检查点行 ──
  @override
  String get compactionStartLabel => 'Komprimering startad';
  @override
  String get compactionEndLabel => 'Komprimering klar';
  @override
  String get compactionSummaryLabel => 'Komprimeringssammanfattning';
  @override
  String get compactionPruneLabel => 'Komprimeringsrensning';
  @override
  String get compactionGenericLabel => 'Komprimering';
  @override
  String compactionMessagesDetail(int count) => count == 1
      ? 'Komprimerade 1 meddelande'
      : 'Komprimerade $count meddelanden';

  // ── 重试/错误内联细行 ──
  @override
  String retryAttemptRange(int attempt, int maxRetries) =>
      '(försök $attempt/$maxRetries)';
  @override
  String retryAttemptSingle(int attempt) => '(försök $attempt)';
  @override
  String retryTitle(String attemptSuffix) =>
      attemptSuffix.isEmpty ? 'Försök igen' : 'Försök igen $attemptSuffix';

  // ── 注入上下文行 ──
  @override
  String get contextRecallLabel => 'Kontextåterkallning';
  @override
  String get contextInjectLabel => 'Kontextinjektion';

  // ── 命令卡 ──
  @override
  String get commandCardTitle => 'Kommando';
  @override
  String get commandRunningStatus => 'Kör…';

  // ── workflow 运行卡 ──
  @override
  String get workflowCompletedStatus => 'Slutfört';
  @override
  String get workflowCancelledStatus => 'Stoppat';
  @override
  String get workflowInterruptedStatus => 'Avbruten';
  @override
  String get workflowMemberDone => 'Klar';
  @override
  String get workflowMemberCancelled => 'Stoppad';
  @override
  String workflowTitled(String name) => 'Arbetsflöde · $name';
  @override
  String get workflowDefaultPhase => 'Standardfas';
  @override
  String workflowPhaseHeader(String phase) => 'Fas $phase';
  @override
  String unknownEventLine(String type) => 'Okänd händelse: $type';

  // ── 消息反馈(feedback) ──
  @override
  String get feedbackLoadFailed => 'Kunde inte läsa in feedback';
  @override
  String noteTooLarge(int limit) =>
      'Anteckningen är för lång (gränsen är $limit tecken, note-too-large)';
  @override
  String get ratingFailed => 'Kunde inte betygsätta';
  @override
  String get ratingWithdrawFailed => 'Kunde inte återkalla betyget';
  @override
  String get rateBeforeNoteError => 'Välj 👍/👎 innan anteckningen sparas';
  @override
  String get helpfulTooltip => 'Hjälpsamt';
  @override
  String get notHelpfulTooltip => 'Inte hjälpsamt';
  @override
  String get noteTooltip => 'Anteckning';
  @override
  String get feedbackNoteSheetTitle => 'Feedback-anteckning för meddelandet';
  @override
  String get currentRatingPositive => 'Aktuellt betyg: 👍 Hjälpsamt';
  @override
  String get currentRatingNegative => 'Aktuellt betyg: 👎 Inte hjälpsamt';
  @override
  String get noteFieldHint => 'Ytterligare anteckning (valfritt)';

  // ── goal 面板与技能菜单 ──
  @override
  String get goalPhaseActive => 'Aktiv';
  @override
  String get goalPhasePaused => 'Pausad';
  @override
  String get goalPhaseBlocked => 'Blockerad';
  @override
  String get goalPhaseComplete => 'Slutfört';
  @override
  String get goalPanelTitle => 'Mål';
  @override
  String goalRoundsStarted(int rounds) =>
      rounds == 1 ? 'Har pågått i 1 omgång' : 'Har pågått i $rounds omgångar';
  @override
  String get goalEditChip => 'Redigera';
  @override
  String get goalPauseChip => 'Pausa';
  @override
  String get goalResumeChip => 'Återuppta';
  @override
  String get goalCompleteChip => 'Slutför';
  @override
  String get skillSheetHeader =>
      'Färdigheter (/name skickas som vanlig prompt)';
  @override
  String skillCatalogLoadFailed(Object error) => 'Kunde inte läsa in: $error';

  // ── 图片附件视图与灯箱 ──
  @override
  String get viewFullImageSemantics => 'Visa hela bilden';
  @override
  String viewImageSemantics(int index) => 'Visa bild $index';
  @override
  String get closePreviewSemantics => 'Stäng';
  @override
  String get imageRetryTapSemantics =>
      'Bilden kunde inte laddas; tryck för att försöka igen';
  @override
  String get retryLoadTooltip => 'Försök läsa in igen';

  // ── 会话行状态点 ──
  @override
  String get sessionDotIdle => 'Sessionsstatus: inaktiv';
  @override
  String get sessionDotRunning => 'Sessionsstatus: kör';
  @override
  String get sessionDotUnread => 'Sessionsstatus: olästa meddelanden';
  @override
  String get sessionDotNeedsInput => 'Sessionsstatus: väntar på inmatning';
  @override
  String get sessionDotError => 'Sessionsstatus: fel';

  // ── markdown 内嵌图 ──
  @override
  String get markdownImageRetryPrompt =>
      'Bilden kunde inte laddas; tryck för att försöka igen';
  @override
  String get imageAltPlaceholder => '[Bild]';

  // ── 链接外开 ──
  @override
  String get unsupportedLinkMessage => 'Den här typen av länk kan inte öppnas';
  @override
  String get linkCopiedFallback =>
      'Kunde inte öppna länken; adressen är kopierad';

  // ── 文件查看器 ──
  @override
  String fileLoadFailed(Object error) =>
      'Det gick inte att läsa in filen: $error';
  @override
  String get fileEmptyLabel => 'Tom fil';
  @override
  String get fileCopyTooltip => 'Kopiera allt';
  @override
  String get fileCopiedToast => 'Filinnehållet är kopierat';
  @override
  String get fileReloadTooltip => 'Läs in igen';
  @override
  String get fileLoadEarlier => 'Läs in tidigare';
  @override
  String get fileLoadMore => 'Läs in mer';
  @override
  String get fileEofLabel => 'Slut på filen';

  // ── 图片拾取 ──
  @override
  String imagePickerOpenFailed(Object error) =>
      'Kunde inte öppna bildväljaren: $error';

  // ── 草稿图缩略图栏 ──
  @override
  String get previewImageSemantics => 'Förhandsgranska bilden';

  // ── 产出文件行 ──
  @override
  String deliverablesMore(int more) => more == 1 ? '+1 fil' : '+$more filer';
  // ── 一次性操作失败兜底(网络断开时的用户可见反馈)──
  @override
  String actionFailed(Object error) => 'Åtgärden misslyckades: $error';

  @override
  String loadOlderFailed(Object error) =>
      'Det gick inte att läsa in tidigare meddelanden: $error';

  // ── 多选复制 ──
  @override
  String get selectMessagesTooltip => 'Markera meddelanden';
  @override
  String selectedCount(int count) =>
      count == 1 ? '1 markerad' : '$count markerade';
  @override
  String get copySelectedTooltip => 'Kopiera markerade';
  @override
  String copySelectedDone(int count) =>
      count == 1 ? 'Kopierade 1 meddelande' : 'Kopierade $count meddelanden';
  @override
  String get copySelectedEmpty => 'Inget att kopiera';
  @override
  String get cancelSelectionTooltip => 'Avsluta markeringen';

  // ── 会话标题栏 ──
  @override
  String get sessionActionsTooltip => 'Fler åtgärder';

  // ── 上下文占用环 ──
  @override
  String contextUsedSemantics(int percent) => 'Kontext $percent % använd';
  @override
  String get contextDetailTitle => 'Kontextanvändning';
  @override
  String get contextSystemLabel => 'Systemprompt';
  @override
  String get contextToolsLabel => 'Verktyg';
  @override
  String get contextMessagesLabel => 'Meddelanden';
  @override
  String contextFigures(String used, String total) => '~$used / $total';

  @override
  String get connectionHostOfflineNotice => "Värden är offline (datorn kan vila eller dsh web är stoppad), försöker igen";

  @override
  String get connectionNetworkUnreachableNotice => "Kan inte nå gatewayen; kontrollera nätverket";

  @override
  String get connectionDirectUnreachableNotice => "Direkt LAN-anslutning tog för lång tid; kontrollera Wi-Fi eller Tailscale";

  @override
  String get connectionLocalPluginMissingNotice => "Lokal DSH saknar pluginet dsh-mobile; installera det för att ansluta";

  @override
  String get copyCommandAction => "Kopiera kommando";

  @override
  String exportSucceeded(String path) => 'Exporterad till $path';

  @override
  String get copyPathAction => 'Kopiera sökväg';

  @override
  String get pendingSendQueued => 'I kö (skickas vid återanslutning)';

  @override
  String get cancelPendingSend => 'Ångra';
}
