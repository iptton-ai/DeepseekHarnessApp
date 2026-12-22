import 'package:singleman/l10n/sections/chat.dart';

// chat 命名空间俄语(ru)实现;引号 « »,复数 одна/две-четыре/пять+
// 经本地 [_p] 在方法体内分支。

/// Русские формы числа: одна (1, 21…) / две-четыре (2-4, 22-24…) / пять+.
String _p(int n, String one, String few, String many) {
  final m10 = n % 10;
  final m100 = n % 100;
  if (m10 == 1 && m100 != 11) return one;
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return few;
  return many;
}

class ChatRu implements ChatL10n {
  const ChatRu();

  // ── 审批/问答应答 ──
  @override
  String get approvalChannelUnavailable => 'Канал одобрения сейчас недоступен';
  @override
  String get approvalLateProcessed =>
      'Этот запрос на одобрение уже обработан (ответ пришёл поздно)';
  @override
  String get approvalRejectedFormat =>
      'Ответ на одобрение отклонён: некорректный формат ответа';
  @override
  String approvalSendFailed(Object error) =>
      'Не удалось отправить ответ на одобрение: $error';
  @override
  String get questionChannelUnavailable => 'Канал взаимодействия недоступен';
  @override
  String answerIncomplete(String detail) => 'Ответ неполный: $detail';
  @override
  String get questionLateProcessed =>
      'Этот вопрос уже обработан (ответ пришёл поздно)';
  @override
  String get answerRejectedFormat =>
      'Ответ отклонён: некорректный формат ответа';
  @override
  String answerSendFailed(Object error) => 'Не удалось отправить ответ: $error';
  @override
  String get queueRemoveFailed =>
      'Не удалось убрать: возможно, сообщение уже отправляется';
  @override
  String get steerApplyFailed =>
      'Не удалось вмешаться: возможно, сообщение уже отправляется';
  @override
  String get imagesNotSupported =>
      'Текущее подключение не поддерживает отправку изображений';

  // ── 侧栏与标题栏动作 ──
  @override
  String get settingsTooltip => 'Настройки';
  @override
  String get newSessionTooltip => 'Новая сессия';
  @override
  String get sessionListTooltip => 'Список сессий';
  @override
  String get expandSidebarTooltip => 'Развернуть боковую панель';
  @override
  String get collapseSidebarTooltip => 'Свернуть боковую панель';
  @override
  String get newSessionHereTooltip =>
      'Новая сессия (в текущей рабочей области)';
  @override
  String get newWorkspaceTooltip => 'Новая рабочая область';
  @override
  String get selectSessionFirst => 'Сначала выберите сессию';
  @override
  String get searchHint => 'Поиск сессий или рабочих областей';
  @override
  String get closeSearchTooltip => 'Закрыть поиск';
  @override
  String get addWorkspaceTooltip => 'Добавить рабочую область';
  @override
  String orderModeTooltip(String modeLabel) => 'Сортировка: $modeLabel';
  @override
  String groupModeTooltip(String modeLabel) => 'Группировка: $modeLabel';

  // ── 远端内容搜索状态行 ──
  @override
  String get searchingStatus => 'Поиск…';
  @override
  String get remoteSearchUnavailable =>
      'Поиск по содержимому недоступен; показаны совпадения только по заголовкам';
  @override
  String searchResultLimit(int count) =>
      'Показаны первые $count ${_p(count, 'результат', 'результата', 'результатов')}';

  // ── 连接状态横幅与徽标 ──
  @override
  String disconnectReason(String reason) => 'Причина отключения: $reason';
  @override
  String get connectionDownNotice =>
      'Соединение прервано. Черновик сохранён; после восстановления связи отправьте снова';
  @override
  String get connectionConnectingNotice =>
      'Подключение к хосту; черновик можно продолжать редактировать';
  @override
  String get reconnectNow => 'Переподключиться сейчас';
  @override
  String get phaseConnected => 'Подключено';
  @override
  String get phaseConnecting => 'Подключение';
  @override
  String get phaseDisconnected => 'Отключено · повторная попытка';
  @override
  String connectedGeneration(int generation) =>
      'Подключено · поколение соединения $generation';

  // ── 历史装载与会话分叉错误 ──
  @override
  String get historyLoadFailedTitle =>
      'Историю сообщений пока не удаётся загрузить';
  @override
  String get reloadAction => 'Перезагрузить';
  @override
  String historyLoadFailed(Object error) =>
      'Не удалось загрузить историю: $error';
  @override
  String get historyLoadFailedPrefix => 'Не удалось загрузить историю:';
  @override
  String forkFailed(Object error) => 'Не удалось создать ответвление: $error';

  // ── 会话行菜单与重命名对话框 ──
  @override
  String get renameAction => 'Переименовать';
  @override
  String get forkHereAction => 'Ответвить здесь';
  @override
  String get exportZipAction => 'Экспорт ZIP';
  @override
  String get renameSessionTitle => 'Переименовать сессию';
  @override
  String get newTitleHint => 'Новый заголовок';
  @override
  String get cancelAction => 'Отмена';
  @override
  String get confirmAction => 'ОК';
  @override
  String get closeAction => 'Закрыть';
  @override
  String get saveAction => 'Сохранить';
  @override
  String get retryAction => 'Повторить';
  @override
  String get brandSubtitle => 'Рабочая среда ИИ';

  // ── 主机切换 ──
  @override
  String get switchHostTooltip => 'Сменить хост';
  @override
  String get addHostPairAction => 'Добавить хост (сопряжение)';

  // ── 空态引导 ──
  @override
  String get emptyHeroImageLabel =>
      'Иллюстрация интеллектуальной рабочей среды DshAPP';
  @override
  String get readyToStartTitle => 'Готовы начать?';
  @override
  String get emptyConversationGuide =>
      'Выберите сессию или создайте её в боковой панели.\n'
      'Опишите цель, вставьте код или введите команду, начинающуюся с «/».';
  @override
  String get hintPillCode => 'Работа над кодом';
  @override
  String get hintPillIdeas => 'Проработка идей';
  @override
  String get hintPillTasks => 'Выполнение задач';
  @override
  String get emptyConversationFooter =>
      'Выберите или создайте сессию, чтобы начать общение';
  @override
  String get noMatchingSessions => 'Подходящих сессий нет';
  @override
  String get tryAnotherKeyword => 'Попробуйте другой запрос';
  @override
  String get noSessionsYet => 'Сессий пока нет';
  @override
  String get startWithPlusHint =>
      'Нажмите + рядом с рабочей областью, чтобы начать новую беседу';

  // ── 工作区/工作模式/访问模式选择 ──
  @override
  String get ungroupedLabel => 'Без группы';
  @override
  String get switchWorkspaceTitle => 'Переключение рабочей области';
  @override
  String get workModeSheetTitle => 'Рабочий режим';
  @override
  String get switchingNow => 'Переключение…';
  @override
  String get noWorkModesAvailable =>
      'На этом хосте нет доступных рабочих режимов';
  @override
  String get defaultLabel => 'По умолчанию';
  @override
  String get standardModeLabel => 'Стандартный';
  @override
  String get modelCommandDescription => 'Сменить модель этой сессии';
  @override
  String presetCatalogLoadFailed(String detail) =>
      'Не удалось загрузить каталог предустановок: $detail';
  @override
  String workModeSwitchFailed(Object error) =>
      'Не удалось переключиться: $error';
  @override
  String accessSwitchFailed(Object error) => 'Не удалось переключиться: $error';
  @override
  String get accessModeSheetTitle => 'Режим доступа';
  @override
  String get permissionReadOnly => 'Только чтение';
  @override
  String get permissionWorkspaceWrite => 'Запись в рабочую область';
  @override
  String get permissionFullAccess => 'Полный доступ';
  @override
  String get confirmFullAccessTitle => 'Включить полный доступ?';
  @override
  String get fullAccessWarningBody =>
      '«Полный доступ» (danger-full-access) предоставляет инструментам '
      'неограниченный доступ к файловой системе и выполнению команд.';
  @override
  String get riskAcceptContinue => 'Я понимаю риск, продолжить';

  // ── goal 面板 dock 与标题栏 ──
  @override
  String get createGoalTitle => 'Новая цель';
  @override
  String get editGoalTitle => 'Изменить цель';
  @override
  String get objectiveHint => 'Описание цели';
  @override
  String goalOperationFailed(Object error) =>
      'Не удалось выполнить действие с целью: $error';
  @override
  String get trajectoryTooltip => 'Траектория';
  @override
  String get dismissErrorTooltip => 'Скрыть ошибку';
  @override
  String commandDirectoryNotReady(String name) =>
      'Каталог команд ещё не готов; пока нельзя разобрать /$name, повторите чуть позже';
  @override
  String commandExecuteFailed(Object error) =>
      'Не удалось выполнить команду: $error';

  // ── composer ──
  @override
  String get composerPlaceholder => 'Введите сообщение';
  @override
  String sendFailedFallback(Object error) => 'Не удалось отправить: $error';
  @override
  String get commandsTooltip => 'Команды';
  @override
  String get addImageTooltip => 'Добавить изображения';
  @override
  String get modelChipPlaceholder => 'Модель';
  @override
  String get sendLabel => 'Отправить';
  @override
  String get stopLabel => 'Остановить';

  // ── 节点流公共控件 ──
  @override
  String get scrollToBottomTooltip => 'Прокрутить вниз';
  @override
  String get loadEarlierLabel => 'Загрузить более ранние';
  @override
  String get loadingEarlierLabel => 'Загрузка…';

  // ── 用户/助手气泡 ──
  @override
  String get steeringBadge => 'Вмешательство';
  @override
  String get copyMessageTooltip => 'Копировать сообщение';
  @override
  String get generatingBadge => 'Генерация…';
  @override
  String get copiedTooltip => 'Скопировано';
  @override
  String get copyFullTextTooltip => 'Копировать весь текст';
  @override
  String get forkFromHereTooltip => 'Ответвить отсюда новую сессию';

  // ── think 折叠块 ──
  @override
  String get thinkingTitle => 'Ход размышлений';
  @override
  String get thinkingEllipsis => 'Размышляет…';
  @override
  String get thinkingBadge => 'Размышляет';
  @override
  String thinkTruncatedSuffix(int total) =>
      '…(обрезано, всего $total ${_p(total, 'символ', 'символа', 'символов')})';
  @override
  String get thinkFullTextTitle => 'Полный текст размышлений';
  @override
  String get viewFullThinkingLabel => 'Посмотреть размышления целиком';

  // ── карточка группы процесса и управление ходом (показ шагов работы) ──
  @override
  String get processKindThinking => 'Анализ';

  @override
  String get processSummarySeparator => ', ';

  @override
  String processStepsCount(int count) =>
      '$count ${_p(count, 'шаг', 'шага', 'шагов')}';

  @override
  String turnCompletedTook(String duration) => 'Завершено за $duration';

  @override
  String get turnCompletedLabel => 'Завершено';

  @override
  String get turnStoppedLabel => 'Остановлено';

  @override
  String get turnFailedLabel => 'Не удалось';

  @override
  String turnDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds ~/ 60) % 60;
    final s = seconds % 60;
    final parts = <String>[
      if (h > 0) '$h ч',
      if (seconds >= 60) '$m мин',
      '$s с',
    ];
    return parts.join(' ');
  }

  // ── 工具卡 ──
  @override
  String toolErrorLine(Object error) => 'Ошибка: $error';
  @override
  String get toolInputLabel => 'Ввод';
  @override
  String get toolOutputLabel => 'Вывод';
  @override
  String get clipboardCopiedToast => 'Скопировано в буфер обмена';
  @override
  String get copyButtonLabel => 'Копировать';
  @override
  String get viewFullscreenButtonLabel => 'Во весь экран';
  @override
  String get copyAllTooltip => 'Копировать всё';
  @override
  String get fullscreenCloseTooltip => 'Закрыть';
  @override
  String toolHeaderLine(String toolName) => 'Инструмент: $toolName';
  @override
  String callIdLine(String callId) => 'Номер вызова: $callId';
  @override
  String toolInputBlock(String input) => '\nВвод:\n$input';
  @override
  String toolOutputBlock(String output) => '\nВывод:\n$output';
  @override
  String toolErrorBlock(String error) => '\nОшибка:\n$error';
  @override
  String displayTruncatedSuffix(int total) =>
      '…(обрезано, всего $total ${_p(total, 'символ', 'символа', 'символов')}'
      ' — остальное в полноэкранном режиме)';
  @override
  String get statusRunning => 'Выполняется';
  @override
  String get statusSuccess => 'Успех';
  @override
  String get statusFailed => 'Сбой';
  @override
  String get statusInterrupted => 'Прервано';
  @override
  String get toolNameTerminal => 'Команда терминала';
  @override
  String get toolNameReadFile => 'Чтение файла';
  @override
  String get toolNameWriteFile => 'Запись файла';
  @override
  String get toolNameEditFile => 'Правка файла';
  @override
  String get toolNameFindFiles => 'Поиск файлов по имени';
  @override
  String get toolNameSearchContent => 'Поиск по содержимому';
  @override
  String get toolNameUpdateTodos => 'Обновление списка задач';
  @override
  String get toolNameWebSearch => 'Поиск в интернете';
  @override
  String get toolNameRunCode => 'Запуск кода';
  @override
  String get toolNameAskUser => 'Вопрос пользователю';
  @override
  String get toolNameManageGoals => 'Управление целями';
  @override
  String get toolNameInvokeSkill => 'Вызов навыка';
  @override
  String get toolNameWorkflowCard => 'Рабочий процесс';
  @override
  String get toolNameSubagent => 'Субагент';
  @override
  String get codeCopyTooltip => 'Копировать код';

  // ── todo 快照卡 ──
  @override
  String todoAllDone(int total) =>
      'План выполнен полностью ($total ${_p(total, 'пункт', 'пункта', 'пунктов')})';
  @override
  String todoProgress(int total, int done) =>
      'План: $total ${_p(total, 'пункт', 'пункта', 'пунктов')} · выполнено $done';

  // ── 压缩检查点行 ──
  @override
  String get compactionStartLabel => 'Начало сжатия';
  @override
  String get compactionEndLabel => 'Завершение сжатия';
  @override
  String get compactionSummaryLabel => 'Сводка сжатия';
  @override
  String get compactionPruneLabel => 'Очистка при сжатии';
  @override
  String get compactionGenericLabel => 'Сжатие';
  @override
  String compactionMessagesDetail(int count) =>
      'Сжато $count ${_p(count, 'сообщение', 'сообщения', 'сообщений')}';

  // ── 重试/错误内联细行 ──
  @override
  String retryAttemptRange(int attempt, int maxRetries) =>
      '(попытка $attempt из $maxRetries)';
  @override
  String retryAttemptSingle(int attempt) => '(попытка $attempt)';
  @override
  String retryTitle(String attemptSuffix) =>
      attemptSuffix.isEmpty ? 'Повторить' : 'Повторить $attemptSuffix';

  // ── 注入上下文行 ──
  @override
  String get contextRecallLabel => 'Выборка контекста';
  @override
  String get contextInjectLabel => 'Вставка контекста';

  // ── 命令卡 ──
  @override
  String get commandCardTitle => 'Команда';
  @override
  String get commandRunningStatus => 'Выполняется…';

  // ── workflow 运行卡 ──
  @override
  String get workflowCompletedStatus => 'Завершён';
  @override
  String get workflowCancelledStatus => 'Отменён';
  @override
  String get workflowInterruptedStatus => 'Прерван';
  @override
  String get workflowMemberDone => 'Готово';
  @override
  String get workflowMemberCancelled => 'Отменено';
  @override
  String workflowTitled(String name) => 'Рабочий процесс · $name';
  @override
  String get workflowDefaultPhase => 'Этап по умолчанию';
  @override
  String workflowPhaseHeader(String phase) => 'Этап $phase';
  @override
  String unknownEventLine(String type) => 'Неизвестное событие: $type';

  // ── 消息反馈(feedback) ──
  @override
  String get feedbackLoadFailed => 'Не удалось загрузить отзывы';
  @override
  String noteTooLarge(int limit) =>
      'Примечание слишком длинное (лимит — $limit '
      '${_p(limit, 'символ', 'символа', 'символов')}, note-too-large)';
  @override
  String get ratingFailed => 'Не удалось поставить оценку';
  @override
  String get ratingWithdrawFailed => 'Не удалось отозвать оценку';
  @override
  String get rateBeforeNoteError =>
      'Сначала поставьте оценку 👍/👎, затем сохраняйте примечание';
  @override
  String get helpfulTooltip => 'Полезно';
  @override
  String get notHelpfulTooltip => 'Бесполезно';
  @override
  String get noteTooltip => 'Примечание';
  @override
  String get feedbackNoteSheetTitle => 'Примечание к отзыву о сообщении';
  @override
  String get currentRatingPositive => 'Текущая оценка: 👍 полезно';
  @override
  String get currentRatingNegative => 'Текущая оценка: 👎 бесполезно';
  @override
  String get noteFieldHint => 'Дополнительное примечание (необязательно)';

  // ── goal 面板与技能菜单 ──
  @override
  String get goalPhaseActive => 'Активна';
  @override
  String get goalPhasePaused => 'Приостановлена';
  @override
  String get goalPhaseBlocked => 'Заблокирована';
  @override
  String get goalPhaseComplete => 'Завершена';
  @override
  String get goalPanelTitle => 'Цель';
  @override
  String goalRoundsStarted(int rounds) {
    final word = _p(rounds, 'ход', 'хода', 'ходов');
    return rounds % 10 == 1 && rounds % 100 != 11
        ? 'Выполнен $rounds $word'
        : 'Выполнено $rounds $word';
  }

  @override
  String get goalEditChip => 'Изменить';
  @override
  String get goalPauseChip => 'Пауза';
  @override
  String get goalResumeChip => 'Возобновить';
  @override
  String get goalCompleteChip => 'Завершить';
  @override
  String get skillSheetHeader =>
      'Навыки (/name отправляется как обычный prompt)';
  @override
  String skillCatalogLoadFailed(Object error) => 'Не удалось загрузить: $error';

  // ── 图片附件视图与灯箱 ──
  @override
  String get viewFullImageSemantics => 'Открыть изображение целиком';
  @override
  String viewImageSemantics(int index) => 'Открыть изображение $index';
  @override
  String get closePreviewSemantics => 'Закрыть';
  @override
  String get imageRetryTapSemantics =>
      'Не удалось загрузить изображение; нажмите, чтобы повторить';
  @override
  String get retryLoadTooltip => 'Повторить загрузку';

  // ── 会话行状态点 ──
  @override
  String get sessionDotIdle => 'Состояние сессии: ожидание';
  @override
  String get sessionDotRunning => 'Состояние сессии: выполнение';
  @override
  String get sessionDotUnread => 'Состояние сессии: есть непрочитанные';
  @override
  String get sessionDotNeedsInput => 'Состояние сессии: ожидает ввода';
  @override
  String get sessionDotError => 'Состояние сессии: ошибка';

  // ── markdown 内嵌图 ──
  @override
  String get markdownImageRetryPrompt =>
      'Не удалось загрузить изображение; нажмите, чтобы повторить';
  @override
  String get imageAltPlaceholder => '[изображение]';

  // ── 链接外开 ──
  @override
  String get unsupportedLinkMessage => 'Ссылки такого типа открывать нельзя';
  @override
  String get linkCopiedFallback =>
      'Не удалось открыть ссылку; адрес скопирован';

  // ── 文件查看器 ──
  @override
  String fileLoadFailed(Object error) => 'Не удалось загрузить файл: $error';
  @override
  String get fileEmptyLabel => 'Пустой файл';
  @override
  String get fileCopyTooltip => 'Копировать всё';
  @override
  String get fileCopiedToast => 'Содержимое файла скопировано';
  @override
  String get fileReloadTooltip => 'Обновить';
  @override
  String get fileLoadEarlier => 'Загрузить более ранние';
  @override
  String get fileLoadMore => 'Загрузить ещё';
  @override
  String get fileEofLabel => 'Конец файла';

  // ── 图片拾取 ──
  @override
  String imagePickerOpenFailed(Object error) =>
      'Не удалось открыть окно выбора изображений: $error';

  // ── 草稿图缩略图栏 ──
  @override
  String get previewImageSemantics => 'Предпросмотр изображения';

  // ── 产出文件行 ──
  @override
  String deliverablesMore(int more) =>
      '+$more ${_p(more, 'файл', 'файла', 'файлов')}';
  // ── 一次性操作失败兜底(网络断开时的用户可见反馈)──
  @override
  String actionFailed(Object error) => 'Не удалось выполнить операцию: $error';

  @override
  String loadOlderFailed(Object error) =>
      'Не удалось загрузить более ранние сообщения: $error';

  // ── 多选复制 ──
  @override
  String get selectMessagesTooltip => 'Выбрать сообщения';
  @override
  String selectedCount(int count) =>
      'Выбрано $count ${_p(count, 'сообщение', 'сообщения', 'сообщений')}';
  @override
  String get copySelectedTooltip => 'Копировать выбранное';
  @override
  String copySelectedDone(int count) =>
      'Скопировано $count ${_p(count, 'сообщение', 'сообщения', 'сообщений')}';
  @override
  String get copySelectedEmpty => 'Нет содержимого для копирования';
  @override
  String get cancelSelectionTooltip => 'Выйти из выбора';

  // ── 会话标题栏 ──
  @override
  String get sessionActionsTooltip => 'Другие действия';

  // ── 上下文占用环 ──
  @override
  String contextUsedSemantics(int percent) => 'Контекст занят на $percent%';
  @override
  String get contextDetailTitle => 'Использование контекста';
  @override
  String get contextSystemLabel => 'Системная инструкция';
  @override
  String get contextToolsLabel => 'Инструменты';
  @override
  String get contextMessagesLabel => 'Сообщения';
  @override
  String contextFigures(String used, String total) => '~$used / $total';

  @override
  String get connectionHostOfflineNotice => "Хост не в сети (компьютер спит или dsh web остановлен), повтор";

  @override
  String get connectionNetworkUnreachableNotice => "Не удаётся подключиться к шлюзу; проверьте сеть";

  @override
  String get connectionDirectUnreachableNotice => "Тайм-аут прямого LAN-подключения; проверьте Wi-Fi или Tailscale";

  @override
  String get connectionLocalPluginMissingNotice => "В локальном DSH не установлен плагин dsh-mobile";

  @override
  String get copyCommandAction => "Копировать команду";

  @override
  String exportSucceeded(String path) => 'Экспортировано в $path';

  @override
  String get copyPathAction => 'Копировать путь';

  @override
  String get pendingSendQueued => 'В очереди (отправится после подключения)';

  @override
  String get cancelPendingSend => 'Отменить';
}
