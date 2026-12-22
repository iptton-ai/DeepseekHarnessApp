import 'package:singleman/l10n/sections/pairing.dart';

// pairing — svenska (sv) implementation (parkoppling, Mobil åtkomst; juridisk
// text i sekretessporten översatt utan försköning).
class PairingSv implements PairingL10n {
  const PairingSv();

  @override
  String get title => 'Parkoppling';

  @override
  String get heroSemantics =>
      'Illustration av en telefon som ansluter säkert till en dator';

  @override
  String get chooseMethodHint =>
      'Anslut till en dator som kör DSH — välj valfri metod';

  @override
  String get scanPairRecommended => 'Skanna QR-kod (rekommenderas)';

  @override
  String get pasteInviteRecommended => 'Klistra in inbjudan (rekommenderas)';

  @override
  String get scanInviteHint =>
      'Skanna QR-koden i Macens fönster ”Mobil åtkomst” — gatewayadressen '
      'följer med koden; adressen som matas in nedan används inte';

  @override
  String get pasteInviteHint =>
      'Klistra in inbjudningslänken som kopierats från Macens fönster '
      '”Mobil åtkomst” — gatewayadressen följer med inbjudan; adressen som '
      'matas in nedan används inte';

  @override
  String get orManualPairing => 'Eller koppla ihop manuellt';

  @override
  String detectedInviteHint(String target) => 'Inbjudan hittades · $target';

  @override
  String get detectedInviteAction => 'Anslut';

  @override
  String get gatewayLabel => 'Gatewayadress (manuell parkoppling)';

  @override
  String get gatewayHelper =>
      'Ange gatewayadressen → skapa parkopplingskod → knappa in den i Macens '
      'fönster ”Mobil åtkomst”; en bar tioställig kod använder också denna adress';

  @override
  String deviceNameLabel(String name) => 'Den här enheten · $name';

  @override
  String get localDeviceName => 'Den här enheten';

  @override
  String get namePlaceholder => '…';

  @override
  String invalidInvite(String origin) =>
      '$origin innehåller ingen giltig parkopplingsinbjudan'
      '(skanna QR-koden från dsh web ”Mobil åtkomst”; eller skanna med '
      'systemkameran, tryck ”Kopiera” på landningssidan och klistra in här)';

  @override
  String get scanOrigin => 'Skannat innehåll';

  @override
  String get clipboardOrigin => 'Urklippsinnehåll';

  @override
  String get directConnectTitle => "Direkt";

  @override
  String directConnectHint(String label) =>
      'Direkt till $label (samma LAN / Tailscale, ingen relägateway)';

  @override
  String get directConnectAction => "Direktanslut";

  @override
  String directConnectFailed(String detail) =>
      'Direktanslutning misslyckades: $detail';

  @override
  String get badAddressFormat =>
      'Ogiltigt adressformat — bara http:// eller https:// stöds';

  @override
  String pairStartFailed(String detail) =>
      'Kunde inte starta parkoppling: $detail';

  @override
  String pollFailed(String message) => 'Pollningen misslyckades: $message';

  @override
  String get codeAlreadyUsed => 'Parkopplingskoden har redan använts. Börja om';

  @override
  String tokenExpiredNotice(String date) =>
      'Ditt parkopplingstoken gick ut $date. Parkoppla igen genom att skanna QR-koden';

  @override
  String get tokenRejectedNotice =>
      'Denna parkoppling är inte längre giltig (token avvisades av gatewayen). Parkoppla igen';

  @override
  String get codeExpired => 'Parkopplingskoden har gått ut. Börja om';

  @override
  String confirmFailed(String detail) =>
      'Kunde inte bekräfta parkoppling: $detail';

  @override
  String selfCode(String code) => 'Din kod $code';

  @override
  String get waitingNoInvite =>
      'Knappa in den här koden i dsh web ”Mobil åtkomst” på din Mac '
      '(eller terminalens pair.sh):';

  @override
  String waitingWithInvite(String label, String authority) =>
      'Skanninbjudan från $label är redo (gateway $authority); '
      'Macen accepterar automatiskt:';

  @override
  String get codeValidDuration => 'Gäller i 10 minuter';

  @override
  String get waitingForHost => 'Väntar på att datorn ska acceptera…';

  @override
  String get cancelAction => 'Avbryt';

  @override
  String get pickMatchingHostCode =>
      'Välj den värdkod som matchar din Mac-terminal';

  @override
  String anchoredHostCode(String formatted) =>
      'Macen du ansluter till ska visa värdkoden $formatted';

  @override
  String inviteOfferHint(String label) =>
      'Från $label — det gröna kortet är Macen du skannade';

  @override
  String get verifyMatchGuidance =>
      'Koderna matchar vad mål-Macen visar → tryck på ✓-symbolen på det '
      'kortet för att bekräfta';

  @override
  String get verifyMismatchWarning =>
      'En kod som inte matchar dök upp → möjlig skadlig anslutning: din '
      'gatewayserver kan ha komprometterats. Markera den inte';

  @override
  String get scanMatchedBadge => 'Skannmatchning';

  @override
  String offerSubtitle(String hostLabel, int port) =>
      '$hostLabel · Tunnel $port';

  @override
  String get defaultHostName => 'Mac';

  @override
  String get confirming => 'Bekräftar parkoppling…';

  @override
  String get switchPairedHost => 'Byt till en ihopkopplad värd';

  @override
  String get tapToSwitchHost => 'Tryck för att byta till den här värden';

  @override
  String get generatePairingCode => 'Skapa parkopplingskod';

  @override
  String get qrScanTitle => 'Skanna för parkoppling';

  @override
  String get aimAtQrHint =>
      'Sikta på QR-koden i dsh web ”Mobil åtkomst” på Macen';

  @override
  String get torchOffTooltip => 'Släck ficklampan';

  @override
  String get torchOnTooltip => 'Tänd ficklampan';

  @override
  String get pasteFromClipboard => 'Klistra in från urklipp';

  @override
  String get cameraDeniedMessage =>
      'Kamerabehörighet nekades.\nTillåt DshAPP att använda kameran i '
      'systeminställningarna och försök igen, eller skanna med systemkameran, '
      'tryck ”Kopiera” på landningssidan och klistra in här.';

  @override
  String cameraUnavailable(String code) =>
      'Kameran är inte tillgänglig ($code).\nDu kan försöka igen eller '
      'klistra in inbjudan från urklippet.';

  @override
  String get retryAction => 'Försök igen';

  @override
  String get communityDisclaimer =>
      'Appen är en gemenskapsbyggd variant utan någon direkt koppling till '
      'det officiella DeepSeek Harness-projektet; den finns för att göra mobil '
      'åtkomst till DeepSeek Harness på värddatorer bekväm från '
      'HarmonyOS-enheter.';

  @override
  List<String> get summaryPoints => const <String>[
    'Ett terminalstyrsverktyg för utvecklare till DeepSeek Harness (dsh), byggt för programmerare',
    'Samlar in ingen data — inga konton, ingen reklam, ingen statistik, ingen spårning',
    'Tillhandahåller inga backend- eller LLM-tjänster; tjänsterna kommer från värden du själv ansluter till',
    'Nätverksanslutningar startar först efter att du tryckt ”Godkänn”; mål väljs helt av dig',
  ];

  @override
  List<PolicySection> get policySections => const <PolicySection>[
    PolicySection('1. Hur vi samlar in och använder information', <String>[
      'DshAPP samlar inte in några personuppgifter: inget kontosystem, ingen '
          'enhetsidentifiering, inga analys-/annons-/spårnings-SDK:er, ingen '
          'kraschrapportering.',
      'Ditt sessionsinnehåll överförs bara mellan din enhet och värden du '
          'själv konfigurerar; vi deltar inte och kan inte se det.',
    ]),
    PolicySection('2. Hur tjänsterna tillhandahålls', <String>[
      'Appen är ett terminalstyrsverktyg för programmeringsverktyget DeepSeek '
          'Harness (dsh); den tillhandahåller själva ingen backend- eller '
          'LLM-tjänst.',
      'Alla tjänster kommer från backend som du (utvecklaren) ansluter till '
          'och från DeepSeek Harness.',
    ]),
    PolicySection('3. Lokal data och lagring', <String>[
      'Appen lagrar bara på den här enheten: parkopplingsuppgifter '
          '(enhetstoken), enhetsnamn och gränssnittsinställningar; '
          'avinstallation tar bort allt.',
      'Enhetsnamnet skickas bara till din egen gateway vid parkoppling/'
          'anslutning, för listan över ihopkopplade enheter på värdsidan.',
    ]),
    PolicySection('4. Systembehörigheter', <String>[
      'Nätverksbehörighet: ansluter till de värddatorer och den gateway du '
          'konfigurerar och bär sessioner och styrkommandon.',
      'Kamerabehörighet (mobila Android/iOS/OHOS): bara för att skanna '
          'parkopplings-QR-koder; inga foton, ingen video. Att neka påverkar '
          'inte andra funktioner — manuell inmatning och urklippsparkoppling '
          'finns kvar. Skrivbordsversionen begär aldrig kameraåtkomst.',
    ]),
    PolicySection('5. Dina rättigheter', <String>[
      'Du kan återkalla behörigheter när som helst i systeminställningarna; '
          'avinstallation tar bort alla lokala data; håller du inte med om '
          'policyn kan du avsluta appen när som helst.',
    ]),
    PolicySection('6. Policyuppdateringar och kontakt', <String>[
      'När policyn ändras väsentligen ber vi om ditt samtycke igen inne i appen.',
      'Frågor eller utövande av dina datarättigheter: kontakta iptton@gmail.com',
    ]),
  ];

  @override
  String get declinedDialogTitle => 'Neka och avsluta?';

  @override
  String get declinedDialogBody =>
      'DshAPP kan inte användas utan att integritetspolicyn godkänns. '
      'Om du har synpunkter på enskilda villkor, tryck ”Tänk vidare”, '
      'eller kontakta oss via e-post.';

  @override
  String get declineReconsider => 'Tänk vidare';

  @override
  String get declineAndExit => 'Neka och avsluta';

  @override
  String fullPolicyLine(String url) => 'Fullständig integritetspolicy: $url';

  @override
  String get declineAction => 'Neka';

  @override
  String get agreeAndContinue => 'Acceptera och fortsätt';

  @override
  String get welcomeTitle => 'Välkommen till DshAPP';

  @override
  String get welcomeSubtitle =>
      'Läs och acceptera integritetspolicyn innan du använder appen';
}
