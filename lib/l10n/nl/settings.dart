import 'package:singleman/l10n/sections/settings.dart';

// nl 语言实现:settings 命名空间(协议词 provider/danger-full-access/
// loopback 与命令样例原样保留;引号统一 “ ”)。
class SettingsNl implements SettingsL10n {
  const SettingsNl();

  @override
  String get language => 'Taal';

  @override
  String get settingsTitle => 'Instellingen';

  @override
  String get refreshing => 'Bezig met vernieuwen…';

  @override
  String get refreshTooltip => 'Vernieuwen';

  @override
  String get sectionSession => 'Sessie';

  @override
  String get sectionConnection => 'Verbinding';

  @override
  String get sectionAppearance => 'Weergave';

  @override
  String get sectionProviders => 'Modelproviders';

  @override
  String get sectionGeneral => 'Algemeen';

  @override
  String get noProviders => 'Geen providers beschikbaar';

  @override
  String reloadFailed(String detail) => 'Vernieuwen mislukt: $detail';

  @override
  String operationFailed(String detail) => 'Actie mislukt: $detail';

  @override
  String get conflictReloaded =>
      'De configuratie is elders gewijzigd; de nieuwste versie is opnieuw geladen';

  @override
  String get pickModel => 'Modelkeuze';

  @override
  String get pickModelSubtitle =>
      'Kies het model en de redeneerinspanning voor de huidige sessie';

  @override
  String get startPairing => 'Koppeling starten';

  @override
  String get startPairingSubtitle =>
      'Genereer een koppelingscode om te koppelen met een computer waarop DSH draait';

  @override
  String get addHost => 'Host toevoegen (koppelen)';

  @override
  String get addHostSubtitle =>
      'Genereer een koppelingscode om te koppelen met een andere computer waarop DSH draait';

  @override
  String get deviceNameTitle => 'Apparaatnaam';

  @override
  String deviceNameWithValue(String value) => 'Apparaatnaam · $value';

  @override
  String get deviceNameSubtitle =>
      'Naam die tijdens het koppelen aan de computer wordt getoond';

  @override
  String get connected => 'Verbonden';

  @override
  String connectedWith(String machine) => 'Verbonden · $machine';

  @override
  String get connectedSessionsAvailable => 'Verbonden · sessies beschikbaar';

  @override
  String get disconnected => 'Niet verbonden';

  @override
  String disconnectedWith(String machine) => '$machine · niet verbonden';

  @override
  String get reconnectingLost =>
      'Verbinding verloren; er wordt automatisch opnieuw verbonden';

  @override
  String get dshOnline => 'DSH-service online, sessies beschikbaar';

  @override
  String get tapToSwitchHost => 'Tik om naar deze host te wisselen';

  @override
  String get reconnect => 'Opnieuw verbinden';

  @override
  String get removeHost => 'Host verwijderen';

  @override
  String removeHostActiveBody(String name) =>
      'Hiermee worden de koppelingsgegevens van “$name” verwijderd; de huidige '
      'verbinding wisselt naar een andere gekoppelde host. '
      'Dit kan niet ongedaan worden gemaakt.';

  @override
  String removeHostInactiveBody(String name) =>
      'Hiermee worden de koppelingsgegevens van “$name” verwijderd. '
      'Dit kan niet ongedaan worden gemaakt.';

  @override
  String get delete => 'Verwijderen';

  @override
  String get cancel => 'Annuleren';

  @override
  String get routableBadge => 'Routeerbaar';

  @override
  String get notConfigured => 'Niet geconfigureerd';

  @override
  String get customBadge => 'Aangepast';

  @override
  String get defaultPermissionPreset => 'Standaard machtigingspreset';

  @override
  String permissionUpdatedTo(String preset) =>
      'Standaard machtiging gewijzigd in $preset';

  @override
  String get notSet => 'Niet ingesteld';

  @override
  String get dangerConfirmTitle => 'Risicobevestiging: volledige toegang';

  @override
  String get dangerConfirmBody =>
      'Volledige toegang (danger-full-access) geeft hulpmiddelen onbeperkte '
      'machtigingen voor het bestandssysteem en het uitvoeren van opdrachten, en '
      'geldt voor alle sessies die daarna worden aangemaakt. Bevestig dat u dit '
      'risico begrijpt en accepteert.';

  @override
  String get dangerConfirmAccept => 'Ik begrijp het risico, doorgaan';

  @override
  String get apiKeyRequired => 'Voer een API-sleutel in';

  @override
  String get credentialRefMissing =>
      'Deze provider heeft geen gekoppelde credential-verwijzing; '
      'de sleutel kan niet worden weggeschreven';

  @override
  String get keySaved => 'Sleutel opgeslagen';

  @override
  String get invalidBaseUrl => 'Voer een geldige HTTP- of HTTPS-url in';

  @override
  String get baseUrlSaved => 'Base URL opgeslagen';

  @override
  String get modelsUpdated => 'Modellijst bijgewerkt';

  @override
  String get deleteProvider => 'Provider verwijderen';

  @override
  String deleteProviderBody(String name, String? credentialRef) {
    final refNote = credentialRef != null
        ? ', inclusief de bijbehorende credential-verwijzing $credentialRef'
        : '';
    return 'Hiermee wordt de configuratie van “$name” verwijderd$refNote. '
        'Dit kan niet ongedaan worden gemaakt.';
  }

  @override
  String get deleted => 'Verwijderd';

  @override
  String get apiKeyLabel => 'API-sleutel';

  @override
  String get configuredBadge => 'Geconfigureerd';

  @override
  String get apiKeyHint =>
      'Voer een sleutel in om te overschrijven (alleen schrijven, nooit in leesbare vorm zichtbaar)';

  @override
  String get showKeyTooltip => 'Sleutel tonen';

  @override
  String get hideKeyTooltip => 'Sleutel verbergen';

  @override
  String get saving => 'Opslaan…';

  @override
  String get saveKey => 'Sleutel opslaan';

  @override
  String get baseUrlLabel => 'Base URL';

  @override
  String get saveBaseUrl => 'Base URL opslaan';

  @override
  String get modelsLabel => 'Modellen';

  @override
  String get noModels => 'Nog geen modellen';

  @override
  String get discovering => 'Ophalen…';

  @override
  String get discoverModelsAction => 'Beschikbare modellen ophalen';

  @override
  String discoverFailed(String detail) => 'Ophalen mislukt: $detail';

  @override
  String get discoveredEmpty =>
      'Het verzoek is geslaagd, maar er zijn geen bruikbare modellen gevonden';

  @override
  String get availableModelsLabel =>
      'Beschikbare modellen (vink aan en pas toe)';

  @override
  String get applying => 'Toepassen…';

  @override
  String get applySelectedModels => 'Geselecteerde modellen toepassen';

  @override
  String get deleting => 'Verwijderen…';

  @override
  String get providerKeyConfigured => 'Sleutel geconfigureerd';

  @override
  String get credentialsMissing => 'Credentials ontbreken';

  @override
  String get credentialsNoRef => 'Geen credential-verwijzing';

  @override
  String get semanticCredentialsConfigured => 'Credentials geconfigureerd';

  @override
  String get semanticCredentialsNone => 'Geen credentials geconfigureerd';

  @override
  String get readOnlyNotice =>
      'De huidige configuratie is alleen-lezen; u kunt deze bekijken maar niet opslaan of verwijderen.';

  @override
  String get privilegeNote =>
      'Providers en algemene instellingen zijn alleen beschikbaar bij lokale '
      'desktopverbindingen (loopback) of geauthenticeerde externe verbindingen';

  @override
  String get retry => 'Opnieuw';

  @override
  String get connectHostTitle => 'Verbinden met DSH-host';

  @override
  String get connectLanHelper =>
      'LAN-hosts vereisen dsh web --host <IP> --trusted-host <authority>';

  @override
  String get connectAction => 'Verbinden';

  @override
  String get privilegeHiddenNote =>
      'Deze functie is alleen beschikbaar bij lokale desktopverbindingen (loopback)';

  @override
  String loadFailed(String error) => 'Laden mislukt: $error';

  @override
  String get unroutableWarning =>
      'De huidige provider kan niet worden gerouteerd: verzendingen geven model-unavailable';

  @override
  String get reasoningEffortLabel => 'Redeneerinspanning';

  @override
  String get selectModel => 'Model kiezen';

  @override
  String get apply => 'Toepassen';

  @override
  String get deviceNameInvalid =>
      'De naam mag niet leeg zijn en niet “localhost” zijn (1-32 tekens)';

  @override
  String get deviceNameFieldLabel => 'Apparaatnaam';

  @override
  String get deviceNameHint => 'bijv. iPhone-Studeerkamer of Android-Pixel8';

  @override
  String get save => 'Opslaan';

  @override
  String get themeSaveFailedRestored =>
      'Thema opslaan mislukt; uw vorige keuze is hersteld';

  @override
  String get themeLight => 'Licht';

  @override
  String get themeDark => 'Donker';

  @override
  String get themeSystem => 'Systeem';

  @override
  String themeSegmentSemantics(String label) => 'Thema $label';

  @override
  String get welcomeEyebrow => 'Uw AI-werkbank';

  @override
  String get welcomeTitle => 'Welkom bij DshAPP';

  @override
  String get welcomeBody =>
      'DshAPP is de Flutter-client van de dsh-desktopgui, in een desktop- en een '
      'mobiele vorm. Desktop biedt alle mogelijkheden voor werkruimten en '
      'instellingen; mobiel is geoptimaliseerd voor aanraken, met veelgebruikte '
      'acties binnen handbereik. Beide delen dezelfde sessies en configuratie.';

  @override
  List<String> get welcomeTags => const <String>[
    'Desktop + mobiel',
    'Sessies gesynchroniseerd',
    'Geoptimaliseerd voor touch',
  ];

  @override
  String get connectStepEyebrow => 'Verbindingen, helder en beheerst';

  @override
  String get connectStepTitle => 'Verbindingsvormen';

  @override
  String get connectStepBody =>
      'Lokale (loopback) of geauthenticeerde externe verbindingen bieden alle '
      'instellingen, credentials en modelconfiguratie. Niet-geauthenticeerde '
      'LAN-verbindingen behouden de kernfuncties voor chatten, goedkeuren en de '
      'wachtrij; bevoorrechte panelen verdwijnen automatisch. Zorg dat u de host '
      'vertrouwt voordat u verbindt.';

  @override
  List<String> get connectStepTags => const <String>[
    'Lokaal · volledig',
    'Externe auth · volledig',
    'LAN · kernfuncties',
  ];

  @override
  String get readyEyebrow => 'Klaar voor gebruik';

  @override
  String get readyTitle => 'Beginnen';

  @override
  String get readyBody =>
      'Maak of kies een sessie om te beginnen; wissel van werkruimte in de zijbalk '
      'en ga onderaan de zijbalk op elk moment naar Instellingen voor weergave, '
      'verbinding en modellen. Veel plezier!';

  @override
  List<String> get readyTags => const <String>[
    'Kies een sessie',
    'Wissel van werkruimte',
    'Pas alles aan wanneer u wilt',
  ];

  @override
  String get onboardingBack => 'Vorige';

  @override
  String get onboardingNext => 'Volgende';

  @override
  String get onboardingFinish => 'Gereed';

  @override
  String get attentionTitle => 'Vereist uw aandacht';

  @override
  String get attentionEmpty => 'Niets in behandeling';

  @override
  String get attendLater => 'Later';

  @override
  String get awaitingApprovalAndAnswer => 'Wacht op goedkeuring en antwoord';

  @override
  String get awaitingApproval => 'Wacht op goedkeuring';

  @override
  String get awaitingAnswer => 'Wacht op antwoord';

  @override
  String get todoPanelTitle => 'Taken';

  @override
  String todoDone(int n) => '$n voltooid';

  @override
  String todoInProgress(int n) => '$n bezig';

  @override
  String todoPending(int n) => '$n wachtend';

  @override
  String get todoSummaryEmpty => '0 items';

  @override
  String statsTurnsSteps(int turns, int steps) =>
      '${_count(turns, 'beurt')} · ${_count(steps, 'stap')}';

  @override
  String statsLlmDuration(String duration) => 'LLM $duration';

  @override
  String statsToolDuration(String duration) => 'Hulpmiddelen $duration';

  @override
  String statsTtftMean(String duration) => 'TTFT gemiddeld $duration';

  @override
  String statsCacheHit(int percent) => 'cachetreffer $percent%';

  @override
  String statsTokensIO(String input, String output) =>
      'in $input · uit $output';

  @override
  String get chooseDirectory => 'Map kiezen';

  @override
  String get closeTooltip => 'Sluiten';

  @override
  String get homeCrumb => 'Home';

  @override
  String get showHiddenEntries => 'Verborgen items tonen';

  @override
  String get folderNameHint => 'Naam van nieuwe map';

  @override
  String get createFolder => 'Aanmaken';

  @override
  String get chooseThisDirectory => 'Deze map gebruiken';

  @override
  String get directoryEmpty => 'Deze map is leeg';

  /// `1 beurt` / `3 beurten` 简单复数(stap → stappen 走专用分支)。
  static String _count(int n, String unit) {
    if (n == 1) return '$n $unit';
    return '$n ${unit == 'stap' ? 'stappen' : '${unit}en'}';
  }

  // ---- 消息多选 ----
  @override
  String get selectAuxiliaryTitle => 'Denkproces en hulpmiddelen meenemen';
  @override
  String get selectAuxiliarySubtitle =>
      'Als dit aanstaat, kan de selectie ook het denkproces en de tekst van hulpmiddelaanroepen bevatten';

  // ---- werkstappenweergave ----
  @override
  String get transcriptViewTitle => 'Werkdetails';

  @override
  String get transcriptViewSubtitle =>
      'Kies hoeveel detail er voor toolaanroepen wordt getoond';

  @override
  String get transcriptModeCompact => 'Compact';

  @override
  String get transcriptModeStandard => 'Standaard';

  @override
  String get transcriptModeDetailed => 'Gedetailleerd';

  @override
  String get transcriptModeVerbose => 'Volledig uitgeklapt';
}
