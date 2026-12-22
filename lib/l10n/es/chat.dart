import 'package:singleman/l10n/sections/chat.dart';

// es 语言实现:chat 命名空间(语义以 zh 为准,参数用法参照 en)。
class ChatEs implements ChatL10n {
  const ChatEs();

  // ── 审批/问答应答 ──
  @override
  String get approvalChannelUnavailable =>
      'El canal de aprobación no está disponible';
  @override
  String get approvalLateProcessed =>
      'Esta aprobación ya se atendió (respuesta tardía)';
  @override
  String get approvalRejectedFormat =>
      'Respuesta de aprobación rechazada: formato de respuesta incorrecto';
  @override
  String approvalSendFailed(Object error) =>
      'Error al enviar la respuesta de aprobación: $error';
  @override
  String get questionChannelUnavailable => 'Canal de interacción no disponible';
  @override
  String answerIncomplete(String detail) => 'Respuesta incompleta: $detail';
  @override
  String get questionLateProcessed =>
      'Esta pregunta ya se atendió (respuesta tardía)';
  @override
  String get answerRejectedFormat =>
      'Respuesta rechazada: formato de respuesta incorrecto';
  @override
  String answerSendFailed(Object error) =>
      'Error al enviar la respuesta: $error';
  @override
  String get queueRemoveFailed =>
      'No se pudo quitar: puede que este mensaje ya se esté enviando';
  @override
  String get steerApplyFailed =>
      'No se pudo intercalar: puede que este mensaje ya se esté enviando';
  @override
  String get imagesNotSupported =>
      'Esta conexión no admite el envío de imágenes';

  // ── 侧栏与标题栏动作 ──
  @override
  String get settingsTooltip => 'Ajustes';
  @override
  String get newSessionTooltip => 'Nueva sesión';
  @override
  String get sessionListTooltip => 'Lista de sesiones';
  @override
  String get expandSidebarTooltip => 'Expandir barra lateral';
  @override
  String get collapseSidebarTooltip => 'Contraer barra lateral';
  @override
  String get newSessionHereTooltip =>
      'Nueva sesión (espacio de trabajo actual)';
  @override
  String get newWorkspaceTooltip => 'Nuevo espacio de trabajo';
  @override
  String get selectSessionFirst => 'Selecciona primero una sesión';
  @override
  String get searchHint => 'Buscar sesiones o espacios de trabajo';
  @override
  String get closeSearchTooltip => 'Cerrar búsqueda';
  @override
  String get addWorkspaceTooltip => 'Añadir espacio de trabajo';
  @override
  String orderModeTooltip(String modeLabel) => 'Orden: $modeLabel';
  @override
  String groupModeTooltip(String modeLabel) => 'Agrupación: $modeLabel';

  // ── 远端内容搜索状态行 ──
  @override
  String get searchingStatus => 'Buscando…';
  @override
  String get remoteSearchUnavailable =>
      'Búsqueda de contenido no disponible; solo coincidencias de título';
  @override
  String searchResultLimit(int count) => count == 1
      ? 'Mostrando solo el primer resultado'
      : 'Mostrando solo los primeros $count resultados';

  // ── 连接状态横幅与徽标 ──
  @override
  String disconnectReason(String reason) => 'Motivo de la desconexión: $reason';
  @override
  String get connectionDownNotice =>
      'Conexión perdida. Borrador guardado; podrás enviarlo al reconectar';
  @override
  String get connectionConnectingNotice =>
      'Conectando con el equipo; puedes seguir editando el borrador';
  @override
  String get reconnectNow => 'Reconectar ahora';
  @override
  String get phaseConnected => 'Conectado';
  @override
  String get phaseConnecting => 'Conectando';
  @override
  String get phaseDisconnected => 'Desconectado · reintentando';
  @override
  String connectedGeneration(int generation) =>
      'Conectado · generación de conexión $generation';

  // ── 历史装载与会话分叉错误 ──
  @override
  String get historyLoadFailedTitle =>
      'No se puede cargar el historial en este momento';
  @override
  String get reloadAction => 'Volver a cargar';
  @override
  String historyLoadFailed(Object error) =>
      'Error al cargar el historial: $error';
  @override
  String get historyLoadFailedPrefix => 'Error al cargar el historial:';
  @override
  String forkFailed(Object error) => 'Error al bifurcar: $error';

  // ── 会话行菜单与重命名对话框 ──
  @override
  String get renameAction => 'Cambiar nombre';
  @override
  String get forkHereAction => 'Bifurcar aquí';
  @override
  String get exportZipAction => 'Exportar ZIP';
  @override
  String get renameSessionTitle => 'Cambiar nombre de la sesión';
  @override
  String get newTitleHint => 'Nuevo título';
  @override
  String get cancelAction => 'Cancelar';
  @override
  String get confirmAction => 'Aceptar';
  @override
  String get closeAction => 'Cerrar';
  @override
  String get saveAction => 'Guardar';
  @override
  String get retryAction => 'Reintentar';
  @override
  String get brandSubtitle => 'Mesa de trabajo de IA';

  // ── 主机切换 ──
  @override
  String get switchHostTooltip => 'Cambiar de equipo';
  @override
  String get addHostPairAction => 'Añadir equipo (emparejar)';

  // ── 空态引导 ──
  @override
  String get emptyHeroImageLabel =>
      'Ilustración de la mesa de trabajo de DshAPP';
  @override
  String get readyToStartTitle => '¿Listo para empezar?';
  @override
  String get emptyConversationGuide =>
      'Elige una sesión o crea una nueva desde la barra lateral.\n'
      'Puedes describir un objetivo, pegar código o usar un comando /.';
  @override
  String get hintPillCode => 'Colaboración en código';
  @override
  String get hintPillIdeas => 'Organizar ideas';
  @override
  String get hintPillTasks => 'Ejecutar tareas';
  @override
  String get emptyConversationFooter =>
      'Selecciona o crea una sesión para empezar a conversar';
  @override
  String get noMatchingSessions => 'No hay sesiones que coincidan';
  @override
  String get tryAnotherKeyword => 'Prueba con otras palabras clave';
  @override
  String get noSessionsYet => 'Aún no hay sesiones';
  @override
  String get startWithPlusHint =>
      'Toca el + junto a un espacio de trabajo para iniciar una conversación';

  // ── 工作区/工作模式/访问模式选择 ──
  @override
  String get ungroupedLabel => 'Sin agrupar';
  @override
  String get switchWorkspaceTitle => 'Cambiar de espacio de trabajo';
  @override
  String get workModeSheetTitle => 'Modo de trabajo';
  @override
  String get switchingNow => 'Cambiando';
  @override
  String get noWorkModesAvailable =>
      'Este equipo no tiene modos de trabajo disponibles';
  @override
  String get defaultLabel => 'Predeterminado';
  @override
  String get standardModeLabel => 'Estándar';
  @override
  String get modelCommandDescription => 'Cambiar el modelo de esta sesión';
  @override
  String presetCatalogLoadFailed(String detail) =>
      'Error al cargar el catálogo de preajustes: $detail';
  @override
  String workModeSwitchFailed(Object error) => 'Error al cambiar: $error';
  @override
  String accessSwitchFailed(Object error) => 'Error al cambiar: $error';
  @override
  String get accessModeSheetTitle => 'Modo de acceso';
  @override
  String get permissionReadOnly => 'Solo lectura';
  @override
  String get permissionWorkspaceWrite => 'Escritura en el espacio de trabajo';
  @override
  String get permissionFullAccess => 'Acceso total';
  @override
  String get confirmFullAccessTitle => '¿Activar el acceso total?';
  @override
  String get fullAccessWarningBody =>
      '«Acceso total» (danger-full-access) otorga a las herramientas permisos '
      'ilimitados sobre el sistema de archivos y la ejecución de comandos.';
  @override
  String get riskAcceptContinue => 'Entiendo el riesgo, continuar';

  // ── goal 面板 dock 与标题栏 ──
  @override
  String get createGoalTitle => 'Nuevo objetivo';
  @override
  String get editGoalTitle => 'Editar objetivo';
  @override
  String get objectiveHint => 'Descripción del objetivo';
  @override
  String goalOperationFailed(Object error) =>
      'Error en la operación del objetivo: $error';
  @override
  String get trajectoryTooltip => 'Trayectoria';
  @override
  String get dismissErrorTooltip => 'Descartar error';
  @override
  String commandDirectoryNotReady(String name) =>
      'El catálogo de comandos aún no está listo; no se puede resolver /$name, '
      'inténtalo de nuevo en un momento';
  @override
  String commandExecuteFailed(Object error) =>
      'Error al ejecutar el comando: $error';

  // ── composer ──
  @override
  String get composerPlaceholder => 'Escribe un mensaje';
  @override
  String sendFailedFallback(Object error) => 'Error al enviar: $error';
  @override
  String get commandsTooltip => 'Comandos';
  @override
  String get addImageTooltip => 'Añadir imágenes';
  @override
  String get modelChipPlaceholder => 'Modelo';
  @override
  String get sendLabel => 'Enviar';
  @override
  String get stopLabel => 'Detener';

  // ── 节点流公共控件 ──
  @override
  String get scrollToBottomTooltip => 'Ir al final';
  @override
  String get loadEarlierLabel => 'Cargar anteriores';
  @override
  String get loadingEarlierLabel => 'Cargando…';

  // ── 用户/助手气泡 ──
  @override
  String get steeringBadge => 'Intercalado';
  @override
  String get copyMessageTooltip => 'Copiar mensaje';
  @override
  String get generatingBadge => 'Generando';
  @override
  String get copiedTooltip => 'Copiado';
  @override
  String get copyFullTextTooltip => 'Copiar todo el texto';
  @override
  String get forkFromHereTooltip => 'Bifurcar una nueva sesión desde aquí';

  // ── think 折叠块 ──
  @override
  String get thinkingTitle => 'Proceso de razonamiento';
  @override
  String get thinkingEllipsis => 'Razonando…';
  @override
  String get thinkingBadge => 'Razonando';
  @override
  String thinkTruncatedSuffix(int total) =>
      '…(truncado; $total caracteres en total)';
  @override
  String get thinkFullTextTitle => 'Texto completo del razonamiento';
  @override
  String get viewFullThinkingLabel => 'Ver el razonamiento completo';

  // ── tarjeta de grupo de proceso y control de turno (visualización de pasos) ──
  @override
  String get processKindThinking => 'Reflexión';

  @override
  String get processSummarySeparator => ', ';

  @override
  String processStepsCount(int count) => count == 1 ? '1 paso' : '$count pasos';

  @override
  String turnCompletedTook(String duration) => 'Completado en $duration';

  @override
  String get turnCompletedLabel => 'Completado';

  @override
  String get turnStoppedLabel => 'Detenido';

  @override
  String get turnFailedLabel => 'Falló';

  @override
  String turnDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds ~/ 60) % 60;
    final s = seconds % 60;
    final parts = <String>[
      if (h > 0) '$h h',
      if (seconds >= 60) '$m min',
      '$s s',
    ];
    return parts.join(' ');
  }

  // ── 工具卡 ──
  @override
  String toolErrorLine(Object error) => 'Error: $error';
  @override
  String get toolInputLabel => 'Entrada';
  @override
  String get toolOutputLabel => 'Salida';
  @override
  String get clipboardCopiedToast => 'Copiado al portapapeles';
  @override
  String get copyButtonLabel => 'Copiar';
  @override
  String get viewFullscreenButtonLabel => 'Ver a pantalla completa';
  @override
  String get copyAllTooltip => 'Copiar todo';
  @override
  String get fullscreenCloseTooltip => 'Cerrar';
  @override
  String toolHeaderLine(String toolName) => 'Herramienta: $toolName';
  @override
  String callIdLine(String callId) => 'ID de llamada: $callId';
  @override
  String toolInputBlock(String input) => '\nEntrada:\n$input';
  @override
  String toolOutputBlock(String output) => '\nSalida:\n$output';
  @override
  String toolErrorBlock(String error) => '\nError:\n$error';
  @override
  String displayTruncatedSuffix(int total) =>
      '…(truncado; $total caracteres en total — usa «Ver a pantalla completa» '
      'para verlo íntegro)';
  @override
  String get statusRunning => 'En ejecución';
  @override
  String get statusSuccess => 'Correcto';
  @override
  String get statusFailed => 'Fallido';
  @override
  String get statusInterrupted => 'Interrumpido';
  @override
  String get toolNameTerminal => 'Comando de terminal';
  @override
  String get toolNameReadFile => 'Leer archivo';
  @override
  String get toolNameWriteFile => 'Escribir archivo';
  @override
  String get toolNameEditFile => 'Editar archivo';
  @override
  String get toolNameFindFiles => 'Buscar archivos';
  @override
  String get toolNameSearchContent => 'Buscar contenido';
  @override
  String get toolNameUpdateTodos => 'Actualizar lista de tareas';
  @override
  String get toolNameWebSearch => 'Búsqueda web';
  @override
  String get toolNameRunCode => 'Ejecutar código';
  @override
  String get toolNameAskUser => 'Hacerte una pregunta';
  @override
  String get toolNameManageGoals => 'Gestión de objetivos';
  @override
  String get toolNameInvokeSkill => 'Invocar habilidad';
  @override
  String get toolNameWorkflowCard => 'Flujo de trabajo';
  @override
  String get toolNameSubagent => 'Subagente';
  @override
  String get codeCopyTooltip => 'Copiar código';

  // ── todo 快照卡 ──
  @override
  String todoAllDone(int total) =>
      'Plan completado ($total ${total == 1 ? 'elemento' : 'elementos'})';
  @override
  String todoProgress(int total, int done) =>
      'Plan: $total ${total == 1 ? 'elemento' : 'elementos'} · '
      'completados: $done';

  // ── 压缩检查点行 ──
  @override
  String get compactionStartLabel => 'Compactación iniciada';
  @override
  String get compactionEndLabel => 'Compactación terminada';
  @override
  String get compactionSummaryLabel => 'Resumen de compactación';
  @override
  String get compactionPruneLabel => 'Limpieza de compactación';
  @override
  String get compactionGenericLabel => 'Compactación';
  @override
  String compactionMessagesDetail(int count) =>
      count == 1 ? 'Se compactó 1 mensaje' : 'Se compactaron $count mensajes';

  // ── 重试/错误内联细行 ──
  @override
  String retryAttemptRange(int attempt, int maxRetries) =>
      '(intento $attempt/$maxRetries)';
  @override
  String retryAttemptSingle(int attempt) => '(intento $attempt)';
  @override
  String retryTitle(String attemptSuffix) =>
      attemptSuffix.isEmpty ? 'Reintentar' : 'Reintentar $attemptSuffix';

  // ── 注入上下文行 ──
  @override
  String get contextRecallLabel => 'Recuperación de contexto';
  @override
  String get contextInjectLabel => 'Inyección de contexto';

  // ── 命令卡 ──
  @override
  String get commandCardTitle => 'Comando';
  @override
  String get commandRunningStatus => 'Ejecutando…';

  // ── workflow 运行卡 ──
  @override
  String get workflowCompletedStatus => 'Completado';
  @override
  String get workflowCancelledStatus => 'Cancelado';
  @override
  String get workflowInterruptedStatus => 'Interrumpido';
  @override
  String get workflowMemberDone => 'Hecho';
  @override
  String get workflowMemberCancelled => 'Cancelado';
  @override
  String workflowTitled(String name) => 'Flujo de trabajo · $name';
  @override
  String get workflowDefaultPhase => 'Fase predeterminada';
  @override
  String workflowPhaseHeader(String phase) => 'Fase $phase';
  @override
  String unknownEventLine(String type) => 'Evento desconocido: $type';

  // ── 消息反馈(feedback) ──
  @override
  String get feedbackLoadFailed => 'Error al cargar los comentarios';
  @override
  String noteTooLarge(int limit) =>
      'Nota demasiado larga (límite de $limit caracteres, note-too-large)';
  @override
  String get ratingFailed => 'Error al valorar';
  @override
  String get ratingWithdrawFailed => 'Error al retirar la valoración';
  @override
  String get rateBeforeNoteError => 'Elige 👍/👎 antes de guardar una nota';
  @override
  String get helpfulTooltip => 'Útil';
  @override
  String get notHelpfulTooltip => 'No útil';
  @override
  String get noteTooltip => 'Nota';
  @override
  String get feedbackNoteSheetTitle => 'Nota de comentarios del mensaje';
  @override
  String get currentRatingPositive => 'Valoración actual: 👍 Útil';
  @override
  String get currentRatingNegative => 'Valoración actual: 👎 No útil';
  @override
  String get noteFieldHint => 'Nota adicional (opcional)';

  // ── goal 面板与技能菜单 ──
  @override
  String get goalPhaseActive => 'En curso';
  @override
  String get goalPhasePaused => 'En pausa';
  @override
  String get goalPhaseBlocked => 'Bloqueado';
  @override
  String get goalPhaseComplete => 'Completado';
  @override
  String get goalPanelTitle => 'Objetivo';
  @override
  String goalRoundsStarted(int rounds) =>
      '$rounds ${rounds == 1 ? 'ronda' : 'rondas'} iniciadas';
  @override
  String get goalEditChip => 'Editar';
  @override
  String get goalPauseChip => 'Pausar';
  @override
  String get goalResumeChip => 'Reanudar';
  @override
  String get goalCompleteChip => 'Completar';
  @override
  String get skillSheetHeader =>
      'Habilidades (/name se envía como prompt normal)';
  @override
  String skillCatalogLoadFailed(Object error) => 'Error al cargar: $error';

  // ── 图片附件视图与灯箱 ──
  @override
  String get viewFullImageSemantics => 'Ver imagen completa';
  @override
  String viewImageSemantics(int index) => 'Ver imagen $index';
  @override
  String get closePreviewSemantics => 'Cerrar';
  @override
  String get imageRetryTapSemantics =>
      'No se pudo cargar la imagen; toca para reintentar';
  @override
  String get retryLoadTooltip => 'Reintentar carga';

  // ── 会话行状态点 ──
  @override
  String get sessionDotIdle => 'Estado de la sesión: inactiva';
  @override
  String get sessionDotRunning => 'Estado de la sesión: en ejecución';
  @override
  String get sessionDotUnread => 'Estado de la sesión: mensajes sin leer';
  @override
  String get sessionDotNeedsInput => 'Estado de la sesión: esperando entrada';
  @override
  String get sessionDotError => 'Estado de la sesión: error';

  // ── markdown 内嵌图 ──
  @override
  String get markdownImageRetryPrompt =>
      'No se pudo cargar la imagen; toca para reintentar';
  @override
  String get imageAltPlaceholder => '[Imagen]';

  // ── 链接外开 ──
  @override
  String get unsupportedLinkMessage => 'No se puede abrir este tipo de enlace';
  @override
  String get linkCopiedFallback =>
      'No se pudo abrir el enlace; dirección copiada';

  // ── 文件查看器 ──
  @override
  String fileLoadFailed(Object error) => 'Error al cargar el archivo: $error';
  @override
  String get fileEmptyLabel => 'Archivo vacío';
  @override
  String get fileCopyTooltip => 'Copiar todo';
  @override
  String get fileCopiedToast => 'Contenido del archivo copiado';
  @override
  String get fileReloadTooltip => 'Recargar';
  @override
  String get fileLoadEarlier => 'Cargar anteriores';
  @override
  String get fileLoadMore => 'Cargar más';
  @override
  String get fileEofLabel => 'Fin del archivo';

  // ── 图片拾取 ──
  @override
  String imagePickerOpenFailed(Object error) =>
      'No se pudo abrir el selector de imágenes: $error';

  // ── 草稿图缩略图栏 ──
  @override
  String get previewImageSemantics => 'Vista previa de la imagen';

  // ── 产出文件行 ──
  @override
  String deliverablesMore(int more) => '+$more archivos';
  // ── 一次性操作失败兜底(网络断开时的用户可见反馈)──
  @override
  String actionFailed(Object error) => 'Error en la operación: $error';

  @override
  String loadOlderFailed(Object error) =>
      'Error al cargar mensajes anteriores: $error';

  // ── 多选复制 ──
  @override
  String get selectMessagesTooltip => 'Seleccionar mensajes';
  @override
  String selectedCount(int count) =>
      count == 1 ? '1 seleccionado' : '$count seleccionados';
  @override
  String get copySelectedTooltip => 'Copiar selección';
  @override
  String copySelectedDone(int count) =>
      count == 1 ? 'Se copió 1 mensaje' : 'Se copiaron $count mensajes';
  @override
  String get copySelectedEmpty => 'No hay contenido que copiar';
  @override
  String get cancelSelectionTooltip => 'Salir de la selección';

  // ── 会话标题栏 ──
  @override
  String get sessionActionsTooltip => 'Más acciones';

  // ── 上下文占用环 ──
  @override
  String contextUsedSemantics(int percent) => 'Contexto usado al $percent%';
  @override
  String get contextDetailTitle => 'Uso del contexto';
  @override
  String get contextSystemLabel => 'Prompt del sistema';
  @override
  String get contextToolsLabel => 'Herramientas';
  @override
  String get contextMessagesLabel => 'Mensajes';
  @override
  String contextFigures(String used, String total) => '~$used / $total';

  @override
  String get connectionHostOfflineNotice => "El equipo está sin conexión (puede estar en reposo o dsh web detenido), reintentando";

  @override
  String get connectionNetworkUnreachableNotice => "No se puede contactar con la pasarela; revisa tu red";

  @override
  String get connectionDirectUnreachableNotice => "Tiempo de espera agotado en conexión directa LAN; revisa Wi-Fi o Tailscale";

  @override
  String get connectionLocalPluginMissingNotice => "Falta el plugin dsh-mobile en el DSH local; instálalo para conectar";

  @override
  String get copyCommandAction => "Copiar comando";

  @override
  String exportSucceeded(String path) => 'Exportado a $path';

  @override
  String get copyPathAction => 'Copiar ruta';

  @override
  String get pendingSendQueued => 'En cola (se enviará al reconectar)';

  @override
  String get cancelPendingSend => 'Deshacer';
}
