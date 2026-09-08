import 'package:singleman/l10n/sections/cordis.dart';

// cordis 命名空间乌克兰语(uk)实现;@pluginId、/name、wire 原值不翻译。

/// Українські форми числа: одна (1, 21…) / дві-чотири / п'ять і більше.
String _p(int n, String one, String few, String many) {
  final m10 = n % 10;
  final m100 = n % 100;
  if (m10 == 1 && m100 != 11) return one;
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return few;
  return many;
}

class CordisUk implements CordisL10n {
  const CordisUk();

  // ── 插件面板 ──
  @override
  String get pluginsTitle => 'Плагіни';

  @override
  String runningCountShort(int count) => 'Запущено: $count';

  @override
  String get pendingApprovalChip => 'Очікує схвалення';

  @override
  String get approvalRunAction => 'Запустити';

  @override
  String get approvalUpdateAction => 'Оновити';

  @override
  String approvalLine(String pluginId, String action) =>
      '$pluginId · $action — потрібне схвалення';

  @override
  String get declineAction => 'Відхилити';

  @override
  String get trustAndApprove => 'Довірити та схвалити';

  @override
  String get approveAction => 'Схвалити';

  @override
  String headerCounts(int approvals, int running) =>
      'Очікують: $approvals · Працюють: $running';

  @override
  String get refreshTooltip => 'Оновити';

  @override
  String get fetchFailedFallback => 'Не вдалося отримати дані';

  @override
  String get sectionThisSession => 'Ця сесія';

  @override
  String get sectionOtherSessions => 'Інші сесії';

  @override
  String get sectionAllPlugins => 'Усі плагіни';

  @override
  String sessionOwnerLine(String shortId) => 'Сесія $shortId';

  @override
  String get emptyInventory =>
      'На цьому хості немає динамічних плагінів';

  @override
  String get runAction => 'Запустити';

  @override
  String get updateAction => 'Оновити';

  @override
  String get stopAction => 'Зупинити';

  @override
  String get removePluginTitle => 'Видалити плагін';

  @override
  String removePluginBody(String pluginId, int versionCount) {
    if (versionCount == 1) {
      return 'Буде видалено $pluginId разом з його єдиною версією. '
          'Цю дію не можна скасувати.';
    }
    return 'Буде видалено $pluginId і всі його $versionCount '
        '${_p(versionCount, 'версія', 'версії', 'версій')}. '
        'Цю дію не можна скасувати.';
  }

  @override
  String get removeAction => 'Видалити';

  @override
  String get cancelAction => 'Скасувати';

  @override
  String approvalToast(String name) =>
      'Плагін «$name» запитує схвалення';

  @override
  String get viewAction => 'Переглянути';

  // ── 子代理目录 ──
  @override
  String subagentsTotal(int count) =>
      '$count ${_p(count, 'субагент', 'субагенти', 'субагентів')}';

  @override
  String subagentsRunning(int count, int running) =>
      '$count ${_p(count, 'субагент', 'субагенти', 'субагентів')}, '
          'з них запущено $running';

  @override
  String get catalogTitle => 'Субагенти';

  @override
  String get parentUnavailableBanner =>
      'Батьківську сесію завершено; субагенти доступні лише для перегляду, '
          'продовження неможливе';

  @override
  String get refreshFailedNote =>
      'Не вдалося оновити каталог; нижче показано вміст останнього успішного '
          'завантаження';

  @override
  String get loadingSubagentsRow => 'Завантаження субагентів…';

  @override
  String get emptySubagentsRow => 'Субагентів поки немає';

  @override
  String diagnosticLine(Object reason) => 'Діагностика ($reason)';

  @override
  String get diagnosticUnavailableSubtitle => 'Цей субагент недоступний';

  @override
  String get modeContinuable => 'Поновлюваний';

  @override
  String get modeOneShot => 'Одноразовий';

  @override
  String get statusRunning => 'Працює';

  @override
  String get collapseBranchTooltip => 'Згорнути';

  @override
  String get expandBranchTooltip => 'Розгорнути вкладені';

  @override
  String get sentToast => 'Надіслано';

  @override
  String get interruptRequestedToast => 'Запит на переривання надіслано';

  @override
  String get loadOlderButton => 'Завантажити попередні';

  @override
  String partialEventsError(String error) =>
      'Частину подій не завантажено: $error';

  @override
  String get noEventsYet => 'У цього субагента поки немає подій';

  @override
  String get viewRawEventsButton => 'Переглянути вихідні події';

  @override
  String get rawEventsTitle => 'Вихідні події';

  @override
  String get closeTooltip => 'Закрити';

  @override
  String get emptyEventText => '(без текстового вмісту)';

  @override
  String truncatedEventText(int total) =>
      '…(обрізано, всього $total ${_p(total, 'символ', 'символи', 'символів')})';

  @override
  String get roleUser => 'Користувач';

  @override
  String get roleAssistant => 'Асистент';

  @override
  String get retryAction => 'Повторити';

  @override
  String get composerRunningDisabled =>
      'Субагент працює; введення вимкнено';

  @override
  String get interruptingLabel => 'Переривання…';

  @override
  String get oneShotEndedNote =>
      'Це запис одноразового виконання; він завершений і не може бути продовжений';

  @override
  String get parentGoneNote =>
      'Батьківська сесія недоступна; продовжити розмову не можна';

  @override
  String get continueInputHint => 'Повідомлення для продовження…';

  @override
  String get sendAction => 'Надіслати';

  // ── 命令与技能菜单 ──
  @override
  String get menuTitleCommandsSkills => 'Команди та навички';

  @override
  String get menuTitleAll => 'Команди, навички та плагіни';

  @override
  String get searchCommandsSkillsHint => 'Пошук серед команд і навичок';

  @override
  String get searchAllHint => 'Пошук серед команд, навичок і плагінів';

  @override
  String loadFailedMessage(String? detail) =>
      "Не вдалося завантажити: ${detail ?? 'невідома помилка'}";

  @override
  String get groupCommandsHeader => 'Команди';

  @override
  String get groupSkillsHeader => 'Навички';

  @override
  String get groupPluginsHeader => 'Плагіни';

  @override
  String get emptyNoCommands => 'Немає доступних команд або навичок';

  @override
  String get emptyNoMatches => 'Збігів немає';

  @override
  String inputHintSuffix(String hint) => 'Введення: $hint';

  @override
  String get degradedAgentBusy =>
      'Ця сесія не надає команд (сесія субагента)';

  @override
  String get degradedCatalogPrefix =>
      'Не вдалося завантажити каталог команд';

  // ── 交互卡 ──
  @override
  String get approvalRespondFailed =>
      'Не вдалося обробити схвалення. Повторіть';

  @override
  String get approvalCardTitle => 'Запит на схвалення';

  @override
  String get processingLabel => 'Обробка…';

  @override
  String get allowOnceAction => 'Дозволити один раз';

  @override
  String get questionFormTitle => 'Питання агента';

  @override
  String get laterAction => 'Пізніше';

  @override
  String get submitAction => 'Надіслати';

  @override
  String get customAnswerHint => "Свій варіант відповіді (необов'язково)";

  @override
  String queueDockTitle(int count) => 'Черга повідомлень ($count)';

  @override
  String get removeItemTooltip => 'Прибрати';

  @override
  String get steerTooltip => 'Надіслати як втручання';

  @override
  String get steerDisabledTooltip =>
      'Втручатися можна лише під час виконання';

  @override
  String get previewEmptyMessage => '(немає тексту повідомлення)';

  @override
  String get previewNonTextMessage => '(нетекстове повідомлення)';
  @override
  String get degradedSkills => 'Не вдалося завантажити каталог навичок; лише команди';

}
