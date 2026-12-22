import 'package:singleman/l10n/sections/settings.dart';

// es 语言实现:settings 命名空间(协议词 provider/danger-full-access/loopback
// 与命令样例原样保留;复数在方法体内分支处理)。
class SettingsEs implements SettingsL10n {
  const SettingsEs();

  @override
  String get language => 'Idioma';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get refreshing => 'Actualizando…';

  @override
  String get refreshTooltip => 'Actualizar';

  @override
  String get sectionSession => 'Sesión';

  @override
  String get sectionConnection => 'Conexión';

  @override
  String get sectionAppearance => 'Apariencia';

  @override
  String get sectionProviders => 'Proveedores de modelos';

  @override
  String get sectionGeneral => 'General';

  @override
  String get noProviders => 'No hay proveedores disponibles';

  @override
  String reloadFailed(String detail) => 'Error al actualizar: $detail';

  @override
  String operationFailed(String detail) => 'Error en la operación: $detail';

  @override
  String get conflictReloaded =>
      'La configuración se modificó en otro lugar; se recargó la versión más reciente';

  @override
  String get pickModel => 'Selección de modelo';

  @override
  String get pickModelSubtitle =>
      'Elige el modelo y el nivel de razonamiento para la sesión actual';

  @override
  String get startPairing => 'Iniciar emparejamiento';

  @override
  String get startPairingSubtitle =>
      'Genera un código de emparejamiento para emparejarte con un equipo que ejecute DSH';

  @override
  String get addHost => 'Añadir equipo (emparejar)';

  @override
  String get addHostSubtitle =>
      'Genera un código de emparejamiento para emparejarte con otro equipo que ejecute DSH';

  @override
  String get deviceNameTitle => 'Nombre del dispositivo';

  @override
  String deviceNameWithValue(String value) => 'Nombre del dispositivo · $value';

  @override
  String get deviceNameSubtitle =>
      'Nombre que verá el equipo durante el emparejamiento';

  @override
  String get connected => 'Conectado';

  @override
  String connectedWith(String machine) => 'Conectado · $machine';

  @override
  String get connectedSessionsAvailable => 'Conectado · sesiones disponibles';

  @override
  String get disconnected => 'Sin conexión';

  @override
  String disconnectedWith(String machine) => '$machine · sin conexión';

  @override
  String get reconnectingLost =>
      'Conexión perdida, reconectando automáticamente';

  @override
  String get dshOnline => 'Servicio DSH en línea, sesiones disponibles';

  @override
  String get tapToSwitchHost => 'Toca para cambiar a este equipo';

  @override
  String get reconnect => 'Reconectar';

  @override
  String get removeHost => 'Eliminar equipo';

  @override
  String removeHostActiveBody(String name) =>
      'Se eliminarán las credenciales de emparejamiento de «$name»; '
      'la conexión actual cambiará a otro equipo emparejado. '
      'Esta acción no se puede deshacer.';

  @override
  String removeHostInactiveBody(String name) =>
      'Se eliminarán las credenciales de emparejamiento de «$name». '
      'Esta acción no se puede deshacer.';

  @override
  String get delete => 'Eliminar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get routableBadge => 'Enrutable';

  @override
  String get notConfigured => 'Sin configurar';

  @override
  String get customBadge => 'Personalizado';

  @override
  String get defaultPermissionPreset => 'Preajuste de permisos predeterminado';

  @override
  String permissionUpdatedTo(String preset) =>
      'Preajuste de permisos actualizado a $preset';

  @override
  String get notSet => 'Sin establecer';

  @override
  String get dangerConfirmTitle => 'Confirmación de riesgo: acceso total';

  @override
  String get dangerConfirmBody =>
      'El acceso total (danger-full-access) otorga a las herramientas permisos '
      'ilimitados sobre el sistema de archivos y la ejecución de comandos, '
      'y afecta a todas las sesiones creadas a partir de entonces. '
      'Confirma que entiendes y aceptas este riesgo.';

  @override
  String get dangerConfirmAccept => 'Entiendo el riesgo, continuar';

  @override
  String get apiKeyRequired => 'Introduce una clave de API';

  @override
  String get credentialRefMissing =>
      'Este proveedor no tiene ninguna referencia de credencial asociada; '
      'no se puede escribir la clave';

  @override
  String get keySaved => 'Clave guardada';

  @override
  String get invalidBaseUrl => 'Introduce una URL HTTP o HTTPS válida';

  @override
  String get baseUrlSaved => 'Base URL guardada';

  @override
  String get modelsUpdated => 'Lista de modelos actualizada';

  @override
  String get deleteProvider => 'Eliminar proveedor';

  @override
  String deleteProviderBody(String name, String? credentialRef) {
    final refNote = credentialRef != null
        ? ', además de su referencia de credencial $credentialRef'
        : '';
    return 'Se eliminará la configuración de «$name»$refNote. '
        'Esta acción no se puede deshacer.';
  }

  @override
  String get deleted => 'Eliminado';

  @override
  String get apiKeyLabel => 'Clave de API';

  @override
  String get configuredBadge => 'Configurado';

  @override
  String get apiKeyHint =>
      'Introduce una clave para sobrescribirla (solo escritura, nunca se muestra en claro)';

  @override
  String get showKeyTooltip => 'Mostrar clave';

  @override
  String get hideKeyTooltip => 'Ocultar clave';

  @override
  String get saving => 'Guardando…';

  @override
  String get saveKey => 'Guardar clave';

  @override
  String get baseUrlLabel => 'Base URL';

  @override
  String get saveBaseUrl => 'Guardar Base URL';

  @override
  String get modelsLabel => 'Modelos';

  @override
  String get noModels => 'Aún no hay modelos';

  @override
  String get discovering => 'Obteniendo…';

  @override
  String get discoverModelsAction => 'Obtener modelos disponibles';

  @override
  String discoverFailed(String detail) => 'Error al obtener: $detail';

  @override
  String get discoveredEmpty =>
      'La solicitud se realizó correctamente, pero no se encontraron modelos disponibles';

  @override
  String get availableModelsLabel => 'Modelos disponibles (marca y aplica)';

  @override
  String get applying => 'Aplicando…';

  @override
  String get applySelectedModels => 'Aplicar los modelos seleccionados';

  @override
  String get deleting => 'Eliminando…';

  @override
  String get providerKeyConfigured => 'Clave configurada';

  @override
  String get credentialsMissing => 'Falta la credencial';

  @override
  String get credentialsNoRef => 'Sin referencia de credencial';

  @override
  String get semanticCredentialsConfigured => 'Credencial configurada';

  @override
  String get semanticCredentialsNone => 'Sin credencial configurada';

  @override
  String get readOnlyNotice =>
      'La configuración actual es de solo lectura; puedes consultarla, pero no guardarla ni eliminarla.';

  @override
  String get privilegeNote =>
      'Los proveedores y la configuración general solo están disponibles en conexiones '
      'locales de escritorio (loopback) o remotas autenticadas';

  @override
  String get retry => 'Reintentar';

  @override
  String get connectHostTitle => 'Conectar con el equipo DSH';

  @override
  String get connectLanHelper =>
      'Los equipos LAN requieren dsh web --host <IP> --trusted-host <authority>';

  @override
  String get connectAction => 'Conectar';

  @override
  String get privilegeHiddenNote =>
      'Esta función solo está disponible en conexiones locales de escritorio (loopback)';

  @override
  String loadFailed(String error) => 'Error al cargar: $error';

  @override
  String get unroutableWarning =>
      'El proveedor actual no es enrutable: los envíos recibirán model-unavailable';

  @override
  String get reasoningEffortLabel => 'Nivel de razonamiento';

  @override
  String get selectModel => 'Elegir modelo';

  @override
  String get apply => 'Aplicar';

  @override
  String get deviceNameInvalid =>
      'El nombre no puede estar vacío ni ser «localhost» (1-32 caracteres)';

  @override
  String get deviceNameFieldLabel => 'Nombre del dispositivo';

  @override
  String get deviceNameHint => 'p. ej., iPhone-Oficina o Android-Pixel8';

  @override
  String get save => 'Guardar';

  @override
  String get themeSaveFailedRestored =>
      'No se pudo guardar el tema; se restauró tu elección anterior';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeSystem => 'Según el sistema';

  @override
  String themeSegmentSemantics(String label) => 'Tema $label';

  @override
  String get welcomeEyebrow => 'Tu mesa de trabajo de IA';

  @override
  String get welcomeTitle => 'Te damos la bienvenida a DshAPP';

  @override
  String get welcomeBody =>
      'DshAPP es el cliente Flutter de la GUI de escritorio de dsh, en formatos '
      'de escritorio y móvil. El escritorio ofrece todas las funciones de espacios '
      'de trabajo y ajustes; el móvil está optimizado para el tacto, con las acciones '
      'frecuentes a un solo toque. Ambos comparten las mismas sesiones y configuración.';

  @override
  List<String> get welcomeTags => const <String>[
    'Escritorio + móvil',
    'Sesiones sincronizadas',
    'Optimizado para el tacto',
  ];

  @override
  String get connectStepEyebrow => 'Conexiones claras y controladas';

  @override
  String get connectStepTitle => 'Formas de conexión';

  @override
  String get connectStepBody =>
      'Las conexiones locales (loopback) o remotas autenticadas desbloquean todos los '
      'ajustes, credenciales y configuración de modelos. Las conexiones LAN sin '
      'autenticar conservan las funciones básicas de chat, aprobaciones y cola; '
      'los paneles privilegiados se ocultan automáticamente. Antes de conectar, '
      'asegúrate de que confías en el equipo.';

  @override
  List<String> get connectStepTags => const <String>[
    'Local · funciones completas',
    'Remota autenticada · funciones completas',
    'LAN · funciones básicas',
  ];

  @override
  String get readyEyebrow => 'Todo listo';

  @override
  String get readyTitle => 'Empieza';

  @override
  String get readyBody =>
      'Crea o elige una sesión para empezar a conversar; cambia de espacio de trabajo '
      'desde la barra lateral y entra en Ajustes cuando quieras, al final de la barra '
      'lateral, para ajustar apariencia, conexión y modelos. ¡Que lo disfrutes!';

  @override
  List<String> get readyTags => const <String>[
    'Elige una sesión',
    'Cambia de espacio de trabajo',
    'Ajusta cuando quieras',
  ];

  @override
  String get onboardingBack => 'Anterior';

  @override
  String get onboardingNext => 'Siguiente';

  @override
  String get onboardingFinish => 'Listo';

  @override
  String get attentionTitle => 'Requiere tu atención';

  @override
  String get attentionEmpty => 'Nada pendiente';

  @override
  String get attendLater => 'Más tarde';

  @override
  String get awaitingApprovalAndAnswer => 'Esperando aprobación y respuesta';

  @override
  String get awaitingApproval => 'Esperando aprobación';

  @override
  String get awaitingAnswer => 'Esperando respuesta';

  @override
  String get todoPanelTitle => 'Tareas';

  @override
  String todoDone(int n) => n == 1 ? '$n completada' : '$n completadas';

  @override
  String todoInProgress(int n) => '$n en curso';

  @override
  String todoPending(int n) => n == 1 ? '$n pendiente' : '$n pendientes';

  @override
  String get todoSummaryEmpty => '0 elementos';

  @override
  String statsTurnsSteps(int turns, int steps) =>
      '${_count(turns, 'turno')} · ${_count(steps, 'paso')}';

  @override
  String statsLlmDuration(String duration) => 'LLM $duration';

  @override
  String statsToolDuration(String duration) => 'Herramientas $duration';

  @override
  String statsTtftMean(String duration) => 'TTFT medio $duration';

  @override
  String statsCacheHit(int percent) => 'acierto de caché $percent%';

  @override
  String statsTokensIO(String input, String output) =>
      'entrada $input · salida $output';

  @override
  String get chooseDirectory => 'Elegir directorio';

  @override
  String get closeTooltip => 'Cerrar';

  @override
  String get homeCrumb => 'Inicio';

  @override
  String get showHiddenEntries => 'Mostrar elementos ocultos';

  @override
  String get folderNameHint => 'Nombre de la carpeta nueva';

  @override
  String get createFolder => 'Crear';

  @override
  String get chooseThisDirectory => 'Usar este directorio';

  @override
  String get directoryEmpty => 'Este directorio está vacío';

  /// `1 turno` / `3 turnos` 简单复数。
  static String _count(int n, String unit) =>
      n == 1 ? '$n $unit' : '$n ${unit}s';
  // ---- 消息多选 ----
  @override
  String get selectAuxiliaryTitle => 'Incluir razonamiento y herramientas';
  @override
  String get selectAuxiliarySubtitle =>
      'Si se activa, la selección puede incluir el proceso de razonamiento y el texto de las llamadas a herramientas';

  // ---- visualización de pasos de trabajo ----
  @override
  String get transcriptViewTitle => 'Detalles del trabajo';

  @override
  String get transcriptViewSubtitle =>
      'Elige cuánto detalle mostrar de las llamadas a herramientas';

  @override
  String get transcriptModeCompact => 'Compacto';

  @override
  String get transcriptModeStandard => 'Estándar';

  @override
  String get transcriptModeDetailed => 'Detallado';

  @override
  String get transcriptModeVerbose => 'Todo expandido';
}
