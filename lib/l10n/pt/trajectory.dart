import 'package:singleman/l10n/sections/trajectory.dart';

// pt 语言实现:trajectory 命名空间。欧洲葡语(pt-PT):trajetória/
// rodada/utilizador;错误码括号原样保留。
class TrajectoryPt implements TrajectoryL10n {
  const TrajectoryPt();

  @override
  String get pageTitle => 'Trajetória';

  @override
  String turnsSummary(int turns, int between) =>
      '$turns ${turns == 1 ? 'rodada' : 'rodadas'} · $between fora de rodada';

  @override
  String get scrollToTail => 'Ir para o fim';

  @override
  String get collapseAll => 'Recolher tudo';

  @override
  String get expandAll => 'Expandir tudo';

  @override
  String get searchHint => 'Pesquisar (tipo/resumo)';

  @override
  String get clearFilter => 'Limpar';

  @override
  String get emptyEvents => 'Ainda não há eventos de trajetória';

  @override
  String get noMatchingEvents => 'Sem trajetórias correspondentes';

  @override
  String get loadingOlder => 'A carregar…';

  @override
  String get loadOlder => 'Carregar anteriores';

  @override
  String turnAt(int turn) => 'Rodada $turn';

  @override
  String get turnFallback => 'Rodada';

  @override
  String get statusInProgress => 'Em curso';

  @override
  String get statusEnded => 'Terminada';

  @override
  String rowCount(int rows) => '$rows ${rows == 1 ? 'linha' : 'linhas'}';

  @override
  String betweenEvents(int count) =>
      'Eventos fora de rodada ($count)';

  @override
  String jsonTruncated(int chars) =>
      '…($chars caracteres no total, truncado — utilize «Copiar tudo» para o JSON completo)';

  @override
  String get timeLabel => 'Hora';

  @override
  String get elapsedLabel => 'Duração';

  @override
  String get summaryLabel => 'Resumo';

  @override
  String get rawJsonLabel => 'JSON bruto';

  @override
  String get copiedFullJson => 'JSON completo copiado';

  @override
  String get copyAllLabel => 'Copiar tudo';

  @override
  String get roleUser => 'Utilizador';

  @override
  String get roleAssistant => 'Assistente';

  @override
  String get roleTool => 'Ferramenta';

  @override
  String get roleCompaction => 'Compactação';

  @override
  String get roleRetry => 'Repetição';

  @override
  String get roleError => 'Erro';

  @override
  String get roleOther => 'Outro';

  @override
  String get workflowMemberFallback => 'Membro';

  @override
  String get turnAbortedTitle => 'Rodada parada';

  @override
  String get maxTokensTitle => 'A saída atingiu o limite de comprimento';

  @override
  String get sessionInterruptedTitle =>
      'A sessão foi interrompida inesperadamente';

  @override
  String get hostCrashedDetail =>
      'O anfitrião terminou de forma anómala; a rodada não terminou corretamente';

  @override
  String get abortedByUser => 'Parada pelo utilizador';

  @override
  String get abortedByParent => 'Parada pela sessão pai';

  @override
  String get hookStopped => 'Parada por um hook';

  @override
  String hookStoppedReason(String reason) =>
      'Parada por um hook: $reason';

  @override
  String get sessionDisposedDetail => 'Sessão libertada';

  @override
  String get turnFailedFallback => 'A rodada falhou';

  @override
  String get untitledTodo => '(sem título)';

  @override
  String get modeSendLabel => 'Enviar';

  @override
  String get modeSteerLabel => 'Intervir';

  @override
  String get errSteerUnavailable =>
      'Não é possível intervir: a rodada atual terminou ou a sessão não aceita '
          'intervenções (steer-unavailable)';

  @override
  String get errAgentBusy =>
      'A sessão está ocupada; tente novamente dentro de instantes (agent-busy)';

  @override
  String get errUnknownCommand =>
      'Comando desconhecido: apenas comandos do catálogo são suportados (unknown-command)';

  @override
  String get errCommandError =>
      'Falha na execução do comando (command-error)';

  @override
  String get errModelUnavailable =>
      'O modelo atual não é encaminhável; não é possível enviar (model-unavailable)';

  @override
  String get errSessionNotFound =>
      'Sessão inexistente ou eliminada (session-not-found)';

  @override
  String get errQueueItemNotFound =>
      'Item da fila inexistente; pode já ter sido tratado (queue-item-not-found)';

  @override
  String get errCancelled => 'Operação cancelada (cancelled)';

  @override
  String get errInternal => 'Erro interno; tente novamente mais tarde (internal)';

  @override
  String get errSendFailedFallback => 'Falha ao enviar';

  @override
  String errSendFailedCode(String code) => 'Falha ao enviar ($code)';
}
