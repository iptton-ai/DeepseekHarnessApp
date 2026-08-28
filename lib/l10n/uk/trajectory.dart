import 'package:singleman/l10n/sections/trajectory.dart';

// trajectory 命名空间乌克兰语(uk)实现;协议错误码 (steer-unavailable) 等
// 原样保留。

/// Українські форми числа: одна (1, 21…) / дві-чотири / п'ять і більше.
String _p(int n, String one, String few, String many) {
  final m10 = n % 10;
  final m100 = n % 100;
  if (m10 == 1 && m100 != 11) return one;
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return few;
  return many;
}

class TrajectoryUk implements TrajectoryL10n {
  const TrajectoryUk();

  // ── 轨迹页 ──
  @override
  String get pageTitle => 'Траєкторія';

  @override
  String turnsSummary(int turns, int between) =>
      '$turns ${_p(turns, 'хід', 'ходи', 'ходів')} · поза ходами: $between';

  @override
  String get scrollToTail => 'До останніх';

  @override
  String get collapseAll => 'Згорнути все';

  @override
  String get expandAll => 'Розгорнути все';

  @override
  String get searchHint => 'Пошук (тип/резюме)';

  @override
  String get clearFilter => 'Скинути';

  @override
  String get emptyEvents => 'Подій траєкторії поки немає';

  @override
  String get noMatchingEvents => 'Немає відповідних подій';

  @override
  String get loadingOlder => 'Завантаження…';

  @override
  String get loadOlder => 'Завантажити попередні';

  @override
  String turnAt(int turn) => 'Хід $turn';

  @override
  String get turnFallback => 'Хід';

  @override
  String get statusInProgress => 'Триває';

  @override
  String get statusEnded => 'Завершено';

  @override
  String rowCount(int rows) =>
      '$rows ${_p(rows, 'рядок', 'рядки', 'рядків')}';

  @override
  String betweenEvents(int count) => 'Події поза ходами ($count)';

  @override
  String jsonTruncated(int chars) =>
      '…(обрізано, всього $chars '
          '${_p(chars, 'символ', 'символи', 'символів')}; повний JSON — '
          'кнопкою «Копіювати все»)';

  @override
  String get timeLabel => 'Час';

  @override
  String get elapsedLabel => 'Тривалість';

  @override
  String get summaryLabel => 'Резюме';

  @override
  String get rawJsonLabel => 'Вихідний JSON';

  @override
  String get copiedFullJson => 'Повний JSON скопійовано';

  @override
  String get copyAllLabel => 'Копіювати все';

  // ── 行角色徽标 ──
  @override
  String get roleUser => 'Користувач';

  @override
  String get roleAssistant => 'Асистент';

  @override
  String get roleTool => 'Інструмент';

  @override
  String get roleCompaction => 'Стиснення';

  @override
  String get roleRetry => 'Повтор';

  @override
  String get roleError => 'Помилка';

  @override
  String get roleOther => 'Інше';

  // ── 会话事件节点合成语 ──
  @override
  String get workflowMemberFallback => 'Учасник';

  @override
  String get turnAbortedTitle => 'Хід зупинено';

  @override
  String get maxTokensTitle => 'Досягнуто межі довжини виводу';

  @override
  String get sessionInterruptedTitle => 'Сесію несподівано перервано';

  @override
  String get hostCrashedDetail =>
      'Хост аварійно завершився; хід не було завершено штатно';

  @override
  String get abortedByUser => 'Зупинено користувачем';

  @override
  String get abortedByParent => 'Зупинено батьківською сесією';

  @override
  String get hookStopped => 'Зупинено гаком';

  @override
  String hookStoppedReason(String reason) => 'Зупинено гаком: $reason';

  @override
  String get sessionDisposedDetail => 'Сесію звільнено';

  @override
  String get turnFailedFallback => 'Збій ходу';

  @override
  String get untitledTodo => '(без назви)';

  // ── PromptMode 动作按钮 ──
  @override
  String get modeSendLabel => 'Надіслати';

  @override
  String get modeSteerLabel => 'Втрутитися';

  // ── 发送失败错误码映射 ──
  @override
  String get errSteerUnavailable =>
      'Неможливо втрутитися: поточний хід завершено або сесія не приймає '
          'втручань (steer-unavailable)';

  @override
  String get errAgentBusy =>
      'Сесія зайнята; спробуйте пізніше (agent-busy)';

  @override
  String get errUnknownCommand =>
      'Невідома команда: підтримуються лише команди з каталогу '
          '(unknown-command)';

  @override
  String get errCommandError =>
      'Не вдалося виконати команду (command-error)';

  @override
  String get errModelUnavailable =>
      'Поточна модель недоступна для маршрутизації; надіслання неможливе '
          '(model-unavailable)';

  @override
  String get errSessionNotFound =>
      'Сесію не знайдено або видалено (session-not-found)';

  @override
  String get errQueueItemNotFound =>
      'Елемент черги не знайдено; можливо, уже оброблено '
          '(queue-item-not-found)';

  @override
  String get errCancelled => 'Операцію скасовано (cancelled)';

  @override
  String get errInternal =>
      'Внутрішня помилка; спробуйте пізніше (internal)';

  @override
  String get errSendFailedFallback => 'Не вдалося надіслати';

  @override
  String errSendFailedCode(String code) =>
      'Не вдалося надіслати ($code)';
}
