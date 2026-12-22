import 'package:singleman/l10n/sections/settings.dart';

// settings — dansk (da) implementation (protokolord provider/
// model-unavailable/danger-full-access og kommandoeksempler bevares; simpel
// pluralis via små forgreninger, ingen ICU).
class SettingsDa implements SettingsL10n {
  const SettingsDa();

  @override
  String get language => 'Sprog';

  @override
  String get settingsTitle => 'Indstillinger';

  @override
  String get refreshing => 'Opdaterer…';

  @override
  String get refreshTooltip => 'Opdater';

  @override
  String get sectionSession => 'Session';

  @override
  String get sectionConnection => 'Forbindelse';

  @override
  String get sectionAppearance => 'Udseende';

  @override
  String get sectionProviders => 'Modeludbydere';

  @override
  String get sectionGeneral => 'Generelt';

  @override
  String get noProviders => 'Ingen tilgængelige udbydere';

  @override
  String reloadFailed(String detail) => 'Opdatering mislykkedes: $detail';

  @override
  String operationFailed(String detail) => 'Handlingen mislykkedes: $detail';

  @override
  String get conflictReloaded =>
      'Konfigurationen blev ændret et andet sted; den seneste version er indlæst';

  @override
  String get pickModel => 'Modelvalg';

  @override
  String get pickModelSubtitle =>
      'Vælg model og resonneringsindsats for den aktuelle session';

  @override
  String get startPairing => 'Start parring';

  @override
  String get startPairingSubtitle =>
      'Generér en parringskode for at koble til en computer, der kører DSH';

  @override
  String get addHost => 'Tilføj vært (parring)';

  @override
  String get addHostSubtitle =>
      'Generér en parringskode for at koble til en anden computer, der kører DSH';

  @override
  String get deviceNameTitle => 'Enhedsnavn';

  @override
  String deviceNameWithValue(String value) => 'Enhedsnavn · $value';

  @override
  String get deviceNameSubtitle => 'Vises for computeren under parring';

  @override
  String get connected => 'Forbundet';

  @override
  String connectedWith(String machine) => 'Forbundet · $machine';

  @override
  String get connectedSessionsAvailable => 'Forbundet · sessioner tilgængelige';

  @override
  String get disconnected => 'Ikke forbundet';

  @override
  String disconnectedWith(String machine) => '$machine · ikke forbundet';

  @override
  String get reconnectingLost => 'Forbindelsen mistet, genopretter automatisk';

  @override
  String get dshOnline => 'DSH-tjenesten er online, sessioner tilgængelige';

  @override
  String get tapToSwitchHost => 'Tryk for at skifte til denne vært';

  @override
  String get reconnect => 'Genopret forbindelse';

  @override
  String get removeHost => 'Fjern vært';

  @override
  String removeHostActiveBody(String name) =>
      'Parringslegitimationen for ”$name” fjernes; den aktuelle forbindelse '
      'skifter til en anden tilknyttet vært. Dette kan ikke fortrydes.';

  @override
  String removeHostInactiveBody(String name) =>
      'Parringslegitimationen for ”$name” fjernes. Dette kan ikke fortrydes.';

  @override
  String get delete => 'Slet';

  @override
  String get cancel => 'Annuller';

  @override
  String get routableBadge => 'Routerbar';

  @override
  String get notConfigured => 'Ikke konfigureret';

  @override
  String get customBadge => 'Brugerdefineret';

  @override
  String get defaultPermissionPreset =>
      'Standardforudindstilling for tilladelser';

  @override
  String permissionUpdatedTo(String preset) =>
      'Standardtilladelserne er opdateret til $preset';

  @override
  String get notSet => 'Ikke angivet';

  @override
  String get dangerConfirmTitle => 'Risikobekræftelse: fuld adgang';

  @override
  String get dangerConfirmBody =>
      'Fuld adgang (danger-full-access) giver værktøjerne ubegrænset adgang '
      'til filsystemet og kommandoudførelse og påvirker alle sessioner, '
      'der oprettes bagefter. Bekræft, at du forstår og accepterer risikoen.';

  @override
  String get dangerConfirmAccept => 'Jeg forstår risikoen, fortsæt';

  @override
  String get apiKeyRequired => 'Indtast en API-nøgle';

  @override
  String get credentialRefMissing =>
      'Udbyderen har ingen tilknyttet legitimationsreference; nøglen kan ikke skrives';

  @override
  String get keySaved => 'Nøglen er gemt';

  @override
  String get invalidBaseUrl => 'Indtast en gyldig HTTP- eller HTTPS-adresse';

  @override
  String get baseUrlSaved => 'Base URL gemt';

  @override
  String get modelsUpdated => 'Modellisten er opdateret';

  @override
  String get deleteProvider => 'Slet udbyder';

  @override
  String deleteProviderBody(String name, String? credentialRef) {
    final refNote = credentialRef != null
        ? ', og ryd dens legitimationsreference $credentialRef'
        : '';
    return 'Konfigurationen for ”$name” slettes$refNote. '
        'Dette kan ikke fortrydes.';
  }

  @override
  String get deleted => 'Slettet';

  @override
  String get apiKeyLabel => 'API-nøgle';

  @override
  String get configuredBadge => 'Konfigureret';

  @override
  String get apiKeyHint =>
      'Indtast en nøgle for at overskrive (kun skrivning, vises aldrig i klartekst)';

  @override
  String get showKeyTooltip => 'Vis nøgle';

  @override
  String get hideKeyTooltip => 'Skjul nøgle';

  @override
  String get saving => 'Gemmer…';

  @override
  String get saveKey => 'Gem nøgle';

  @override
  String get baseUrlLabel => 'Base URL';

  @override
  String get saveBaseUrl => 'Gem Base URL';

  @override
  String get modelsLabel => 'Modeller';

  @override
  String get noModels => 'Ingen modeller endnu';

  @override
  String get discovering => 'Henter…';

  @override
  String get discoverModelsAction => 'Hent tilgængelige modeller';

  @override
  String discoverFailed(String detail) => 'Hentning mislykkedes: $detail';

  @override
  String get discoveredEmpty =>
      'Forespørgslen lykkedes, men der blev ikke fundet nogen brugbare modeller';

  @override
  String get availableModelsLabel =>
      'Tilgængelige modeller (afmærk, og anvend derefter)';

  @override
  String get applying => 'Anvender…';

  @override
  String get applySelectedModels => 'Anvend valgte modeller';

  @override
  String get deleting => 'Sletter…';

  @override
  String get providerKeyConfigured => 'Nøglen er konfigureret';

  @override
  String get credentialsMissing => 'Legitimationsoplysninger mangler';

  @override
  String get credentialsNoRef => 'Ingen legitimationsreference';

  @override
  String get semanticCredentialsConfigured =>
      'Legitimationsoplysninger konfigureret';

  @override
  String get semanticCredentialsNone =>
      'Ingen legitimationsoplysninger konfigureret';

  @override
  String get readOnlyNotice =>
      'Den aktuelle konfiguration er skrivebeskyttet; du kan se indholdet, men ikke gemme eller slette.';

  @override
  String get privilegeNote =>
      'Modeludbydere og generelle indstillinger er kun tilgængelige ved '
      'skrivebord på samme maskine (loopback) eller godkendt fjernforbindelse';

  @override
  String get retry => 'Prøv igen';

  @override
  String get connectHostTitle => 'Forbind til DSH-vært';

  @override
  String get connectLanHelper =>
      'LAN-værter kræver dsh web --host <IP> --trusted-host <authority>';

  @override
  String get connectAction => 'Forbind';

  @override
  String get privilegeHiddenNote =>
      'Denne funktion er kun tilgængelig ved skrivebord på samme maskine (loopback)';

  @override
  String loadFailed(String error) => 'Kunne ikke indlæse: $error';

  @override
  String get unroutableWarning =>
      'Den aktuelle provider kan ikke routes: afsendelser giver model-unavailable';

  @override
  String get reasoningEffortLabel => 'Resonneringsindsats';

  @override
  String get selectModel => 'Vælg model';

  @override
  String get apply => 'Anvend';

  @override
  String get deviceNameInvalid =>
      'Navnet må ikke være tomt eller ”localhost” (1–32 tegn)';

  @override
  String get deviceNameFieldLabel => 'Enhedsnavn';

  @override
  String get deviceNameHint => 'fx iPhone-Kontoret eller Android-Pixel8';

  @override
  String get save => 'Gem';

  @override
  String get themeSaveFailedRestored =>
      'Temaet kunne ikke gemmes; dit tidligere valg er gendannet';

  @override
  String get themeLight => 'Lys';

  @override
  String get themeDark => 'Mørk';

  @override
  String get themeSystem => 'Følg systemet';

  @override
  String themeSegmentSemantics(String label) => 'Temavalg: $label';

  @override
  String get welcomeEyebrow => 'Dit AI-værksted';

  @override
  String get welcomeTitle => 'Velkommen til DshAPP';

  @override
  String get welcomeBody =>
      'DshAPP er Flutter-klienten til dsh-skrivebordsgrænssnittet, i to '
      'former: skrivebord og mobil. Skrivebordet har komplet arbejdsområde- '
      'og indstillingsfunktionalitet; mobil er touch-optimeret med de mest '
      'brugte handlinger ét tryk væk — begge former deler samme sessioner '
      'og konfiguration.';

  @override
  List<String> get welcomeTags => const <String>[
    'Skrivebord + mobil',
    'Sessionssynk',
    'Touch-optimeret',
  ];

  @override
  String get connectStepEyebrow => 'Forbindelser – klare og styrede';

  @override
  String get connectStepTitle => 'Forbindelsestyper';

  @override
  String get connectStepBody =>
      'Loopback- eller godkendte fjernforbindelser giver fuld adgang til '
      'indstillinger, legitimation og modelkonfiguration. Ugodkendte '
      'LAN-forbindelser bevarer kernefunktionerne chat, godkendelse og kø; '
      'privilegerede paneler skjules automatisk. Sørg for, at du stoler på '
      'værten, før du forbinder.';

  @override
  List<String> get connectStepTags => const <String>[
    'Loopback · alle funktioner',
    'Godkendt fjern · alle funktioner',
    'LAN · kernefunktioner',
  ];

  @override
  String get readyEyebrow => 'Alt er klar';

  @override
  String get readyTitle => 'Kom i gang';

  @override
  String get readyBody =>
      'Opret eller vælg en session for at begynde at chatte; skift '
      'arbejdsområde i sidebjælken, og nå Indstillinger når som helst '
      'nederst i sidebjælken for at justere udseende, forbindelse og '
      'modeller. God fornøjelse!';

  @override
  List<String> get readyTags => const <String>[
    'Vælg session',
    'Skift arbejdsområde',
    'Justér når som helst',
  ];

  @override
  String get onboardingBack => 'Tilbage';

  @override
  String get onboardingNext => 'Næste';

  @override
  String get onboardingFinish => 'Færdig';

  @override
  String get attentionTitle => 'Kræver din opmærksomhed';

  @override
  String get attentionEmpty => 'Ingen ventende punkter';

  @override
  String get attendLater => 'Senere';

  @override
  String get awaitingApprovalAndAnswer => 'Venter på godkendelse og svar';

  @override
  String get awaitingApproval => 'Venter på godkendelse';

  @override
  String get awaitingAnswer => 'Venter på svar';

  @override
  String get todoPanelTitle => 'Opgaver';

  @override
  String todoDone(int n) => n == 1 ? '$n gennemført' : '$n gennemførte';

  @override
  String todoInProgress(int n) => '$n i gang';

  @override
  String todoPending(int n) => '$n ventende';

  @override
  String get todoSummaryEmpty => '0 punkter';

  @override
  String statsTurnsSteps(int turns, int steps) =>
      '${_count(turns, 'runde', 'runder')} · '
      '${_count(steps, 'trin', 'trin')}';

  @override
  String statsLlmDuration(String duration) => 'LLM $duration';

  @override
  String statsToolDuration(String duration) => 'Værktøj $duration';

  @override
  String statsTtftMean(String duration) => 'TTFT-gennemsnit $duration';

  @override
  String statsCacheHit(int percent) => 'Cache-hit $percent %';

  @override
  String statsTokensIO(String input, String output) =>
      'ind $input · ud $output';

  @override
  String get chooseDirectory => 'Vælg mappe';

  @override
  String get closeTooltip => 'Luk';

  @override
  String get homeCrumb => 'Hjem';

  @override
  String get showHiddenEntries => 'Vis skjulte elementer';

  @override
  String get folderNameHint => 'Nyt mappenavn';

  @override
  String get createFolder => 'Opret';

  @override
  String get chooseThisDirectory => 'Brug denne mappe';

  @override
  String get directoryEmpty => 'Mappen er tom';

  /// `1 runde` / `3 runder` simpel pluralis.
  static String _count(int n, String one, String many) =>
      n == 1 ? '$n $one' : '$n $many';
  // ---- 消息多选 ----
  @override
  String get selectAuxiliaryTitle => 'Medtag tankeproces og værktøjer';
  @override
  String get selectAuxiliarySubtitle =>
      'Når den er slået til, kan valget omfatte tankeprocessen og tekst fra værktøjskald';

  // ---- arbejdstrin-visning ----
  @override
  String get transcriptViewTitle => 'Arbejdsdetaljer';

  @override
  String get transcriptViewSubtitle =>
      'Vælg hvor meget detalje der vises for værktøjskald';

  @override
  String get transcriptModeCompact => 'Kompakt';

  @override
  String get transcriptModeStandard => 'Standard';

  @override
  String get transcriptModeDetailed => 'Detaljeret';

  @override
  String get transcriptModeVerbose => 'Fuldt udfoldet';
}
