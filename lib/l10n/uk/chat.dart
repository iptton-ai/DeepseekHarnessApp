import 'package:singleman/l10n/sections/chat.dart';

// chat 命名空间乌克兰语(uk)实现;引号 « »,复数 одна/дві-чотири/п'ять+
// 经本地 [_p] 在方法体内分支。

/// Українські форми числа: одна (1, 21…) / дві-чотири / п'ять і більше.
String _p(int n, String one, String few, String many) {
  final m10 = n % 10;
  final m100 = n % 100;
  if (m10 == 1 && m100 != 11) return one;
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return few;
  return many;
}

class ChatUk implements ChatL10n {
  const ChatUk();

  // ── 审批/问答应答 ──
  @override
  String get approvalChannelUnavailable => 'Канал схвалення наразі недоступний';
  @override
  String get approvalLateProcessed =>
      'Цей запит на схвалення вже оброблено (відповідь надійшла із запізненням)';
  @override
  String get approvalRejectedFormat =>
      'Відповідь на схвалення відхилено: некоректний формат відповіді';
  @override
  String approvalSendFailed(Object error) =>
      "Не вдалося надіслати відповідь на схвалення: $error";
  @override
  String get questionChannelUnavailable => 'Канал взаємодії недоступний';
  @override
  String answerIncomplete(String detail) => 'Відповідь неповна: $detail';
  @override
  String get questionLateProcessed =>
      'Це питання вже оброблено (відповідь надійшла із запізненням)';
  @override
  String get answerRejectedFormat =>
      'Відповідь відхилено: некоректний формат відповіді';
  @override
  String answerSendFailed(Object error) =>
      "Не вдалося надіслати відповідь: $error";
  @override
  String get queueRemoveFailed =>
      'Не вдалося прибрати: можливо, повідомлення вже надсилається';
  @override
  String get steerApplyFailed =>
      'Не вдалося втрутитися: можливо, повідомлення вже надсилається';
  @override
  String get imagesNotSupported =>
      "Поточне з'єднання не підтримує надсилання зображень";

  // ── 侧栏与标题栏动作 ──
  @override
  String get settingsTooltip => 'Налаштування';
  @override
  String get newSessionTooltip => 'Нова сесія';
  @override
  String get sessionListTooltip => 'Список сесій';
  @override
  String get expandSidebarTooltip => 'Розгорнути бічну панель';
  @override
  String get collapseSidebarTooltip => 'Згорнути бічну панель';
  @override
  String get newSessionHereTooltip => 'Нова сесія (у поточній робочій області)';
  @override
  String get newWorkspaceTooltip => 'Нова робоча область';
  @override
  String get selectSessionFirst => 'Спочатку виберіть сесію';
  @override
  String get searchHint => 'Пошук сесій або робочих областей';
  @override
  String get closeSearchTooltip => 'Закрити пошук';
  @override
  String get addWorkspaceTooltip => 'Додати робочу область';
  @override
  String orderModeTooltip(String modeLabel) => 'Сортування: $modeLabel';
  @override
  String groupModeTooltip(String modeLabel) => 'Групування: $modeLabel';

  // ── 远端内容搜索状态行 ──
  @override
  String get searchingStatus => 'Пошук…';
  @override
  String get remoteSearchUnavailable =>
      'Пошук за вмістом недоступний; показано збіги лише за заголовками';
  @override
  String searchResultLimit(int count) =>
      'Показано перші $count ${_p(count, 'результат', 'результати', 'результатів')}';

  // ── 连接状态横幅与徽标 ──
  @override
  String disconnectReason(String reason) => 'Причина відключення: $reason';
  @override
  String get connectionDownNotice =>
      "З'єднання перервано. Чернетку збережено; після відновлення зв'язку "
      'надішліть ще раз';
  @override
  String get connectionConnectingNotice =>
      "З'єднання з хостом; чернетку можна редагувати далі";
  @override
  String get reconnectNow => "Під'єднатися зараз";
  @override
  String get phaseConnected => "З'єднано";
  @override
  String get phaseConnecting => "З'єднання";
  @override
  String get phaseDisconnected => "Від'єднано · повторна спроба";
  @override
  String connectedGeneration(int generation) =>
      "З'єднано · покоління з'єднання $generation";

  // ── 历史装载与会话分叉错误 ──
  @override
  String get historyLoadFailedTitle =>
      'Історію повідомлень поки не вдалося завантажити';
  @override
  String get reloadAction => 'Перезавантажити';
  @override
  String historyLoadFailed(Object error) =>
      'Не вдалося завантажити історію: $error';
  @override
  String get historyLoadFailedPrefix => 'Не вдалося завантажити історію:';
  @override
  String forkFailed(Object error) => 'Не вдалося створити відгалуження: $error';

  // ── 会话行菜单与重命名对话框 ──
  @override
  String get renameAction => 'Перейменувати';
  @override
  String get forkHereAction => 'Відгалузити тут';
  @override
  String get exportZipAction => 'Експорт ZIP';
  @override
  String get renameSessionTitle => 'Перейменувати сесію';
  @override
  String get newTitleHint => 'Новий заголовок';
  @override
  String get cancelAction => 'Скасувати';
  @override
  String get confirmAction => 'ОК';
  @override
  String get closeAction => 'Закрити';
  @override
  String get saveAction => 'Зберегти';
  @override
  String get retryAction => 'Повторити';
  @override
  String get brandSubtitle => 'Робоче середовище ШІ';

  // ── 主机切换 ──
  @override
  String get switchHostTooltip => 'Змінити хост';
  @override
  String get addHostPairAction => 'Додати хост (спарювання)';

  // ── 空态引导 ──
  @override
  String get emptyHeroImageLabel =>
      'Ілюстрація інтелектуального робочного середовища DshAPP';
  @override
  String get readyToStartTitle => 'Готові почати?';
  @override
  String get emptyConversationGuide =>
      'Виберіть сесію або створіть її в бічній панелі.\n'
      'Опишіть ціль, вставте код або введіть команду, що починається з «/».';
  @override
  String get hintPillCode => 'Робота над кодом';
  @override
  String get hintPillIdeas => 'Опрацювання ідей';
  @override
  String get hintPillTasks => 'Виконання завдань';
  @override
  String get emptyConversationFooter =>
      'Виберіть або створіть сесію, щоб почати спілкування';
  @override
  String get noMatchingSessions => 'Немає відповідних сесій';
  @override
  String get tryAnotherKeyword => 'Спробуйте інший запит';
  @override
  String get noSessionsYet => 'Сесій поки немає';
  @override
  String get startWithPlusHint =>
      'Натисніть + поруч із робочою областю, щоб розпочати нову розмову';

  // ── 工作区/工作模式/访问模式选择 ──
  @override
  String get ungroupedLabel => 'Без групи';
  @override
  String get switchWorkspaceTitle => 'Перемикання робочої області';
  @override
  String get workModeSheetTitle => 'Робочий режим';
  @override
  String get switchingNow => 'Перемикання…';
  @override
  String get noWorkModesAvailable =>
      'На цьому хості немає доступних робочих режимів';
  @override
  String get defaultLabel => 'За замовчуванням';
  @override
  String get standardModeLabel => 'Стандартний';
  @override
  String get modelCommandDescription => 'Змінити модель цієї сесії';
  @override
  String presetCatalogLoadFailed(String detail) =>
      'Не вдалося завантажити каталог передустановок: $detail';
  @override
  String workModeSwitchFailed(Object error) =>
      'Не вдалося перемкнитися: $error';
  @override
  String accessSwitchFailed(Object error) => 'Не вдалося перемкнитися: $error';
  @override
  String get accessModeSheetTitle => 'Режим доступу';
  @override
  String get permissionReadOnly => 'Тільки читання';
  @override
  String get permissionWorkspaceWrite => 'Запис у робочу область';
  @override
  String get permissionFullAccess => 'Повний доступ';
  @override
  String get confirmFullAccessTitle => 'Увімкнути повний доступ?';
  @override
  String get fullAccessWarningBody =>
      '«Повний доступ» (danger-full-access) надає інструментам необмежений '
      'доступ до файлової системи та виконання команд.';
  @override
  String get riskAcceptContinue => 'Я розумію ризик, продовжити';

  // ── goal 面板 dock 与标题栏 ──
  @override
  String get createGoalTitle => 'Нова ціль';
  @override
  String get editGoalTitle => 'Змінити ціль';
  @override
  String get objectiveHint => 'Опис цілі';
  @override
  String goalOperationFailed(Object error) =>
      'Не вдалося виконати дію з ціллю: $error';
  @override
  String get trajectoryTooltip => 'Траєкторія';
  @override
  String get dismissErrorTooltip => 'Сховати помилку';
  @override
  String commandDirectoryNotReady(String name) =>
      'Каталог команд ще не готовий; поки не вдається розібрати /$name, '
      'спробуйте пізніше';
  @override
  String commandExecuteFailed(Object error) =>
      'Не вдалося виконати команду: $error';

  // ── composer ──
  @override
  String get composerPlaceholder => 'Введіть повідомлення';
  @override
  String sendFailedFallback(Object error) => 'Не вдалося надіслати: $error';
  @override
  String get commandsTooltip => 'Команди';
  @override
  String get addImageTooltip => 'Додати зображення';
  @override
  String get modelChipPlaceholder => 'Модель';
  @override
  String get sendLabel => 'Надіслати';
  @override
  String get stopLabel => 'Зупинити';

  // ── 节点流公共控件 ──
  @override
  String get scrollToBottomTooltip => 'Прокрутити вниз';
  @override
  String get loadEarlierLabel => 'Завантажити попередні';
  @override
  String get loadingEarlierLabel => 'Завантаження…';

  // ── 用户/助手气泡 ──
  @override
  String get steeringBadge => 'Втручання';
  @override
  String get copyMessageTooltip => 'Копіювати повідомлення';
  @override
  String get generatingBadge => 'Генерація…';
  @override
  String get copiedTooltip => 'Скопійовано';
  @override
  String get copyFullTextTooltip => 'Копіювати весь текст';
  @override
  String get forkFromHereTooltip => 'Відгалузити нову сесію звідси';

  // ── think 折叠块 ──
  @override
  String get thinkingTitle => 'Хід роздумів';
  @override
  String get thinkingEllipsis => 'Роздумує…';
  @override
  String get thinkingBadge => 'Роздуми';
  @override
  String thinkTruncatedSuffix(int total) =>
      '…(обрізано, всього $total ${_p(total, 'символ', 'символи', 'символів')})';
  @override
  String get thinkFullTextTitle => 'Повний текст роздумів';
  @override
  String get viewFullThinkingLabel => 'Переглянути роздуми повністю';

  // ── картка групи процесу та керування ходом (показ кроків роботи) ──
  @override
  String get processKindThinking => 'Аналіз';

  @override
  String get processSummarySeparator => ', ';

  @override
  String processStepsCount(int count) =>
      '$count ${_p(count, 'крок', 'кроки', 'кроків')}';

  @override
  String turnCompletedTook(String duration) => 'Завершено за $duration';

  @override
  String get turnCompletedLabel => 'Завершено';

  @override
  String get turnStoppedLabel => 'Зупинено';

  @override
  String get turnFailedLabel => 'Не вдалося';

  @override
  String turnDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds ~/ 60) % 60;
    final s = seconds % 60;
    final parts = <String>[
      if (h > 0) '$h год',
      if (seconds >= 60) '$m хв',
      '$s с',
    ];
    return parts.join(' ');
  }

  // ── 工具卡 ──
  @override
  String toolErrorLine(Object error) => 'Помилка: $error';
  @override
  String get toolInputLabel => 'Введення';
  @override
  String get toolOutputLabel => 'Виведення';
  @override
  String get clipboardCopiedToast => 'Скопійовано в буфер обміну';
  @override
  String get copyButtonLabel => 'Копіювати';
  @override
  String get viewFullscreenButtonLabel => 'На весь екран';
  @override
  String get copyAllTooltip => 'Копіювати все';
  @override
  String get fullscreenCloseTooltip => 'Закрити';
  @override
  String toolHeaderLine(String toolName) => 'Інструмент: $toolName';
  @override
  String callIdLine(String callId) => 'Номер виклику: $callId';
  @override
  String toolInputBlock(String input) => '\nВведення:\n$input';
  @override
  String toolOutputBlock(String output) => '\nВиведення:\n$output';
  @override
  String toolErrorBlock(String error) => '\nПомилка:\n$error';
  @override
  String displayTruncatedSuffix(int total) =>
      '…(обрізано, всього $total ${_p(total, 'символ', 'символи', 'символів')}'
      ' — решта в повноекранному режимі)';
  @override
  String get statusRunning => 'Виконується';
  @override
  String get statusSuccess => 'Успіх';
  @override
  String get statusFailed => 'Збій';
  @override
  String get statusInterrupted => 'Перервано';
  @override
  String get toolNameTerminal => 'Команда термінала';
  @override
  String get toolNameReadFile => 'Зчитування файлу';
  @override
  String get toolNameWriteFile => 'Запис файлу';
  @override
  String get toolNameEditFile => 'Редагування файлу';
  @override
  String get toolNameFindFiles => 'Пошук файлів за назвою';
  @override
  String get toolNameSearchContent => 'Пошук за вмістом';
  @override
  String get toolNameUpdateTodos => 'Оновлення списку завдань';
  @override
  String get toolNameWebSearch => 'Пошук в інтернеті';
  @override
  String get toolNameRunCode => 'Запуск коду';
  @override
  String get toolNameAskUser => 'Питання вам';
  @override
  String get toolNameManageGoals => 'Керування цілями';
  @override
  String get toolNameInvokeSkill => 'Виклик навички';
  @override
  String get toolNameWorkflowCard => 'Робочий процес';
  @override
  String get toolNameSubagent => 'Субагент';
  @override
  String get codeCopyTooltip => 'Копіювати код';

  // ── todo 快照卡 ──
  @override
  String todoAllDone(int total) =>
      'План виконано повністю ($total ${_p(total, 'пункт', 'пункти', 'пунктів')})';
  @override
  String todoProgress(int total, int done) =>
      'План: $total ${_p(total, 'пункт', 'пункти', 'пунктів')} · '
      'виконано $done';

  // ── 压缩检查点行 ──
  @override
  String get compactionStartLabel => 'Початок стиснення';
  @override
  String get compactionEndLabel => 'Завершення стиснення';
  @override
  String get compactionSummaryLabel => 'Резюме стиснення';
  @override
  String get compactionPruneLabel => 'Очищення під час стиснення';
  @override
  String get compactionGenericLabel => 'Стиснення';
  @override
  String compactionMessagesDetail(int count) =>
      'Стиснуто $count ${_p(count, 'повідомлення', 'повідомлення', 'повідомлень')}';

  // ── 重试/错误内联细行 ──
  @override
  String retryAttemptRange(int attempt, int maxRetries) =>
      '(спроба $attempt з $maxRetries)';
  @override
  String retryAttemptSingle(int attempt) => '(спроба $attempt)';
  @override
  String retryTitle(String attemptSuffix) =>
      attemptSuffix.isEmpty ? 'Повторити' : 'Повторити $attemptSuffix';

  // ── 注入上下文行 ──
  @override
  String get contextRecallLabel => 'Вибірка контексту';
  @override
  String get contextInjectLabel => 'Вставлення контексту';

  // ── 命令卡 ──
  @override
  String get commandCardTitle => 'Команда';
  @override
  String get commandRunningStatus => 'Виконується…';

  // ── workflow 运行卡 ──
  @override
  String get workflowCompletedStatus => 'Завершено';
  @override
  String get workflowCancelledStatus => 'Скасовано';
  @override
  String get workflowInterruptedStatus => 'Перервано';
  @override
  String get workflowMemberDone => 'Готово';
  @override
  String get workflowMemberCancelled => 'Скасовано';
  @override
  String workflowTitled(String name) => 'Робочий процес · $name';
  @override
  String get workflowDefaultPhase => 'Етап за замовчуванням';
  @override
  String workflowPhaseHeader(String phase) => 'Етап $phase';
  @override
  String unknownEventLine(String type) => 'Невідома подія: $type';

  // ── 消息反馈(feedback) ──
  @override
  String get feedbackLoadFailed => 'Не вдалося завантажити відгуки';
  @override
  String noteTooLarge(int limit) =>
      'Примітка занадто довга (ліміт — $limit '
      '${_p(limit, 'символ', 'символи', 'символів')}, note-too-large)';
  @override
  String get ratingFailed => 'Не вдалося оцінити';
  @override
  String get ratingWithdrawFailed => 'Не вдалося відкликати оцінку';
  @override
  String get rateBeforeNoteError =>
      'Спочатку поставте оцінку 👍/👎, а потім зберігайте примітку';
  @override
  String get helpfulTooltip => 'Корисно';
  @override
  String get notHelpfulTooltip => 'Некорисно';
  @override
  String get noteTooltip => 'Примітка';
  @override
  String get feedbackNoteSheetTitle => 'Примітка до відгуку про повідомлення';
  @override
  String get currentRatingPositive => 'Поточна оцінка: 👍 корисно';
  @override
  String get currentRatingNegative => 'Поточна оцінка: 👎 некорисно';
  @override
  String get noteFieldHint => "Додаткова примітка (необов'язково)";

  // ── goal 面板与技能菜单 ──
  @override
  String get goalPhaseActive => 'Активна';
  @override
  String get goalPhasePaused => 'Призупинена';
  @override
  String get goalPhaseBlocked => 'Заблокована';
  @override
  String get goalPhaseComplete => 'Завершена';
  @override
  String get goalPanelTitle => 'Ціль';
  @override
  String goalRoundsStarted(int rounds) =>
      'Виконано $rounds ${_p(rounds, 'хід', 'ходи', 'ходів')}';
  @override
  String get goalEditChip => 'Змінити';
  @override
  String get goalPauseChip => 'Пауза';
  @override
  String get goalResumeChip => 'Відновити';
  @override
  String get goalCompleteChip => 'Завершити';
  @override
  String get skillSheetHeader =>
      'Навички (/name надсилається як звичайний prompt)';
  @override
  String skillCatalogLoadFailed(Object error) =>
      'Не вдалося завантажити: $error';

  // ── 图片附件视图与灯箱 ──
  @override
  String get viewFullImageSemantics => 'Переглянути зображення повністю';
  @override
  String viewImageSemantics(int index) => 'Переглянути зображення $index';
  @override
  String get closePreviewSemantics => 'Закрити';
  @override
  String get imageRetryTapSemantics =>
      'Не вдалося завантажити зображення; натисніть, щоб повторити';
  @override
  String get retryLoadTooltip => 'Повторити завантаження';

  // ── 会话行状态点 ──
  @override
  String get sessionDotIdle => 'Стан сесії: очікування';
  @override
  String get sessionDotRunning => 'Стан сесії: виконання';
  @override
  String get sessionDotUnread => 'Стан сесії: є непрочитані';
  @override
  String get sessionDotNeedsInput => 'Стан сесії: очікує на введення';
  @override
  String get sessionDotError => 'Стан сесії: помилка';

  // ── markdown 内嵌图 ──
  @override
  String get markdownImageRetryPrompt =>
      'Не вдалося завантажити зображення; натисніть, щоб повторити';
  @override
  String get imageAltPlaceholder => '[зображення]';

  // ── 链接外开 ──
  @override
  String get unsupportedLinkMessage =>
      'Посилання такого типу відкривати не можна';
  @override
  String get linkCopiedFallback =>
      'Не вдалося відкрити посилання; адресу скопійовано';

  // ── 文件查看器 ──
  @override
  String fileLoadFailed(Object error) => 'Не вдалося завантажити файл: $error';
  @override
  String get fileEmptyLabel => 'Порожній файл';
  @override
  String get fileCopyTooltip => 'Копіювати все';
  @override
  String get fileCopiedToast => 'Вміст файлу скопійовано';
  @override
  String get fileReloadTooltip => 'Оновити';
  @override
  String get fileLoadEarlier => 'Завантажити попередні';
  @override
  String get fileLoadMore => 'Завантажити ще';
  @override
  String get fileEofLabel => 'Кінець файлу';

  // ── 图片拾取 ──
  @override
  String imagePickerOpenFailed(Object error) =>
      'Не вдалося відкрити вікно вибору зображень: $error';

  // ── 草稿图缩略图栏 ──
  @override
  String get previewImageSemantics => 'Попередній перегляд зображення';

  // ── 产出文件行 ──
  @override
  String deliverablesMore(int more) =>
      '+$more ${_p(more, 'файл', 'файли', 'файлів')}';
  // ── 一次性操作失败兜底(网络断开时的用户可见反馈)──
  @override
  String actionFailed(Object error) => 'Не вдалося виконати операцію: $error';

  @override
  String loadOlderFailed(Object error) =>
      'Не вдалося завантажити попередні повідомлення: $error';

  // ── 多选复制 ──
  @override
  String get selectMessagesTooltip => 'Вибрати повідомлення';
  @override
  String selectedCount(int count) =>
      'Вибрано $count ${_p(count, 'повідомлення', 'повідомлення', 'повідомлень')}';
  @override
  String get copySelectedTooltip => 'Копіювати вибране';
  @override
  String copySelectedDone(int count) =>
      'Скопійовано $count ${_p(count, 'повідомлення', 'повідомлення', 'повідомлень')}';
  @override
  String get copySelectedEmpty => 'Немає вмісту для копіювання';
  @override
  String get cancelSelectionTooltip => 'Вийти з вибору';

  // ── 会话标题栏 ──
  @override
  String get sessionActionsTooltip => 'Інші дії';

  // ── 上下文占用环 ──
  @override
  String contextUsedSemantics(int percent) => 'Контекст зайнято на $percent%';
  @override
  String get contextDetailTitle => 'Використання контексту';
  @override
  String get contextSystemLabel => 'Системна інструкція';
  @override
  String get contextToolsLabel => 'Інструменти';
  @override
  String get contextMessagesLabel => 'Повідомлення';
  @override
  String contextFigures(String used, String total) => '~$used / $total';

  @override
  String get connectionHostOfflineNotice => "Хост не в мережі (компʼютер спить або dsh web зупинено), повтор";

  @override
  String get connectionNetworkUnreachableNotice => "Не вдається підключитися до шлюзу; перевірте мережу";

  @override
  String get connectionDirectUnreachableNotice => "Час очікування прямого LAN-підключення вийшов; перевірте Wi-Fi або Tailscale";

  @override
  String get connectionLocalPluginMissingNotice => "У локальному DSH бракує плагіна dsh-mobile";

  @override
  String get copyCommandAction => "Копіювати команду";

  @override
  String exportSucceeded(String path) => 'Експортовано до $path';

  @override
  String get copyPathAction => 'Копіювати шлях';

  @override
  String get pendingSendQueued => 'У черзі (надішлеться після підключення)';

  @override
  String get cancelPendingSend => 'Скасувати';
}
