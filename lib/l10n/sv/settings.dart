import 'package:singleman/l10n/sections/settings.dart';

// settings — svenska (sv) implementation (protokollord provider/
// model-unavailable/danger-full-access och kommandoexempel behålls oförändrade;
// enkel plural via små grenar, inga ICU-paket).
class SettingsSv implements SettingsL10n {
  const SettingsSv();

  @override
  String get language => 'Språk';

  @override
  String get settingsTitle => 'Inställningar';

  @override
  String get refreshing => 'Uppdaterar…';

  @override
  String get refreshTooltip => 'Uppdatera';

  @override
  String get sectionSession => 'Session';

  @override
  String get sectionConnection => 'Anslutning';

  @override
  String get sectionAppearance => 'Utseende';

  @override
  String get sectionProviders => 'Modellleverantörer';

  @override
  String get sectionGeneral => 'Allmänt';

  @override
  String get noProviders => 'Inga leverantörer tillgängliga';

  @override
  String reloadFailed(String detail) => 'Uppdateringen misslyckades: $detail';

  @override
  String operationFailed(String detail) => 'Åtgärden misslyckades: $detail';

  @override
  String get conflictReloaded =>
      'Konfigurationen ändrades någon annanstans; senaste versionen har lästs in';

  @override
  String get pickModel => 'Modellval';

  @override
  String get pickModelSubtitle =>
      'Välj modell och resonemangsinsats för den aktuella sessionen';

  @override
  String get startPairing => 'Starta parkoppling';

  @override
  String get startPairingSubtitle =>
      'Skapa en parkopplingskod för att koppla ihop med en dator som kör DSH';

  @override
  String get addHost => 'Lägg till värd (parkoppling)';

  @override
  String get addHostSubtitle =>
      'Skapa en parkopplingskod för att koppla ihop med en annan dator som kör DSH';

  @override
  String get deviceNameTitle => 'Enhetsnamn';

  @override
  String deviceNameWithValue(String value) => 'Enhetsnamn · $value';

  @override
  String get deviceNameSubtitle => 'Visas för datorn vid parkoppling';

  @override
  String get connected => 'Ansluten';

  @override
  String connectedWith(String machine) => 'Ansluten · $machine';

  @override
  String get connectedSessionsAvailable => 'Ansluten · sessioner tillgängliga';

  @override
  String get disconnected => 'Ej ansluten';

  @override
  String disconnectedWith(String machine) => '$machine · ej ansluten';

  @override
  String get reconnectingLost =>
      'Anslutningen förlorades, återansluter automatiskt';

  @override
  String get dshOnline => 'DSH-tjänsten är online, sessioner tillgängliga';

  @override
  String get tapToSwitchHost => 'Tryck för att byta till den här värden';

  @override
  String get reconnect => 'Återanslut';

  @override
  String get removeHost => 'Ta bort värd';

  @override
  String removeHostActiveBody(String name) =>
      'Parkopplingsuppgifterna för ”$name” tas bort; den aktuella '
      'anslutningen växlar till en annan ihopkopplad värd. '
      'Detta går inte att ångra.';

  @override
  String removeHostInactiveBody(String name) =>
      'Parkopplingsuppgifterna för ”$name” tas bort. Detta går inte att ångra.';

  @override
  String get delete => 'Ta bort';

  @override
  String get cancel => 'Avbryt';

  @override
  String get routableBadge => 'Dirigerbar';

  @override
  String get notConfigured => 'Ej konfigurerad';

  @override
  String get customBadge => 'Anpassad';

  @override
  String get defaultPermissionPreset =>
      'Standardförinställning för behörigheter';

  @override
  String permissionUpdatedTo(String preset) =>
      'Standardbehörigheten har uppdaterats till $preset';

  @override
  String get notSet => 'Inte angivet';

  @override
  String get dangerConfirmTitle => 'Riskbekräftelse: fullständig åtkomst';

  @override
  String get dangerConfirmBody =>
      'Fullständig åtkomst (danger-full-access) ger verktygen obegränsad '
      'behörighet till filsystemet och kommandokörning och påverkar alla '
      'sessioner som skapas efteråt. Bekräfta att du förstår och '
      'accepterar risken.';

  @override
  String get dangerConfirmAccept => 'Jag förstår risken, fortsätt';

  @override
  String get apiKeyRequired => 'Ange en API-nyckel';

  @override
  String get credentialRefMissing =>
      'Leverantören har ingen kopplad autentiseringsreferens; nyckeln kan inte skrivas';

  @override
  String get keySaved => 'Nyckeln är sparad';

  @override
  String get invalidBaseUrl => 'Ange en giltig HTTP- eller HTTPS-adress';

  @override
  String get baseUrlSaved => 'Base URL sparad';

  @override
  String get modelsUpdated => 'Modellistan har uppdaterats';

  @override
  String get deleteProvider => 'Ta bort leverantör';

  @override
  String deleteProviderBody(String name, String? credentialRef) {
    final refNote = credentialRef != null
        ? ', samt rensa dess autentiseringsreferens $credentialRef'
        : '';
    return 'Konfigurationen för ”$name” tas bort$refNote. '
        'Detta går inte att ångra.';
  }

  @override
  String get deleted => 'Borttagen';

  @override
  String get apiKeyLabel => 'API-nyckel';

  @override
  String get configuredBadge => 'Konfigurerad';

  @override
  String get apiKeyHint =>
      'Ange en nyckel för att åsidosätta (endast skrivning, visas aldrig i klartext)';

  @override
  String get showKeyTooltip => 'Visa nyckel';

  @override
  String get hideKeyTooltip => 'Dölj nyckel';

  @override
  String get saving => 'Sparar…';

  @override
  String get saveKey => 'Spara nyckel';

  @override
  String get baseUrlLabel => 'Base URL';

  @override
  String get saveBaseUrl => 'Spara Base URL';

  @override
  String get modelsLabel => 'Modeller';

  @override
  String get noModels => 'Inga modeller än';

  @override
  String get discovering => 'Hämtar…';

  @override
  String get discoverModelsAction => 'Hämta tillgängliga modeller';

  @override
  String discoverFailed(String detail) => 'Hämtningen misslyckades: $detail';

  @override
  String get discoveredEmpty =>
      'Begäran lyckades, men inga användbara modeller hittades';

  @override
  String get availableModelsLabel =>
      'Tillgängliga modeller (bocka för, sedan tillämpa)';

  @override
  String get applying => 'Tillämpar…';

  @override
  String get applySelectedModels => 'Tillämpa valda modeller';

  @override
  String get deleting => 'Tar bort…';

  @override
  String get providerKeyConfigured => 'Nyckeln är konfigurerad';

  @override
  String get credentialsMissing => 'Autentiseringsuppgift saknas';

  @override
  String get credentialsNoRef => 'Ingen autentiseringsreferens';

  @override
  String get semanticCredentialsConfigured =>
      'Autentiseringsuppgift konfigurerad';

  @override
  String get semanticCredentialsNone =>
      'Ingen autentiseringsuppgift konfigurerad';

  @override
  String get readOnlyNotice =>
      'Den aktuella konfigurationen är skrivskyddad; du kan visa innehållet men inte spara eller ta bort.';

  @override
  String get privilegeNote =>
      'Modellleverantörer och allmänna inställningar finns bara vid skrivbord '
      'på samma maskin (loopback) eller via autentiserad fjärranslutning';

  @override
  String get retry => 'Försök igen';

  @override
  String get connectHostTitle => 'Anslut till DSH-värd';

  @override
  String get connectLanHelper =>
      'LAN-värdar kräver dsh web --host <IP> --trusted-host <authority>';

  @override
  String get connectAction => 'Anslut';

  @override
  String get privilegeHiddenNote =>
      'Funktionen är bara tillgänglig vid skrivbord på samma maskin (loopback)';

  @override
  String loadFailed(String error) => 'Kunde inte läsa in: $error';

  @override
  String get unroutableWarning =>
      'Den aktuella providern kan inte dirigeras: sändningar ger model-unavailable';

  @override
  String get reasoningEffortLabel => 'Resonemangsinsats';

  @override
  String get selectModel => 'Välj modell';

  @override
  String get apply => 'Tillämpa';

  @override
  String get deviceNameInvalid =>
      'Namnet får inte vara tomt eller ”localhost” (1–32 tecken)';

  @override
  String get deviceNameFieldLabel => 'Enhetsnamn';

  @override
  String get deviceNameHint => 't.ex. iPhone-Kontoret eller Android-Pixel8';

  @override
  String get save => 'Spara';

  @override
  String get themeSaveFailedRestored =>
      'Temat kunde inte sparas; ditt tidigare val har återställts';

  @override
  String get themeLight => 'Ljust';

  @override
  String get themeDark => 'Mörkt';

  @override
  String get themeSystem => 'Följ systemet';

  @override
  String themeSegmentSemantics(String label) => 'Temaval: $label';

  @override
  String get welcomeEyebrow => 'Din AI-arbetsbänk';

  @override
  String get welcomeTitle => 'Välkommen till DshAPP';

  @override
  String get welcomeBody =>
      'DshAPP är Flutter-klienten till dsh:s skrivbordsgränssnitt, i två '
      'former: skrivbord och mobil. Skrivbordet erbjuder full '
      'arbetsyte- och inställningsfunktionalitet; mobilen är pekoptimerad '
      'med de vanligaste åtgärderna ett tryck bort — båda delar samma '
      'sessioner och konfiguration.';

  @override
  List<String> get welcomeTags => const <String>[
    'Skrivbord + mobil',
    'Sessionssynk',
    'Pekoptimerat',
  ];

  @override
  String get connectStepEyebrow => 'Anslutningar – tydliga och styrda';

  @override
  String get connectStepTitle => 'Anslutningsformer';

  @override
  String get connectStepBody =>
      'Loopback eller autentiserade fjärranslutningar ger full tillgång till '
      'inställningar, autentiseringsuppgifter och modellkonfiguration. '
      'Oautentiserade LAN-anslutningar behåller kärnfunktionerna chatt, '
      'godkännanden och kö; privilegierade paneler döljs automatiskt. '
      'Kontrollera att du litar på värden innan du ansluter.';

  @override
  List<String> get connectStepTags => const <String>[
    'Loopback · alla funktioner',
    'Autentiserad fjärr · alla funktioner',
    'LAN · kärnfunktioner',
  ];

  @override
  String get readyEyebrow => 'Allt är redo';

  @override
  String get readyTitle => 'Kom igång';

  @override
  String get readyBody =>
      'Skapa eller välj en session för att börja chatta; byt arbetsyta i '
      'sidofältet, och nå Inställningar när som helst längst ner i '
      'sidofältet för att justera utseende, anslutning och modeller. '
      'Lycka till!';

  @override
  List<String> get readyTags => const <String>[
    'Välj session',
    'Byt arbetsyta',
    'Justera när som helst',
  ];

  @override
  String get onboardingBack => 'Tillbaka';

  @override
  String get onboardingNext => 'Nästa';

  @override
  String get onboardingFinish => 'Klar';

  @override
  String get attentionTitle => 'Behöver din uppmärksamhet';

  @override
  String get attentionEmpty => 'Inget väntar';

  @override
  String get attendLater => 'Senare';

  @override
  String get awaitingApprovalAndAnswer => 'Väntar på godkännande och svar';

  @override
  String get awaitingApproval => 'Väntar på godkännande';

  @override
  String get awaitingAnswer => 'Väntar på svar';

  @override
  String get todoPanelTitle => 'Uppgifter';

  @override
  String todoDone(int n) => n == 1 ? '$n slutförd' : '$n slutförda';

  @override
  String todoInProgress(int n) => '$n pågår';

  @override
  String todoPending(int n) => '$n väntar';

  @override
  String get todoSummaryEmpty => '0 poster';

  @override
  String statsTurnsSteps(int turns, int steps) =>
      '${_count(turns, 'omgång', 'omgångar')} · '
      '${_count(steps, 'steg', 'steg')}';

  @override
  String statsLlmDuration(String duration) => 'LLM $duration';

  @override
  String statsToolDuration(String duration) => 'Verktyg $duration';

  @override
  String statsTtftMean(String duration) => 'TTFT-medelvärde $duration';

  @override
  String statsCacheHit(int percent) => 'Cacheträff $percent %';

  @override
  String statsTokensIO(String input, String output) => 'in $input · ut $output';

  @override
  String get chooseDirectory => 'Välj katalog';

  @override
  String get closeTooltip => 'Stäng';

  @override
  String get homeCrumb => 'Hem';

  @override
  String get showHiddenEntries => 'Visa dolda objekt';

  @override
  String get folderNameHint => 'Nytt mappnamn';

  @override
  String get createFolder => 'Skapa';

  @override
  String get chooseThisDirectory => 'Använd den här katalogen';

  @override
  String get directoryEmpty => 'Katalogen är tom';

  /// `1 omgang` / `3 omgångar` enkel pluralis.
  static String _count(int n, String one, String many) =>
      n == 1 ? '$n $one' : '$n $many';
  // ---- 消息多选 ----
  @override
  String get selectAuxiliaryTitle => 'Inkludera tankeprocess och verktyg';
  @override
  String get selectAuxiliarySubtitle =>
      'När det är på kan markeringen omfatta tankeprocessen och text från verktygsanrop';

  // ---- arbetsstegsvy ----
  @override
  String get transcriptViewTitle => 'Arbetsdetaljer';

  @override
  String get transcriptViewSubtitle =>
      'Välj hur mycket detalj som visas för verktygsanrop';

  @override
  String get transcriptModeCompact => 'Kompakt';

  @override
  String get transcriptModeStandard => 'Standard';

  @override
  String get transcriptModeDetailed => 'Detaljerad';

  @override
  String get transcriptModeVerbose => 'Helt expanderad';
}
