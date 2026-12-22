import 'package:singleman/l10n/sections/settings.dart';

// settings 命名空间俄语(ru)实现;provider、loopback、settings.yaml、
// model-unavailable 与命令样例原样保留。复数经本地 [_p] 分支。

/// Русские формы числа: одна (1, 21…) / две-четыре / пять+.
String _p(int n, String one, String few, String many) {
  final m10 = n % 10;
  final m100 = n % 100;
  if (m10 == 1 && m100 != 11) return one;
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return few;
  return many;
}

class SettingsRu implements SettingsL10n {
  const SettingsRu();

  @override
  String get language => 'Язык';

  // ---- 设置中心页框 ----
  @override
  String get settingsTitle => 'Настройки';

  @override
  String get refreshing => 'Обновление…';

  @override
  String get refreshTooltip => 'Обновить';

  @override
  String get sectionSession => 'Сессия';

  @override
  String get sectionConnection => 'Подключение';

  @override
  String get sectionAppearance => 'Внешний вид';

  @override
  String get sectionProviders => 'Поставщики моделей';

  @override
  String get sectionGeneral => 'Общие';

  @override
  String get noProviders => 'Нет доступных поставщиков';

  @override
  String reloadFailed(String detail) => 'Не удалось обновить: $detail';

  @override
  String operationFailed(String detail) => 'Операция не выполнена: $detail';

  @override
  String get conflictReloaded =>
      'Конфигурация изменена в другом месте; загружена актуальная версия';

  // ---- 会话分区 ----
  @override
  String get pickModel => 'Выбор модели';

  @override
  String get pickModelSubtitle =>
      'Модель и глубина рассуждений для текущей сессии';

  // ---- 连接分区 ----
  @override
  String get startPairing => 'Начать сопряжение';

  @override
  String get startPairingSubtitle =>
      'Сгенерируйте код сопряжения для компьютера с DSH';

  @override
  String get addHost => 'Добавить хост (сопряжение)';

  @override
  String get addHostSubtitle =>
      'Сгенерируйте код сопряжения для другого компьютера с DSH';

  @override
  String get deviceNameTitle => 'Имя устройства';

  @override
  String deviceNameWithValue(String value) => 'Имя устройства · $value';

  @override
  String get deviceNameSubtitle =>
      'Имя устройства, которое увидит компьютер при сопряжении';

  @override
  String get connected => 'Подключено';

  @override
  String connectedWith(String machine) => 'Подключено · $machine';

  @override
  String get connectedSessionsAvailable => 'Подключено · сессии доступны';

  @override
  String get disconnected => 'Нет подключения';

  @override
  String disconnectedWith(String machine) => '$machine · нет подключения';

  @override
  String get reconnectingLost =>
      'Связь прервана; переподключаемся автоматически';

  @override
  String get dshOnline => 'Сервис DSH онлайн, сессии доступны';

  @override
  String get tapToSwitchHost => 'Нажмите, чтобы переключиться на этот хост';

  @override
  String get reconnect => 'Переподключить';

  @override
  String get removeHost => 'Удалить хост';

  @override
  String removeHostActiveBody(String name) =>
      'Будут удалены учётные данные сопряжения «$name»; текущее подключение '
      'переключится на другой сопряжённый хост. Действие необратимо.';

  @override
  String removeHostInactiveBody(String name) =>
      'Будут удалены учётные данные сопряжения «$name». Действие необратимо.';

  @override
  String get delete => 'Удалить';

  @override
  String get cancel => 'Отмена';

  // ---- 提供方列表 ----
  @override
  String get routableBadge => 'Маршрутизируемый';

  @override
  String get notConfigured => 'Не настроено';

  @override
  String get customBadge => 'Пользовательский';

  // ---- 通用分区 ----
  @override
  String get defaultPermissionPreset => 'Профиль разрешений по умолчанию';

  @override
  String permissionUpdatedTo(String preset) =>
      'Профиль разрешений по умолчанию обновлён: $preset';

  @override
  String get notSet => 'Не задано';

  // ---- 风险确认 ----
  @override
  String get dangerConfirmTitle => 'Подтверждение риска: полный доступ';

  @override
  String get dangerConfirmBody =>
      '«Полный доступ» (danger-full-access) даёт инструментам неограниченный '
      'доступ к файловой системе и выполнению команд и влияет на все '
      'сессии, созданные далее. Подтвердите, что вы понимаете и принимаете '
      'этот риск.';

  @override
  String get dangerConfirmAccept => 'Я понимаю риск, продолжить';

  // ---- 提供方编辑二级页 ----
  @override
  String get apiKeyRequired => 'Введите ключ API';

  @override
  String get credentialRefMissing =>
      'У этого поставщика нет привязанной ссылки на учётные данные; '
      'записать ключ нельзя';

  @override
  String get keySaved => 'Ключ сохранён';

  @override
  String get invalidBaseUrl => 'Введите корректный HTTP- или HTTPS-адрес';

  @override
  String get baseUrlSaved => 'Base URL сохранён';

  @override
  String get modelsUpdated => 'Список моделей обновлён';

  @override
  String get deleteProvider => 'Удалить поставщика';

  @override
  String deleteProviderBody(String name, String? credentialRef) {
    final refNote = credentialRef != null
        ? ', а также привязанные учётные данные $credentialRef'
        : '';
    return 'Будет удалена конфигурация «$name»$refNote. Действие необратимо.';
  }

  @override
  String get deleted => 'Удалено';

  @override
  String get apiKeyLabel => 'Ключ API';

  @override
  String get configuredBadge => 'Настроено';

  @override
  String get apiKeyHint =>
      'Введите ключ, чтобы переопределить (значение записывается, никогда не показывается)';

  @override
  String get showKeyTooltip => 'Показать ключ';

  @override
  String get hideKeyTooltip => 'Скрыть ключ';

  @override
  String get saving => 'Сохранение…';

  @override
  String get saveKey => 'Сохранить ключ';

  @override
  String get baseUrlLabel => 'Base URL';

  @override
  String get saveBaseUrl => 'Сохранить Base URL';

  @override
  String get modelsLabel => 'Модели';

  @override
  String get noModels => 'Моделей пока нет';

  @override
  String get discovering => 'Получение…';

  @override
  String get discoverModelsAction => 'Получить доступные модели';

  @override
  String discoverFailed(String detail) => 'Не удалось получить: $detail';

  @override
  String get discoveredEmpty =>
      'Запрос прошёл, но доступных моделей не нашлось';

  @override
  String get availableModelsLabel => 'Доступные модели (отметьте и примените)';

  @override
  String get applying => 'Применение…';

  @override
  String get applySelectedModels => 'Применить выбранные модели';

  @override
  String get deleting => 'Удаление…';

  @override
  String get providerKeyConfigured => 'Ключ настроен';

  @override
  String get credentialsMissing => 'Учётные данные отсутствуют';

  @override
  String get credentialsNoRef => 'Нет ссылки на учётные данные';

  @override
  String get semanticCredentialsConfigured => 'Учётные данные настроены';

  @override
  String get semanticCredentialsNone => 'Учётные данные не настроены';

  // ---- 页面杂项 ----
  @override
  String get readOnlyNotice =>
      'Текущая конфигурация только для чтения; просматривать можно, '
      'сохранять и удалять нельзя.';

  @override
  String get privilegeNote =>
      'Поставщики моделей и общие настройки доступны только при настольном '
      'локальном (loopback) или авторизованном удалённом подключении';

  @override
  String get retry => 'Повторить';

  // ---- 连接配置对话框 ----
  @override
  String get connectHostTitle => 'Подключение к хосту DSH';

  @override
  String get connectLanHelper =>
      'LAN-хосту требуется: dsh web --host <IP> --trusted-host <authority>';

  @override
  String get connectAction => 'Подключиться';

  @override
  String get privilegeHiddenNote =>
      'Функция доступна только при настольном локальном (loopback) подключении';

  // ---- 模型选择器 ----
  @override
  String loadFailed(String error) => 'Не удалось загрузить: $error';

  @override
  String get unroutableWarning =>
      'Текущий provider не маршрутизируется: отправка вернёт model-unavailable';

  @override
  String get reasoningEffortLabel => 'Глубина рассуждений';

  @override
  String get selectModel => 'Выбор модели';

  @override
  String get apply => 'Применить';

  // ---- 设备名对话框 ----
  @override
  String get deviceNameInvalid =>
      'Имя не может быть пустым или «localhost» (от 1 до 32 символов)';

  @override
  String get deviceNameFieldLabel => 'Имя устройства';

  @override
  String get deviceNameHint => 'например iPhone-Home или Android-Pixel8';

  @override
  String get save => 'Сохранить';

  // ---- 主题行 ----
  @override
  String get themeSaveFailedRestored =>
      'Не удалось сохранить тему; восстановлен предыдущий выбор';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get themeSystem => 'Системная';

  @override
  String themeSegmentSemantics(String label) => '$label тема';

  // ---- 首用引导 ----
  @override
  String get welcomeEyebrow => 'Ваша рабочая среда ИИ';

  @override
  String get welcomeTitle => 'Добро пожаловать в DshAPP';

  @override
  String get welcomeBody =>
      'DshAPP — клиент Flutter для настольного GUI dsh в двух вариантах: '
      'настольном и мобильном. Настольный даёт полноценные рабочие области '
      'и настройки; мобильный оптимизирован под касания — повседневные '
      'действия в один тап; оба варианта используют одни и те же сессии '
      'и конфигурацию.';

  @override
  List<String> get welcomeTags => const <String>[
    'Настольный + мобильный',
    'Синхронизация сессий',
    'Оптимизация под касания',
  ];

  @override
  String get connectStepEyebrow => 'Подключения: ясно и под контролем';

  @override
  String get connectStepTitle => 'Варианты подключения';

  @override
  String get connectStepBody =>
      'Локальное (loopback) или авторизованное удалённое подключение открывает '
      'полные настройки, учётные данные и конфигурацию моделей. '
      'Неавторизованное подключение по LAN сохраняет базовые возможности '
      'чата, одобрений и очереди; привилегированные панели скрываются '
      'автоматически. Перед подключением убедитесь, что доверяете хосту.';

  @override
  List<String> get connectStepTags => const <String>[
    'Loopback · все функции',
    'Авторизованный remote · все функции',
    'LAN · базовые функции',
  ];

  @override
  String get readyEyebrow => 'Всё готово';

  @override
  String get readyTitle => 'Начать работу';

  @override
  String get readyBody =>
      'Создайте или выберите сессию и начинайте общение; рабочие области '
      'переключаются в боковой панели, а настройки — внешний вид, '
      'подключение и модели — всегда доступны внизу боковой панели. '
      'Приятной работы!';

  @override
  List<String> get readyTags => const <String>[
    'Выбрать сессию',
    'Сменить рабочую область',
    'Настраивать на ходу',
  ];

  @override
  String get onboardingBack => 'Назад';

  @override
  String get onboardingNext => 'Далее';

  @override
  String get onboardingFinish => 'Готово';

  // ---- 关注聚合弹窗 ----
  @override
  String get attentionTitle => 'Требует вашего внимания';

  @override
  String get attentionEmpty => 'Ожидающих элементов пока нет';

  @override
  String get attendLater => 'Отложить';

  @override
  String get awaitingApprovalAndAnswer => 'Ждёт одобрения и ответа';

  @override
  String get awaitingApproval => 'Ждёт одобрения';

  @override
  String get awaitingAnswer => 'Ждёт ответа';

  // ---- 任务面板 ----
  @override
  String get todoPanelTitle => 'Задачи';

  @override
  String todoDone(int n) => '$n завершено';

  @override
  String todoInProgress(int n) => '$n выполняется';

  @override
  String todoPending(int n) => '$n в очереди';

  @override
  String get todoSummaryEmpty => '0 задач';

  // ---- 统计条 ----
  @override
  String statsTurnsSteps(int turns, int steps) =>
      '$turns ${_p(turns, 'ход', 'хода', 'ходов')} · '
      '$steps ${_p(steps, 'шаг', 'шага', 'шагов')}';

  @override
  String statsLlmDuration(String duration) => 'LLM $duration';

  @override
  String statsToolDuration(String duration) => 'Инструменты $duration';

  @override
  String statsTtftMean(String duration) => 'TTFT в среднем $duration';

  @override
  String statsCacheHit(int percent) => 'Попадания в кэш: $percent%';

  @override
  String statsTokensIO(String input, String output) =>
      'Ввод $input · вывод $output';

  // ---- 目录浏览弹层 ----
  @override
  String get chooseDirectory => 'Выбор каталога';

  @override
  String get closeTooltip => 'Закрыть';

  @override
  String get homeCrumb => 'Домой';

  @override
  String get showHiddenEntries => 'Показывать скрытые элементы';

  @override
  String get folderNameHint => 'Название новой папки';

  @override
  String get createFolder => 'Создать';

  @override
  String get chooseThisDirectory => 'Выбрать этот каталог';

  @override
  String get directoryEmpty => 'Каталог пуст';
  // ---- 消息多选 ----
  @override
  String get selectAuxiliaryTitle => 'Учитывать размышления и инструменты';
  @override
  String get selectAuxiliarySubtitle =>
      'Если включено, в выборку попадут текст размышлений и вызовов инструментов';

  // ---- показ шагов работы ----
  @override
  String get transcriptViewTitle => 'Сведения о работе';

  @override
  String get transcriptViewSubtitle =>
      'Выберите, сколько деталей вызовов инструментов показывать';

  @override
  String get transcriptModeCompact => 'Компактно';

  @override
  String get transcriptModeStandard => 'Стандартно';

  @override
  String get transcriptModeDetailed => 'Подробно';

  @override
  String get transcriptModeVerbose => 'Развёрнуто';
}
