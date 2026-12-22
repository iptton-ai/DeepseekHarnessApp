import 'package:singleman/l10n/sections/pairing.dart';

// pairing 命名空间俄语(ru)实现;«Mobile Access»、pair.sh、dsh web 等为
// 远端界面字面,保留原文。引号 « »。

class PairingRu implements PairingL10n {
  const PairingRu();

  // ── 配对页 ──
  @override
  String get title => 'Сопряжение';

  @override
  String get heroSemantics =>
      'Схема защищённого подключения телефона к компьютеру';

  @override
  String get chooseMethodHint =>
      'Подключитесь к компьютеру с DSH любым из способов';

  @override
  String get scanPairRecommended => 'Сопряжение по QR-коду (рекомендуется)';

  @override
  String get pasteInviteRecommended =>
      'Вставить приглашение для сопряжения (рекомендуется)';

  @override
  String get scanInviteHint =>
      'Отсканируйте QR-код из окна «Mobile Access» на Mac — адрес шлюза зашит '
      'в код, введённый ниже адрес не используется';

  @override
  String get pasteInviteHint =>
      'Вставьте ссылку-приглашение, скопированную из окна «Mobile Access» на '
      'Mac, — адрес шлюза зашит в приглашении, введённый ниже адрес не используется';

  @override
  String get orManualPairing => 'Или сопряжение вручную';

  @override
  String detectedInviteHint(String target) => 'Найдено приглашение · $target';

  @override
  String get detectedInviteAction => 'Подключить';

  @override
  String get gatewayLabel => 'Адрес шлюза (для ручного сопряжения)';

  @override
  String get gatewayHelper =>
      'Введите адрес шлюза → сгенерируйте код сопряжения → введите его в окне '
      '«Mobile Access» на Mac; вставленный «голый» 10-значный код тоже '
      'отправляется на этот адрес';

  @override
  String deviceNameLabel(String name) => 'Имя устройства · $name';

  @override
  String get localDeviceName => 'Это устройство';

  @override
  String get namePlaceholder => '…';

  @override
  String invalidInvite(String origin) =>
      '$origin не содержит действительного приглашения для сопряжения '
      '(отсканируйте QR-код раздела «Mobile Access» в dsh web; либо '
      'отсканируйте камерой системы, нажмите «Копировать» на открывшейся '
      'странице и вставьте сюда)';

  @override
  String get scanOrigin => 'Отсканированное содержимое';

  @override
  String get clipboardOrigin => 'Содержимое буфера обмена';

  @override
  String get directConnectTitle => "Напрямую";

  @override
  String directConnectHint(String label) =>
      'Прямое подключение к $label (та же LAN / Tailscale, без ретранслирующего шлюза)';

  @override
  String get directConnectAction => "Прямое подключение";

  @override
  String directConnectFailed(String detail) =>
      'Ошибка прямого подключения: $detail';

  @override
  String get badAddressFormat =>
      'Неверный формат адреса; поддерживается только http:// или https://';

  @override
  String pairStartFailed(String detail) =>
      'Не удалось начать сопряжение: $detail';

  @override
  String pollFailed(String message) => 'Ошибка опроса: $message';

  @override
  String get codeAlreadyUsed =>
      'Этот код сопряжения уже использован; начните заново';

  @override
  String tokenExpiredNotice(String date) =>
      'Токен сопряжения истёк $date. Выполните сопряжение заново, отсканировав QR-код';

  @override
  String get tokenRejectedNotice =>
      'Сопряжение больше недействительно (шлюз отклонил токен). Выполните сопряжение заново';

  @override
  String get codeExpired => 'Код сопряжения истёк; начните заново';

  @override
  String confirmFailed(String detail) =>
      'Не удалось подтвердить сопряжение: $detail';

  @override
  String selfCode(String code) => 'Код этого устройства $code';

  @override
  String get waitingNoInvite =>
      'Введите этот код на странице «Mobile Access» dsh web на Mac '
      '(или в терминале pair.sh):';

  @override
  String waitingWithInvite(String label, String authority) =>
      'Приглашение по QR-коду от $label готово (шлюз $authority); '
      'Mac примет его автоматически:';

  @override
  String get codeValidDuration => 'Действителен 10 минут';

  @override
  String get waitingForHost => 'Ожидание подтверждения компьютера…';

  @override
  String get cancelAction => 'Отмена';

  @override
  String get pickMatchingHostCode =>
      'Выберите код хоста, совпадающий с показанным в терминале Mac';

  @override
  String anchoredHostCode(String formatted) =>
      'На Mac, к которому вы подключаетесь, должен отображаться код хоста $formatted';

  @override
  String inviteOfferHint(String label) =>
      'От $label — зелёная карточка и есть тот Mac, чей QR-код вы сканировали';

  @override
  String get verifyMatchGuidance =>
      'Если код совпадает с тем, что на экране целевого Mac, подтвердите, '
      'нажав значок ✓ справа на карточке';

  @override
  String get verifyMismatchWarning =>
      'Появился несовпадающий код — возможна вредоносная атака: ваш шлюз '
      '(gateway) мог быть скомпрометирован. Не выбирайте эту карточку';

  @override
  String get scanMatchedBadge => 'Найдено по QR';

  @override
  String offerSubtitle(String hostLabel, int port) =>
      '$hostLabel · туннель $port';

  @override
  String get defaultHostName => 'Mac';

  @override
  String get confirming => 'Подтверждение сопряжения…';

  @override
  String get switchPairedHost => 'Переключиться на сопряжённый хост';

  @override
  String get tapToSwitchHost => 'Нажмите, чтобы переключиться на этот хост';

  @override
  String get generatePairingCode => 'Сгенерировать код сопряжения';

  // ── 扫码页 ──
  @override
  String get qrScanTitle => 'Сопряжение по QR-коду';

  @override
  String get aimAtQrHint =>
      'Наведите камеру на QR-код раздела «Mobile Access» в dsh web на Mac';

  @override
  String get torchOffTooltip => 'Выключить фонарик';

  @override
  String get torchOnTooltip => 'Включить фонарик';

  @override
  String get pasteFromClipboard => 'Вставить из буфера обмена';

  @override
  String get cameraDeniedMessage =>
      'Доступ к камере запрещён.\nРазрешите DshAPP доступ к камере в системных '
      'настройках и повторите попытку; либо отсканируйте камерой системы, '
      'нажмите «Копировать» на открывшейся странице и вернитесь сюда, '
      'чтобы вставить.';

  @override
  String cameraUnavailable(String code) =>
      'Камера недоступна ($code).\nПовторите попытку или вставьте приглашение '
      'из буфера обмена.';

  @override
  String get retryAction => 'Повторить';

  // ── 隐私门 ──
  @override
  String get communityDisclaimer =>
      'Это приложение — сборка для сообщества, оно никак официально не связано '
      'с DeepSeek Harness; задача — удобное мобильное подключение с '
      'устройств HarmonyOS к DeepSeek Harness на вашем компьютере.';

  @override
  List<String> get summaryPoints => const <String>[
    'Инструмент управления терминалом разработчика DeepSeek Harness (dsh), '
        'созданный для программистов',
    'Не собирает никаких данных — ни учётных записей, ни рекламы, '
        'ни статистики, ни слежки',
    'Не предоставляет фоновых и LLM-сервисов; сервисами обеспечивает хост, '
        'к которому вы подключаетесь сами',
    'Сетевое подключение возникает только после нажатия «Согласиться»; '
        'цели подключения настраиваете только вы',
  ];

  @override
  List<PolicySection> get policySections => const <PolicySection>[
    PolicySection('1. Как мы собираем и используем информацию', <String>[
      'DshAPP не собирает персональные данные: нет системы учётных записей, '
          'сбора идентификаторов устройства, статистических/рекламных/'
          'следящих SDK, отчётов о сбоях.',
      'Содержимое ваших сессий передаётся только между вашим устройством и '
          'настроенным вами хостом; мы не участвуем в обмене и не видим его.',
    ]),
    PolicySection('2. Как предоставляются сервисы', <String>[
      'Это приложение — средство управления для инструмента программирования '
          'DeepSeek Harness (dsh); само оно не предоставляет никаких '
          'фоновых и LLM-сервисов.',
      'Все сервисы предоставляются бэкендом, к которому подключаетесь вы '
          '(разработчик), и самим DeepSeek Harness.',
    ]),
    PolicySection('3. Локальные данные и хранение', <String>[
      'Приложение хранит только локально: учётные данные сопряжения (токен '
          'устройства), имя устройства и настройки интерфейса; при удалении '
          'приложения всё стирается.',
      'Имя устройства отправляется только вашему шлюзу при сопряжении или '
          'подключении — для списка «сопряжённых устройств» на стороне хоста.',
    ]),
    PolicySection('4. Системные разрешения', <String>[
      'Сетевое разрешение: подключение к настроенным вами хосту и шлюзу, '
          'передача сессий и управляющих команд.',
      'Разрешение на камеру (мобильные Android/iOS/OHOS): только для '
          'сканирования QR-кодов сопряжения; без фото и видео. Отказ не '
          'влияет на остальные функции — доступны ручной ввод или '
          'сопряжение через буфер обмена. Настольная версия камеру не запрашивает.',
    ]),
    PolicySection('5. Ваши права', <String>[
      'Вы можете в любой момент отозвать разрешения в системных настройках; '
          'удалить все локальные данные, удалив приложение; если политика '
          'вам не подходит — выйти из приложения в любой момент.',
    ]),
    PolicySection('6. Изменения политики и связь с нами', <String>[
      'При существенных изменениях политики мы заново попросим ваше '
          'согласие внутри приложения.',
      'Вопросы и реализация прав на данные: iptton@gmail.com',
    ]),
  ];

  @override
  String get declinedDialogTitle => 'Отклонить и выйти?';

  @override
  String get declinedDialogBody =>
      'Без согласия с Политикой конфиденциальности DshAPP использовать нельзя. '
      'Если сомнения лишь в отдельных пунктах, выберите «Подумать ещё», '
      'либо напишите нам по почте.';

  @override
  String get declineReconsider => 'Подумать ещё';

  @override
  String get declineAndExit => 'Отклонить и выйти';

  @override
  String fullPolicyLine(String url) =>
      'Полная политика конфиденциальности: $url';

  @override
  String get declineAction => 'Отклонить';

  @override
  String get agreeAndContinue => 'Согласиться и продолжить';

  @override
  String get welcomeTitle => 'Добро пожаловать в DshAPP';

  @override
  String get welcomeSubtitle =>
      'Перед использованием прочитайте Политику конфиденциальности и примите её';
}
