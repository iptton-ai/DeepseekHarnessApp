import 'package:singleman/l10n/sections/settings.dart';

// settings 命名空间 de 语言实现(协议词 provider/danger-full-access 与
// 命令样例原样保留;简单复数分支,不引 ICU)。
class SettingsDe implements SettingsL10n {
  const SettingsDe();

  @override
  String get language => 'Sprache';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get refreshing => 'Wird aktualisiert…';

  @override
  String get refreshTooltip => 'Aktualisieren';

  @override
  String get sectionSession => 'Sitzung';

  @override
  String get sectionConnection => 'Verbindung';

  @override
  String get sectionAppearance => 'Erscheinungsbild';

  @override
  String get sectionProviders => 'Modellanbieter';

  @override
  String get sectionGeneral => 'Allgemein';

  @override
  String get noProviders => 'Keine Anbieter verfügbar';

  @override
  String reloadFailed(String detail) =>
      'Aktualisierung fehlgeschlagen: $detail';

  @override
  String operationFailed(String detail) => 'Operation fehlgeschlagen: $detail';

  @override
  String get conflictReloaded =>
      'Konfiguration wurde an anderer Stelle geändert; neuer Stand geladen';

  @override
  String get pickModel => 'Modellauswahl';

  @override
  String get pickModelSubtitle =>
      'Modell und Denkaufwand für die aktuelle Sitzung wählen';

  @override
  String get startPairing => 'Kopplung starten';

  @override
  String get startPairingSubtitle =>
      'Kopplungscode erzeugen, um sich mit einem DSH-Computer zu koppeln';

  @override
  String get addHost => 'Host hinzufügen (koppeln)';

  @override
  String get addHostSubtitle =>
      'Kopplungscode erzeugen, um sich mit einem weiteren DSH-Computer zu koppeln';

  @override
  String get deviceNameTitle => 'Name dieses Geräts';

  @override
  String deviceNameWithValue(String value) => 'Name dieses Geräts · $value';

  @override
  String get deviceNameSubtitle =>
      'Gerätename, der beim Koppeln dem Computer angezeigt wird';

  @override
  String get connected => 'Verbunden';

  @override
  String connectedWith(String machine) => 'Verbunden · $machine';

  @override
  String get connectedSessionsAvailable => 'Verbunden · Sitzungen verfügbar';

  @override
  String get disconnected => 'Nicht verbunden';

  @override
  String disconnectedWith(String machine) => '$machine · nicht verbunden';

  @override
  String get reconnectingLost =>
      'Verbindung verloren, wird automatisch neu verbunden';

  @override
  String get dshOnline => 'DSH-Dienst online, Sitzungen verfügbar';

  @override
  String get tapToSwitchHost => 'Tippen, um zu diesem Host zu wechseln';

  @override
  String get reconnect => 'Neu verbinden';

  @override
  String get removeHost => 'Host entfernen';

  @override
  String removeHostActiveBody(String name) =>
      'Damit werden die Kopplungsnachweise von „$name“ entfernt; die aktuelle '
      'Verbindung wechselt zu einem anderen gekoppelten Host. Diese Aktion '
      'lässt sich nicht rückgängig machen.';

  @override
  String removeHostInactiveBody(String name) =>
      'Damit werden die Kopplungsnachweise von „$name“ entfernt. Diese Aktion '
      'lässt sich nicht rückgängig machen.';

  @override
  String get delete => 'Löschen';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get routableBadge => 'Routbar';

  @override
  String get notConfigured => 'Nicht konfiguriert';

  @override
  String get customBadge => 'Benutzerdefiniert';

  @override
  String get defaultPermissionPreset => 'Standard-Berechtigungspreset';

  @override
  String permissionUpdatedTo(String preset) =>
      'Standard-Berechtigung aktualisiert auf $preset';

  @override
  String get notSet => 'Nicht festgelegt';

  @override
  String get dangerConfirmTitle => 'Risikobestätigung: Vollzugriff';

  @override
  String get dangerConfirmBody =>
      '„Vollzugriff“ (danger-full-access) räumt Werkzeugen uneingeschränkte '
      'Dateisystem- und Befehlsausführungsrechte ein und wirkt sich auf alle '
      'danach erstellten Sitzungen aus. Bitte bestätigen Sie, dass Sie dieses '
      'Risiko verstehen und akzeptieren.';

  @override
  String get dangerConfirmAccept =>
      'Ich habe das Risiko verstanden, fortfahren';

  @override
  String get apiKeyRequired => 'Bitte einen API-Schlüssel eingeben';

  @override
  String get credentialRefMissing =>
      'Dieser Anbieter hat keinen zugeordneten Berechtigungsnachweis-Verweis; '
      'der Schlüssel lässt sich nicht schreiben';

  @override
  String get keySaved => 'Schlüssel gespeichert';

  @override
  String get invalidBaseUrl =>
      'Bitte eine gültige HTTP- oder HTTPS-Adresse eingeben';

  @override
  String get baseUrlSaved => 'Base URL gespeichert';

  @override
  String get modelsUpdated => 'Modellliste aktualisiert';

  @override
  String get deleteProvider => 'Anbieter löschen';

  @override
  String deleteProviderBody(String name, String? credentialRef) {
    final refNote = credentialRef != null
        ? ', außerdem wird der zugeordnete Berechtigungsnachweis '
              '$credentialRef entfernt'
        : '';
    return 'Damit wird die Konfiguration von „$name“ gelöscht$refNote. '
        'Diese Aktion lässt sich nicht rückgängig machen.';
  }

  @override
  String get deleted => 'Gelöscht';

  @override
  String get apiKeyLabel => 'API-Schlüssel';

  @override
  String get configuredBadge => 'Konfiguriert';

  @override
  String get apiKeyHint =>
      'Schlüssel zum Überschreiben eingeben (nur schreibbar, nie im Klartext sichtbar)';

  @override
  String get showKeyTooltip => 'Schlüssel anzeigen';

  @override
  String get hideKeyTooltip => 'Schlüssel verbergen';

  @override
  String get saving => 'Wird gespeichert…';

  @override
  String get saveKey => 'Schlüssel speichern';

  @override
  String get baseUrlLabel => 'Base URL';

  @override
  String get saveBaseUrl => 'Base URL speichern';

  @override
  String get modelsLabel => 'Modelle';

  @override
  String get noModels => 'Noch keine Modelle';

  @override
  String get discovering => 'Wird abgerufen…';

  @override
  String get discoverModelsAction => 'Verfügbare Modelle abrufen';

  @override
  String discoverFailed(String detail) => 'Abrufen fehlgeschlagen: $detail';

  @override
  String get discoveredEmpty =>
      'Anfrage erfolgreich, aber es wurden keine nutzbaren Modelle gefunden';

  @override
  String get availableModelsLabel =>
      'Verfügbare Modelle (anhaken, dann übernehmen)';

  @override
  String get applying => 'Wird übernommen…';

  @override
  String get applySelectedModels => 'Ausgewählte Modelle übernehmen';

  @override
  String get deleting => 'Wird gelöscht…';

  @override
  String get providerKeyConfigured => 'Schlüssel konfiguriert';

  @override
  String get credentialsMissing => 'Berechtigungsnachweis fehlt';

  @override
  String get credentialsNoRef => 'Kein Berechtigungsnachweis-Verweis';

  @override
  String get semanticCredentialsConfigured =>
      'Berechtigungsnachweis konfiguriert';

  @override
  String get semanticCredentialsNone =>
      'Kein Berechtigungsnachweis konfiguriert';

  @override
  String get readOnlyNotice =>
      'Die aktuelle Konfiguration ist schreibgeschützt; der Inhalt lässt sich '
      'ansehen, aber nicht speichern oder löschen.';

  @override
  String get privilegeNote =>
      'Modellanbieter und allgemeine Einstellungen sind nur bei '
      'Desktop-Gleichrechner-(loopback)- oder authentifizierten Fernverbindungen verfügbar';

  @override
  String get retry => 'Wiederholen';

  @override
  String get connectHostTitle => 'Mit DSH-Host verbinden';

  @override
  String get connectLanHelper =>
      'LAN-Hosts benötigen dsh web --host <IP> --trusted-host <authority>';

  @override
  String get connectAction => 'Verbinden';

  @override
  String get privilegeHiddenNote =>
      'Diese Funktion ist nur bei Desktop-Gleichrechner-(loopback-)Verbindungen verfügbar';

  @override
  String loadFailed(String error) => 'Laden fehlgeschlagen: $error';

  @override
  String get unroutableWarning =>
      'Der aktuelle Provider ist nicht routbar: Senden liefert '
      'model-unavailable';

  @override
  String get reasoningEffortLabel => 'Denkaufwand';

  @override
  String get selectModel => 'Modell wählen';

  @override
  String get apply => 'Übernehmen';

  @override
  String get deviceNameInvalid =>
      'Der Name darf weder leer noch „localhost“ sein (1–32 Zeichen)';

  @override
  String get deviceNameFieldLabel => 'Gerätename';

  @override
  String get deviceNameHint => 'z. B. iPhone-Arbeitszimmer oder Android-Pixel8';

  @override
  String get save => 'Speichern';

  @override
  String get themeSaveFailedRestored =>
      'Design konnte nicht gespeichert werden; vorherige Auswahl wiederhergestellt';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeSystem => 'System';

  @override
  String themeSegmentSemantics(String label) => '$label-Design';

  @override
  String get welcomeEyebrow => 'Ihr KI-Arbeitsplatz';

  @override
  String get welcomeTitle => 'Willkommen bei DshAPP';

  @override
  String get welcomeBody =>
      'DshAPP ist der Flutter-Client der dsh-Desktop-GUI, in Desktop- und '
      'Mobilform. Der Desktop bietet vollständige Arbeitsbereichs- und '
      'Einstellungsfunktionen; die mobile Form ist auf Touch optimiert und '
      'legt häufige Aktionen mit einem Tastendruck frei — beide Formen '
      'teilen dieselben Sitzungen und Einstellungen.';

  @override
  List<String> get welcomeTags => const [
    'Desktop + Mobil',
    'Sitzungssynchronisierung',
    'Touch-optimiert',
  ];

  @override
  String get connectStepEyebrow => 'Verbindungen, klar kontrolliert';

  @override
  String get connectStepTitle => 'Verbindungsformen';

  @override
  String get connectStepBody =>
      'Gleichrechnerverbindungen (loopback) oder authentifizierte '
      'Fernverbindungen schalten vollständige Einstellungen sowie '
      'Berechtigungs- und Modellkonfiguration frei. Unauthentifizierte '
      'LAN-Verbindungen behalten Kernfunktionen für Chat, Genehmigung und '
      'Warteschlange; privilegierte Bereiche verbergen sich automatisch. '
      'Verbinden Sie sich nur mit Hosts, denen Sie vertrauen.';

  @override
  List<String> get connectStepTags => const [
    'Loopback · Voller Funktionsumfang',
    'Authentifiziert fern · Voller Funktionsumfang',
    'LAN · Kernfunktionen',
  ];

  @override
  String get readyEyebrow => 'Alles bereit';

  @override
  String get readyTitle => 'Loslegen';

  @override
  String get readyBody =>
      'Erstellen oder wählen Sie eine Sitzung, um zu chatten; über das '
      'Seitenmenü wechseln Sie den Arbeitsbereich, und ganz unten im '
      'Seitenmenü erreichen Sie jederzeit die Einstellungen für '
      'Erscheinungsbild, Verbindung und Modelle. Viel Spaß!';

  @override
  List<String> get readyTags => const [
    'Sitzung wählen',
    'Arbeitsbereich wechseln',
    'Jederzeit anpassen',
  ];

  @override
  String get onboardingBack => 'Zurück';

  @override
  String get onboardingNext => 'Weiter';

  @override
  String get onboardingFinish => 'Fertig';

  @override
  String get attentionTitle => 'Braucht Ihre Aufmerksamkeit';

  @override
  String get attentionEmpty => 'Nichts ausstehend';

  @override
  String get attendLater => 'Später erledigen';

  @override
  String get awaitingApprovalAndAnswer => 'Wartet auf Genehmigung und Antwort';

  @override
  String get awaitingApproval => 'Wartet auf Genehmigung';

  @override
  String get awaitingAnswer => 'Wartet auf Antwort';

  @override
  String get todoPanelTitle => 'Aufgaben';

  @override
  String todoDone(int n) => '$n erledigt';

  @override
  String todoInProgress(int n) => '$n in Bearbeitung';

  @override
  String todoPending(int n) => '$n ausstehend';

  @override
  String get todoSummaryEmpty => '0 Einträge';

  @override
  String statsTurnsSteps(int turns, int steps) =>
      '${_count(turns, 'Runde', 'Runden')} · ${_count(steps, 'Schritt', 'Schritte')}';

  @override
  String statsLlmDuration(String duration) => 'LLM $duration';

  @override
  String statsToolDuration(String duration) => 'Werkzeuge $duration';

  @override
  String statsTtftMean(String duration) => 'TTFT-Ø $duration';

  @override
  String statsCacheHit(int percent) => 'Cache-Treffer $percent%';

  @override
  String statsTokensIO(String input, String output) =>
      'Eingabe $input · Ausgabe $output';

  @override
  String get chooseDirectory => 'Verzeichnis wählen';

  @override
  String get closeTooltip => 'Schließen';

  @override
  String get homeCrumb => 'Start';

  @override
  String get showHiddenEntries => 'Verborgene Einträge anzeigen';

  @override
  String get folderNameHint => 'Name des neuen Ordners';

  @override
  String get createFolder => 'Erstellen';

  @override
  String get chooseThisDirectory => 'Dieses Verzeichnis wählen';

  @override
  String get directoryEmpty => 'Dieses Verzeichnis ist leer';

  /// `1 Runde` / `3 Runden` — schlichte Zweifach-Behandlung.
  static String _count(int n, String singular, String plural) =>
      n == 1 ? '$n $singular' : '$n $plural';
  // ---- 消息多选 ----
  @override
  String get selectAuxiliaryTitle => 'Denkprozess und Werkzeuge einbeziehen';
  @override
  String get selectAuxiliarySubtitle =>
      'Wenn aktiviert, kann die Auswahl Denkprozess- und Werkzeugaufruf-Texte enthalten';

  // ---- Arbeitsschritt-Anzeige ----
  @override
  String get transcriptViewTitle => 'Arbeitsdetails';

  @override
  String get transcriptViewSubtitle =>
      'Wählen Sie, wie viele Details zu Tool-Aufrufen angezeigt werden';

  @override
  String get transcriptModeCompact => 'Kompakt';

  @override
  String get transcriptModeStandard => 'Standard';

  @override
  String get transcriptModeDetailed => 'Detailliert';

  @override
  String get transcriptModeVerbose => 'Vollständig ausgeklappt';
}
