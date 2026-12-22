import 'package:singleman/l10n/sections/pairing.dart';

// pairing 命名空间乌克兰语(uk)实现;«Mobile Access»、pair.sh、dsh web
// 等为远端界面字面,保留原文。引号 « »。

class PairingUk implements PairingL10n {
  const PairingUk();

  // ── 配对页 ──
  @override
  String get title => 'Спарювання';

  @override
  String get heroSemantics =>
      "Схема захищеного з'єднання телефону з комп'ютером";

  @override
  String get chooseMethodHint =>
      "Під'єднайтеся до комп'ютера з DSH будь-яким зі способів";

  @override
  String get scanPairRecommended => 'Спарювання за QR-кодом (рекомендовано)';

  @override
  String get pasteInviteRecommended =>
      'Вставити запрошення для спарювання (рекомендовано)';

  @override
  String get scanInviteHint =>
      'Відскануйте QR-код з вікна «Mobile Access» на Mac — адреса шлюзу зашита '
      'в коді, введена нижче адреса не використовується';

  @override
  String get pasteInviteHint =>
      'Вставте посилання-запрошення, скопійоване з вікна «Mobile Access» на '
      "Mac, — адреса шлюзу зашита в запрошенні, введена нижче адреса не "
      'використовується';

  @override
  String get orManualPairing => 'Або спарювання вручну';

  @override
  String detectedInviteHint(String target) => 'Знайдено запрошення · $target';

  @override
  String get detectedInviteAction => 'Підключити';

  @override
  String get gatewayLabel => 'Адреса шлюзу (для ручного спарювання)';

  @override
  String get gatewayHelper =>
      'Введіть адресу шлюзу → створіть код спарювання → введіть його у вікні '
      '«Mobile Access» на Mac; вставлений «голий» 10-значний код теж '
      'надсилається на цю адресу';

  @override
  String deviceNameLabel(String name) => 'Назва пристрою · $name';

  @override
  String get localDeviceName => 'Цей пристрій';

  @override
  String get namePlaceholder => '…';

  @override
  String invalidInvite(String origin) =>
      '$origin не містить дійсного запрошення для спарювання (відскануйте '
      'QR-код розділу «Mobile Access» у dsh web; або відскануйте камерою '
      'системи, натисніть «Копіювати» на сторінці, що відкрилася, '
      'і вставте сюди)';

  @override
  String get scanOrigin => 'Відсканований вміст';

  @override
  String get clipboardOrigin => 'Вміст буфера обміну';

  @override
  String get directConnectTitle => "Напряму";

  @override
  String directConnectHint(String label) =>
      'Пряме підключення до $label (та сама LAN / Tailscale, без шлюзу ретрансляції)';

  @override
  String get directConnectAction => "Пряме підключення";

  @override
  String directConnectFailed(String detail) =>
      'Помилка прямого підключення: $detail';

  @override
  String get badAddressFormat =>
      'Неправильний формат адреси; підтримуються лише http:// або https://';

  @override
  String pairStartFailed(String detail) =>
      'Не вдалося розпочати спарювання: $detail';

  @override
  String pollFailed(String message) => 'Помилка опитування: $message';

  @override
  String get codeAlreadyUsed =>
      'Цей код спарювання вже використано; почніть заново';

  @override
  String tokenExpiredNotice(String date) =>
      'Токен сопряження минув $date. Виконайте сопряження знову, відсканувавши QR-код';

  @override
  String get tokenRejectedNotice =>
      'Сопряження більше недійсне (шлюз відхилив токен). Виконайте сопряження знову';

  @override
  String get codeExpired => 'Термін дії коду спарювання минув; почніть заново';

  @override
  String confirmFailed(String detail) =>
      'Не вдалося підтвердити спарювання: $detail';

  @override
  String selfCode(String code) => 'Код цього пристрою $code';

  @override
  String get waitingNoInvite =>
      'Введіть цей код на сторінці «Mobile Access» dsh web на Mac '
      '(або в терміналі pair.sh):';

  @override
  String waitingWithInvite(String label, String authority) =>
      'Запрошення за QR-кодом від $label готове (шлюз $authority); '
      'Mac прийме його автоматично:';

  @override
  String get codeValidDuration => 'Дійсний 10 хвилин';

  @override
  String get waitingForHost => "Очікування підтвердження комп'ютера…";

  @override
  String get cancelAction => 'Скасувати';

  @override
  String get pickMatchingHostCode =>
      'Виберіть код хоста, який збігається з показаним у терміналі Mac';

  @override
  String anchoredHostCode(String formatted) =>
      "На Mac, до якого ви під'єднуєтеся, має бути показаний код хоста $formatted";

  @override
  String inviteOfferHint(String label) =>
      'Від $label — зелена картка це і є той Mac, QR-код якого ви сканували';

  @override
  String get verifyMatchGuidance =>
      'Якщо код збігається з тим, що на екрані цільового Mac, підтвердіть, '
      'натиснувши значок ✓ праворуч на картці';

  @override
  String get verifyMismatchWarning =>
      "З'явився код, що не збігається, — можлива зловмисна атака: ваш шлюз "
      '(gateway) міг бути скомпрометованим. Не обирайте цю картку';

  @override
  String get scanMatchedBadge => 'Знайдено за QR';

  @override
  String offerSubtitle(String hostLabel, int port) =>
      '$hostLabel · тунель $port';

  @override
  String get defaultHostName => 'Mac';

  @override
  String get confirming => 'Підтвердження спарювання…';

  @override
  String get switchPairedHost => 'Перейти до спарованих хостів';

  @override
  String get tapToSwitchHost => 'Торкніться, щоб перейти до цього хоста';

  @override
  String get generatePairingCode => 'Створити код спарювання';

  // ── 扫码页 ──
  @override
  String get qrScanTitle => 'Спарювання за QR-кодом';

  @override
  String get aimAtQrHint =>
      'Наведіть камеру на QR-код розділу «Mobile Access» у dsh web на Mac';

  @override
  String get torchOffTooltip => 'Вимкнути ліхтарик';

  @override
  String get torchOnTooltip => 'Увімкнути ліхтарик';

  @override
  String get pasteFromClipboard => 'Вставити з буфера обміну';

  @override
  String get cameraDeniedMessage =>
      'Доступ до камери заборонено.\nДозвольте DshAPP доступ до камери в '
      'системних налаштуваннях і повторіть спробу; або відскануйте камерою '
      'системи, натисніть «Копіювати» на сторінці, що відкрилася, '
      'і поверніться сюди, щоб вставити.';

  @override
  String cameraUnavailable(String code) =>
      'Камера недоступна ($code).\nПовторіть спробу або вставте запрошення '
      'з буфера обміну.';

  @override
  String get retryAction => 'Повторити';

  // ── 隐私门 ──
  @override
  String get communityDisclaimer =>
      'Цей застосунок — збірка для спільноти й офіційно не пов\'язана з '
      'DeepSeek Harness; її мета — зручне мобільне з\'єднання з пристроїв '
      'HarmonyOS до DeepSeek Harness на вашому комп\'ютері.';

  @override
  List<String> get summaryPoints => const <String>[
    'Інструмент керування терміналом розробника DeepSeek Harness (dsh), '
        'створений для програмістів',
    'Не збирає жодних даних: ані облікових записів, ані реклами, '
        'ані статистики, ані стеження',
    'Не надає фонових сервісів та сервісів LLM; сервісами забезпечує хост, '
        "до якого ви під'єднуєтеся самостійно",
    'Мережеве з\'єднання виникає лише після натискання «Погоджуюся»; '
        "цілі під'єднання налаштовуєте тільки ви",
  ];

  @override
  List<PolicySection> get policySections => const <PolicySection>[
    PolicySection('1. Як ми збираємо та використовуємо інформацію', <String>[
      'DshAPP не збирає персональні дані: немає облікових записів, '
          'збирання ідентифікаторів пристрою, SDK для статистики/реклами/'
          'стеження, звітів про збої.',
      'Вміст ваших сесій передається лише між вашим пристроєм і настроєним '
          'вами хостом; ми не беремо участі в обміні та не бачимо його.',
    ]),
    PolicySection('2. Як надаються сервіси', <String>[
      'Цей застосунок — засіб керування для інструмента програмування '
          'DeepSeek Harness (dsh); сам він не надає жодних фонових '
          'сервісів та сервісів LLM.',
      'Усі сервіси надають бекенд, до якого під\'єднуєтеся ви '
          '(розробник), і сам DeepSeek Harness.',
    ]),
    PolicySection('3. Локальні дані та зберігання', <String>[
      'Застосунок зберігає лише локально: облікові дані спарювання (токен '
          'пристрою), назву пристрою та налаштування інтерфейсу; після '
          'видалення застосунку все стирається.',
      'Назву пристрою надсилають лише вашому шлюзу під час спарювання чи '
          'з\'єднання — для списку «спарованих пристроїв» на боці хоста.',
    ]),
    PolicySection('4. Системні дозволи', <String>[
      'Мережевий дозвіл: з\'єднання з настроєними вами хостом і шлюзом, '
          'передавання сесій та керівних команд.',
      'Дозвіл на камеру (мобільні Android/iOS/OHOS): лише для сканування '
          'QR-кодів спарювання; без фото й відео. Відмова не впливає на '
          'інші функції — доступні ручне введення або спарювання через '
          'буфер обміну. Настільна версія камеру не запитує.',
    ]),
    PolicySection('5. Ваші права', <String>[
      'Ви можете будь-коли відкликати дозволи в системних налаштуваннях; '
          'видалити всі локальні дані, видаливши застосунок; якщо політика '
          'вам не підходить — вийти із застосунку в будь-який момент.',
    ]),
    PolicySection("6. Зміни політики та зв'язок із нами", <String>[
      'У разі суттєвих змін політики ми знову попросимо вашу згоду '
          'всередині застосунку.',
      'Питання та реалізація прав на дані: iptton@gmail.com',
    ]),
  ];

  @override
  String get declinedDialogTitle => 'Відхилити та вийти?';

  @override
  String get declinedDialogBody =>
      'Без згоди з Політикою конфіденційності DshAPP використовувати не можна. '
      'Якщо сумніви стосуються лише окремих пунктів, виберіть '
      '«Подумати ще», або напишіть нам листа.';

  @override
  String get declineReconsider => 'Подумати ще';

  @override
  String get declineAndExit => 'Відхилити та вийти';

  @override
  String fullPolicyLine(String url) => 'Повна політика конфіденційності: $url';

  @override
  String get declineAction => 'Відхилити';

  @override
  String get agreeAndContinue => 'Погодитися й продовжити';

  @override
  String get welcomeTitle => 'Ласкаво просимо до DshAPP';

  @override
  String get welcomeSubtitle =>
      'Перед використанням прочитайте Політику конфіденційності та погодьтеся з нею';
}
