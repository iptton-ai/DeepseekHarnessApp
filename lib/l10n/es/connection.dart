import 'package:singleman/l10n/sections/connection.dart';

// es 语言实现:connection 命名空间(错误码括号保留,便于对照协议排查)。
class ConnectionEs implements ConnectionL10n {
  const ConnectionEs();

  @override
  String get cordisAwaitingApproval => 'Pendiente de aprobación';

  @override
  String get cordisStarting => 'Iniciando';

  @override
  String get cordisRunning => 'En ejecución';

  @override
  String get cordisClientPending => 'Esperando cliente web';

  @override
  String get cordisStopped => 'Detenido';

  @override
  String get cordisFailed => 'Fallido';

  @override
  String get approvalNotPending =>
      'Esa solicitud de aprobación ya no está pendiente';

  @override
  String get approvalAlreadyResolved => 'Esa solicitud de aprobación ya se atendió';

  @override
  String get pluginMissingFromInventory =>
      'El plugin no está en el inventario (quizá se eliminó)';

  @override
  String get pluginNoRunnableVersion =>
      'Este plugin no tiene ninguna versión ejecutable';

  @override
  String get malformedActionResponse => 'Formato de respuesta inesperado';

  @override
  String get noRunningInstance => 'No hay ninguna instancia en ejecución';

  @override
  String actionFailedReason(String reason) => 'Falló ($reason)';

  @override
  String get actionFailedFallback => 'Error en la operación';

  @override
  String get actionTimedOut => 'Tiempo de espera agotado en la operación';

  @override
  String get fetchTimedOut => 'Tiempo de espera agotado al obtener';

  @override
  String transportFailed(String detail) => 'Error de transporte: $detail';

  @override
  String get presetStandardName => 'Modo estándar';

  @override
  String get presetStandardDescription =>
      'Un agente de programación con todas las funciones: edición de archivos, shell, '
          'recuperación de archivos y web, habilidades, planificación, objetivos, '
          'subagentes y flujos de trabajo.';

  @override
  String get presetCodeName => 'Modo PTC';

  @override
  String get presetCodeDescription =>
      'Todo lo del modo estándar, con las herramientas expuestas mediante el SDK de '
          'Code Mode para que el modelo componga operaciones de varios pasos en un '
          'único programa TypeScript.';

  @override
  String get presetMinimalName => 'Modo minimalista';

  @override
  String get presetMinimalDescription =>
      'Un agente de programación con solo dos herramientas: bash persistente y '
          'str_replace_editor.';

  @override
  String get presetCordisName => 'Modo de creación';

  @override
  String get presetCordisDescription =>
      'Para crear preajustes de agente personalizados: todo lo del modo estándar, más '
          'inspección del tiempo de ejecución, experimentación con plugins y guía para '
          'crear preajustes.';

  @override
  String get presetErrInvalid =>
      'No se pudo cargar este modo en el equipo (agent-preset-invalid)';

  @override
  String get presetErrLocked =>
      'La sesión ya comenzó; el modo de trabajo está bloqueado (agent-preset-locked)';

  @override
  String get presetErrNotFound =>
      'Este modo no existe; puede que el catálogo haya cambiado (agent-preset-not-found)';

  @override
  String get presetErrConflict =>
      'La sesión está vinculada a otro modo de trabajo (agent-preset-conflict)';

  @override
  String get presetErrReadOnly =>
      'Este modo no admite esta operación (agent-preset-read-only)';

  @override
  String get presetErrBusy => 'La sesión está ocupada; inténtalo enseguida (agent-busy)';

  @override
  String get presetErrSessionNotFound =>
      'La sesión no existe o se eliminó (session-not-found)';

  @override
  String get presetSwitchFailedFallback => 'Error al cambiar';

  @override
  String presetSwitchFailedCode(String code) => 'Error al cambiar ($code)';

  @override
  String get presetStaleMountHint =>
      'El archivo de composición de este modo cambió mientras el equipo estaba en '
          'ejecución (suele ocurrir tras actualizar dsh sin reiniciar); las versiones '
          'antigua y nueva entran en conflicto y reintentar no sirve: reinicia el equipo '
          'dsh para recuperarlo';

  @override
  String hostUnreachable(String reason) => 'No se puede conectar con el equipo: $reason';

  @override
  String get dirListTimeout => 'Tiempo de espera agotado al cargar el directorio';

  @override
  String get dirListFailedFallback => 'Error al cargar el directorio';

  @override
  String get dirUnreadableFallback =>
      'Este directorio no se puede leer (sin permisos o no es una carpeta)';

  @override
  String get pickerModeBrowse =>
      'El equipo usa su selector nativo; no se pueden explorar directorios de forma remota';

  @override
  String get pathInvalidFallback => 'Ruta no válida';

  @override
  String dirListFailedAt(String path, String base) =>
      'No se puede leer «$path»: $base';

  @override
  String get dirExistsFallback => 'Ya existe una carpeta con ese nombre';

  @override
  String get dirCreateFailedFallback => 'Error al crear la carpeta';

  @override
  String get pickerModeOperate =>
      'El equipo usa su selector nativo; no se pueden operar directorios de forma remota';

  @override
  String get folderNameInvalidFallback => 'Nombre de carpeta no válido';

  @override
  String subagentDiagnosticTitle(String reason) => 'Diagnóstico ($reason)';

  @override
  String get subagentNotFound => 'El subagente no existe o caducó';

  @override
  String get subagentParentUnavailable =>
      'La sesión padre no está disponible; no se puede operar este subagente';

  @override
  String get subagentNotResumable =>
      'Este subagente no admite continuar (ejecución única o ya terminado)';

  @override
  String get subagentUnauthorized => 'Sin acceso a este subagente';

  @override
  String get subagentDeliveryUnavailable =>
      'La entrega de mensajes del subagente no está disponible temporalmente; '
          'inténtalo enseguida';

  @override
  String get subagentCatalogDiagnostic =>
      'El catálogo de subagentes tiene problemas de diagnóstico; algunas filas '
          'no están disponibles';

  @override
  String opFailedTyped(String type) => 'Error en la operación ($type)';

  @override
  String requestTimeoutDetail(String detail) =>
      'Tiempo de espera agotado en la solicitud: $detail';

  @override
  String opFailedDetail(String detail) => 'Error en la operación: $detail';

  @override
  String unreachable(String authority, String detail) =>
      'No se puede conectar con $authority: $detail';

  @override
  String connectionInterrupted(String detail) => 'Conexión interrumpida: $detail';

  @override
  String tlsHandshakeFailed(String detail) => 'Error de negociación TLS: $detail';

  @override
  String get gatewayResponseNotJson => 'La respuesta del gateway no es JSON';

  @override
  String get gatewayMissingToken => 'La respuesta del gateway no incluye token';

  @override
  String get wrongPassword => 'Contraseña incorrecta';

  @override
  String get passwordLoginDisabled =>
      'Este gateway tiene desactivado el inicio de sesión con contraseña; usa el emparejamiento';

  @override
  String get tooManyAttempts => 'Demasiados intentos; inténtalo más tarde';

  @override
  String gatewayHttpError(int status) => 'Error del gateway (HTTP $status)';

  @override
  String get gatewayNotJsonObject => 'La respuesta del gateway no es un objeto JSON';

  @override
  String get pairCodeConflictRetry =>
      'Colisión del código de emparejamiento; reintenta';

  @override
  String unknownCommandName(String name) => 'Comando desconocido /$name';

  @override
  String commandDirectoryNotReady(String name) =>
      'Catálogo de comandos no listo; se rechazó ejecutar /$name';

  @override
  String commandExecuteFailed(String detail) =>
      'Error al ejecutar el comando: $detail';

  @override
  String get commandExecuteTimeout =>
      'Tiempo de espera agotado al ejecutar el comando';

  @override
  String get ratingStale => 'Tu valoración está obsoleta; reintenta';

  @override
  String noteTooLarge(int maxBytes) =>
      'Nota demasiado larga (límite de $maxBytes caracteres)';

  @override
  String get feedbackReadTimeout =>
      'Tiempo de espera agotado al leer los comentarios';

  @override
  String get ratingSubmitTimeout =>
      'Tiempo de espera agotado al enviar la valoración';

  @override
  String get ratingWithdrawTimeout =>
      'Tiempo de espera agotado al retirar la valoración';

  @override
  String imageCountExceeded(int count, int max) =>
      'Demasiadas imágenes ($count > $max)';

  @override
  String mediaTypeUnsupported(String mediaType) =>
      'Tipo de medio no admitido: $mediaType';

  @override
  String imageTooLarge(int bytes, int max) =>
      'Imagen demasiado grande ($bytes > $max bytes)';

  @override
  String pixelsExceeded(int pixels, int max) =>
      'Presupuesto de píxeles superado ($pixels > $max)';

  @override
  String messageImageBytesExceeded(int total, int max) =>
      'Las imágenes del mensaje superan el límite total de bytes ($total > $max)';
}
