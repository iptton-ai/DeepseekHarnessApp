import 'package:singleman/l10n/sections/connection.dart';

// connection 命名空间乌克兰语(uk)实现;协议错误码与命令样例原样保留。

/// Українські форми числа: одна (1, 21…) / дві-чотири / п'ять і більше.
String _p(int n, String one, String few, String many) {
  final m10 = n % 10;
  final m100 = n % 100;
  if (m10 == 1 && m100 != 11) return one;
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return few;
  return many;
}

class ConnectionUk implements ConnectionL10n {
  const ConnectionUk();

  // ── Cordis 插件面板状态 ──
  @override
  String get cordisAwaitingApproval => 'Очікує схвалення';

  @override
  String get cordisStarting => 'Запускається';

  @override
  String get cordisRunning => 'Працює';

  @override
  String get cordisClientPending => 'Очікує веб-клієнт';

  @override
  String get cordisStopped => 'Зупинено';

  @override
  String get cordisFailed => 'Збій';

  // ── Cordis 动作回执 ──
  @override
  String get approvalNotPending =>
      'Цього запиту на схвалення більше немає серед тих, що очікують';

  @override
  String get approvalAlreadyResolved =>
      'Цей запит на схвалення вже оброблено';

  @override
  String get pluginMissingFromInventory =>
      'Плагіна немає в інвентарі (можливо, його видалено)';

  @override
  String get pluginNoRunnableVersion =>
      'У цього плагіна немає версії, яку можна запустити';

  @override
  String get malformedActionResponse => 'Неочікуваний формат відповіді';

  @override
  String get noRunningInstance => 'Немає запущеного екземпляра';

  @override
  String actionFailedReason(String reason) => 'Не вдалося ($reason)';

  @override
  String get actionFailedFallback => 'Дію не виконано';

  @override
  String get actionTimedOut => 'Перевищено час очікування дії';

  @override
  String get fetchTimedOut => 'Перевищено час очікування під час отримання';

  @override
  String transportFailed(String detail) => 'Помилка транспорту: $detail';

  // ── 内置工作模式 ──
  @override
  String get presetStandardName => 'Стандартний режим';

  @override
  String get presetStandardDescription =>
      'Агент для програмування з повним набором можливостей: редагування '
          'файлів, shell, пошук за файлами та в інтернеті, Skills, план, '
          'цілі, субагенти та робочі процеси.';

  @override
  String get presetCodeName => 'PTC-режим';

  @override
  String get presetCodeDescription =>
      'Усі можливості стандартного режиму, а інструменти подано через '
          'Code Mode SDK, щоб модель поєднувала багатокрокові операції в '
          'одній програмі на TypeScript.';

  @override
  String get presetMinimalName => 'Мінімальний режим';

  @override
  String get presetMinimalDescription =>
      'Агент для програмування лише з двома інструментами: постійним bash '
          'та str_replace_editor.';

  @override
  String get presetCordisName => 'Режим створення';

  @override
  String get presetCordisDescription =>
      'Для створення власних Agent preset: усі можливості стандартного режиму '
          'плюс перевірка стану під час виконання, експерименти з плагінами та '
          'поради щодо написання preset.';

  // ── 工作模式切换业务错误码 ──
  @override
  String get presetErrInvalid =>
      'Не вдалося завантажити цей режим на хості (agent-preset-invalid)';

  @override
  String get presetErrLocked =>
      'Сесія вже почалася; робочий режим зафіксовано (agent-preset-locked)';

  @override
  String get presetErrNotFound =>
      'Такого режиму немає; каталог міг оновитися (agent-preset-not-found)';

  @override
  String get presetErrConflict =>
      "Сесія прив'язана до іншого робочого режиму (agent-preset-conflict)";

  @override
  String get presetErrReadOnly =>
      'Цей режим не підтримує таку операцію (agent-preset-read-only)';

  @override
  String get presetErrBusy =>
      'Сесія зайнята; спробуйте пізніше (agent-busy)';

  @override
  String get presetErrSessionNotFound =>
      'Сесію не знайдено або видалено (session-not-found)';

  @override
  String get presetSwitchFailedFallback => 'Не вдалося перемкнути режим';

  @override
  String presetSwitchFailedCode(String code) =>
      'Не вдалося перемкнути режим ($code)';

  @override
  String get presetStaleMountHint =>
      'Файл композиції цього режиму змінювався, поки хост працював '
          '(зазвичай після оновлення dsh без перезапуску); стара й нова версії '
          'конфліктують, і повтор не допоможе — перезапустіть хост із dsh, '
          'щоб відновити роботу';

  // ── 目录浏览 ──
  @override
  String hostUnreachable(String reason) =>
      "Не вдається зв'язатися з хостом: $reason";

  @override
  String get dirListTimeout =>
      'Перевищено час очікування завантаження каталогу';

  @override
  String get dirListFailedFallback => 'Не вдалося завантажити каталог';

  @override
  String get dirUnreadableFallback =>
      'Каталог недоступний для читання (немає прав або це не папка)';

  @override
  String get pickerModeBrowse =>
      'На хості увімкнено режим системного вибору файлів; віддалений перегляд '
          'каталогу недоступний';

  @override
  String get pathInvalidFallback => 'Недійсний шлях';

  @override
  String dirListFailedAt(String path, String base) =>
      'Не вдалося прочитати «$path»: $base';

  @override
  String get dirExistsFallback => 'Папка з такою назвою вже існує';

  @override
  String get dirCreateFailedFallback => 'Не вдалося створити папку';

  @override
  String get pickerModeOperate =>
      'На хості увімкнено режим системного вибору файлів; віддалені операції '
          'з каталогом недоступні';

  @override
  String get folderNameInvalidFallback => 'Недійсна назва папки';

  // ── 子代理 ──
  @override
  String subagentDiagnosticTitle(String reason) => 'Діагностика ($reason)';

  @override
  String get subagentNotFound => 'Субагент не існує або недійсний';

  @override
  String get subagentParentUnavailable =>
      'Батьківська сесія недоступна; операції з цим субагентом неможливі';

  @override
  String get subagentNotResumable =>
      'Із цим субагентом не можна продовжити спілкування (разовий запуск '
          'або він завершений)';

  @override
  String get subagentUnauthorized => 'Немає доступу до цього субагента';

  @override
  String get subagentDeliveryUnavailable =>
      'Доставлення повідомлень субагента тимчасово недоступне; спробуйте пізніше';

  @override
  String get subagentCatalogDiagnostic =>
      'У каталозі субагентів є діагностичні проблеми; частина рядків недоступна';

  @override
  String opFailedTyped(String type) => 'Операцію не виконано ($type)';

  @override
  String requestTimeoutDetail(String detail) =>
      'Перевищено час очікування запиту: $detail';

  @override
  String opFailedDetail(String detail) => 'Операцію не виконано: $detail';

  // ── 登录与配对 ──
  @override
  String unreachable(String authority, String detail) =>
      "Не вдається під'єднатися до $authority: $detail";

  @override
  String connectionInterrupted(String detail) =>
      "З'єднання перервано: $detail";

  @override
  String tlsHandshakeFailed(String detail) =>
      'Помилка рукостискання TLS: $detail';

  @override
  String get gatewayResponseNotJson => 'Відповідь шлюзу — не JSON';

  @override
  String get gatewayMissingToken => 'У відповіді шлюзу немає токена';

  @override
  String get wrongPassword => 'Неправильний пароль';

  @override
  String get passwordLoginDisabled =>
      'На цьому шлюзі вимкнено вхід за паролем; використайте спарювання';

  @override
  String get tooManyAttempts => 'Занадто багато спроб; повторіть пізніше';

  @override
  String gatewayHttpError(int status) => 'Помилка шлюзу (HTTP $status)';

  @override
  String get gatewayNotJsonObject => "Відповідь шлюзу — не об'єкт JSON";

  @override
  String get pairCodeConflictRetry =>
      'Конфлікт під час створення коду спарювання; повторіть';

  // ── 斜杠命令 ──
  @override
  String unknownCommandName(String name) => 'Невідома команда /$name';

  @override
  String commandDirectoryNotReady(String name) =>
      'Каталог команд ще не готовий; виконання /$name відхилено';

  @override
  String commandExecuteFailed(String detail) =>
      'Не вдалося виконати команду: $detail';

  @override
  String get commandExecuteTimeout =>
      'Перевищено час виконання команди';

  // ── 消息反馈 ──
  @override
  String get ratingStale => 'Оцінка застаріла; повторіть';

  @override
  String noteTooLarge(int maxBytes) =>
      'Примітка занадто довга (ліміт — $maxBytes '
          '${_p(maxBytes, 'символ', 'символи', 'символів')})';

  @override
  String get feedbackReadTimeout =>
      'Перевищено час очікування читання відгуку';

  @override
  String get ratingSubmitTimeout =>
      'Перевищено час очікування надсилання оцінки';

  @override
  String get ratingWithdrawTimeout =>
      'Перевищено час очікування відкликання оцінки';

  // ── 图片附件本地预拒 ──
  @override
  String imageCountExceeded(int count, int max) =>
      'Забагато зображень ($count > $max)';

  @override
  String mediaTypeUnsupported(String mediaType) =>
      'Непідтримуваний тип медіа: $mediaType';

  @override
  String imageTooLarge(int bytes, int max) =>
      'Зображення завелике ($bytes > $max '
          '${_p(bytes, 'байт', 'байти', 'байтів')})';

  @override
  String pixelsExceeded(int pixels, int max) =>
      'Перевищено ліміт пікселів ($pixels > $max)';

  @override
  String messageImageBytesExceeded(int total, int max) =>
      'Сумарний обсяг зображень повідомлення перевищив ліміт ($total > $max '
          '${_p(total, 'байт', 'байти', 'байтів')})';
}
