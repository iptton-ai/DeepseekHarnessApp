import 'package:singleman/l10n/sections/cordis.dart';

// cordis 命名空间俄语(ru)实现;@pluginId、/name、wire 原值不翻译。

/// Русские формы числа: одна (1, 21…) / две-четыре / пять+.
String _p(int n, String one, String few, String many) {
  final m10 = n % 10;
  final m100 = n % 100;
  if (m10 == 1 && m100 != 11) return one;
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return few;
  return many;
}

class CordisRu implements CordisL10n {
  const CordisRu();

  // ── 插件面板 ──
  @override
  String get pluginsTitle => 'Плагины';

  @override
  String runningCountShort(int count) => 'Запущено: $count';

  @override
  String get pendingApprovalChip => 'Ожидает одобрения';

  @override
  String get approvalRunAction => 'Запустить';

  @override
  String get approvalUpdateAction => 'Обновить';

  @override
  String approvalLine(String pluginId, String action) =>
      '$pluginId · $action — требуется одобрение';

  @override
  String get declineAction => 'Отклонить';

  @override
  String get trustAndApprove => 'Доверять и одобрить';

  @override
  String get approveAction => 'Одобрить';

  @override
  String headerCounts(int approvals, int running) =>
      'Ожидают: $approvals · Работают: $running';

  @override
  String get refreshTooltip => 'Обновить';

  @override
  String get fetchFailedFallback => 'Не удалось получить данные';

  @override
  String get sectionThisSession => 'Эта сессия';

  @override
  String get sectionOtherSessions => 'Другие сессии';

  @override
  String get sectionAllPlugins => 'Все плагины';

  @override
  String sessionOwnerLine(String shortId) => 'Сессия $shortId';

  @override
  String get emptyInventory => 'На этом хосте нет динамических плагинов';

  @override
  String get runAction => 'Запустить';

  @override
  String get updateAction => 'Обновить';

  @override
  String get stopAction => 'Остановить';

  @override
  String get removePluginTitle => 'Удалить плагин';

  @override
  String removePluginBody(String pluginId, int versionCount) {
    if (versionCount == 1) {
      return 'Будет удалён $pluginId вместе с его единственной версией. '
          'Это действие необратимо.';
    }
    return 'Будет удалён $pluginId и все его $versionCount '
        '${_p(versionCount, 'версия', 'версии', 'версий')}. '
        'Это действие необратимо.';
  }

  @override
  String get removeAction => 'Удалить';

  @override
  String get cancelAction => 'Отмена';

  @override
  String approvalToast(String name) =>
      'Плагин «$name» запрашивает одобрение';

  @override
  String get viewAction => 'Просмотреть';

  // ── 子代理目录 ──
  @override
  String subagentsTotal(int count) =>
      '$count ${_p(count, 'субагент', 'субагента', 'субагентов')}';

  @override
  String subagentsRunning(int count, int running) =>
      '$count ${_p(count, 'субагент', 'субагента', 'субагентов')}, '
          'из них запущено $running';

  @override
  String get catalogTitle => 'Субагенты';

  @override
  String get parentUnavailableBanner =>
      'Родительская сессия завершена; субагенты доступны только для просмотра, '
          'продолжение невозможно';

  @override
  String get refreshFailedNote =>
      'Не удалось обновить каталог; ниже показано содержимое последней успешной загрузки';

  @override
  String get loadingSubagentsRow => 'Загрузка субагентов…';

  @override
  String get emptySubagentsRow => 'Субагентов пока нет';

  @override
  String diagnosticLine(Object reason) => 'Диагностика ($reason)';

  @override
  String get diagnosticUnavailableSubtitle => 'Этот субагент недоступен';

  @override
  String get modeContinuable => 'Возобновляемый';

  @override
  String get modeOneShot => 'Одноразовый';

  @override
  String get statusRunning => 'Работает';

  @override
  String get collapseBranchTooltip => 'Свернуть';

  @override
  String get expandBranchTooltip => 'Развернуть вложенные';

  @override
  String get sentToast => 'Отправлено';

  @override
  String get interruptRequestedToast => 'Запрошено прерывание';

  @override
  String get loadOlderButton => 'Загрузить более ранние';

  @override
  String partialEventsError(String error) =>
      'Часть событий не загружена: $error';

  @override
  String get noEventsYet => 'У этого субагента пока нет событий';

  @override
  String get viewRawEventsButton => 'Просмотреть исходные события';

  @override
  String get rawEventsTitle => 'Исходные события';

  @override
  String get closeTooltip => 'Закрыть';

  @override
  String get emptyEventText => '(без текстового содержимого)';

  @override
  String truncatedEventText(int total) =>
      '…(обрезано, всего $total ${_p(total, 'символ', 'символа', 'символов')})';

  @override
  String get roleUser => 'Пользователь';

  @override
  String get roleAssistant => 'Ассистент';

  @override
  String get retryAction => 'Повторить';

  @override
  String get composerRunningDisabled => 'Субагент работает; ввод отключён';

  @override
  String get interruptingLabel => 'Прерывание…';

  @override
  String get oneShotEndedNote =>
      'Это запись одноразового выполнения; она завершена и не может быть продолжена';

  @override
  String get parentGoneNote =>
      'Родительская сессия недоступна; продолжить разговор нельзя';

  @override
  String get continueInputHint => 'Сообщение для продолжения…';

  @override
  String get sendAction => 'Отправить';

  // ── 命令与技能菜单 ──
  @override
  String get menuTitleCommandsSkills => 'Команды и навыки';

  @override
  String get menuTitleAll => 'Команды, навыки и плагины';

  @override
  String get searchCommandsSkillsHint => 'Поиск по командам и навыкам';

  @override
  String get searchAllHint => 'Поиск по командам, навыкам и плагинам';

  @override
  String loadFailedMessage(String? detail) =>
      'Не удалось загрузить: ${detail ?? 'неизвестная ошибка'}';

  @override
  String get groupCommandsHeader => 'Команды';

  @override
  String get groupSkillsHeader => 'Навыки';

  @override
  String get groupPluginsHeader => 'Плагины';

  @override
  String get emptyNoCommands => 'Нет доступных команд или навыков';

  @override
  String get emptyNoMatches => 'Совпадений нет';

  @override
  String inputHintSuffix(String hint) => 'Ввод: $hint';

  @override
  String get degradedAgentBusy =>
      'Эта сессия не предоставляет команды (сессия субагента)';

  @override
  String get degradedCatalogPrefix => 'Не удалось загрузить каталог команд';

  // ── 交互卡 ──
  @override
  String get approvalRespondFailed =>
      'Не удалось обработать одобрение. Повторите';

  @override
  String get approvalCardTitle => 'Запрос на одобрение';

  @override
  String get processingLabel => 'Обработка…';

  @override
  String get allowOnceAction => 'Разрешить один раз';

  @override
  String get questionFormTitle => 'Вопрос агента';

  @override
  String get laterAction => 'Позже';

  @override
  String get submitAction => 'Отправить';

  @override
  String get customAnswerHint => 'Свой вариант ответа (необязательно)';

  @override
  String queueDockTitle(int count) => 'Очередь сообщений ($count)';

  @override
  String get removeItemTooltip => 'Убрать';

  @override
  String get steerTooltip => 'Отправить как вмешательство';

  @override
  String get steerDisabledTooltip =>
      'Вмешиваться можно только во время выполнения';

  @override
  String get previewEmptyMessage => '(нет текста сообщения)';

  @override
  String get previewNonTextMessage => '(нетекстовое сообщение)';
  @override
  String get degradedSkills => 'Не удалось загрузить каталог навыков; только команды';

}
