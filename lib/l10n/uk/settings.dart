import 'package:singleman/l10n/sections/settings.dart';

// settings 命名空间乌克兰语(uk)实现;provider、loopback、settings.yaml、
// model-unavailable 与命令样例原样保留。复数经本地 [_p] 分支。

/// Українські форми числа: одна (1, 21…) / дві-чотири / п'ять і більше.
String _p(int n, String one, String few, String many) {
  final m10 = n % 10;
  final m100 = n % 100;
  if (m10 == 1 && m100 != 11) return one;
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return few;
  return many;
}

class SettingsUk implements SettingsL10n {
  const SettingsUk();

  @override
  String get language => 'Мова';

  // ---- 设置中心页框 ----
  @override
  String get settingsTitle => 'Налаштування';

  @override
  String get refreshing => 'Оновлення…';

  @override
  String get refreshTooltip => 'Оновити';

  @override
  String get sectionSession => 'Сесія';

  @override
  String get sectionConnection => "З'єднання";

  @override
  String get sectionAppearance => 'Зовнішній вигляд';

  @override
  String get sectionProviders => 'Постачальники моделей';

  @override
  String get sectionGeneral => 'Загальні';

  @override
  String get noProviders => 'Немає доступних постачальників';

  @override
  String reloadFailed(String detail) => 'Не вдалося оновити: $detail';

  @override
  String operationFailed(String detail) => 'Операцію не виконано: $detail';

  @override
  String get conflictReloaded =>
      'Конфігурацію змінено в іншому місці; завантажено актуальну версію';

  // ---- 会话分区 ----
  @override
  String get pickModel => 'Вибір моделі';

  @override
  String get pickModelSubtitle =>
      'Модель і глибина міркувань для поточної сесії';

  // ---- 连接分区 ----
  @override
  String get startPairing => 'Почати спарювання';

  @override
  String get startPairingSubtitle =>
      "Створіть код спарювання для комп'ютера з DSH";

  @override
  String get addHost => 'Додати хост (спарювання)';

  @override
  String get addHostSubtitle =>
      "Створіть код спарювання для іншого комп'ютера з DSH";

  @override
  String get deviceNameTitle => 'Назва пристрою';

  @override
  String deviceNameWithValue(String value) => 'Назва пристрою · $value';

  @override
  String get deviceNameSubtitle =>
      "Назва пристрою, яку побачить комп'ютер під час спарювання";

  @override
  String get connected => "З'єднано";

  @override
  String connectedWith(String machine) => "З'єднано · $machine";

  @override
  String get connectedSessionsAvailable => "З'єднано · сесії доступні";

  @override
  String get disconnected => "Немає з'єднання";

  @override
  String disconnectedWith(String machine) => "$machine · немає з'єднання";

  @override
  String get reconnectingLost =>
      "Зв'язок перервано; повторне з'єднання автоматично";

  @override
  String get dshOnline => 'Сервіс DSH онлайн, сесії доступні';

  @override
  String get tapToSwitchHost => 'Торкніться, щоб перейти до цього хоста';

  @override
  String get reconnect => "Повторне з'єднання";

  @override
  String get removeHost => 'Видалити хост';

  @override
  String removeHostActiveBody(String name) =>
      'Буде видалено облікові дані спарювання «$name»; поточне з\'єднання '
      'перейде до іншого спарованого хоста. Цю дію не можна скасувати.';

  @override
  String removeHostInactiveBody(String name) =>
      'Буде видалено облікові дані спарювання «$name». '
      'Цю дію не можна скасувати.';

  @override
  String get delete => 'Видалити';

  @override
  String get cancel => 'Скасувати';

  // ---- 提供方列表 ----
  @override
  String get routableBadge => 'Маршрутизований';

  @override
  String get notConfigured => 'Не налаштовано';

  @override
  String get customBadge => 'Власний';

  // ---- 通用分区 ----
  @override
  String get defaultPermissionPreset => 'Профіль дозволів за замовчуванням';

  @override
  String permissionUpdatedTo(String preset) =>
      'Профіль дозволів за замовчуванням оновлено: $preset';

  @override
  String get notSet => 'Не задано';

  // ---- 风险确认 ----
  @override
  String get dangerConfirmTitle => 'Підтвердження ризику: повний доступ';

  @override
  String get dangerConfirmBody =>
      '«Повний доступ» (danger-full-access) дає інструментам необмежений '
      'доступ до файлової системи та виконання команд і стосується всіх '
      'сесій, створених далі. Підтвердьте, що ви розумієте та приймаєте '
      'цей ризик.';

  @override
  String get dangerConfirmAccept => 'Я розумію ризик, продовжити';

  // ---- 提供方编辑二级页 ----
  @override
  String get apiKeyRequired => 'Введіть ключ API';

  @override
  String get credentialRefMissing =>
      "У цього постачальника немає прив'язаного посилання на облікові дані; "
      'записати ключ не можна';

  @override
  String get keySaved => 'Ключ збережено';

  @override
  String get invalidBaseUrl => 'Введіть коректну HTTP- або HTTPS-адресу';

  @override
  String get baseUrlSaved => 'Base URL збережено';

  @override
  String get modelsUpdated => 'Список моделей оновлено';

  @override
  String get deleteProvider => 'Видалити постачальника';

  @override
  String deleteProviderBody(String name, String? credentialRef) {
    final refNote = credentialRef != null
        ? ", а також прив'язані облікові дані $credentialRef"
        : '';
    return 'Буде видалено конфігурацію «$name»$refNote. '
        'Цю дію не можна скасувати.';
  }

  @override
  String get deleted => 'Видалено';

  @override
  String get apiKeyLabel => 'Ключ API';

  @override
  String get configuredBadge => 'Налаштовано';

  @override
  String get apiKeyHint =>
      'Введіть ключ, щоб перекрити (значення записується, ніколи не показується)';

  @override
  String get showKeyTooltip => 'Показати ключ';

  @override
  String get hideKeyTooltip => 'Сховати ключ';

  @override
  String get saving => 'Збереження…';

  @override
  String get saveKey => 'Зберегти ключ';

  @override
  String get baseUrlLabel => 'Base URL';

  @override
  String get saveBaseUrl => 'Зберегти Base URL';

  @override
  String get modelsLabel => 'Моделі';

  @override
  String get noModels => 'Моделей поки немає';

  @override
  String get discovering => 'Отримання…';

  @override
  String get discoverModelsAction => 'Отримати доступні моделі';

  @override
  String discoverFailed(String detail) => 'Не вдалося отримати: $detail';

  @override
  String get discoveredEmpty =>
      'Запит пройшов, але доступних моделей не знайдено';

  @override
  String get availableModelsLabel => 'Доступні моделі (позначте та застосуйте)';

  @override
  String get applying => 'Застосування…';

  @override
  String get applySelectedModels => 'Застосувати вибрані моделі';

  @override
  String get deleting => 'Видалення…';

  @override
  String get providerKeyConfigured => 'Ключ налаштовано';

  @override
  String get credentialsMissing => 'Облікові дані відсутні';

  @override
  String get credentialsNoRef => 'Немає посилання на облікові дані';

  @override
  String get semanticCredentialsConfigured => 'Облікові дані налаштовано';

  @override
  String get semanticCredentialsNone => 'Облікові дані не налаштовано';

  // ---- 页面杂项 ----
  @override
  String get readOnlyNotice =>
      'Поточна конфігурація лише для читання; переглядати можна, '
      'зберігати та видаляти не можна.';

  @override
  String get privilegeNote =>
      "Постачальники моделей і загальні налаштування доступні лише за "
      "настільного локального (loopback) чи авторизованого віддаленого "
      "з'єднання";

  @override
  String get retry => 'Повторити';

  // ---- 连接配置对话框 ----
  @override
  String get connectHostTitle => "З'єднання з хостом DSH";

  @override
  String get connectLanHelper =>
      'LAN-хосту потрібно: dsh web --host <IP> --trusted-host <authority>';

  @override
  String get connectAction => "Під'єднатися";

  @override
  String get privilegeHiddenNote =>
      "Функція доступна лише за настільного локального (loopback) з'єднання";

  // ---- 模型选择器 ----
  @override
  String loadFailed(String error) => 'Не вдалося завантажити: $error';

  @override
  String get unroutableWarning =>
      'Поточний provider не маршрутизується: надсилання поверне '
      'model-unavailable';

  @override
  String get reasoningEffortLabel => 'Глибина міркувань';

  @override
  String get selectModel => 'Вибір моделі';

  @override
  String get apply => 'Застосувати';

  // ---- 设备名对话框 ----
  @override
  String get deviceNameInvalid =>
      'Назва не може бути порожньою або «localhost» (від 1 до 32 символів)';

  @override
  String get deviceNameFieldLabel => 'Назва пристрою';

  @override
  String get deviceNameHint => 'наприклад iPhone-Home або Android-Pixel8';

  @override
  String get save => 'Зберегти';

  // ---- 主题行 ----
  @override
  String get themeSaveFailedRestored =>
      'Не вдалося зберегти тему; відновлено попередній вибір';

  @override
  String get themeLight => 'Світла';

  @override
  String get themeDark => 'Темна';

  @override
  String get themeSystem => 'Системна';

  @override
  String themeSegmentSemantics(String label) => '$label тема';

  // ---- 首用引导 ----
  @override
  String get welcomeEyebrow => 'Ваше робоче середовище ШІ';

  @override
  String get welcomeTitle => 'Ласкаво просимо до DshAPP';

  @override
  String get welcomeBody =>
      'DshAPP — клієнт Flutter для настільного GUI dsh у двох варіантах: '
      'настільному та мобільному. Настільний дає повноцінні робочі області '
      'та налаштування; мобільний оптимізовано під дотики — щоденні дії '
      'одним торканням; обидва варіанти використовують ті самі сесії '
      'та конфігурацію.';

  @override
  List<String> get welcomeTags => const <String>[
    'Настільний + мобільний',
    'Синхронізація сесій',
    'Оптимізація під дотики',
  ];

  @override
  String get connectStepEyebrow => "З'єднання: зрозуміло й під контролем";

  @override
  String get connectStepTitle => "Варіанти з'єднання";

  @override
  String get connectStepBody =>
      "Локальне (loopback) або авторизоване віддалене з'єднання відкриває "
      'повні налаштування, облікові дані та конфігурацію моделей. '
      "Неавторизоване з'єднання через LAN зберігає базові можливості чату, "
      'схвалень і черги; привілейовані панелі ховаються автоматично. '
      "Перед з'єднанням переконайтеся, що довіряєте хостові.";

  @override
  List<String> get connectStepTags => const <String>[
    'Loopback · усі функції',
    'Авторизований remote · усі функції',
    'LAN · базові функції',
  ];

  @override
  String get readyEyebrow => 'Усе готово';

  @override
  String get readyTitle => 'Почати роботу';

  @override
  String get readyBody =>
      'Створіть або виберіть сесію й починайте спілкування; робочі області '
      "перемикаються в бічній панелі, а налаштування — зовнішній вигляд, "
      "з'єднання та моделі — завжди доступні внизу бічної панелі. "
      'Приємної роботи!';

  @override
  List<String> get readyTags => const <String>[
    'Вибрати сесію',
    'Змінити робочу область',
    'Налаштовувати на ходу',
  ];

  @override
  String get onboardingBack => 'Назад';

  @override
  String get onboardingNext => 'Далі';

  @override
  String get onboardingFinish => 'Готово';

  // ---- 关注聚合弹窗 ----
  @override
  String get attentionTitle => 'Потребує вашої уваги';

  @override
  String get attentionEmpty => 'Очікуючих елементів поки немає';

  @override
  String get attendLater => 'Відкласти';

  @override
  String get awaitingApprovalAndAnswer => 'Чекає схвалення та відповіді';

  @override
  String get awaitingApproval => 'Чекає схвалення';

  @override
  String get awaitingAnswer => 'Чекає відповіді';

  // ---- 任务面板 ----
  @override
  String get todoPanelTitle => 'Завдання';

  @override
  String todoDone(int n) => '$n завершено';

  @override
  String todoInProgress(int n) => '$n виконується';

  @override
  String todoPending(int n) => '$n у черзі';

  @override
  String get todoSummaryEmpty => '0 завдань';

  // ---- 统计条 ----
  @override
  String statsTurnsSteps(int turns, int steps) =>
      '$turns ${_p(turns, 'хід', 'ходи', 'ходів')} · '
      '$steps ${_p(steps, 'крок', 'кроки', 'кроків')}';

  @override
  String statsLlmDuration(String duration) => 'LLM $duration';

  @override
  String statsToolDuration(String duration) => 'Інструменти $duration';

  @override
  String statsTtftMean(String duration) => 'TTFT у середньому $duration';

  @override
  String statsCacheHit(int percent) => 'Влучання в кеш: $percent%';

  @override
  String statsTokensIO(String input, String output) =>
      'Введення $input · виведення $output';

  // ---- 目录浏览弹层 ----
  @override
  String get chooseDirectory => 'Вибір каталогу';

  @override
  String get closeTooltip => 'Закрити';

  @override
  String get homeCrumb => 'Додому';

  @override
  String get showHiddenEntries => 'Показувати приховані елементи';

  @override
  String get folderNameHint => 'Назва нової папки';

  @override
  String get createFolder => 'Створити';

  @override
  String get chooseThisDirectory => 'Вибрати цей каталог';

  @override
  String get directoryEmpty => 'Каталог порожній';
  // ---- 消息多选 ----
  @override
  String get selectAuxiliaryTitle => 'Враховувати роздуми та інструменти';
  @override
  String get selectAuxiliarySubtitle =>
      'Якщо увімкнено, вибір охопить текст роздумів і викликів інструментів';

  // ---- показ кроків роботи ----
  @override
  String get transcriptViewTitle => 'Відомості про роботу';

  @override
  String get transcriptViewSubtitle =>
      'Виберіть, скільки деталей викликів інструментів показувати';

  @override
  String get transcriptModeCompact => 'Компактно';

  @override
  String get transcriptModeStandard => 'Стандартно';

  @override
  String get transcriptModeDetailed => 'Докладно';

  @override
  String get transcriptModeVerbose => 'Розгорнуто';
}
