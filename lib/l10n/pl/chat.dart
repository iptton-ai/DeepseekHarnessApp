import 'package:singleman/l10n/sections/chat.dart';

// chat 命名空间波兰语(pl)实现;引号 „ ”,复数 jeden/dwa-cztery (bez
// 12-14)/pięć+ 经本地 [_p] 在方法体内分支。

/// Polskie formy liczby: jeden (1) / dwa-cztery (2-4, bez 12-14) / pięć+.
String _p(int n, String one, String few, String many) {
  if (n == 1) return one;
  final m10 = n % 10;
  final m100 = n % 100;
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return few;
  return many;
}

class ChatPl implements ChatL10n {
  const ChatPl();

  // ── 审批/问答应答 ──
  @override
  String get approvalChannelUnavailable =>
      'Kanał zatwierdzania jest obecnie niedostępny';
  @override
  String get approvalLateProcessed =>
      'To żądanie zatwierdzenia zostało już obsłużone '
      '(odpowiedź nadeszła za późno)';
  @override
  String get approvalRejectedFormat =>
      'Odpowiedź na zatwierdzenie odrzucona: nieprawidłowy format odpowiedzi';
  @override
  String approvalSendFailed(Object error) =>
      'Nie udało się wysłać odpowiedzi na zatwierdzenie: $error';
  @override
  String get questionChannelUnavailable => 'Kanał interakcji jest niedostępny';
  @override
  String answerIncomplete(String detail) => 'Odpowiedź niekompletna: $detail';
  @override
  String get questionLateProcessed =>
      'To pytanie zostało już obsłużone (odpowiedź nadeszła za późno)';
  @override
  String get answerRejectedFormat =>
      'Odpowiedź odrzucona: nieprawidłowy format odpowiedzi';
  @override
  String answerSendFailed(Object error) =>
      'Nie udało się wysłać odpowiedzi: $error';
  @override
  String get queueRemoveFailed =>
      'Nie udało się usunąć: ta wiadomość może już być wysyłana';
  @override
  String get steerApplyFailed =>
      'Nie udało się wtrącić: ta wiadomość może już być wysyłana';
  @override
  String get imagesNotSupported =>
      'Bieżące połączenie nie obsługuje wysyłania obrazów';

  // ── 侧栏与标题栏动作 ──
  @override
  String get settingsTooltip => 'Ustawienia';
  @override
  String get newSessionTooltip => 'Nowa sesja';
  @override
  String get sessionListTooltip => 'Lista sesji';
  @override
  String get expandSidebarTooltip => 'Rozwiń panel boczny';
  @override
  String get collapseSidebarTooltip => 'Zwiń panel boczny';
  @override
  String get newSessionHereTooltip =>
      'Nowa sesja (w bieżącym obszarze roboczym)';
  @override
  String get newWorkspaceTooltip => 'Nowy obszar roboczy';
  @override
  String get selectSessionFirst => 'Najpierw wybierz sesję';
  @override
  String get searchHint => 'Szukaj sesji lub obszarów roboczych';
  @override
  String get closeSearchTooltip => 'Zamknij wyszukiwanie';
  @override
  String get addWorkspaceTooltip => 'Dodaj obszar roboczy';
  @override
  String orderModeTooltip(String modeLabel) => 'Sortowanie: $modeLabel';
  @override
  String groupModeTooltip(String modeLabel) => 'Grupowanie: $modeLabel';

  // ── 远端内容搜索状态行 ──
  @override
  String get searchingStatus => 'Wyszukiwanie…';
  @override
  String get remoteSearchUnavailable =>
      'Wyszukiwanie w treści niedostępne; pokazano dopasowania tylko w tytułach';
  @override
  String searchResultLimit(int count) {
    if (count == 1) return 'Pokazano tylko pierwszy wynik';
    return 'Pokazano pierwsze $count ${_p(count, 'wynik', 'wyniki', 'wyników')}';
  }

  // ── 连接状态横幅与徽标 ──
  @override
  String disconnectReason(String reason) => 'Przyczyna rozłączenia: $reason';
  @override
  String get connectionDownNotice =>
      'Połączenie przerwane. Szkic został zapisany; po wznowieniu połączenia '
      'wyślij go ponownie';
  @override
  String get connectionConnectingNotice =>
      'Łączenie z hostem; szkic można dalej edytować';
  @override
  String get reconnectNow => 'Połącz ponownie';
  @override
  String get phaseConnected => 'Połączono';
  @override
  String get phaseConnecting => 'Łączenie';
  @override
  String get phaseDisconnected => 'Rozłączono · ponawianie';
  @override
  String connectedGeneration(int generation) =>
      'Połączono · generacja połączenia $generation';

  // ── 历史装载与会话分叉错误 ──
  @override
  String get historyLoadFailedTitle =>
      'Nie udało się teraz wczytać historii wiadomości';
  @override
  String get reloadAction => 'Wczytaj ponownie';
  @override
  String historyLoadFailed(Object error) =>
      'Nie udało się wczytać historii: $error';
  @override
  String get historyLoadFailedPrefix => 'Nie udało się wczytać historii:';
  @override
  String forkFailed(Object error) =>
      'Nie udało się utworzyć rozwidlenia: $error';

  // ── 会话行菜单与重命名对话框 ──
  @override
  String get renameAction => 'Zmień nazwę';
  @override
  String get forkHereAction => 'Rozwidlij tutaj';
  @override
  String get exportZipAction => 'Eksportuj ZIP';
  @override
  String get renameSessionTitle => 'Zmień nazwę sesji';
  @override
  String get newTitleHint => 'Nowy tytuł';
  @override
  String get cancelAction => 'Anuluj';
  @override
  String get confirmAction => 'OK';
  @override
  String get closeAction => 'Zamknij';
  @override
  String get saveAction => 'Zapisz';
  @override
  String get retryAction => 'Ponów';
  @override
  String get brandSubtitle => 'Środowisko pracy AI';

  // ── 主机切换 ──
  @override
  String get switchHostTooltip => 'Przełącz hosta';
  @override
  String get addHostPairAction => 'Dodaj hosta (parowanie)';

  // ── 空态引导 ──
  @override
  String get emptyHeroImageLabel =>
      'Ilustracja inteligentnego środowiska pracy DshAPP';
  @override
  String get readyToStartTitle => 'Gotowi do startu?';
  @override
  String get emptyConversationGuide =>
      'Wybierz sesję albo utwórz ją w panelu bocznym.\n'
      'Opisz cel, wklej kod albo wpisz polecenie zaczynające się od „/”.';
  @override
  String get hintPillCode => 'Praca nad kodem';
  @override
  String get hintPillIdeas => 'Porządkowanie pomysłów';
  @override
  String get hintPillTasks => 'Wykonywanie zadań';
  @override
  String get emptyConversationFooter =>
      'Wybierz lub utwórz sesję, aby rozpocząć rozmowę';
  @override
  String get noMatchingSessions => 'Brak pasujących sesji';
  @override
  String get tryAnotherKeyword => 'Spróbuj innych słów kluczowych';
  @override
  String get noSessionsYet => 'Nie ma jeszcze sesji';
  @override
  String get startWithPlusHint =>
      'Naciśnij + obok obszaru roboczego, aby rozpocząć nową rozmowę';

  // ── 工作区/工作模式/访问模式选择 ──
  @override
  String get ungroupedLabel => 'Bez grupy';
  @override
  String get switchWorkspaceTitle => 'Przełączanie obszaru roboczego';
  @override
  String get workModeSheetTitle => 'Tryb pracy';
  @override
  String get switchingNow => 'Przełączanie…';
  @override
  String get noWorkModesAvailable => 'Ten host nie ma dostępnych trybów pracy';
  @override
  String get defaultLabel => 'Domyślny';
  @override
  String get standardModeLabel => 'Standardowy';
  @override
  String get modelCommandDescription => 'Przełącz model tej sesji';
  @override
  String presetCatalogLoadFailed(String detail) =>
      'Nie udało się wczytać katalogu presetów: $detail';
  @override
  String workModeSwitchFailed(Object error) =>
      'Nie udało się przełączyć: $error';
  @override
  String accessSwitchFailed(Object error) => 'Nie udało się przełączyć: $error';
  @override
  String get accessModeSheetTitle => 'Tryb dostępu';
  @override
  String get permissionReadOnly => 'Tylko odczyt';
  @override
  String get permissionWorkspaceWrite => 'Zapis w obszarze roboczym';
  @override
  String get permissionFullAccess => 'Pełny dostęp';
  @override
  String get confirmFullAccessTitle => 'Włączyć pełny dostęp?';
  @override
  String get fullAccessWarningBody =>
      '„Pełny dostęp” (danger-full-access) daje narzędziom nieograniczony '
      'dostęp do systemu plików i wykonywania poleceń.';
  @override
  String get riskAcceptContinue => 'Rozumiem ryzyko, kontynuuj';

  // ── goal 面板 dock 与标题栏 ──
  @override
  String get createGoalTitle => 'Nowy cel';
  @override
  String get editGoalTitle => 'Edytuj cel';
  @override
  String get objectiveHint => 'Opis celu';
  @override
  String goalOperationFailed(Object error) =>
      'Nie udało się wykonać operacji na celu: $error';
  @override
  String get trajectoryTooltip => 'Trajektoria';
  @override
  String get dismissErrorTooltip => 'Ukryj błąd';
  @override
  String commandDirectoryNotReady(String name) =>
      'Katalog poleceń nie jest jeszcze gotowy; /$name nie da się na razie '
      'rozpoznać, spróbuj ponownie za chwilę';
  @override
  String commandExecuteFailed(Object error) =>
      'Nie udało się wykonać polecenia: $error';

  // ── composer ──
  @override
  String get composerPlaceholder => 'Wpisz wiadomość';
  @override
  String sendFailedFallback(Object error) => 'Nie udało się wysłać: $error';
  @override
  String get commandsTooltip => 'Polecenia';
  @override
  String get addImageTooltip => 'Dodaj obrazy';
  @override
  String get modelChipPlaceholder => 'Model';
  @override
  String get sendLabel => 'Wyślij';
  @override
  String get stopLabel => 'Zatrzymaj';

  // ── 节点流公共控件 ──
  @override
  String get scrollToBottomTooltip => 'Przewiń w dół';
  @override
  String get loadEarlierLabel => 'Wczytaj wcześniejsze';
  @override
  String get loadingEarlierLabel => 'Wczytywanie…';

  // ── 用户/助手气泡 ──
  @override
  String get steeringBadge => 'Wtrącenie';
  @override
  String get copyMessageTooltip => 'Kopiuj wiadomość';
  @override
  String get generatingBadge => 'Generowanie…';
  @override
  String get copiedTooltip => 'Skopiowano';
  @override
  String get copyFullTextTooltip => 'Kopiuj cały tekst';
  @override
  String get forkFromHereTooltip => 'Rozwidlij nową sesję stąd';

  // ── think 折叠块 ──
  @override
  String get thinkingTitle => 'Proces myślenia';
  @override
  String get thinkingEllipsis => 'Myśli…';
  @override
  String get thinkingBadge => 'Myśli';
  @override
  String thinkTruncatedSuffix(int total) =>
      '…(skrócono, łącznie $total ${_p(total, 'znak', 'znaki', 'znaków')})';
  @override
  String get thinkFullTextTitle => 'Pełny tekst myślenia';
  @override
  String get viewFullThinkingLabel => 'Pokaż myślenie w całości';

  // ── karta grupy procesu i sterowanie tury (widok kroków pracy) ──
  @override
  String get processKindThinking => 'Analiza';

  @override
  String get processSummarySeparator => ', ';

  @override
  String processStepsCount(int count) =>
      '$count ${_p(count, 'krok', 'kroki', 'kroków')}';

  @override
  String turnCompletedTook(String duration) => 'Ukończono w $duration';

  @override
  String get turnCompletedLabel => 'Ukończono';

  @override
  String get turnStoppedLabel => 'Zatrzymano';

  @override
  String get turnFailedLabel => 'Nie powiodło się';

  @override
  String turnDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds ~/ 60) % 60;
    final s = seconds % 60;
    final parts = <String>[
      if (h > 0) '$h godz.',
      if (seconds >= 60) '$m min',
      '$s s',
    ];
    return parts.join(' ');
  }

  // ── 工具卡 ──
  @override
  String toolErrorLine(Object error) => 'Błąd: $error';
  @override
  String get toolInputLabel => 'Wejście';
  @override
  String get toolOutputLabel => 'Wyjście';
  @override
  String get clipboardCopiedToast => 'Skopiowano do schowka';
  @override
  String get copyButtonLabel => 'Kopiuj';
  @override
  String get viewFullscreenButtonLabel => 'Na pełnym ekranie';
  @override
  String get copyAllTooltip => 'Kopiuj wszystko';
  @override
  String get fullscreenCloseTooltip => 'Zamknij';
  @override
  String toolHeaderLine(String toolName) => 'Narzędzie: $toolName';
  @override
  String callIdLine(String callId) => 'Identyfikator wywołania: $callId';
  @override
  String toolInputBlock(String input) => '\nWejście:\n$input';
  @override
  String toolOutputBlock(String output) => '\nWyjście:\n$output';
  @override
  String toolErrorBlock(String error) => '\nBłąd:\n$error';
  @override
  String displayTruncatedSuffix(int total) =>
      '…(skrócono, łącznie $total ${_p(total, 'znak', 'znaki', 'znaków')}'
      ' — reszta na pełnym ekranie)';
  @override
  String get statusRunning => 'W toku';
  @override
  String get statusSuccess => 'Sukces';
  @override
  String get statusFailed => 'Niepowodzenie';
  @override
  String get statusInterrupted => 'Przerwano';
  @override
  String get toolNameTerminal => 'Polecenie terminala';
  @override
  String get toolNameReadFile => 'Odczyt pliku';
  @override
  String get toolNameWriteFile => 'Zapis pliku';
  @override
  String get toolNameEditFile => 'Edycja pliku';
  @override
  String get toolNameFindFiles => 'Wyszukiwanie plików po nazwie';
  @override
  String get toolNameSearchContent => 'Wyszukiwanie w treści';
  @override
  String get toolNameUpdateTodos => 'Aktualizacja listy zadań';
  @override
  String get toolNameWebSearch => 'Wyszukiwanie w internecie';
  @override
  String get toolNameRunCode => 'Uruchamianie kodu';
  @override
  String get toolNameAskUser => 'Pytanie do Ciebie';
  @override
  String get toolNameManageGoals => 'Zarządzanie celami';
  @override
  String get toolNameInvokeSkill => 'Wywołanie umiejętności';
  @override
  String get toolNameWorkflowCard => 'Przepływ pracy';
  @override
  String get toolNameSubagent => 'Podagent';
  @override
  String get codeCopyTooltip => 'Kopiuj kod';

  // ── todo 快照卡 ──
  @override
  String todoAllDone(int total) =>
      'Plan w pełni ukończony ($total ${_p(total, 'punkt', 'punkty', 'punktów')})';
  @override
  String todoProgress(int total, int done) =>
      'Plan: $total ${_p(total, 'punkt', 'punkty', 'punktów')} · '
      'ukończono $done';

  // ── 压缩检查点行 ──
  @override
  String get compactionStartLabel => 'Początek kompresji';
  @override
  String get compactionEndLabel => 'Zakończenie kompresji';
  @override
  String get compactionSummaryLabel => 'Podsumowanie kompresji';
  @override
  String get compactionPruneLabel => 'Czyszczenie przy kompresji';
  @override
  String get compactionGenericLabel => 'Kompresja';
  @override
  String compactionMessagesDetail(int count) =>
      'Skompresowano $count '
      '${_p(count, 'wiadomość', 'wiadomości', 'wiadomości')}';

  // ── 重试/错误内联细行 ──
  @override
  String retryAttemptRange(int attempt, int maxRetries) =>
      '(próba $attempt z $maxRetries)';
  @override
  String retryAttemptSingle(int attempt) => '(próba $attempt)';
  @override
  String retryTitle(String attemptSuffix) =>
      attemptSuffix.isEmpty ? 'Ponów' : 'Ponów $attemptSuffix';

  // ── 注入上下文行 ──
  @override
  String get contextRecallLabel => 'Pobranie kontekstu';
  @override
  String get contextInjectLabel => 'Wstawienie kontekstu';

  // ── 命令卡 ──
  @override
  String get commandCardTitle => 'Polecenie';
  @override
  String get commandRunningStatus => 'Wykonywanie…';

  // ── workflow 运行卡 ──
  @override
  String get workflowCompletedStatus => 'Ukończono';
  @override
  String get workflowCancelledStatus => 'Anulowano';
  @override
  String get workflowInterruptedStatus => 'Przerwano';
  @override
  String get workflowMemberDone => 'Gotowe';
  @override
  String get workflowMemberCancelled => 'Anulowano';
  @override
  String workflowTitled(String name) => 'Przepływ pracy · $name';
  @override
  String get workflowDefaultPhase => 'Etap domyślny';
  @override
  String workflowPhaseHeader(String phase) => 'Etap $phase';
  @override
  String unknownEventLine(String type) => 'Nieznane zdarzenie: $type';

  // ── 消息反馈(feedback) ──
  @override
  String get feedbackLoadFailed => 'Nie udało się wczytać opinii';
  @override
  String noteTooLarge(int limit) =>
      'Notatka jest zbyt długa (limit — $limit '
      '${_p(limit, 'znak', 'znaki', 'znaków')}, note-too-large)';
  @override
  String get ratingFailed => 'Nie udało się ocenić';
  @override
  String get ratingWithdrawFailed => 'Nie udało się cofnąć oceny';
  @override
  String get rateBeforeNoteError =>
      'Najpierw wybierz ocenę 👍/👎, a potem zapisuj notatkę';
  @override
  String get helpfulTooltip => 'Pomocne';
  @override
  String get notHelpfulTooltip => 'Niepomocne';
  @override
  String get noteTooltip => 'Notatka';
  @override
  String get feedbackNoteSheetTitle => 'Notatka do opinii o wiadomości';
  @override
  String get currentRatingPositive => 'Bieżąca ocena: 👍 pomocne';
  @override
  String get currentRatingNegative => 'Bieżąca ocena: 👎 niepomocne';
  @override
  String get noteFieldHint => 'Dodatkowa notatka (opcjonalnie)';

  // ── goal 面板与技能菜单 ──
  @override
  String get goalPhaseActive => 'Aktywny';
  @override
  String get goalPhasePaused => 'Wstrzymany';
  @override
  String get goalPhaseBlocked => 'Zablokowany';
  @override
  String get goalPhaseComplete => 'Ukończony';
  @override
  String get goalPanelTitle => 'Cel';
  @override
  String goalRoundsStarted(int rounds) =>
      'Wykonano $rounds ${_p(rounds, 'turę', 'tury', 'tur')}';
  @override
  String get goalEditChip => 'Edytuj';
  @override
  String get goalPauseChip => 'Wstrzymaj';
  @override
  String get goalResumeChip => 'Wznów';
  @override
  String get goalCompleteChip => 'Zakończ';
  @override
  String get skillSheetHeader =>
      'Umiejętności (/name trafia jako zwykły prompt)';
  @override
  String skillCatalogLoadFailed(Object error) =>
      'Nie udało się wczytać: $error';

  // ── 图片附件视图与灯箱 ──
  @override
  String get viewFullImageSemantics => 'Wyświetl cały obraz';
  @override
  String viewImageSemantics(int index) => 'Wyświetl obraz $index';
  @override
  String get closePreviewSemantics => 'Zamknij';
  @override
  String get imageRetryTapSemantics =>
      'Nie udało się wczytać obrazu; dotknij, aby ponowić';
  @override
  String get retryLoadTooltip => 'Ponów wczytywanie';

  // ── 会话行状态点 ──
  @override
  String get sessionDotIdle => 'Stan sesji: bezczynna';
  @override
  String get sessionDotRunning => 'Stan sesji: trwa';
  @override
  String get sessionDotUnread => 'Stan sesji: są nieprzeczytane';
  @override
  String get sessionDotNeedsInput => 'Stan sesji: oczekuje na wprowadzenie';
  @override
  String get sessionDotError => 'Stan sesji: błąd';

  // ── markdown 内嵌图 ──
  @override
  String get markdownImageRetryPrompt =>
      'Nie udało się wczytać obrazu; dotknij, aby ponowić';
  @override
  String get imageAltPlaceholder => '[obraz]';

  // ── 链接外开 ──
  @override
  String get unsupportedLinkMessage => 'Nie można otwierać linków tego typu';
  @override
  String get linkCopiedFallback =>
      'Nie udało się otworzyć linku; adres skopiowano';

  // ── 文件查看器 ──
  @override
  String fileLoadFailed(Object error) => 'Nie udało się wczytać pliku: $error';
  @override
  String get fileEmptyLabel => 'Pusty plik';
  @override
  String get fileCopyTooltip => 'Kopiuj całość';
  @override
  String get fileCopiedToast => 'Skopiowano zawartość pliku';
  @override
  String get fileReloadTooltip => 'Odśwież';
  @override
  String get fileLoadEarlier => 'Wczytaj wcześniejsze';
  @override
  String get fileLoadMore => 'Wczytaj więcej';
  @override
  String get fileEofLabel => 'Koniec pliku';

  // ── 图片拾取 ──
  @override
  String imagePickerOpenFailed(Object error) =>
      'Nie udało się otworzyć okna wyboru obrazów: $error';

  // ── 草稿图缩略图栏 ──
  @override
  String get previewImageSemantics => 'Podgląd obrazu';

  // ── 产出文件行 ──
  @override
  String deliverablesMore(int more) =>
      '+$more ${_p(more, 'plik', 'pliki', 'plików')}';
  // ── 一次性操作失败兜底(网络断开时的用户可见反馈)──
  @override
  String actionFailed(Object error) => 'Operacja nie powiodła się: $error';

  @override
  String loadOlderFailed(Object error) =>
      'Nie udało się wczytać wcześniejszych wiadomości: $error';

  // ── 多选复制 ──
  @override
  String get selectMessagesTooltip => 'Zaznacz wiadomości';
  @override
  String selectedCount(int count) =>
      'Zaznaczono $count ${_p(count, 'wiadomość', 'wiadomości', 'wiadomości')}';
  @override
  String get copySelectedTooltip => 'Kopiuj zaznaczone';
  @override
  String copySelectedDone(int count) =>
      'Skopiowano $count ${_p(count, 'wiadomość', 'wiadomości', 'wiadomości')}';
  @override
  String get copySelectedEmpty => 'Brak treści do skopiowania';
  @override
  String get cancelSelectionTooltip => 'Zakończ zaznaczanie';

  // ── 会话标题栏 ──
  @override
  String get sessionActionsTooltip => 'Więcej działań';

  // ── 上下文占用环 ──
  @override
  String contextUsedSemantics(int percent) => 'Kontekst zajęty w $percent%';
  @override
  String get contextDetailTitle => 'Wykorzystanie kontekstu';
  @override
  String get contextSystemLabel => 'Prompt systemowy';
  @override
  String get contextToolsLabel => 'Narzędzia';
  @override
  String get contextMessagesLabel => 'Wiadomości';
  @override
  String contextFigures(String used, String total) => '~$used / $total';

  @override
  String get connectionHostOfflineNotice => "Host jest offline (komputer może spać lub dsh web jest zatrzymany), ponawianie";

  @override
  String get connectionNetworkUnreachableNotice => "Nie można połączyć z bramką; sprawdź sieć";

  @override
  String get connectionDirectUnreachableNotice => "Przekroczono czas bezpośredniego połączenia LAN; sprawdź Wi-Fi lub Tailscale";

  @override
  String get connectionLocalPluginMissingNotice => "W lokalnym DSH brakuje wtyczki dsh-mobile; zainstaluj ją, aby się połączyć";

  @override
  String get copyCommandAction => "Kopiuj komendę";

  @override
  String exportSucceeded(String path) => 'Wyeksportowano do $path';

  @override
  String get copyPathAction => 'Kopiuj ścieżkę';

  @override
  String get pendingSendQueued => 'W kolejce (wyśle się po połączeniu)';

  @override
  String get cancelPendingSend => 'Cofnij';
}
