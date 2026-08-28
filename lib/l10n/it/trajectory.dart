import 'package:singleman/l10n/sections/trajectory.dart';

// trajectory 命名空间 it 语言实现(术语对齐 dsh web client locale)。
class TrajectoryIt implements TrajectoryL10n {
  const TrajectoryIt();

  @override
  String get pageTitle => "Traiettoria";

  @override
  String turnsSummary(int turns, int between) =>
      "$turns ${turns == 1 ? 'turno' : 'turni'} · $between fuori turno";

  @override
  String get scrollToTail => "Vai al più recente";

  @override
  String get collapseAll => "Comprimi tutto";

  @override
  String get expandAll => "Espandi tutto";

  @override
  String get searchHint => "Cerca (tipo/riepilogo)";

  @override
  String get clearFilter => "Cancella";

  @override
  String get emptyEvents =>
      "Ancora nessun evento di traiettoria";

  @override
  String get noMatchingEvents =>
      "Nessun evento corrispondente";

  @override
  String get loadingOlder => "Caricamento…";

  @override
  String get loadOlder => "Carica precedenti";

  @override
  String turnAt(int turn) => "Turno $turn";

  @override
  String get turnFallback => "Turno";

  @override
  String get statusInProgress => "In corso";

  @override
  String get statusEnded => "Concluso";

  @override
  String rowCount(int rows) => "$rows ${rows == 1 ? 'riga' : 'righe'}";

  @override
  String betweenEvents(int count) =>
      "Eventi fuori turno ($count)";

  @override
  String jsonTruncated(int chars) =>
      "…($chars caratteri in totale, troncato — usa « Copia tutto » per il JSON completo)";

  @override
  String get timeLabel => "Ora";

  @override
  String get elapsedLabel => "Durata";

  @override
  String get summaryLabel => "Riepilogo";

  @override
  String get rawJsonLabel => "JSON grezzo";

  @override
  String get copiedFullJson => "JSON completo copiato";

  @override
  String get copyAllLabel => "Copia tutto";

  // ── 行角色徽标 ──

  @override
  String get roleUser => "Utente";

  @override
  String get roleAssistant => "Assistente";

  @override
  String get roleTool => "Strumento";

  @override
  String get roleCompaction => "Compattazione";

  @override
  String get roleRetry => "Nuovo tentativo";

  @override
  String get roleError => "Errore";

  @override
  String get roleOther => "Altro";

  // ── 会话事件节点合成语 ──

  @override
  String get workflowMemberFallback => "Membro";

  @override
  String get turnAbortedTitle => "Turno interrotto";

  @override
  String get maxTokensTitle =>
      "L'output ha raggiunto il limite di lunghezza";

  @override
  String get sessionInterruptedTitle =>
      "Sessione interrotta in modo imprevisto";

  @override
  String get hostCrashedDetail =>
      "L'host è uscito in modo anomalo; il turno non si è concluso correttamente";

  @override
  String get abortedByUser => "Interrotto dall'utente";

  @override
  String get abortedByParent =>
      "Interrotto dalla sessione padre";

  @override
  String get hookStopped => "Interrotto da un hook";

  @override
  String hookStoppedReason(String reason) =>
      "Interrotto da un hook: $reason";

  @override
  String get sessionDisposedDetail => "Sessione rilasciata";

  @override
  String get turnFailedFallback => "Turno non riuscito";

  @override
  String get untitledTodo => "(senza titolo)";

  // ── PromptMode 动作按钮 ──

  @override
  String get modeSendLabel => "Invia";

  @override
  String get modeSteerLabel => "Anticipa";

  // ── 发送失败错误码映射 ──

  @override
  String get errSteerUnavailable =>
      "Impossibile anticipare: il turno corrente è concluso o la sessione non "
          "accetta anticipazioni (steer-unavailable)";

  @override
  String get errAgentBusy =>
      "La sessione è occupata; riprova tra poco (agent-busy)";

  @override
  String get errUnknownCommand =>
      "Comando sconosciuto: sono supportati solo i comandi del catalogo "
          "(unknown-command)";

  @override
  String get errCommandError =>
      "Esecuzione del comando non riuscita (command-error)";

  @override
  String get errModelUnavailable =>
      "Il modello attuale non è instradabile; impossibile inviare "
          "(model-unavailable)";

  @override
  String get errSessionNotFound =>
      "Sessione inesistente o eliminata (session-not-found)";

  @override
  String get errQueueItemNotFound =>
      "Elemento della coda non trovato; potrebbe essere già stato elaborato "
          "(queue-item-not-found)";

  @override
  String get errCancelled => "Operazione annullata (cancelled)";

  @override
  String get errInternal =>
      "Errore interno; riprova più tardi (internal)";

  @override
  String get errSendFailedFallback => "Invio non riuscito";

  @override
  String errSendFailedCode(String code) =>
      "Invio non riuscito ($code)";
}
