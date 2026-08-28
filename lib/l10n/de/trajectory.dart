import 'package:singleman/l10n/sections/trajectory.dart';

// trajectory 命名空间 de 语言实现(术语对齐 dsh web client locale)。
class TrajectoryDe implements TrajectoryL10n {
  const TrajectoryDe();

  @override
  String get pageTitle => 'Trajektorie';

  @override
  String turnsSummary(int turns, int between) =>
      '$turns ${turns == 1 ? 'Runde' : 'Runden'} · $between außerhalb';

  @override
  String get scrollToTail => 'Zum Neuesten springen';

  @override
  String get collapseAll => 'Alle einklappen';

  @override
  String get expandAll => 'Alle ausklappen';

  @override
  String get searchHint => 'Suchen (Typ/Zusammenfassung)';

  @override
  String get clearFilter => 'Leeren';

  @override
  String get emptyEvents => 'Noch keine Trajektorien-Ereignisse';

  @override
  String get noMatchingEvents => 'Keine passenden Ereignisse';

  @override
  String get loadingOlder => 'Wird geladen…';

  @override
  String get loadOlder => 'Ältere laden';

  @override
  String turnAt(int turn) => 'Runde $turn';

  @override
  String get turnFallback => 'Runde';

  @override
  String get statusInProgress => 'Läuft';

  @override
  String get statusEnded => 'Beendet';

  @override
  String rowCount(int rows) => '$rows ${rows == 1 ? 'Zeile' : 'Zeilen'}';

  @override
  String betweenEvents(int count) =>
      'Ereignisse außerhalb von Runden ($count)';

  @override
  String jsonTruncated(int chars) =>
      '…(insgesamt $chars Zeichen, gekürzt — mit „Alles kopieren“ gibt es das vollständige JSON)';

  @override
  String get timeLabel => 'Zeit';

  @override
  String get elapsedLabel => 'Dauer';

  @override
  String get summaryLabel => 'Zusammenfassung';

  @override
  String get rawJsonLabel => 'Roh-JSON';

  @override
  String get copiedFullJson => 'Vollständiges JSON kopiert';

  @override
  String get copyAllLabel => 'Alles kopieren';

  // ── 行角色徽标 ──

  @override
  String get roleUser => 'Benutzer';

  @override
  String get roleAssistant => 'Assistent';

  @override
  String get roleTool => 'Werkzeug';

  @override
  String get roleCompaction => 'Kompaktierung';

  @override
  String get roleRetry => 'Wiederholung';

  @override
  String get roleError => 'Fehler';

  @override
  String get roleOther => 'Sonstige';

  // ── 会话事件节点合成语 ──

  @override
  String get workflowMemberFallback => 'Mitglied';

  @override
  String get turnAbortedTitle => 'Runde gestoppt';

  @override
  String get maxTokensTitle =>
      'Ausgabe hat das Längenlimit erreicht';

  @override
  String get sessionInterruptedTitle =>
      'Sitzung unerwartet unterbrochen';

  @override
  String get hostCrashedDetail =>
      'Der Host wurde abnormal beendet; die Runde endete nicht sauber';

  @override
  String get abortedByUser => 'Vom Benutzer gestoppt';

  @override
  String get abortedByParent =>
      'Von der übergeordneten Sitzung gestoppt';

  @override
  String get hookStopped => 'Durch Hook gestoppt';

  @override
  String hookStoppedReason(String reason) =>
      'Durch Hook gestoppt: $reason';

  @override
  String get sessionDisposedDetail => 'Sitzung freigegeben';

  @override
  String get turnFailedFallback => 'Runde fehlgeschlagen';

  @override
  String get untitledTodo => '(ohne Titel)';

  // ── PromptMode 动作按钮 ──

  @override
  String get modeSendLabel => 'Senden';

  @override
  String get modeSteerLabel => 'Einschieben';

  // ── 发送失败错误码映射 ──

  @override
  String get errSteerUnavailable =>
      'Einschieben nicht möglich: Die aktuelle Runde ist beendet oder die '
          'Sitzung nimmt kein Einschieben an (steer-unavailable)';

  @override
  String get errAgentBusy =>
      'Die Sitzung ist beschäftigt; bitte gleich erneut versuchen '
          '(agent-busy)';

  @override
  String get errUnknownCommand =>
      'Unbekannter Befehl: Nur Befehle aus dem Katalog werden unterstützt '
          '(unknown-command)';

  @override
  String get errCommandError =>
      'Befehlsausführung fehlgeschlagen (command-error)';

  @override
  String get errModelUnavailable =>
      'Das aktuelle Modell ist nicht routbar; Senden nicht möglich '
          '(model-unavailable)';

  @override
  String get errSessionNotFound =>
      'Sitzung nicht gefunden oder gelöscht (session-not-found)';

  @override
  String get errQueueItemNotFound =>
      'Warteschlangeneintrag nicht gefunden; er wurde möglicherweise bereits '
          'verarbeitet (queue-item-not-found)';

  @override
  String get errCancelled => 'Operation abgebrochen (cancelled)';

  @override
  String get errInternal =>
      'Interner Fehler; bitte später erneut versuchen (internal)';

  @override
  String get errSendFailedFallback => 'Senden fehlgeschlagen';

  @override
  String errSendFailedCode(String code) =>
      'Senden fehlgeschlagen ($code)';
}
