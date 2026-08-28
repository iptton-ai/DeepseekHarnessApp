import 'package:singleman/l10n/sections/trajectory.dart';

// trajectory 命名空间波兰语(pl)实现;协议错误码 (steer-unavailable) 等
// 原样保留。

/// Polskie formy liczby: jeden (1) / dwa-cztery (2-4, bez 12-14) / pięć+.
String _p(int n, String one, String few, String many) {
  if (n == 1) return one;
  final m10 = n % 10;
  final m100 = n % 100;
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return few;
  return many;
}

class TrajectoryPl implements TrajectoryL10n {
  const TrajectoryPl();

  // ── 轨迹页 ──
  @override
  String get pageTitle => 'Trajektoria';

  @override
  String turnsSummary(int turns, int between) =>
      '$turns ${_p(turns, 'tura', 'tury', 'tur')} · poza turami: $between';

  @override
  String get scrollToTail => 'Do najnowszych';

  @override
  String get collapseAll => 'Zwiń wszystko';

  @override
  String get expandAll => 'Rozwiń wszystko';

  @override
  String get searchHint => 'Szukaj (typ/podsumowanie)';

  @override
  String get clearFilter => 'Wyczyść';

  @override
  String get emptyEvents => 'Brak zdarzeń trajektorii';

  @override
  String get noMatchingEvents => 'Brak pasujących zdarzeń';

  @override
  String get loadingOlder => 'Wczytywanie…';

  @override
  String get loadOlder => 'Wczytaj wcześniejsze';

  @override
  String turnAt(int turn) => 'Tura $turn';

  @override
  String get turnFallback => 'Tura';

  @override
  String get statusInProgress => 'W toku';

  @override
  String get statusEnded => 'Zakończona';

  @override
  String rowCount(int rows) =>
      '$rows ${_p(rows, 'wiersz', 'wiersze', 'wierszy')}';

  @override
  String betweenEvents(int count) => 'Zdarzenia poza turami ($count)';

  @override
  String jsonTruncated(int chars) =>
      '…(skrócono, łącznie $chars '
          '${_p(chars, 'znak', 'znaki', 'znaków')}; pełny JSON przyciskiem '
          '„Kopiuj wszystko”)';

  @override
  String get timeLabel => 'Czas';

  @override
  String get elapsedLabel => 'Czas trwania';

  @override
  String get summaryLabel => 'Podsumowanie';

  @override
  String get rawJsonLabel => 'Surowy JSON';

  @override
  String get copiedFullJson => 'Skopiowano pełny JSON';

  @override
  String get copyAllLabel => 'Kopiuj wszystko';

  // ── 行角色徽标 ──
  @override
  String get roleUser => 'Użytkownik';

  @override
  String get roleAssistant => 'Asystent';

  @override
  String get roleTool => 'Narzędzie';

  @override
  String get roleCompaction => 'Kompresja';

  @override
  String get roleRetry => 'Ponowienie';

  @override
  String get roleError => 'Błąd';

  @override
  String get roleOther => 'Inne';

  // ── 会话事件节点合成语 ──
  @override
  String get workflowMemberFallback => 'Element';

  @override
  String get turnAbortedTitle => 'Turę zatrzymano';

  @override
  String get maxTokensTitle => 'Osiągnięto limit długości wyjścia';

  @override
  String get sessionInterruptedTitle => 'Sesję nieoczekiwanie przerwano';

  @override
  String get hostCrashedDetail =>
      'Host zakończył działanie awaryjnie; tura nie została poprawnie '
          'zakończona';

  @override
  String get abortedByUser => 'Zatrzymano przez użytkownika';

  @override
  String get abortedByParent => 'Zatrzymano przez sesję nadrzędną';

  @override
  String get hookStopped => 'Zatrzymano przez hak';

  @override
  String hookStoppedReason(String reason) => 'Zatrzymano przez hak: $reason';

  @override
  String get sessionDisposedDetail => 'Sesję zwolniono';

  @override
  String get turnFailedFallback => 'Tura nie powiodła się';

  @override
  String get untitledTodo => '(bez tytułu)';

  // ── PromptMode 动作按钮 ──
  @override
  String get modeSendLabel => 'Wyślij';

  @override
  String get modeSteerLabel => 'Wtrąć się';

  // ── 发送失败错误码映射 ──
  @override
  String get errSteerUnavailable =>
      'Nie można się wtrącić: bieżąca tura się zakończyła albo sesja nie '
          'przyjmuje wtrąceń (steer-unavailable)';

  @override
  String get errAgentBusy =>
      'Sesja jest zajęta; spróbuj ponownie za chwilę (agent-busy)';

  @override
  String get errUnknownCommand =>
      'Nieznane polecenie: obsługiwane są tylko polecenia z katalogu '
          '(unknown-command)';

  @override
  String get errCommandError =>
      'Wykonanie polecenia nie powiodło się (command-error)';

  @override
  String get errModelUnavailable =>
      'Bieżący model nie jest kierowalny; nie można wysłać '
          '(model-unavailable)';

  @override
  String get errSessionNotFound =>
      'Sesji nie znaleziono lub została usunięta (session-not-found)';

  @override
  String get errQueueItemNotFound =>
      'Nie znaleziono elementu kolejki; możliwe, że już go obsłużono '
          '(queue-item-not-found)';

  @override
  String get errCancelled => 'Operację anulowano (cancelled)';

  @override
  String get errInternal =>
      'Błąd wewnętrzny; spróbuj ponownie później (internal)';

  @override
  String get errSendFailedFallback => 'Nie udało się wysłać';

  @override
  String errSendFailedCode(String code) => 'Nie udało się wysłać ($code)';
}
