import 'package:singleman/l10n/sections/chat.dart';

// chat 命名空间 de 语言实现(术语沿用 dsh web 客户端词表;Sie-Anrede)。
class ChatDe implements ChatL10n {
  const ChatDe();

  // ── 审批/问答应答 ──
  @override
  String get approvalChannelUnavailable =>
      'Der Genehmigungskanal ist derzeit nicht verfügbar';
  @override
  String get approvalLateProcessed =>
      'Diese Genehmigung wurde bereits verarbeitet (Antwort zu spät)';
  @override
  String get approvalRejectedFormat =>
      'Genehmigungsantwort abgelehnt: fehlerhaftes Antwortformat';
  @override
  String approvalSendFailed(Object error) =>
      'Senden der Genehmigungsantwort fehlgeschlagen: $error';
  @override
  String get questionChannelUnavailable =>
      'Der Interaktionskanal ist nicht verfügbar';
  @override
  String answerIncomplete(String detail) => 'Antwort unvollständig: $detail';
  @override
  String get questionLateProcessed =>
      'Diese Frage wurde bereits bearbeitet (Antwort zu spät)';
  @override
  String get answerRejectedFormat =>
      'Antwort abgelehnt: fehlerhaftes Antwortformat';
  @override
  String answerSendFailed(Object error) =>
      'Senden der Antwort fehlgeschlagen: $error';
  @override
  String get queueRemoveFailed =>
      'Entfernen fehlgeschlagen: Diese Nachricht wurde möglicherweise bereits gesendet';
  @override
  String get steerApplyFailed =>
      'Einschieben fehlgeschlagen: Diese Nachricht wurde möglicherweise bereits gesendet';
  @override
  String get imagesNotSupported =>
      'Diese Verbindung unterstützt das Senden von Bildern nicht';

  // ── 侧栏与标题栏动作 ──
  @override
  String get settingsTooltip => 'Einstellungen';
  @override
  String get newSessionTooltip => 'Neue Sitzung';
  @override
  String get sessionListTooltip => 'Sitzungsliste';
  @override
  String get expandSidebarTooltip => 'Seitenleiste öffnen';
  @override
  String get collapseSidebarTooltip => 'Seitenleiste einklappen';
  @override
  String get newSessionHereTooltip =>
      'Neue Sitzung (im aktuellen Arbeitsbereich)';
  @override
  String get newWorkspaceTooltip => 'Neuer Arbeitsbereich';
  @override
  String get selectSessionFirst => 'Bitte zuerst eine Sitzung auswählen';
  @override
  String get searchHint => 'Sitzungen oder Arbeitsbereiche durchsuchen';
  @override
  String get closeSearchTooltip => 'Suche schließen';
  @override
  String get addWorkspaceTooltip => 'Arbeitsbereich hinzufügen';
  @override
  String orderModeTooltip(String modeLabel) => 'Sortierung: $modeLabel';
  @override
  String groupModeTooltip(String modeLabel) => 'Gruppierung: $modeLabel';

  // ── 远端内容搜索状态行 ──
  @override
  String get searchingStatus => 'Wird gesucht…';
  @override
  String get remoteSearchUnavailable =>
      'Inhaltssuche nicht verfügbar; es werden nur Titel-Treffer angezeigt';
  @override
  String searchResultLimit(int count) =>
      'Nur die ersten $count Treffer werden angezeigt';

  // ── 连接状态横幅与徽标 ──
  @override
  String disconnectReason(String reason) => 'Getrennt: $reason';
  @override
  String get connectionDownNotice =>
      'Verbindung unterbrochen. Entwurf gespeichert; nach dem Wiederherstellen erneut senden';
  @override
  String get connectionConnectingNotice =>
      'Verbindung zum Host wird aufgebaut; der Entwurf bleibt bearbeitbar';
  @override
  String get reconnectNow => 'Jetzt neu verbinden';
  @override
  String get phaseConnected => 'Verbunden';
  @override
  String get phaseConnecting => 'Verbinden';
  @override
  String get phaseDisconnected => 'Getrennt · neue Verbindung läuft';
  @override
  String connectedGeneration(int generation) =>
      'Verbunden · Verbindungsgeneration $generation';

  // ── 历史装载与会话分叉错误 ──
  @override
  String get historyLoadFailedTitle =>
      'Der Verlauf kann gerade nicht geladen werden';
  @override
  String get reloadAction => 'Neu laden';
  @override
  String historyLoadFailed(Object error) =>
      'Verlauf konnte nicht geladen werden: $error';
  @override
  String get historyLoadFailedPrefix => 'Verlauf konnte nicht geladen werden:';
  @override
  String forkFailed(Object error) => 'Abspalten fehlgeschlagen: $error';

  // ── 会话行菜单与重命名对话框 ──
  @override
  String get renameAction => 'Umbenennen';
  @override
  String get forkHereAction => 'Hier abspalten';
  @override
  String get exportZipAction => 'ZIP exportieren';
  @override
  String get renameSessionTitle => 'Sitzung umbenennen';
  @override
  String get newTitleHint => 'Neuer Titel';
  @override
  String get cancelAction => 'Abbrechen';
  @override
  String get confirmAction => 'OK';
  @override
  String get closeAction => 'Schließen';
  @override
  String get saveAction => 'Speichern';
  @override
  String get retryAction => 'Wiederholen';
  @override
  String get brandSubtitle => 'KI-Arbeitsplatz';

  // ── 主机切换 ──
  @override
  String get switchHostTooltip => 'Host wechseln';
  @override
  String get addHostPairAction => 'Host hinzufügen (koppeln)';

  // ── 空态引导 ──
  @override
  String get emptyHeroImageLabel => 'Illustration des DshAPP-Arbeitsplatzes';
  @override
  String get readyToStartTitle => 'Bereit loszulegen?';
  @override
  String get emptyConversationGuide =>
      'Wählen Sie eine Sitzung oder erstellen Sie im Seitenmenü eine neue.\n'
      'Beschreiben Sie ein Ziel, fügen Sie Code ein oder verwenden Sie einen /-Befehl.';
  @override
  String get hintPillCode => 'Code-Zusammenarbeit';
  @override
  String get hintPillIdeas => 'Ideen ordnen';
  @override
  String get hintPillTasks => 'Aufgaben ausführen';
  @override
  String get emptyConversationFooter =>
      'Wählen oder erstellen Sie eine Sitzung, um zu chatten';
  @override
  String get noMatchingSessions => 'Keine passenden Sitzungen';
  @override
  String get tryAnotherKeyword => 'Versuchen Sie andere Stichwörter';
  @override
  String get noSessionsYet => 'Noch keine Sitzungen';
  @override
  String get startWithPlusHint =>
      'Tippen Sie auf + neben einem Arbeitsbereich, um eine Unterhaltung zu starten';

  // ── 工作区/工作模式/访问模式选择 ──
  @override
  String get ungroupedLabel => 'Nicht gruppiert';
  @override
  String get switchWorkspaceTitle => 'Arbeitsbereich wechseln';
  @override
  String get workModeSheetTitle => 'Arbeitsmodus';
  @override
  String get switchingNow => 'Wechselt gerade';
  @override
  String get noWorkModesAvailable => 'Dieser Host bietet keine Arbeitsmodi an';
  @override
  String get defaultLabel => 'Standard';
  @override
  String get standardModeLabel => 'Standard';
  @override
  String get modelCommandDescription => 'Das Modell für diese Sitzung wechseln';
  @override
  String presetCatalogLoadFailed(String detail) =>
      'Preset-Katalog konnte nicht geladen werden: $detail';
  @override
  String workModeSwitchFailed(Object error) => 'Wechsel fehlgeschlagen: $error';
  @override
  String accessSwitchFailed(Object error) => 'Wechsel fehlgeschlagen: $error';
  @override
  String get accessModeSheetTitle => 'Zugriffsmodus';
  @override
  String get permissionReadOnly => 'Schreibgeschützt';
  @override
  String get permissionWorkspaceWrite => 'Arbeitsbereich schreiben';
  @override
  String get permissionFullAccess => 'Vollzugriff';
  @override
  String get confirmFullAccessTitle => 'Vollzugriff aktivieren?';
  @override
  String get fullAccessWarningBody =>
      '„Vollzugriff“ (danger-full-access) räumt Werkzeugen uneingeschränkte '
      'Dateisystem- und Befehlsausführungsrechte ein.';
  @override
  String get riskAcceptContinue => 'Ich habe das Risiko verstanden, fortfahren';

  // ── goal 面板 dock 与标题栏 ──
  @override
  String get createGoalTitle => 'Neues Ziel';
  @override
  String get editGoalTitle => 'Ziel bearbeiten';
  @override
  String get objectiveHint => 'Zielbeschreibung';
  @override
  String goalOperationFailed(Object error) =>
      'Zielaktion fehlgeschlagen: $error';
  @override
  String get trajectoryTooltip => 'Trajektorie';
  @override
  String get dismissErrorTooltip => 'Fehlermeldung ausblenden';
  @override
  String commandDirectoryNotReady(String name) =>
      'Befehlskatalog noch nicht bereit; /$name kann noch nicht aufgelöst werden, bitte gleich erneut versuchen';
  @override
  String commandExecuteFailed(Object error) => 'Befehl fehlgeschlagen: $error';

  // ── composer ──
  @override
  String get composerPlaceholder => 'Nachricht schreiben';
  @override
  String sendFailedFallback(Object error) => 'Senden fehlgeschlagen: $error';
  @override
  String get commandsTooltip => 'Befehle';
  @override
  String get addImageTooltip => 'Bilder hinzufügen';
  @override
  String get modelChipPlaceholder => 'Modell';
  @override
  String get sendLabel => 'Senden';
  @override
  String get stopLabel => 'Stopp';

  // ── 节点流公共控件 ──
  @override
  String get scrollToBottomTooltip => 'Nach unten scrollen';
  @override
  String get loadEarlierLabel => 'Ältere laden';
  @override
  String get loadingEarlierLabel => 'Wird geladen…';

  // ── 用户/助手气泡 ──
  @override
  String get steeringBadge => 'Eingeschoben';
  @override
  String get copyMessageTooltip => 'Nachricht kopieren';
  @override
  String get generatingBadge => 'Wird generiert';
  @override
  String get copiedTooltip => 'Kopiert';
  @override
  String get copyFullTextTooltip => 'Gesamten Text kopieren';
  @override
  String get forkFromHereTooltip => 'Ab hier eine neue Sitzung abspalten';

  // ── think 折叠块 ──
  @override
  String get thinkingTitle => 'Denkprozess';
  @override
  String get thinkingEllipsis => 'Denkt…';
  @override
  String get thinkingBadge => 'Denkt';
  @override
  String thinkTruncatedSuffix(int total) =>
      '…(gekürzt von insgesamt $total Zeichen)';
  @override
  String get thinkFullTextTitle => 'Vollständiger Denktext';
  @override
  String get viewFullThinkingLabel => 'Vollständiges Denken anzeigen';

  // ── Prozessgruppen-Karte & Turn-Steuerung (Arbeitsschritt-Anzeige) ──
  @override
  String get processKindThinking => 'Nachdenken';

  @override
  String get processSummarySeparator => ', ';

  @override
  String processStepsCount(int count) =>
      count == 1 ? '1 Schritt' : '$count Schritte';

  @override
  String turnCompletedTook(String duration) => 'Abgeschlossen in $duration';

  @override
  String get turnCompletedLabel => 'Abgeschlossen';

  @override
  String get turnStoppedLabel => 'Angehalten';

  @override
  String get turnFailedLabel => 'Fehlgeschlagen';

  @override
  String turnDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds ~/ 60) % 60;
    final s = seconds % 60;
    final parts = <String>[
      if (h > 0) '$h Std.',
      if (seconds >= 60) '$m Min.',
      '$s Sek.',
    ];
    return parts.join(' ');
  }

  // ── 工具卡 ──
  @override
  String toolErrorLine(Object error) => 'Fehler: $error';
  @override
  String get toolInputLabel => 'Eingabe';
  @override
  String get toolOutputLabel => 'Ausgabe';
  @override
  String get clipboardCopiedToast => 'In die Zwischenablage kopiert';
  @override
  String get copyButtonLabel => 'Kopieren';
  @override
  String get viewFullscreenButtonLabel => 'Vollbild ansehen';
  @override
  String get copyAllTooltip => 'Alles kopieren';
  @override
  String get fullscreenCloseTooltip => 'Schließen';
  @override
  String toolHeaderLine(String toolName) => 'Werkzeug: $toolName';
  @override
  String callIdLine(String callId) => 'Aufruf-ID: $callId';
  @override
  String toolInputBlock(String input) => '\nEingabe:\n$input';
  @override
  String toolOutputBlock(String output) => '\nAusgabe:\n$output';
  @override
  String toolErrorBlock(String error) => '\nFehler:\n$error';
  @override
  String displayTruncatedSuffix(int total) =>
      '…(gekürzt von insgesamt $total Zeichen — im Vollbild sieht man alles)';
  @override
  String get statusRunning => 'Läuft';
  @override
  String get statusSuccess => 'Erfolgreich';
  @override
  String get statusFailed => 'Fehlgeschlagen';
  @override
  String get statusInterrupted => 'Unterbrochen';
  @override
  String get toolNameTerminal => 'Terminal-Befehl';
  @override
  String get toolNameReadFile => 'Datei lesen';
  @override
  String get toolNameWriteFile => 'Datei schreiben';
  @override
  String get toolNameEditFile => 'Datei bearbeiten';
  @override
  String get toolNameFindFiles => 'Dateien suchen';
  @override
  String get toolNameSearchContent => 'Inhalt durchsuchen';
  @override
  String get toolNameUpdateTodos => 'Todo-Liste aktualisieren';
  @override
  String get toolNameWebSearch => 'Websuche';
  @override
  String get toolNameRunCode => 'Code ausführen';
  @override
  String get toolNameAskUser => 'Rückfrage an Sie';
  @override
  String get toolNameManageGoals => 'Zielverwaltung';
  @override
  String get toolNameInvokeSkill => 'Skill-Aufruf';
  @override
  String get toolNameWorkflowCard => 'Workflow';
  @override
  String get toolNameSubagent => 'Subagent';
  @override
  String get codeCopyTooltip => 'Code kopieren';

  // ── todo 快照卡 ──
  @override
  String todoAllDone(int total) =>
      'Plan vollständig erledigt ($total Einträge)';
  @override
  String todoProgress(int total, int done) =>
      'Plan: $total Einträge · erledigt: $done';

  // ── 压缩检查点行 ──
  @override
  String get compactionStartLabel => 'Kompaktierung gestartet';
  @override
  String get compactionEndLabel => 'Kompaktierung beendet';
  @override
  String get compactionSummaryLabel => 'Kompaktierungszusammenfassung';
  @override
  String get compactionPruneLabel => 'Kompaktierungsbereinigung';
  @override
  String get compactionGenericLabel => 'Kompaktierung';
  @override
  String compactionMessagesDetail(int count) =>
      '$count Nachrichten kompaktiert';

  // ── 重试/错误内联细行 ──
  @override
  String retryAttemptRange(int attempt, int maxRetries) =>
      '(Versuch $attempt/$maxRetries)';
  @override
  String retryAttemptSingle(int attempt) => '(Versuch $attempt)';
  @override
  String retryTitle(String attemptSuffix) =>
      attemptSuffix.isEmpty ? 'Wiederholung' : 'Wiederholung $attemptSuffix';

  // ── 注入上下文行 ──
  @override
  String get contextRecallLabel => 'Kontextabruf';
  @override
  String get contextInjectLabel => 'Kontext-Injektion';

  // ── 命令卡 ──
  @override
  String get commandCardTitle => 'Befehl';
  @override
  String get commandRunningStatus => 'Wird ausgeführt…';

  // ── workflow 运行卡 ──
  @override
  String get workflowCompletedStatus => 'Abgeschlossen';
  @override
  String get workflowCancelledStatus => 'Abgebrochen';
  @override
  String get workflowInterruptedStatus => 'Unterbrochen';
  @override
  String get workflowMemberDone => 'Fertig';
  @override
  String get workflowMemberCancelled => 'Abgebrochen';
  @override
  String workflowTitled(String name) => 'Workflow · $name';
  @override
  String get workflowDefaultPhase => 'Standardphase';
  @override
  String workflowPhaseHeader(String phase) => 'Phase $phase';
  @override
  String unknownEventLine(String type) => 'Unbekanntes Ereignis: $type';

  // ── 消息反馈(feedback) ──
  @override
  String get feedbackLoadFailed => 'Feedback konnte nicht geladen werden';
  @override
  String noteTooLarge(int limit) =>
      'Notiz zu lang (Limit $limit Zeichen, note-too-large)';
  @override
  String get ratingFailed => 'Bewertung fehlgeschlagen';
  @override
  String get ratingWithdrawFailed =>
      'Bewertung konnte nicht zurückgenommen werden';
  @override
  String get rateBeforeNoteError =>
      'Bitte erst 👍/👎 bewerten, dann die Notiz speichern';
  @override
  String get helpfulTooltip => 'Hilfreich';
  @override
  String get notHelpfulTooltip => 'Nicht hilfreich';
  @override
  String get noteTooltip => 'Notiz';
  @override
  String get feedbackNoteSheetTitle => 'Feedback-Notiz zur Nachricht';
  @override
  String get currentRatingPositive => 'Aktuelle Bewertung: 👍 Hilfreich';
  @override
  String get currentRatingNegative => 'Aktuelle Bewertung: 👎 Nicht hilfreich';
  @override
  String get noteFieldHint => 'Ergänzende Notiz (optional)';

  // ── goal 面板与技能菜单 ──
  @override
  String get goalPhaseActive => 'Läuft';
  @override
  String get goalPhasePaused => 'Pausiert';
  @override
  String get goalPhaseBlocked => 'Blockiert';
  @override
  String get goalPhaseComplete => 'Abgeschlossen';
  @override
  String get goalPanelTitle => 'Ziel';
  @override
  String goalRoundsStarted(int rounds) =>
      rounds == 1 ? '1 Runde gestartet' : '$rounds Runden gestartet';
  @override
  String get goalEditChip => 'Bearbeiten';
  @override
  String get goalPauseChip => 'Pause';
  @override
  String get goalResumeChip => 'Fortsetzen';
  @override
  String get goalCompleteChip => 'Abschließen';
  @override
  String get skillSheetHeader =>
      'Skills (/name wird als normaler Prompt gesendet)';
  @override
  String skillCatalogLoadFailed(Object error) => 'Laden fehlgeschlagen: $error';

  // ── 图片附件视图与灯箱 ──
  @override
  String get viewFullImageSemantics => 'Bild in voller Größe ansehen';
  @override
  String viewImageSemantics(int index) => 'Bild $index ansehen';
  @override
  String get closePreviewSemantics => 'Schließen';
  @override
  String get imageRetryTapSemantics =>
      'Bild konnte nicht geladen werden; zum Wiederholen tippen';
  @override
  String get retryLoadTooltip => 'Laden wiederholen';

  // ── 会话行状态点 ──
  @override
  String get sessionDotIdle => 'Sitzungsstatus: inaktiv';
  @override
  String get sessionDotRunning => 'Sitzungsstatus: läuft';
  @override
  String get sessionDotUnread => 'Sitzungsstatus: ungelesene Nachrichten';
  @override
  String get sessionDotNeedsInput => 'Sitzungsstatus: wartet auf Eingabe';
  @override
  String get sessionDotError => 'Sitzungsstatus: Fehler';

  // ── markdown 内嵌图 ──
  @override
  String get markdownImageRetryPrompt =>
      'Bild konnte nicht geladen werden; zum Wiederholen tippen';
  @override
  String get imageAltPlaceholder => '[Bild]';

  // ── 链接外开 ──
  @override
  String get unsupportedLinkMessage =>
      'Diese Art von Link lässt sich nicht öffnen';
  @override
  String get linkCopiedFallback =>
      'Link konnte nicht geöffnet werden; Adresse kopiert';

  // ── 文件查看器 ──
  @override
  String fileLoadFailed(Object error) =>
      'Datei konnte nicht geladen werden: $error';
  @override
  String get fileEmptyLabel => 'Leere Datei';
  @override
  String get fileCopyTooltip => 'Alles kopieren';
  @override
  String get fileCopiedToast => 'Dateiinhalt kopiert';
  @override
  String get fileReloadTooltip => 'Neu laden';
  @override
  String get fileLoadEarlier => 'Ältere laden';
  @override
  String get fileLoadMore => 'Mehr laden';
  @override
  String get fileEofLabel => 'Ende der Datei';

  // ── 图片拾取 ──
  @override
  String imagePickerOpenFailed(Object error) =>
      'Bildauswahl ließ sich nicht öffnen: $error';

  // ── 草稿图缩略图栏 ──
  @override
  String get previewImageSemantics => 'Bildvorschau';

  // ── 产出文件行 ──
  @override
  String deliverablesMore(int more) =>
      more == 1 ? '+ 1 Datei' : '+ $more Dateien';
  // ── 一次性操作失败兜底(网络断开时的用户可见反馈)──
  @override
  String actionFailed(Object error) => 'Vorgang fehlgeschlagen: $error';

  @override
  String loadOlderFailed(Object error) =>
      'Frühere Nachrichten konnten nicht geladen werden: $error';

  // ── 多选复制 ──
  @override
  String get selectMessagesTooltip => 'Nachrichten auswählen';
  @override
  String selectedCount(int count) => '$count ausgewählt';
  @override
  String get copySelectedTooltip => 'Auswahl kopieren';
  @override
  String copySelectedDone(int count) =>
      count == 1 ? '1 Nachricht kopiert' : '$count Nachrichten kopiert';
  @override
  String get copySelectedEmpty => 'Keine Inhalte zum Kopieren';
  @override
  String get cancelSelectionTooltip => 'Auswahl beenden';

  // ── 会话标题栏 ──
  @override
  String get sessionActionsTooltip => 'Weitere Aktionen';

  // ── 上下文占用环 ──
  @override
  String contextUsedSemantics(int percent) => 'Kontext zu $percent% belegt';
  @override
  String get contextDetailTitle => 'Kontextbelegung';
  @override
  String get contextSystemLabel => 'System-Prompt';
  @override
  String get contextToolsLabel => 'Werkzeuge';
  @override
  String get contextMessagesLabel => 'Nachrichten';
  @override
  String contextFigures(String used, String total) => '~$used / $total';

  @override
  String get connectionHostOfflineNotice => "Host ist offline (Computer schläft ggf. oder dsh web ist gestoppt), erneuter Versuch";

  @override
  String get connectionNetworkUnreachableNotice => "Gateway nicht erreichbar; bitte Netzwerkverbindung prüfen";

  @override
  String get connectionDirectUnreachableNotice => "Direkte LAN-Verbindung abgelaufen; WLAN oder Tailscale prüfen";

  @override
  String get connectionLocalPluginMissingNotice => "Lokales DSH benötigt das Plugin dsh-mobile zum Verbinden";

  @override
  String get copyCommandAction => "Befehl kopieren";

  @override
  String exportSucceeded(String path) => 'Exportiert nach $path';

  @override
  String get copyPathAction => 'Pfad kopieren';

  @override
  String get pendingSendQueued => 'In Warteschlange (wird bei Verbindung gesendet)';

  @override
  String get cancelPendingSend => 'Rückgängig';
}
