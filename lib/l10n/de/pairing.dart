import 'package:singleman/l10n/sections/pairing.dart';

// pairing 命名空间 de 语言实现(合规话术按原意完整译出,不软化)。
class PairingDe implements PairingL10n {
  const PairingDe();

  @override
  String get title => 'Kopplung';

  @override
  String get heroSemantics =>
      'Illustration einer sicheren Verbindung zwischen Handy und Computer';

  @override
  String get chooseMethodHint =>
      'Mit einem Computer verbinden, auf dem DSH läuft — Methode frei wählen';

  @override
  String get scanPairRecommended =>
      'Per QR-Code koppeln (empfohlen)';

  @override
  String get pasteInviteRecommended =>
      'Einladung einfügen und koppeln (empfohlen)';

  @override
  String get scanInviteHint =>
      'Den QR-Code im Fenster „Mobile-Zugang“ des Mac scannen — die '
          'Gateway-Adresse kommt mit dem Code; die unten eingetragene Adresse '
          'wird nicht verwendet';

  @override
  String get pasteInviteHint =>
      'Den aus dem Fenster „Mobile-Zugang“ des Mac kopierten '
          'Einladungslink einfügen — die Gateway-Adresse kommt mit der '
          'Einladung; die unten eingetragene Adresse wird nicht verwendet';

  @override
  String get orManualPairing => 'Oder manuell koppeln';

  @override
  String get gatewayLabel => 'Gateway-Adresse (manuelle Kopplung)';

  @override
  String get gatewayHelper =>
      'Gateway-Adresse eintragen → Kopplungscode erzeugen → im Fenster '
          '„Mobile-Zugang“ des Mac eingeben; auch ein bloßer 10-stelliger Code '
          'koppelt gegen diese Adresse';

  @override
  String deviceNameLabel(String name) => 'Dieses Gerät · $name';

  @override
  String get localDeviceName => 'Dieses Gerät';

  @override
  String get namePlaceholder => '…';

  @override
  String invalidInvite(String origin) =>
      '$origin enthält keine gültige Kopplungseinladung'
      '(den QR-Code aus dsh web „Mobile-Zugang“ scannen; oder mit der '
          'Systemkamera scannen, auf der Einstiegsseite „Kopieren“ antippen '
          'und hier einfügen)';

  @override
  String get scanOrigin => 'Scaninhalt';

  @override
  String get clipboardOrigin => 'Zwischenablage-Inhalt';

  @override
  String get badAddressFormat =>
      'Ungültiges Adressformat — nur http:// oder https:// wird unterstützt';

  @override
  String get enterPassword => 'Bitte das Passwort eingeben';

  @override
  String pairStartFailed(String detail) =>
      'Kopplung konnte nicht gestartet werden: $detail';

  @override
  String loginFailed(String detail) => 'Anmeldung fehlgeschlagen: $detail';

  @override
  String pollFailed(String message) =>
      'Abfrage fehlgeschlagen: $message';

  @override
  String get codeAlreadyUsed =>
      'Dieser Kopplungscode wurde bereits verwendet. Bitte neu starten';

  @override
  String get codeExpired =>
      'Dieser Kopplungscode ist abgelaufen. Bitte neu starten';

  @override
  String confirmFailed(String detail) =>
      'Kopplung konnte nicht bestätigt werden: $detail';

  @override
  String selfCode(String code) => 'Ihr Code $code';

  @override
  String get waitingNoInvite =>
      'Diesen Code in dsh web „Mobile-Zugang“ auf dem Mac eingeben (oder im '
          'Terminal pair.sh):';

  @override
  String waitingWithInvite(String label, String authority) =>
      'Die gescannte Einladung von $label ist bereit (Gateway $authority); '
          'der Mac nimmt automatisch an:';

  @override
  String get codeValidDuration => '10 Minuten gültig';

  @override
  String get waitingForHost =>
      'Warten auf die Bestätigung des Computers…';

  @override
  String get cancelAction => 'Abbrechen';

  @override
  String get pickMatchingHostCode =>
      'Den Host-Code wählen, der mit der Anzeige im Mac-Terminal übereinstimmt';

  @override
  String anchoredHostCode(String formatted) =>
      'Der Mac, zu dem Sie sich verbinden, sollte den Host-Code $formatted zeigen';

  @override
  String inviteOfferHint(String label) =>
      'Von $label — die grüne Karte ist der gescannte Mac';

  @override
  String get verifyMatchGuidance =>
      'Stimmen die Codes mit der Anzeige auf dem Ziel-Mac überein → auf der '
          'betreffenden Karte das ✓-Symbol zum Bestätigen antippen';

  @override
  String get verifyMismatchWarning =>
      'Es ist ein nicht übereinstimmender Code aufgetaucht → möglicherweise '
          'eine bösartige Verbindung: Ihr Gateway-Server könnte kompromittiert '
          'sein. Bitte nicht auswählen';

  @override
  String get scanMatchedBadge => 'Scan-Treffer';

  @override
  String offerSubtitle(String hostLabel, int port) =>
      '$hostLabel · Tunnel $port';

  @override
  String get defaultHostName => 'Mac';

  @override
  String get confirming => 'Kopplung wird bestätigt…';

  @override
  String get orPasswordLogin => 'Oder mit Passwort anmelden';

  @override
  String get passwordLabel => 'Passwort';

  @override
  String get passwordHelper =>
      'Vom Gateway-Administrator gesetztes Zugangspasswort';

  @override
  String get passwordLoginFallback =>
      'Mit Passwort anmelden (Rückfallebene)';

  @override
  String get switchPairedHost =>
      'Zu einem gekoppelten Host wechseln';

  @override
  String get tapToSwitchHost =>
      'Tippen, um zu diesem Host zu wechseln';

  @override
  String get generatePairingCode => 'Kopplungscode erzeugen';

  // ── 扫码页(qr_scan_page)──

  @override
  String get qrScanTitle => 'Zum Koppeln scannen';

  @override
  String get aimAtQrHint =>
      'Auf den QR-Code in dsh web „Mobile-Zugang“ auf dem Mac richten';

  @override
  String get torchOffTooltip => 'Taschenlampe ausschalten';

  @override
  String get torchOnTooltip => 'Taschenlampe einschalten';

  @override
  String get pasteFromClipboard => 'Aus der Zwischenablage einfügen';

  @override
  String get cameraDeniedMessage =>
      'Kameraberechtigung wurde abgelehnt.\nIn den Systemeinstellungen den '
          'Kamerazugriff für DshAPP erlauben und erneut versuchen, oder mit der '
          'Systemkamera scannen, auf der Einstiegsseite „Kopieren“ antippen und '
          'hier einfügen.';

  @override
  String cameraUnavailable(String code) =>
      'Kamera nicht verfügbar ($code).\nSie können es erneut versuchen oder '
          'die Einladung aus der Zwischenablage einfügen.';

  @override
  String get retryAction => 'Wiederholen';

  // ── 隐私门(privacy_gate)──

  @override
  String get communityDisclaimer =>
      'Diese App ist ein Community-Build ohne direkte Verbindung zum offiziellen '
          'DeepSeek-Harness-Projekt; sie existiert, um den mobilen Zugriff auf '
          'DeepSeek Harness auf Hosts von HarmonyOS-Geräten aus bequem zu machen.';

  @override
  List<String> get summaryPoints => const <String>[
        'Ein Terminal-Steuerungswerkzeug für DeepSeek Harness (dsh), '
            'gemacht für Programmierer',
        'Sammelt keinerlei Daten — keine Konten, keine Werbung, keine '
            'Statistiken, kein Tracking',
        'Stellt selbst keine Backend- oder LLM-Dienste bereit; die Dienste '
            'kommen vom selbst verbundenen Host',
        'Netzwerkverbindungen starten erst nach dem Antippen von '
            '„Zustimmen“; Verbindungsziele legen vollständig Sie fest',
      ];

  @override
  List<PolicySection> get policySections => const <PolicySection>[
        PolicySection('1. Wie wir Informationen erfassen und verwenden', <String>[
          'DshAPP erfasst keinerlei persönliche Informationen: kein '
              'Kontosystem, keine Gerätekennungen, keine Analyse-/Werbe-/'
              'Tracking-SDKs, keine Absturzberichte.',
          'Ihre Sitzungsinhalte laufen ausschließlich zwischen Ihrem Gerät und '
              'dem von Ihnen selbst konfigurierten Host; wir sind nicht '
              'beteiligt und können sie nicht einsehen.',
        ]),
        PolicySection('2. Wie Dienste bereitgestellt werden', <String>[
          'Diese App ist ein Terminal-Steuerungswerkzeug für das '
              'Programmierwerkzeug DeepSeek Harness (dsh); sie stellt selbst '
              'keinerlei Backend- oder LLM-Dienste bereit.',
          'Alle Dienste kommen vom Backend, mit dem Sie (als Entwickler) sich '
              'verbinden, und von DeepSeek Harness.',
        ]),
        PolicySection('3. Lokale Daten und Speicherung', <String>[
          'Die App speichert nur auf diesem Gerät: Kopplungsnachweise '
              '(Geräte-Token), Gerätenamen und Oberflächeneinstellungen; '
              'bei Deinstallation wird alles entfernt.',
          'Der Gerätename wird nur während Kopplung/Verbindung an Ihr eigenes '
              'Gateway gesendet, für die Anzeige der gekoppelten Geräte auf der '
              'Host-Seite.',
        ]),
        PolicySection('4. Systemberechtigungen', <String>[
          'Netzwerkberechtigung: verbindet sich mit den von Ihnen '
              'konfigurierten Hosts und Gateways und überträgt Sitzungen und '
              'Steuerbefehle.',
          'Kameraberechtigung (mobil unter Android/iOS/OHOS): ausschließlich '
              'zum Scannen von Kopplungs-QR-Codes; keine Fotos, keine Videos. '
              'Eine Ablehnung beeinträchtigt andere Funktionen nicht — '
              'manuelle Eingabe oder Kopplung über die Zwischenablage bleiben '
              'möglich. Die Desktop-Version fordert niemals Kamerazugriff an.',
        ]),
        PolicySection('5. Ihre Rechte', <String>[
          'Sie können Berechtigungen jederzeit in den Systemeinstellungen '
              'entziehen; die Deinstallation löscht sämtliche lokalen Daten. '
              'Wenn Sie dieser Richtlinie nicht zustimmen, können Sie die App '
              'jederzeit beenden.',
        ]),
        PolicySection('6. Richtlinienaktualisierungen und Kontakt', <String>[
          'Ändert sich diese Richtlinie wesentlich, holen wir Ihre Zustimmung '
              'in der App erneut ein.',
          'Bei Fragen oder zur Ausübung Ihrer Datenrechte erreichen Sie uns '
              'unter: iptton@gmail.com',
        ]),
      ];

  @override
  String get declinedDialogTitle => 'Ablehnen und beenden?';

  @override
  String get declinedDialogBody =>
      'Ohne Zustimmung zur Datenschutzrichtlinie lässt sich DshAPP nicht '
          'nutzen. Wenn Sie Bedenken zu einzelnen Klauseln haben, tippen Sie '
          'auf „Überlegen“, oder schreiben Sie uns eine E-Mail.';

  @override
  String get declineReconsider => 'Überlegen';

  @override
  String get declineAndExit => 'Ablehnen und beenden';

  @override
  String fullPolicyLine(String url) =>
      'Vollständige Datenschutzrichtlinie: $url';

  @override
  String get declineAction => 'Nicht zustimmen';

  @override
  String get agreeAndContinue => 'Zustimmen und fortfahren';

  @override
  String get welcomeTitle => 'Willkommen bei DshAPP';

  @override
  String get welcomeSubtitle =>
      'Bitte lesen Sie vor der Nutzung die Datenschutzrichtlinie und '
          'stimmen Sie ihr zu';
}
