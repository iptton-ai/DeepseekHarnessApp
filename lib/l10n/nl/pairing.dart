import 'package:singleman/l10n/sections/pairing.dart';

// nl 语言实现:pairing 命名空间(koppelen=配对;「移动接入」译为
// “Mobiele toegang”;品牌 DshAPP/DSH、pair.sh 与邮箱原样保留;
// 引号统一 “ ”)。
class PairingNl implements PairingL10n {
  const PairingNl();

  @override
  String get title => 'Koppelen';

  @override
  String get heroSemantics =>
      'Illustratie van een telefoon die veilig verbinding maakt met een computer';

  @override
  String get chooseMethodHint =>
      'Maak verbinding met een computer met DSH — kies een van beide manieren';

  @override
  String get scanPairRecommended => 'Scannen om te koppelen (aanbevolen)';

  @override
  String get pasteInviteRecommended =>
      'Uitnodiging plakken om te koppelen (aanbevolen)';

  @override
  String get scanInviteHint =>
      'Scan de QR-code in het venster “Mobiele toegang” op de Mac — het gatewayadres '
      'zit in de code; het hieronder ingevulde adres wordt niet gebruikt';

  @override
  String get pasteInviteHint =>
      'Plak de uitnodigingslink die u uit het venster “Mobiele toegang” op de Mac hebt '
      'gekopieerd — het gatewayadres zit in de uitnodiging; het hieronder ingevulde '
      'adres wordt niet gebruikt';

  @override
  String get orManualPairing => 'Of handmatig koppelen';

  @override
  String detectedInviteHint(String target) => 'Uitnodiging gedetecteerd · $target';

  @override
  String get detectedInviteAction => 'Verbinden';

  @override
  String get gatewayLabel => 'Gatewayadres (handmatig koppelen)';

  @override
  String get gatewayHelper =>
      'Voer het gatewayadres in → genereer een koppelingscode → typ die in het venster '
      '“Mobiele toegang” op de Mac; een kale code van 10 cijfers koppelt ook tegen '
      'dit adres';

  @override
  String deviceNameLabel(String name) => 'Dit apparaat · $name';

  @override
  String get localDeviceName => 'Dit apparaat';

  @override
  String get namePlaceholder => '…';

  @override
  String invalidInvite(String origin) =>
      '$origin bevat geen geldige koppelingsuitnodiging'
      '(scan de QR-code uit “Mobiele toegang” van dsh web; of scan met de systeemcamera, '
      'tik op “Kopiëren” op de landingspagina en plak hier)';

  @override
  String get scanOrigin => 'Gescande inhoud';

  @override
  String get clipboardOrigin => 'Klembordinhoud';

  @override
  String get directConnectTitle => "Direct";

  @override
  String directConnectHint(String label) =>
      'Rechtstreeks naar $label (zelfde LAN / Tailscale, zonder relay-gateway)';

  @override
  String get directConnectAction => "Directe verbinding";

  @override
  String directConnectFailed(String detail) =>
      'Directe verbinding mislukt: $detail';

  @override
  String get badAddressFormat =>
      'Ongeldig adresformaat — alleen http:// of https:// wordt ondersteund';

  @override
  String pairStartFailed(String detail) => 'Koppeling starten mislukt: $detail';

  @override
  String pollFailed(String message) => 'Polling mislukt: $message';

  @override
  String get codeAlreadyUsed =>
      'Deze koppelingscode is al gebruikt. Begin opnieuw';

  @override
  String tokenExpiredNotice(String date) =>
      'Je koppelingstoken is verlopen op $date. Koppel opnieuw door de QR-code te scannen';

  @override
  String get tokenRejectedNotice =>
      'Deze koppeling is niet meer geldig (token geweigerd door de gateway). Koppel opnieuw';

  @override
  String get codeExpired => 'Deze koppelingscode is verlopen. Begin opnieuw';

  @override
  String confirmFailed(String detail) =>
      'Koppeling bevestigen mislukt: $detail';

  @override
  String selfCode(String code) => 'Uw code $code';

  @override
  String get waitingNoInvite =>
      'Typ deze code in “Mobiele toegang” van dsh web op uw Mac '
      '(of pair.sh in de terminal):';

  @override
  String waitingWithInvite(String label, String authority) =>
      'De scanuitnodiging van $label is klaar (gateway $authority); '
      'de Mac accepteert automatisch:';

  @override
  String get codeValidDuration => '10 minuten geldig';

  @override
  String get waitingForHost => 'Wachten tot de computer accepteert…';

  @override
  String get cancelAction => 'Annuleren';

  @override
  String get pickMatchingHostCode =>
      'Kies de hostcode die gelijk is aan wat uw Mac-terminal toont';

  @override
  String anchoredHostCode(String formatted) =>
      'De Mac waarmee u verbindt moet hostcode $formatted tonen';

  @override
  String inviteOfferHint(String label) =>
      'Van $label — het groene kaartje is de Mac die u scant';

  @override
  String get verifyMatchGuidance =>
      'De codes komen overeen met wat uw doel-Mac toont → tik op het ✓-icoon van dat '
      'kaartje om te bevestigen';

  @override
  String get verifyMismatchWarning =>
      'Er verscheen een niet-overeenkomende code → mogelijk een kwaadaardige verbinding: '
      'uw gatewayserver kan zijn gecompromitteerd. Selecteer deze niet';

  @override
  String get scanMatchedBadge => 'Scan-overeenkomst';

  @override
  String offerSubtitle(String hostLabel, int port) =>
      '$hostLabel · Tunnel $port';

  @override
  String get defaultHostName => 'Mac';

  @override
  String get confirming => 'Koppeling bevestigen…';

  @override
  String get switchPairedHost => 'Wisselen naar een gekoppelde host';

  @override
  String get tapToSwitchHost => 'Tik om naar deze host te wisselen';

  @override
  String get generatePairingCode => 'Koppelingscode genereren';

  @override
  String get qrScanTitle => 'Scannen om te koppelen';

  @override
  String get aimAtQrHint =>
      'Richt op de QR-code van “Mobiele toegang” in dsh web op uw Mac';

  @override
  String get torchOffTooltip => 'Zaklamp uit';

  @override
  String get torchOnTooltip => 'Zaklamp aan';

  @override
  String get pasteFromClipboard => 'Plakken vanaf klembord';

  @override
  String get cameraDeniedMessage =>
      'Cameratoestemming geweigerd.\nSta DshAPP cameratoegang toe in de '
      'systeeminstellingen en probeer het opnieuw, of scan met de systeemcamera, '
      'tik op “Kopiëren” op de landingspagina en plak hier terug.';

  @override
  String cameraUnavailable(String code) =>
      'Camera niet beschikbaar ($code).\nU kunt het opnieuw proberen of de uitnodiging '
      'vanaf het klembord plakken.';

  @override
  String get retryAction => 'Opnieuw';

  @override
  String get communityDisclaimer =>
      'Deze app is een community-versie zonder directe band met het officiële '
      'DeepSeek Harness; ze bestaat om vanaf HarmonyOS-apparaten gemakkelijk mobiel '
      'toegang te krijgen tot DeepSeek Harness op uw host.';

  @override
  List<String> get summaryPoints => const <String>[
    'Een terminalcontroletool voor ontwikkelaars, bij DeepSeek Harness (dsh)',
    'Verzamelt geen gegevens — geen accounts, geen advertenties, geen statistieken, geen tracking',
    'Biedt geen backend- of LLM-diensten; diensten komen van de host waarmee u verbindt',
    'Netwerkverbindingen beginnen pas nadat u op “Akkoord” tikt; bestemmingen stelt u zelf volledig in',
  ];

  @override
  List<PolicySection> get policySections => const <PolicySection>[
    PolicySection('1. Hoe wij informatie verzamelen en gebruiken', <String>[
      'DshAPP verzamelt geen persoonlijke gegevens: geen accountsysteem, geen '
          'apparaatidentificaties, geen analytics-, advertentie- of tracking-SDK’s, '
          'geen crashrapportage.',
      'De inhoud van uw sessies met de host reist alleen tussen uw apparaat en de '
          'door uzelf geconfigureerde host; wij spelen daarbij geen rol en kunnen '
          'haar niet zien.',
    ]),
    PolicySection('2. Hoe diensten worden geleverd', <String>[
      'Deze app is een terminalcontroletool voor de programmeertool DeepSeek Harness '
          '(dsh); zelf biedt ze geen backend- of LLM-diensten.',
      'Alle diensten komen van de backend waarmee u (de ontwikkelaar) verbindt en '
          'van DeepSeek Harness.',
    ]),
    PolicySection('3. Lokale gegevens en opslag', <String>[
      'De app bewaart alleen op dit apparaat: koppelingscredentials (apparaattoken), '
          'apparaatnaam en interfacevoorkeuren; bij verwijdering wordt alles gewist.',
      'De apparaatnaam gaat alleen naar uw eigen gateway tijdens het koppelen/'
          'verbinden, voor de lijst “gekoppelde apparaten” aan de hostkant.',
    ]),
    PolicySection('4. Systeemmachtigingen', <String>[
      'Netwerkmachtiging: verbindt met de door u geconfigureerde hosts en gateway, '
          'voor sessies en besturingsopdrachten.',
      'Cameramachtiging (mobiel Android/iOS/OHOS): alleen voor het scannen van '
          'koppelings-QR-codes, zonder fotograferen of video-opname. Weigeren heeft '
          'geen invloed op andere functies: handmatige invoer en koppelen via het '
          'klembord blijven beschikbaar. De desktopversie vraagt nooit cameratoegang.',
    ]),
    PolicySection('5. Uw rechten', <String>[
      'U kunt machtigingen altijd intrekken in de systeeminstellingen; door de app '
          'te verwijderen wist u alle lokale gegevens; als u niet met dit beleid '
          'instemt, kunt u de app op elk moment afsluiten.',
    ]),
    PolicySection('6. Beleidsupdates en contact', <String>[
      'Bij wezenlijke wijzigingen vragen wij binnen de app opnieuw om uw toestemming.',
      'Voor vragen of om uw gegevensrechten uit te oefenen, neemt u contact op via: iptton@gmail.com',
    ]),
  ];

  @override
  String get declinedDialogTitle => 'Weigeren en afsluiten?';

  @override
  String get declinedDialogBody =>
      'DshAPP kan niet worden gebruikt zonder de Privacyverklaring te accepteren. Hebt '
      'u twijfels over bepaalde punten, tik dan op “Opnieuw bedenken” of mail ons.';

  @override
  String get declineReconsider => 'Opnieuw bedenken';

  @override
  String get declineAndExit => 'Weigeren en afsluiten';

  @override
  String fullPolicyLine(String url) => 'Volledige privacyverklaring: $url';

  @override
  String get declineAction => 'Weigeren';

  @override
  String get agreeAndContinue => 'Akkoord en doorgaan';

  @override
  String get welcomeTitle => 'Welkom bij DshAPP';

  @override
  String get welcomeSubtitle =>
      'Lees en accepteer de Privacyverklaring voordat u de app gebruikt';
}
