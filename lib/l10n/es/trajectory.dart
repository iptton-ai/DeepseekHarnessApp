import 'package:singleman/l10n/sections/trajectory.dart';

// es 语言实现:trajectory 命名空间(轨迹=trayectoria;轮次=turno;
// 错误码括号原样保留)。
class TrajectoryEs implements TrajectoryL10n {
  const TrajectoryEs();

  @override
  String get pageTitle => 'Trayectoria';

  @override
  String turnsSummary(int turns, int between) =>
      '$turns ${turns == 1 ? 'turno' : 'turnos'} · $between fuera de turno';

  @override
  String get scrollToTail => 'Ir al último';

  @override
  String get collapseAll => 'Contraer todo';

  @override
  String get expandAll => 'Expandir todo';

  @override
  String get searchHint => 'Buscar (tipo/resumen)';

  @override
  String get clearFilter => 'Limpiar';

  @override
  String get emptyEvents => 'Aún no hay eventos de trayectoria';

  @override
  String get noMatchingEvents => 'Ningún evento coincide';

  @override
  String get loadingOlder => 'Cargando…';

  @override
  String get loadOlder => 'Cargar anteriores';

  @override
  String turnAt(int turn) => 'Turno $turn';

  @override
  String get turnFallback => 'Turno';

  @override
  String get statusInProgress => 'En curso';

  @override
  String get statusEnded => 'Terminado';

  @override
  String rowCount(int rows) => '$rows ${rows == 1 ? 'fila' : 'filas'}';

  @override
  String betweenEvents(int count) => 'Eventos fuera de turno ($count)';

  @override
  String jsonTruncated(int chars) =>
      '…($chars caracteres en total, truncado — usa «Copiar todo» para el JSON completo)';

  @override
  String get timeLabel => 'Hora';

  @override
  String get elapsedLabel => 'Duración';

  @override
  String get summaryLabel => 'Resumen';

  @override
  String get rawJsonLabel => 'JSON sin procesar';

  @override
  String get copiedFullJson => 'JSON completo copiado';

  @override
  String get copyAllLabel => 'Copiar todo';

  @override
  String get roleUser => 'Usuario';

  @override
  String get roleAssistant => 'Asistente';

  @override
  String get roleTool => 'Herramienta';

  @override
  String get roleCompaction => 'Compactación';

  @override
  String get roleRetry => 'Reintento';

  @override
  String get roleError => 'Error';

  @override
  String get roleOther => 'Otro';

  @override
  String get workflowMemberFallback => 'Miembro';

  @override
  String get turnAbortedTitle => 'Turno detenido';

  @override
  String get maxTokensTitle => 'La salida alcanzó el límite de longitud';

  @override
  String get sessionInterruptedTitle =>
      'La sesión se interrumpió inesperadamente';

  @override
  String get hostCrashedDetail =>
      'El equipo cerró de forma anómala; el turno no terminó correctamente';

  @override
  String get abortedByUser => 'Detenido por el usuario';

  @override
  String get abortedByParent => 'Detenido por la sesión padre';

  @override
  String get hookStopped => 'Detenido por un hook';

  @override
  String hookStoppedReason(String reason) => 'Detenido por un hook: $reason';

  @override
  String get sessionDisposedDetail => 'Sesión liberada';

  @override
  String get turnFailedFallback => 'El turno falló';

  @override
  String get untitledTodo => '(sin título)';

  @override
  String get modeSendLabel => 'Enviar';

  @override
  String get modeSteerLabel => 'Intercalar';

  @override
  String get errSteerUnavailable =>
      'No se puede intercalar: el turno actual terminó o la sesión no admite '
      'intercalar (steer-unavailable)';

  @override
  String get errAgentBusy =>
      'La sesión está ocupada; inténtalo enseguida (agent-busy)';

  @override
  String get errUnknownCommand =>
      'Comando desconocido: solo se admiten comandos del catálogo (unknown-command)';

  @override
  String get errCommandError => 'Error al ejecutar el comando (command-error)';

  @override
  String get errModelUnavailable =>
      'El modelo actual no es enrutable; no se puede enviar (model-unavailable)';

  @override
  String get errSessionNotFound =>
      'La sesión no existe o se eliminó (session-not-found)';

  @override
  String get errQueueItemNotFound =>
      'El elemento de la cola no existe; quizá ya se procesó (queue-item-not-found)';

  @override
  String get errCancelled => 'Operación cancelada (cancelled)';

  @override
  String get errInternal => 'Error interno; inténtalo más tarde (internal)';

  @override
  String get errSendFailedFallback => 'Error al enviar';

  @override
  String errSendFailedCode(String code) => 'Error al enviar ($code)';
}
