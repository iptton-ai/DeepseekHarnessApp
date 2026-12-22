import 'package:singleman/l10n/sections/pairing.dart';

// es 语言实现:pairing 命名空间(配对=emparejamiento;「移动接入」译为
// «Acceso móvil»;品牌 DshAPP/DSH、pair.sh 与邮箱原样保留)。
class PairingEs implements PairingL10n {
  const PairingEs();

  @override
  String get title => 'Emparejamiento';

  @override
  String get heroSemantics =>
      'Ilustración de un teléfono conectado de forma segura a un equipo';

  @override
  String get chooseMethodHint =>
      'Conéctate a un equipo con DSH: elige uno de los dos métodos';

  @override
  String get scanPairRecommended => 'Escanear QR para emparejar (recomendado)';

  @override
  String get pasteInviteRecommended =>
      'Pegar invitación para emparejar (recomendado)';

  @override
  String get scanInviteHint =>
      'Escanea el código QR de la ventana «Acceso móvil» del Mac: la dirección del '
      'gateway viene incluida en el código; la dirección escrita abajo no se usa';

  @override
  String get pasteInviteHint =>
      'Pega el enlace de invitación copiado de la ventana «Acceso móvil» del Mac: '
      'la dirección del gateway viene incluida en la invitación; la dirección '
      'escrita abajo no se usa';

  @override
  String get orManualPairing => 'O emparejar manualmente';

  @override
  String detectedInviteHint(String target) => 'Invitación detectada · $target';

  @override
  String get detectedInviteAction => 'Conectar';

  @override
  String get gatewayLabel => 'Dirección del gateway (emparejamiento manual)';

  @override
  String get gatewayHelper =>
      'Introduce la dirección del gateway → genera un código de emparejamiento → '
      'escríbelo en la ventana «Acceso móvil» del Mac; un código suelto de 10 '
      'dígitos también se empareja contra esta dirección';

  @override
  String deviceNameLabel(String name) => 'Este dispositivo · $name';

  @override
  String get localDeviceName => 'Este dispositivo';

  @override
  String get namePlaceholder => '…';

  @override
  String invalidInvite(String origin) =>
      '$origin no contiene una invitación de emparejamiento válida'
      '(escanea el código QR de «Acceso móvil» en dsh web; o escanea con la cámara '
      'del sistema, pulsa «Copiar» en la página resultante y pega aquí)';

  @override
  String get scanOrigin => 'Lo escaneado';

  @override
  String get clipboardOrigin => 'El contenido del portapapeles';

  @override
  String get directConnectTitle => "Directa";

  @override
  String directConnectHint(String label) =>
      'Conexión directa a $label (misma LAN / Tailscale, sin pasarela de retransmisión)';

  @override
  String get directConnectAction => "Conexión directa";

  @override
  String directConnectFailed(String detail) =>
      'Error de conexión directa: $detail';

  @override
  String get badAddressFormat =>
      'Formato de dirección no válido: solo se admite http:// o https://';

  @override
  String pairStartFailed(String detail) =>
      'Error al iniciar el emparejamiento: $detail';

  @override
  String pollFailed(String message) => 'Error de sondeo: $message';

  @override
  String get codeAlreadyUsed =>
      'Este código de emparejamiento ya se usó. Empieza de nuevo';

  @override
  String tokenExpiredNotice(String date) =>
      'Tu token de emparejamiento caducó el $date. Vuelve a emparejar escaneando el código QR';

  @override
  String get tokenRejectedNotice =>
      'Este emparejamiento ya no es válido (la pasarela rechazó el token). Vuelve a emparejar';

  @override
  String get codeExpired =>
      'Este código de emparejamiento caducó. Empieza de nuevo';

  @override
  String confirmFailed(String detail) =>
      'Error al confirmar el emparejamiento: $detail';

  @override
  String selfCode(String code) => 'Tu código $code';

  @override
  String get waitingNoInvite =>
      'Escribe este código en «Acceso móvil» de dsh web en tu Mac '
      '(o en el terminal, pair.sh):';

  @override
  String waitingWithInvite(String label, String authority) =>
      'La invitación escaneada de $label está lista (gateway $authority); '
      'el Mac la aceptará automáticamente:';

  @override
  String get codeValidDuration => 'Válido durante 10 minutos';

  @override
  String get waitingForHost => 'Esperando a que el equipo acepte…';

  @override
  String get cancelAction => 'Cancelar';

  @override
  String get pickMatchingHostCode =>
      'Elige el código de equipo que coincida con el que muestra el terminal de tu Mac';

  @override
  String anchoredHostCode(String formatted) =>
      'El Mac al que te conectas debería mostrar el código de equipo $formatted';

  @override
  String inviteOfferHint(String label) =>
      'De $label — la tarjeta verde es el Mac que escaneaste';

  @override
  String get verifyMatchGuidance =>
      'Los códigos coinciden con lo que muestra tu Mac de destino → pulsa el icono ✓ '
      'de esa tarjeta para confirmar';

  @override
  String get verifyMismatchWarning =>
      'Apareció un código que no coincide → posible conexión maliciosa: tu servidor '
      'gateway podría estar comprometido. No lo selecciones';

  @override
  String get scanMatchedBadge => 'Coincidencia por escaneo';

  @override
  String offerSubtitle(String hostLabel, int port) =>
      '$hostLabel · Túnel $port';

  @override
  String get defaultHostName => 'Mac';

  @override
  String get confirming => 'Confirmando el emparejamiento…';

  @override
  String get switchPairedHost => 'Cambiar a un equipo emparejado';

  @override
  String get tapToSwitchHost => 'Toca para cambiar a este equipo';

  @override
  String get generatePairingCode => 'Generar código de emparejamiento';

  @override
  String get qrScanTitle => 'Escanear para emparejar';

  @override
  String get aimAtQrHint =>
      'Apunta al código QR de «Acceso móvil» en dsh web de tu Mac';

  @override
  String get torchOffTooltip => 'Apagar linterna';

  @override
  String get torchOnTooltip => 'Encender linterna';

  @override
  String get pasteFromClipboard => 'Pegar desde el portapapeles';

  @override
  String get cameraDeniedMessage =>
      'Se denegó el permiso de cámara.\nPermite el acceso de DshAPP a la cámara en los '
      'ajustes del sistema e inténtalo de nuevo, o escanea con la cámara del sistema, '
      'pulsa «Copiar» en la página resultante y vuelve aquí para pegar.';

  @override
  String cameraUnavailable(String code) =>
      'Cámara no disponible ($code).\nPuedes reintentarlo o pegar la invitación desde el portapapeles.';

  @override
  String get retryAction => 'Reintentar';

  @override
  String get communityDisclaimer =>
      'Esta app es una versión comunitaria sin relación oficial directa con DeepSeek '
      'Harness; existe para facilitar, desde dispositivos HarmonyOS, el acceso móvil '
      'al DeepSeek Harness de tu equipo.';

  @override
  List<String> get summaryPoints => const <String>[
    'Herramienta de control de terminal, para programadores, de DeepSeek Harness (dsh)',
    'No recopila ningún dato: sin cuentas, sin publicidad, sin estadísticas ni rastreo',
    'No presta servicios de backend ni de LLM; los servicios los ofrece el host al que te conectas',
    'Las conexiones de red empiezan solo cuando pulsas «Aceptar»; los destinos los configuras tú por completo',
  ];

  @override
  List<PolicySection> get policySections => const <PolicySection>[
    PolicySection('1. Cómo recopilamos y usamos la información', <String>[
      'DshAPP no recopila información personal: sin sistema de cuentas, sin '
          'recolección de identificadores de dispositivo, sin SDK de estadísticas/'
          'publicidad/rastreo, sin informes de fallos.',
      'El contenido de tus sesiones con el host circula únicamente entre tu '
          'dispositivo y el host que configures; nosotros no participamos ni podemos verlo.',
    ]),
    PolicySection('2. Cómo se prestan los servicios', <String>[
      'Esta aplicación es una herramienta de control de terminal para la herramienta '
          'de programación DeepSeek Harness (dsh); por sí misma no presta servicios '
          'de backend ni de LLM.',
      'Todos los servicios los prestan el backend al que te conectas (como '
          'desarrollador) y DeepSeek Harness.',
    ]),
    PolicySection('3. Datos locales y almacenamiento', <String>[
      'La aplicación guarda solo en este dispositivo: credenciales de emparejamiento '
          '(token del dispositivo), nombre del dispositivo y preferencias de interfaz; '
          'al desinstalar se borra todo.',
      'El nombre del dispositivo se envía únicamente a tu propio gateway durante el '
          'emparejamiento/conexión, para la lista de «dispositivos emparejados» en el '
          'lado del host.',
    ]),
    PolicySection('4. Permisos del sistema', <String>[
      'Permiso de red: conecta con el host y el gateway que configures para transmitir '
          'sesiones y órdenes de control.',
      'Permiso de cámara (Android/iOS/OHOS móvil): solo para escanear códigos QR de '
          'emparejamiento; no hace fotos ni graba vídeo. Denegarlo no afecta a otras '
          'funciones: siguen disponibles la entrada manual o el emparejamiento por '
          'portapapeles. La versión de escritorio no solicita cámara.',
    ]),
    PolicySection('5. Tus derechos', <String>[
      'Puedes revocar los permisos cuando quieras en los ajustes del sistema; '
          'desinstalar la aplicación borra todos los datos locales; si no estás de '
          'acuerdo con esta política, puedes salir de la aplicación en cualquier momento.',
    ]),
    PolicySection('6. Actualización de la política y contacto', <String>[
      'Si esta política cambia sustancialmente, volveremos a pedirte tu consentimiento '
          'dentro de la aplicación.',
      'Para dudas o para ejercer tus derechos sobre datos, contacta con: iptton@gmail.com',
    ]),
  ];

  @override
  String get declinedDialogTitle => '¿Rechazar y salir?';

  @override
  String get declinedDialogBody =>
      'DshAPP no se puede usar sin aceptar la Política de privacidad. Si tienes dudas '
      'sobre alguna cláusula, pulsa «Reconsiderarlo» o escríbenos por correo.';

  @override
  String get declineReconsider => 'Reconsiderarlo';

  @override
  String get declineAndExit => 'Rechazar y salir';

  @override
  String fullPolicyLine(String url) => 'Política de privacidad completa: $url';

  @override
  String get declineAction => 'No aceptar';

  @override
  String get agreeAndContinue => 'Aceptar y continuar';

  @override
  String get welcomeTitle => 'Te damos la bienvenida a DshAPP';

  @override
  String get welcomeSubtitle =>
      'Lee y acepta la Política de privacidad antes de usar la app';
}
