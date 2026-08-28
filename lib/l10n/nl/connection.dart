import 'package:singleman/l10n/sections/connection.dart';

// nl 语言实现:connection 命名空间(koppelen=配对;错误码括号保留,
// 便于对照协议排查)。
class ConnectionNl implements ConnectionL10n {
  const ConnectionNl();

  @override
  String get cordisAwaitingApproval => 'Goedkeuring in behandeling';

  @override
  String get cordisStarting => 'Starten';

  @override
  String get cordisRunning => 'Wordt uitgevoerd';

  @override
  String get cordisClientPending => 'Wachten op webclient';

  @override
  String get cordisStopped => 'Gestopt';

  @override
  String get cordisFailed => 'Mislukt';

  @override
  String get approvalNotPending =>
      'Dat goedkeuringsverzoek is niet meer in behandeling';

  @override
  String get approvalAlreadyResolved =>
      'Dat goedkeuringsverzoek is al behandeld';

  @override
  String get pluginMissingFromInventory =>
      'De plug-in staat niet in de inventaris (misschien verwijderd)';

  @override
  String get pluginNoRunnableVersion =>
      'Deze plug-in heeft geen uitvoerbare versie';

  @override
  String get malformedActionResponse => 'Onverwacht antwoordformaat';

  @override
  String get noRunningInstance => 'Er wordt geen exemplaar uitgevoerd';

  @override
  String actionFailedReason(String reason) => 'Mislukt ($reason)';

  @override
  String get actionFailedFallback => 'Actie mislukt';

  @override
  String get actionTimedOut => 'Time-out bij de actie';

  @override
  String get fetchTimedOut => 'Time-out bij het ophalen';

  @override
  String transportFailed(String detail) => 'Transport mislukt: $detail';

  @override
  String get presetStandardName => 'Standaardmodus';

  @override
  String get presetStandardDescription =>
      'Een volwaardige codeeragent met bestandsbewerking, shell, bestands- en '
          'webopvraging, vaardigheden, plan, doelen, subagents en workflows.';

  @override
  String get presetCodeName => 'PTC-modus';

  @override
  String get presetCodeDescription =>
      'Alles uit de standaardmodus, met hulpmiddelen ontsloten via de Code Mode SDK, '
          'zodat het model meerstapsacties in één TypeScript-programma samenvoegt.';

  @override
  String get presetMinimalName => 'Minimale modus';

  @override
  String get presetMinimalDescription =>
      'Een codeeragent met slechts twee hulpmiddelen: persistente bash en '
          'str_replace_editor.';

  @override
  String get presetCordisName => 'Creatormodus';

  @override
  String get presetCordisDescription =>
      'Voor het maken van aangepaste agentpresets: alles uit de standaardmodus plus '
          'runtimeinspectie, plug-inexperimenten en begeleiding bij het schrijven '
          'van presets.';

  @override
  String get presetErrInvalid =>
      'Kon deze modus niet op de host laden (agent-preset-invalid)';

  @override
  String get presetErrLocked =>
      'Sessie al gestart; de werkmodus staat vast (agent-preset-locked)';

  @override
  String get presetErrNotFound =>
      'Deze modus bestaat niet; de catalogus is misschien veranderd (agent-preset-not-found)';

  @override
  String get presetErrConflict =>
      'De sessie is aan een andere werkmodus gebonden (agent-preset-conflict)';

  @override
  String get presetErrReadOnly =>
      'Deze modus ondersteunt deze actie niet (agent-preset-read-only)';

  @override
  String get presetErrBusy =>
      'De sessie is bezig; probeer het zo dadelijk opnieuw (agent-busy)';

  @override
  String get presetErrSessionNotFound =>
      'Sessie niet gevonden of verwijderd (session-not-found)';

  @override
  String get presetSwitchFailedFallback => 'Wisselen mislukt';

  @override
  String presetSwitchFailedCode(String code) => 'Wisselen mislukt ($code)';

  @override
  String get presetStaleMountHint =>
      'Het compositiebestand van deze modus is gewijzigd terwijl de host draaide '
          '(meestal een dsh-upgrade zonder herstart); oude en nieuwe versie botsen en '
          'opnieuw proberen helpt niet — herstart de dsh-host om te herstellen';

  @override
  String hostUnreachable(String reason) =>
      'Kan de host niet bereiken: $reason';

  @override
  String get dirListTimeout => 'Time-out bij het laden van de map';

  @override
  String get dirListFailedFallback => 'Map laden mislukt';

  @override
  String get dirUnreadableFallback =>
      'Deze map is niet leesbaar (geen rechten of geen map)';

  @override
  String get pickerModeBrowse =>
      'De host gebruikt zijn eigen native keuzescherm; mappen op afstand bekijken is niet mogelijk';

  @override
  String get pathInvalidFallback => 'Ongeldig pad';

  @override
  String dirListFailedAt(String path, String base) =>
      'Kan “$path” niet lezen: $base';

  @override
  String get dirExistsFallback =>
      'Er bestaat al een map met die naam';

  @override
  String get dirCreateFailedFallback => 'Map aanmaken mislukt';

  @override
  String get pickerModeOperate =>
      'De host gebruikt zijn eigen native keuzescherm; mappen op afstand beheren is niet mogelijk';

  @override
  String get folderNameInvalidFallback => 'Ongeldige mapnaam';

  @override
  String subagentDiagnosticTitle(String reason) => 'Diagnose ($reason)';

  @override
  String get subagentNotFound =>
      'De subagent bestaat niet of is verlopen';

  @override
  String get subagentParentUnavailable =>
      'Hoofdsessie niet beschikbaar; deze subagent kan niet worden bediend';

  @override
  String get subagentNotResumable =>
      'Deze subagent kan niet worden voortgezet (eenmalig of al afgerond)';

  @override
  String get subagentUnauthorized => 'Geen toegang tot deze subagent';

  @override
  String get subagentDeliveryUnavailable =>
      'Het bezorgen van subagentberichten is tijdelijk niet mogelijk; '
          'probeer het zo dadelijk opnieuw';

  @override
  String get subagentCatalogDiagnostic =>
      'De subagentcatalogus heeft diagnoseproblemen; sommige rijen zijn onbruikbaar';

  @override
  String opFailedTyped(String type) => 'Bewerking mislukt ($type)';

  @override
  String requestTimeoutDetail(String detail) =>
      'Time-out bij verzoek: $detail';

  @override
  String opFailedDetail(String detail) => 'Bewerking mislukt: $detail';

  @override
  String unreachable(String authority, String detail) =>
      'Kan geen verbinding maken met $authority: $detail';

  @override
  String connectionInterrupted(String detail) =>
      'Verbinding onderbroken: $detail';

  @override
  String tlsHandshakeFailed(String detail) =>
      'TLS-handshake mislukt: $detail';

  @override
  String get gatewayResponseNotJson => 'Gateway-antwoord is geen JSON';

  @override
  String get gatewayMissingToken =>
      'In het gateway-antwoord ontbreekt een token';

  @override
  String get wrongPassword => 'Onjuist wachtwoord';

  @override
  String get passwordLoginDisabled =>
      'Inloggen met wachtwoord is uitgeschakeld op deze gateway; gebruik koppelen';

  @override
  String get tooManyAttempts =>
      'Te veel pogingen; probeer het later opnieuw';

  @override
  String gatewayHttpError(int status) => 'Gatewayfout (HTTP $status)';

  @override
  String get gatewayNotJsonObject =>
      'Gateway-antwoord is geen JSON-object';

  @override
  String get pairCodeConflictRetry =>
      'Botsing van koppelingscodes; probeer het opnieuw';

  @override
  String unknownCommandName(String name) => 'Onbekende opdracht /$name';

  @override
  String commandDirectoryNotReady(String name) =>
      'Commandocatalogus niet gereed; uitvoeren van /$name geweigerd';

  @override
  String commandExecuteFailed(String detail) =>
      'Uitvoering van opdracht mislukt: $detail';

  @override
  String get commandExecuteTimeout =>
      'Time-out bij het uitvoeren van de opdracht';

  @override
  String get ratingStale =>
      'Uw beoordeling is verouderd; probeer het opnieuw';

  @override
  String noteTooLarge(int maxBytes) =>
      'Notitie te lang (limiet is $maxBytes tekens)';

  @override
  String get feedbackReadTimeout =>
      'Time-out bij het lezen van feedback';

  @override
  String get ratingSubmitTimeout =>
      'Time-out bij het indienen van de beoordeling';

  @override
  String get ratingWithdrawTimeout =>
      'Time-out bij het intrekken van de beoordeling';

  @override
  String imageCountExceeded(int count, int max) =>
      'Te veel afbeeldingen ($count > $max)';

  @override
  String mediaTypeUnsupported(String mediaType) =>
      'Niet-ondersteund mediatype: $mediaType';

  @override
  String imageTooLarge(int bytes, int max) =>
      'Afbeelding te groot ($bytes > $max bytes)';

  @override
  String pixelsExceeded(int pixels, int max) =>
      'Pixelbudget overschreden ($pixels > $max)';

  @override
  String messageImageBytesExceeded(int total, int max) =>
      'Berichtafbeeldingen overschrijden de totale bytelimiet ($total > $max)';
}
