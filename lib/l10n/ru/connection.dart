import 'package:singleman/l10n/sections/connection.dart';

// connection 命名空间俄语(ru)实现;协议错误码与命令样例原样保留。

/// Русские формы числа: одна (1, 21…) / две-четыре / пять+.
String _p(int n, String one, String few, String many) {
  final m10 = n % 10;
  final m100 = n % 100;
  if (m10 == 1 && m100 != 11) return one;
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return few;
  return many;
}

class ConnectionRu implements ConnectionL10n {
  const ConnectionRu();

  // ── Cordis 插件面板状态 ──
  @override
  String get cordisAwaitingApproval => 'Ожидает одобрения';

  @override
  String get cordisStarting => 'Запускается';

  @override
  String get cordisRunning => 'Работает';

  @override
  String get cordisClientPending => 'Ожидает веб-клиент';

  @override
  String get cordisStopped => 'Остановлено';

  @override
  String get cordisFailed => 'Сбой';

  // ── Cordis 动作回执 ──
  @override
  String get approvalNotPending =>
      'Этого запроса на одобрение больше нет в списке ожидающих';

  @override
  String get approvalAlreadyResolved =>
      'Этот запрос на одобрение уже обработан';

  @override
  String get pluginMissingFromInventory =>
      'Плагина нет в инвентаре (возможно, он удалён)';

  @override
  String get pluginNoRunnableVersion =>
      'У этого плагина нет версии, которую можно запустить';

  @override
  String get malformedActionResponse => 'Неожиданный формат ответа';

  @override
  String get noRunningInstance => 'Нет запущенного экземпляра';

  @override
  String actionFailedReason(String reason) => 'Не удалось ($reason)';

  @override
  String get actionFailedFallback => 'Действие не выполнено';

  @override
  String get actionTimedOut => 'Истекло время ожидания действия';

  @override
  String get fetchTimedOut => 'Истекло время ожидания при получении';

  @override
  String transportFailed(String detail) => 'Ошибка транспорта: $detail';

  // ── 内置工作模式 ──
  @override
  String get presetStandardName => 'Стандартный режим';

  @override
  String get presetStandardDescription =>
      'Агент для программирования с полным набором возможностей: '
          'редактирование файлов, shell, поиск по файлам и в интернете, '
          'Skills, план, цели, субагенты и рабочие процессы.';

  @override
  String get presetCodeName => 'PTC-режим';

  @override
  String get presetCodeDescription =>
      'Все возможности стандартного режима, а инструменты предоставляются '
          'через Code Mode SDK, чтобы модель собирала многошаговые операции '
          'в одной программе на TypeScript.';

  @override
  String get presetMinimalName => 'Минимальный режим';

  @override
  String get presetMinimalDescription =>
      'Агент для программирования всего с двумя инструментами: '
          'постоянный bash и str_replace_editor.';

  @override
  String get presetCordisName => 'Режим создания';

  @override
  String get presetCordisDescription =>
      'Для создания собственных Agent preset: все возможности стандартного '
          'режима плюс проверка состояния во время выполнения, эксперименты '
          'с плагинами и руководство по написанию preset.';

  // ── 工作模式切换业务错误码 ──
  @override
  String get presetErrInvalid =>
      'Не удалось загрузить этот режим на хосте (agent-preset-invalid)';

  @override
  String get presetErrLocked =>
      'Сессия уже началась; рабочий режим зафиксирован (agent-preset-locked)';

  @override
  String get presetErrNotFound =>
      'Такого режима нет; каталог мог обновиться (agent-preset-not-found)';

  @override
  String get presetErrConflict =>
      'Сессия привязана к другому рабочему режиму (agent-preset-conflict)';

  @override
  String get presetErrReadOnly =>
      'Этот режим не поддерживает данную операцию (agent-preset-read-only)';

  @override
  String get presetErrBusy => 'Сессия занята; попробуйте позже (agent-busy)';

  @override
  String get presetErrSessionNotFound =>
      'Сессия не найдена или удалена (session-not-found)';

  @override
  String get presetSwitchFailedFallback => 'Не удалось переключить режим';

  @override
  String presetSwitchFailedCode(String code) =>
      'Не удалось переключить режим ($code)';

  @override
  String get presetStaleMountHint =>
      'Файл композиции этого режима менялся, пока хост работал (обычно после '
          'обновления dsh без перезапуска); старая и новая версии конфликтуют, '
          'и повтор не поможет — перезапустите хост с dsh, чтобы восстановить работу';

  // ── 目录浏览 ──
  @override
  String hostUnreachable(String reason) =>
      'Не удаётся связаться с хостом: $reason';

  @override
  String get dirListTimeout =>
      'Истекло время ожидания при загрузке каталога';

  @override
  String get dirListFailedFallback => 'Не удалось загрузить каталог';

  @override
  String get dirUnreadableFallback =>
      'Каталог недоступен для чтения (нет прав или это не папка)';

  @override
  String get pickerModeBrowse =>
      'На хосте включён режим системного выбора файлов; удалённо просмотреть каталог нельзя';

  @override
  String get pathInvalidFallback => 'Недопустимый путь';

  @override
  String dirListFailedAt(String path, String base) =>
      'Не удалось прочитать «$path»: $base';

  @override
  String get dirExistsFallback => 'Папка с таким именем уже существует';

  @override
  String get dirCreateFailedFallback => 'Не удалось создать папку';

  @override
  String get pickerModeOperate =>
      'На хосте включён режим системного выбора файлов; удалённо изменять каталог нельзя';

  @override
  String get folderNameInvalidFallback => 'Недопустимое имя папки';

  // ── 子代理 ──
  @override
  String subagentDiagnosticTitle(String reason) => 'Диагностика ($reason)';

  @override
  String get subagentNotFound => 'Субагент не существует или недействителен';

  @override
  String get subagentParentUnavailable =>
      'Родительская сессия недоступна; операции с этим субагентом невозможны';

  @override
  String get subagentNotResumable =>
      'С этим субагентом нельзя продолжить общение (разовый запуск или он завершён)';

  @override
  String get subagentUnauthorized => 'Нет доступа к этому субагенту';

  @override
  String get subagentDeliveryUnavailable =>
      'Доставка сообщений субагента временно недоступна; попробуйте позже';

  @override
  String get subagentCatalogDiagnostic =>
      'В каталоге субагентов есть диагностические проблемы; часть строк недоступна';

  @override
  String opFailedTyped(String type) => 'Операция не выполнена ($type)';

  @override
  String requestTimeoutDetail(String detail) =>
      'Истекло время ожидания запроса: $detail';

  @override
  String opFailedDetail(String detail) => 'Операция не выполнена: $detail';

  // ── 登录与配对 ──
  @override
  String unreachable(String authority, String detail) =>
      'Не удаётся подключиться к $authority: $detail';

  @override
  String connectionInterrupted(String detail) =>
      'Соединение прервано: $detail';

  @override
  String tlsHandshakeFailed(String detail) =>
      'Ошибка рукопожатия TLS: $detail';

  @override
  String get gatewayResponseNotJson => 'Ответ шлюза — не JSON';

  @override
  String get gatewayMissingToken => 'В ответе шлюза нет токена';

  @override
  String get wrongPassword => 'Неверный пароль';

  @override
  String get passwordLoginDisabled =>
      'На этом шлюзе выключен вход по паролю; используйте сопряжение';

  @override
  String get tooManyAttempts => 'Слишком много попыток; повторите позже';

  @override
  String gatewayHttpError(int status) => 'Ошибка шлюза (HTTP $status)';

  @override
  String get gatewayNotJsonObject => 'Ответ шлюза — не объект JSON';

  @override
  String get pairCodeConflictRetry =>
      'Конфликт при генерации кода сопряжения; повторите';

  // ── 斜杠命令 ──
  @override
  String unknownCommandName(String name) => 'Неизвестная команда /$name';

  @override
  String commandDirectoryNotReady(String name) =>
      'Каталог команд ещё не готов; выполнение /$name отклонено';

  @override
  String commandExecuteFailed(String detail) =>
      'Не удалось выполнить команду: $detail';

  @override
  String get commandExecuteTimeout => 'Истекло время выполнения команды';

  // ── 消息反馈 ──
  @override
  String get ratingStale => 'Оценка устарела; повторите';

  @override
  String noteTooLarge(int maxBytes) =>
      'Примечание слишком длинное (лимит — $maxBytes '
          '${_p(maxBytes, 'символ', 'символа', 'символов')})';

  @override
  String get feedbackReadTimeout =>
      'Истекло время ожидания при чтении отзыва';

  @override
  String get ratingSubmitTimeout =>
      'Истекло время ожидания при отправке оценки';

  @override
  String get ratingWithdrawTimeout =>
      'Истекло время ожидания при отзыве оценки';

  // ── 图片附件本地预拒 ──
  @override
  String imageCountExceeded(int count, int max) =>
      'Слишком много изображений ($count > $max)';

  @override
  String mediaTypeUnsupported(String mediaType) =>
      'Неподдерживаемый тип медиа: $mediaType';

  @override
  String imageTooLarge(int bytes, int max) =>
      'Изображение слишком большое ($bytes > $max '
          '${_p(bytes, 'байт', 'байта', 'байт')})';

  @override
  String pixelsExceeded(int pixels, int max) =>
      'Превышен лимит пикселей ($pixels > $max)';

  @override
  String messageImageBytesExceeded(int total, int max) =>
      'Суммарный объём изображений сообщения превысил лимит ($total > $max '
          '${_p(total, 'байт', 'байта', 'байт')})';
}
