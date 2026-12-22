import 'package:singleman/l10n/sections/pairing.dart';

// pairing — dansk (da) implementation (parring, Mobil adgang; fortroligheds-
// portens juridiske tekst oversat uden udglidning).
class PairingDa implements PairingL10n {
  const PairingDa();

  @override
  String get title => 'Parring';

  @override
  String get heroSemantics =>
      'Illustration af en telefon, der sikkert forbinder til en computer';

  @override
  String get chooseMethodHint =>
      'Forbind til en computer, der kører DSH — vælg en af metoderne';

  @override
  String get scanPairRecommended => 'Scan QR-kode (anbefalet)';

  @override
  String get pasteInviteRecommended => 'Indsæt invitation (anbefalet)';

  @override
  String get scanInviteHint =>
      'Scan QR-koden i Macens vindue ”Mobil adgang” — gateway-adressen '
      'følger med koden; adressen, der tastes ind nedenfor, bruges ikke';

  @override
  String get pasteInviteHint =>
      'Indsæt invitationslinket, der er kopieret fra Macens vindue '
      '”Mobil adgang” — gateway-adressen følger med invitationen; adressen, '
      'der tastes ind nedenfor, bruges ikke';

  @override
  String get orManualPairing => 'Eller parr manuelt';

  @override
  String detectedInviteHint(String target) => 'Invitation fundet · $target';

  @override
  String get detectedInviteAction => 'Forbind';

  @override
  String get gatewayLabel => 'Gateway-adresse (manuel parring)';

  @override
  String get gatewayHelper =>
      'Indtast gateway-adressen → generér parringskode → tast den ind i '
      'Macens vindue ”Mobil adgang”; en bar 10-cifret kode parrer også mod '
      'denne adresse';

  @override
  String deviceNameLabel(String name) => 'Denne enhed · $name';

  @override
  String get localDeviceName => 'Denne enhed';

  @override
  String get namePlaceholder => '…';

  @override
  String invalidInvite(String origin) =>
      '$origin indeholder ingen gyldig parringsinvitation'
      '(scan QR-koden fra dsh web ”Mobil adgang”; eller scan med systemkameraet, '
      'tryk ”Kopiér” på landingssiden, og indsæt her)';

  @override
  String get scanOrigin => 'Scannet indhold';

  @override
  String get clipboardOrigin => 'Udklipsholderindhold';

  @override
  String get directConnectTitle => "Direkte";

  @override
  String directConnectHint(String label) =>
      'Direkte til $label (samme LAN / Tailscale, uden relægateway)';

  @override
  String get directConnectAction => "Direkte forbindelse";

  @override
  String directConnectFailed(String detail) =>
      'Direkte forbindelse mislykkedes: $detail';

  @override
  String get badAddressFormat =>
      'Ugyldigt adresseformat — kun http:// eller https:// understøttes';

  @override
  String pairStartFailed(String detail) => 'Kunne ikke starte parring: $detail';

  @override
  String pollFailed(String message) => 'Polling mislykkedes: $message';

  @override
  String get codeAlreadyUsed =>
      'Denne parringskode er allerede brugt. Start forfra';

  @override
  String tokenExpiredNotice(String date) =>
      'Dit parringstoken er udløbet $date. Par igen ved at scanne QR-koden';

  @override
  String get tokenRejectedNotice =>
      'Denne parring er ikke længere gyldig (token afvist af gatewayen). Par igen';

  @override
  String get codeExpired => 'Parringskoden er udløbet. Start forfra';

  @override
  String confirmFailed(String detail) => 'Kunne ikke bekræfte parring: $detail';

  @override
  String selfCode(String code) => 'Din kode $code';

  @override
  String get waitingNoInvite =>
      'Tast denne kode ind i dsh web ”Mobil adgang” på din Mac '
      '(eller terminalens pair.sh):';

  @override
  String waitingWithInvite(String label, String authority) =>
      'Scan-invitation fra $label er klar (gateway $authority); '
      'Macen accepterer automatisk:';

  @override
  String get codeValidDuration => 'Gyldig i 10 minutter';

  @override
  String get waitingForHost => 'Venter på, at computeren accepterer…';

  @override
  String get cancelAction => 'Annuller';

  @override
  String get pickMatchingHostCode =>
      'Vælg værtkoden, der matcher den i din Mac-terminal';

  @override
  String anchoredHostCode(String formatted) =>
      'Macen, du forbinder til, skal vise værtkode $formatted';

  @override
  String inviteOfferHint(String label) =>
      'Fra $label — det grønne kort er den Mac, du scannede';

  @override
  String get verifyMatchGuidance =>
      'Koderne matcher, hvad din mål-Mac viser → tryk på ✓-ikonet på det '
      'kort for at bekræfte';

  @override
  String get verifyMismatchWarning =>
      'En ikke-matchende kode dukkede op → mulig ondsindet forbindelse: din '
      'gateway-server kan være kompromitteret. Vælg den ikke';

  @override
  String get scanMatchedBadge => 'Scannematch';

  @override
  String offerSubtitle(String hostLabel, int port) =>
      '$hostLabel · Tunnel $port';

  @override
  String get defaultHostName => 'Mac';

  @override
  String get confirming => 'Bekræfter parring…';

  @override
  String get switchPairedHost => 'Skift til en tilknyttet vært';

  @override
  String get tapToSwitchHost => 'Tryk for at skifte til denne vært';

  @override
  String get generatePairingCode => 'Generér parringskode';

  @override
  String get qrScanTitle => 'Scan for at parre';

  @override
  String get aimAtQrHint =>
      'Ret mod QR-koden i dsh web ”Mobil adgang” på din Mac';

  @override
  String get torchOffTooltip => 'Sluk lommelygten';

  @override
  String get torchOnTooltip => 'Tænd lommelygten';

  @override
  String get pasteFromClipboard => 'Indsæt fra udklipsholder';

  @override
  String get cameraDeniedMessage =>
      'Kameratilladelsen blev nægtet.\nGiv DshAPP kameradgang i '
      'systemindstillingerne, og prøv igen, eller scan med systemkameraet, '
      'tryk ”Kopiér” på landingssiden, og indsæt her.';

  @override
  String cameraUnavailable(String code) =>
      'Kameraet er ikke tilgængeligt ($code).\nDu kan prøve igen eller '
      'indsætte invitationen fra udklipsholderen.';

  @override
  String get retryAction => 'Prøv igen';

  @override
  String get communityDisclaimer =>
      'Appen er et community-bygget produkt uden direkte tilknytning til det '
      'officielle DeepSeek Harness-projekt; den findes for at gøre mobil '
      'adgang til DeepSeek Harness på værter bekvemt fra HarmonyOS-enheder.';

  @override
  List<String> get summaryPoints => const <String>[
    'Et terminalstyringsværktøj for udviklere til DeepSeek Harness (dsh), bygget til programmører',
    'Indsamler ingen data — ingen konti, ingen reklamer, ingen statistik, ingen sporing',
    'Leverer ingen backend- eller LLM-tjenester; tjenesterne kommer fra værten, du selv forbinder til',
    'Netværksforbindelser starter først, når du trykker ”Godkend”; mål konfigureres helt af dig',
  ];

  @override
  List<PolicySection> get policySections => const <PolicySection>[
    PolicySection('1. Hvordan vi indsamler og anvender oplysninger', <String>[
      'DshAPP indsamler ingen personoplysninger: intet kontosystem, ingen '
          'enhedsidentifikation, ingen analyse-/reklame-/sporings-SDK’er, '
          'ingen crash-rapportering.',
      'Dit sessionsindhold overføres kun mellem din enhed og værten, du selv '
          'konfigurerer; vi er ikke involveret og kan ikke se det.',
    ]),
    PolicySection('2. Hvordan tjenesterne leveres', <String>[
      'Appen er et terminalstyringsværktøj til programmeringsværktøjet DeepSeek '
          'Harness (dsh); den leverer selv ingen backend- eller LLM-tjenester.',
      'Alle tjenester kommer fra den backend, du (udvikleren) forbinder til, '
          'og fra DeepSeek Harness.',
    ]),
    PolicySection('3. Lokale data og lagring', <String>[
      'Appen gemmer kun på denne enhed: parringslegitimation (enhedstoken), '
          'enhedsnavn og indstillingspræferencer; afinstallation fjerner alt.',
      'Enhedsnavnet sendes kun til din egen gateway ved parring/forbindelse, '
          'til listen over tilknyttede enheder på værtssiden.',
    ]),
    PolicySection('4. Systemtilladelser', <String>[
      'Netværkstilladelse: forbinder til de værter og den gateway, du '
          'konfigurerer, og bærer sessioner og styringskommandoer.',
      'Kameratilladelse (mobil Android/iOS/OHOS): kun til scanning af '
          'parrings-QR-koder; ingen fotos, ingen video. At nægte påvirker '
          'ikke andre funktioner — manuel indtastning og udklipsholder-parring '
          'er stadig tilgængelige. Skrivebordsversionen anmoder aldrig om '
          'kameradgang.',
    ]),
    PolicySection('5. Dine rettigheder', <String>[
      'Du kan til enhver tid tilbagekalde tilladelser i systemindstillingerne; '
          'afinstallation sletter alle lokale data; er du uenig i politikken, '
          'kan du forlade appen når som helst.',
    ]),
    PolicySection('6. Politikkopdateringer og kontakt', <String>[
      'Når politikken ændres væsentligt, beder vi om dit samtykke igen i appen.',
      'Spørgsmål eller brug af dine datarettigheder: kontakt iptton@gmail.com',
    ]),
  ];

  @override
  String get declinedDialogTitle => 'Afvis og afslut?';

  @override
  String get declinedDialogBody =>
      'DshAPP kan ikke bruges uden at acceptere Fortrolighedspolitikken. '
      'Har du forbehold ved enkelte vilkår, kan du trykke ”Ombestem dig”, '
      'eller kontakte os pr. e-mail.';

  @override
  String get declineReconsider => 'Ombestem dig';

  @override
  String get declineAndExit => 'Afvis og afslut';

  @override
  String fullPolicyLine(String url) => 'Fuld fortrolighedspolitik: $url';

  @override
  String get declineAction => 'Afvis';

  @override
  String get agreeAndContinue => 'Acceptér og fortsæt';

  @override
  String get welcomeTitle => 'Velkommen til DshAPP';

  @override
  String get welcomeSubtitle =>
      'Læs og acceptér Fortrolighedspolitikken, før du bruger appen';
}
