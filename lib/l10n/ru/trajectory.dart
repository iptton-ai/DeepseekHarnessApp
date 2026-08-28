import 'package:singleman/l10n/sections/trajectory.dart';

// trajectory 命名空间俄语(ru)实现;协议错误码 (steer-unavailable) 等原样保留。

/// Русские формы числа: одна (1, 21…) / две-четыре / пять+.
String _p(int n, String one, String few, String many) {
  final m10 = n % 10;
  final m100 = n % 100;
  if (m10 == 1 && m100 != 11) return one;
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return few;
  return many;
}

class TrajectoryRu implements TrajectoryL10n {
  const TrajectoryRu();

  // ── 轨迹页 ──
  @override
  String get pageTitle => 'Траектория';

  @override
  String turnsSummary(int turns, int between) =>
      '$turns ${_p(turns, 'ход', 'хода', 'ходов')} · вне ходов: $between';

  @override
  String get scrollToTail => 'К последним';

  @override
  String get collapseAll => 'Свернуть всё';

  @override
  String get expandAll => 'Развернуть всё';

  @override
  String get searchHint => 'Поиск (тип/сводка)';

  @override
  String get clearFilter => 'Сбросить';

  @override
  String get emptyEvents => 'Событий траектории пока нет';

  @override
  String get noMatchingEvents => 'Подходящих событий нет';

  @override
  String get loadingOlder => 'Загрузка…';

  @override
  String get loadOlder => 'Загрузить более ранние';

  @override
  String turnAt(int turn) => 'Ход $turn';

  @override
  String get turnFallback => 'Ход';

  @override
  String get statusInProgress => 'Идёт';

  @override
  String get statusEnded => 'Завершён';

  @override
  String rowCount(int rows) =>
      '$rows ${_p(rows, 'строка', 'строки', 'строк')}';

  @override
  String betweenEvents(int count) => 'События вне ходов ($count)';

  @override
  String jsonTruncated(int chars) =>
      '…(обрезано, всего $chars '
          '${_p(chars, 'символ', 'символа', 'символов')}; полный JSON — '
          'кнопкой «Копировать всё»)';

  @override
  String get timeLabel => 'Время';

  @override
  String get elapsedLabel => 'Длительность';

  @override
  String get summaryLabel => 'Сводка';

  @override
  String get rawJsonLabel => 'Исходный JSON';

  @override
  String get copiedFullJson => 'Полный JSON скопирован';

  @override
  String get copyAllLabel => 'Копировать всё';

  // ── 行角色徽标 ──
  @override
  String get roleUser => 'Пользователь';

  @override
  String get roleAssistant => 'Ассистент';

  @override
  String get roleTool => 'Инструмент';

  @override
  String get roleCompaction => 'Сжатие';

  @override
  String get roleRetry => 'Повтор';

  @override
  String get roleError => 'Ошибка';

  @override
  String get roleOther => 'Прочее';

  // ── 会话事件节点合成语 ──
  @override
  String get workflowMemberFallback => 'Участник';

  @override
  String get turnAbortedTitle => 'Ход остановлен';

  @override
  String get maxTokensTitle => 'Достигнут предел длины вывода';

  @override
  String get sessionInterruptedTitle => 'Сессия неожиданно прервана';

  @override
  String get hostCrashedDetail =>
      'Хост завершился аварийно; ход не был завершён штатно';

  @override
  String get abortedByUser => 'Остановлено пользователем';

  @override
  String get abortedByParent => 'Остановлено родительской сессией';

  @override
  String get hookStopped => 'Остановлено хуком';

  @override
  String hookStoppedReason(String reason) => 'Остановлено хуком: $reason';

  @override
  String get sessionDisposedDetail => 'Сессия освобождена';

  @override
  String get turnFailedFallback => 'Сбой хода';

  @override
  String get untitledTodo => '(без названия)';

  // ── PromptMode 动作按钮 ──
  @override
  String get modeSendLabel => 'Отправить';

  @override
  String get modeSteerLabel => 'Вмешаться';

  // ── 发送失败错误码映射 ──
  @override
  String get errSteerUnavailable =>
      'Невозможно вмешаться: текущий ход завершён или сессия не принимает '
          'вмешательства (steer-unavailable)';

  @override
  String get errAgentBusy => 'Сессия занята; попробуйте позже (agent-busy)';

  @override
  String get errUnknownCommand =>
      'Неизвестная команда: поддерживаются только команды из каталога '
          '(unknown-command)';

  @override
  String get errCommandError =>
      'Не удалось выполнить команду (command-error)';

  @override
  String get errModelUnavailable =>
      'Текущая модель не маршрутизируется; отправка невозможна '
          '(model-unavailable)';

  @override
  String get errSessionNotFound =>
      'Сессия не найдена или удалена (session-not-found)';

  @override
  String get errQueueItemNotFound =>
      'Элемент очереди не найден; возможно, уже обработан '
          '(queue-item-not-found)';

  @override
  String get errCancelled => 'Операция отменена (cancelled)';

  @override
  String get errInternal => 'Внутренняя ошибка; попробуйте позже (internal)';

  @override
  String get errSendFailedFallback => 'Не удалось отправить';

  @override
  String errSendFailedCode(String code) => 'Не удалось отправить ($code)';
}
