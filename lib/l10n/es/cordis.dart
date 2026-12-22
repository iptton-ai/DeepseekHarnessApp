import 'package:singleman/l10n/sections/cordis.dart';

// es 语言实现:cordis 命名空间(术语:plugins/habilidades/subagentes;
// 协议词 @pluginId、/name 样例原样保留)。
class CordisEs implements CordisL10n {
  const CordisEs();

  @override
  String get pluginsTitle => 'Plugins';

  @override
  String runningCountShort(int count) => '$count en ejecución';

  @override
  String get pendingApprovalChip => 'Pendiente de aprobación';

  @override
  String get approvalRunAction => 'Ejecutar';

  @override
  String get approvalUpdateAction => 'Actualizar';

  @override
  String approvalLine(String pluginId, String action) =>
      '$pluginId · $action solicita tu aprobación';

  @override
  String get declineAction => 'Rechazar';

  @override
  String get trustAndApprove => 'Confiar y aprobar';

  @override
  String get approveAction => 'Aprobar';

  @override
  String headerCounts(int approvals, int running) =>
      '$approvals pendientes · $running en ejecución';

  @override
  String get refreshTooltip => 'Actualizar';

  @override
  String get fetchFailedFallback => 'Error al obtener';

  @override
  String get sectionThisSession => 'Esta sesión';

  @override
  String get sectionOtherSessions => 'Otras sesiones';

  @override
  String get sectionAllPlugins => 'Todos los plugins';

  @override
  String sessionOwnerLine(String shortId) => 'Sesión $shortId';

  @override
  String get emptyInventory => 'No hay plugins dinámicos en este equipo';

  @override
  String get runAction => 'Ejecutar';

  @override
  String get updateAction => 'Actualizar';

  @override
  String get stopAction => 'Detener';

  @override
  String get removePluginTitle => 'Eliminar plugin';

  @override
  String removePluginBody(String pluginId, int versionCount) =>
      'Elimina $pluginId y sus ${versionCount == 1 ? '1 versión' : '$versionCount versiones'}. '
      'Esta acción no se puede deshacer.';

  @override
  String get removeAction => 'Eliminar';

  @override
  String get cancelAction => 'Cancelar';

  @override
  String approvalToast(String name) => 'El plugin «$name» solicita aprobación';

  @override
  String get viewAction => 'Ver';

  @override
  String subagentsTotal(int count) =>
      count == 1 ? '$count subagente' : '$count subagentes';

  @override
  String subagentsRunning(int count, int running) =>
      '${count == 1 ? '$count subagente' : '$count subagentes'}, '
      '$running en ejecución';

  @override
  String get catalogTitle => 'Subagentes';

  @override
  String get parentUnavailableBanner =>
      'La sesión padre terminó; los subagentes son de solo lectura y no pueden continuar';

  @override
  String get refreshFailedNote =>
      'Error al actualizar el catálogo; se muestra el último contenido conocido';

  @override
  String get loadingSubagentsRow => 'Cargando subagentes…';

  @override
  String get emptySubagentsRow => 'No hay subagentes';

  @override
  String diagnosticLine(Object reason) => 'Diagnóstico ($reason)';

  @override
  String get diagnosticUnavailableSubtitle =>
      'Este subagente no está disponible';

  @override
  String get modeContinuable => 'Continuable';

  @override
  String get modeOneShot => 'De una sola vez';

  @override
  String get statusRunning => 'En ejecución';

  @override
  String get collapseBranchTooltip => 'Contraer';

  @override
  String get expandBranchTooltip => 'Expandir ramas';

  @override
  String get sentToast => 'Enviado';

  @override
  String get interruptRequestedToast => 'Interrupción solicitada';

  @override
  String get loadOlderButton => 'Cargar anteriores';

  @override
  String partialEventsError(String error) =>
      'Algunos eventos no se cargaron: $error';

  @override
  String get noEventsYet => 'Este subagente aún no tiene eventos';

  @override
  String get viewRawEventsButton => 'Ver eventos sin procesar';

  @override
  String get rawEventsTitle => 'Eventos sin procesar';

  @override
  String get closeTooltip => 'Cerrar';

  @override
  String get emptyEventText => '(sin contenido de texto)';

  @override
  String truncatedEventText(int total) =>
      '…(truncado; $total caracteres en total)';

  @override
  String get roleUser => 'Usuario';

  @override
  String get roleAssistant => 'Asistente';

  @override
  String get retryAction => 'Reintentar';

  @override
  String get composerRunningDisabled =>
      'El subagente está en ejecución; la entrada está desactivada';

  @override
  String get interruptingLabel => 'Interrumpiendo…';

  @override
  String get oneShotEndedNote =>
      'Registro de ejecución única; terminó y no puede continuar';

  @override
  String get parentGoneNote =>
      'La sesión padre no está disponible; no se puede continuar este subagente';

  @override
  String get continueInputHint => 'Mensaje de continuación…';

  @override
  String get sendAction => 'Enviar';

  @override
  String get menuTitleCommandsSkills => 'Comandos y habilidades';

  @override
  String get menuTitleAll => 'Comandos, habilidades y plugins';

  @override
  String get searchCommandsSkillsHint => 'Buscar comandos o habilidades';

  @override
  String get searchAllHint => 'Buscar comandos, habilidades o plugins';

  @override
  String loadFailedMessage(String? detail) =>
      'Error al cargar: ${detail ?? 'error desconocido'}';

  @override
  String get groupCommandsHeader => 'Comandos';

  @override
  String get groupSkillsHeader => 'Habilidades';

  @override
  String get groupPluginsHeader => 'Plugins';

  @override
  String get emptyNoCommands => 'No hay comandos ni habilidades disponibles';

  @override
  String get emptyNoMatches => 'Sin coincidencias';

  @override
  String inputHintSuffix(String hint) => 'Entrada: $hint';

  @override
  String get degradedAgentBusy =>
      'Esta sesión no ofrece comandos (sesión de subagente)';

  @override
  String get degradedCatalogPrefix => 'Error al cargar el catálogo de comandos';

  @override
  String get approvalRespondFailed =>
      'No se pudo procesar la aprobación. Inténtalo de nuevo';

  @override
  String get approvalCardTitle => 'Solicitud de aprobación';

  @override
  String get processingLabel => 'Procesando…';

  @override
  String get allowOnceAction => 'Permitir una vez';

  @override
  String get questionFormTitle => 'Pregunta del agente';

  @override
  String get laterAction => 'Más tarde';

  @override
  String get submitAction => 'Enviar';

  @override
  String get customAnswerHint => 'Añade una respuesta personalizada (opcional)';

  @override
  String queueDockTitle(int count) => 'Mensajes en cola ($count)';

  @override
  String get removeItemTooltip => 'Quitar';

  @override
  String get steerTooltip => 'Enviar intercalado';

  @override
  String get steerDisabledTooltip =>
      'Solo se puede intercalar mientras se está en ejecución';

  @override
  String get previewEmptyMessage => '(sin cuerpo de mensaje)';

  @override
  String get previewNonTextMessage => '(mensaje no textual)';
  @override
  String get degradedSkills =>
      'No se pudo cargar el catálogo de habilidades; solo comandos';
}
