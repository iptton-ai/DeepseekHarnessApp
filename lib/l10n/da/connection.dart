import 'package:singleman/l10n/sections/connection.dart';

// connection — dansk (da) implementation (fejlkoder i parenteser bevares).
class ConnectionDa implements ConnectionL10n {
  const ConnectionDa();

  @override
  String get cordisAwaitingApproval => 'Venter på godkendelse';

  @override
  String get cordisStarting => 'Starter';

  @override
  String get cordisRunning => 'Kører';

  @override
  String get cordisClientPending => 'Venter på webklient';

  @override
  String get cordisStopped => 'Stoppet';

  @override
  String get cordisFailed => 'Mislykkedes';

  @override
  String get approvalNotPending =>
      'Godkendelsesanmodningen er ikke længere verserende';

  @override
  String get approvalAlreadyResolved =>
      'Godkendelsesanmodningen er allerede behandlet';

  @override
  String get pluginMissingFromInventory =>
      'Pluginnet findes ikke på listen (det er muligvis slettet)';

  @override
  String get pluginNoRunnableVersion =>
      'Pluginnet har ingen version, der kan køres';

  @override
  String get malformedActionResponse => 'Uventet svarformat';

  @override
  String get noRunningInstance => 'Ingen kørende instans';

  @override
  String actionFailedReason(String reason) => 'Mislykkedes ($reason)';

  @override
  String get actionFailedFallback => 'Handlingen mislykkedes';

  @override
  String get actionTimedOut => 'Handlingen fik timeout';

  @override
  String get fetchTimedOut => 'Hentning fik timeout';

  @override
  String transportFailed(String detail) =>
      'Transporten mislykkedes: $detail';

  @override
  String get presetStandardName => 'Standardtilstand';

  @override
  String get presetStandardDescription =>
      'En fuldt udstyret kodeagent med filredigering, shell, fil- og '
      'websøgning, færdigheder, planer, mål, underagenter og workflows.';

  @override
  String get presetCodeName => 'PTC-tilstand';

  @override
  String get presetCodeDescription =>
      'Det hele fra Standardtilstanden, med værktøjer eksponeret via Code '
      'Mode SDK, så modellen kan sammensætte flertrinshandlinger i ét '
      'TypeScript-program.';

  @override
  String get presetMinimalName => 'Minimaltilstand';

  @override
  String get presetMinimalDescription =>
      'En kodeagent med kun to værktøjer: vedvarende bash og '
      'str_replace_editor.';

  @override
  String get presetCordisName => 'Skabertilstand';

  @override
  String get presetCordisDescription =>
      'Til at oprette egne agent-presets: det hele fra Standardtilstanden '
      'plus runtime-inspektion, plugin-eksperimenter og vejledning i '
      'preset-forfatterskab.';

  @override
  String get presetErrInvalid =>
      'Kunne ikke indlæse tilstanden på værten (agent-preset-invalid)';

  @override
  String get presetErrLocked =>
      'Sessionen er allerede startet; arbejdstilstanden er låst '
      '(agent-preset-locked)';

  @override
  String get presetErrNotFound =>
      'Tilstanden findes ikke; kataloget kan være ændret '
      '(agent-preset-not-found)';

  @override
  String get presetErrConflict =>
      'Sessionen er bundet til en anden arbejdstilstand '
      '(agent-preset-conflict)';

  @override
  String get presetErrReadOnly =>
      'Denne tilstand understøtter ikke denne handling '
      '(agent-preset-read-only)';

  @override
  String get presetErrBusy =>
      'Sessionen er optaget; prøv igen om lidt (agent-busy)';

  @override
  String get presetErrSessionNotFound =>
      'Sessionen findes ikke eller er slettet (session-not-found)';

  @override
  String get presetSwitchFailedFallback => 'Skiftet mislykkedes';

  @override
  String presetSwitchFailedCode(String code) =>
      'Skiftet mislykkedes ($code)';

  @override
  String get presetStaleMountHint =>
      'Tilstandens kompositionsfil blev ændret, mens værten kørte (ofte en '
      'dsh-opgradering uden genstart); gammel og ny version er i konflikt, '
      'og forsøg hjælper ikke — genstart dsh-værten for at gendanne';

  @override
  String hostUnreachable(String reason) =>
      'Kan ikke nå værten: $reason';

  @override
  String get dirListTimeout =>
      'Timeout ved indlæsning af mappen';

  @override
  String get dirListFailedFallback =>
      'Kunne ikke indlæse mappen';

  @override
  String get dirUnreadableFallback =>
      'Mappen kan ikke læses (ingen adgang eller ikke en mappe)';

  @override
  String get pickerModeBrowse =>
      'Værten bruger sin egen vælger; fjernbrowsing af mapper er ikke tilgængelig';

  @override
  String get pathInvalidFallback => 'Ugyldig sti';

  @override
  String dirListFailedAt(String path, String base) =>
      'Kan ikke læse ”$path”: $base';

  @override
  String get dirExistsFallback =>
      'Der findes allerede en mappe med det navn';

  @override
  String get dirCreateFailedFallback =>
      'Kunne ikke oprette mappen';

  @override
  String get pickerModeOperate =>
      'Værten bruger sin egen vælger; fjernstyring af mapper er ikke tilgængelig';

  @override
  String get folderNameInvalidFallback => 'Ugyldigt mappenavn';

  @override
  String subagentDiagnosticTitle(String reason) =>
      'Diagnose ($reason)';

  @override
  String get subagentNotFound =>
      'Underagenten findes ikke eller er udløbet';

  @override
  String get subagentParentUnavailable =>
      'Overordnet session er utilgængelig; underagenten kan ikke betjenes';

  @override
  String get subagentNotResumable =>
      'Underagenten kan ikke fortsættes (one-shot eller afsluttet)';

  @override
  String get subagentUnauthorized =>
      'Ingen adgang til underagenten';

  @override
  String get subagentDeliveryUnavailable =>
      'Levering af underagentbeskeder er midlertidigt utilgængelig; prøv igen om lidt';

  @override
  String get subagentCatalogDiagnostic =>
      'Underagentkataloget har diagnoseproblemer; nogle rækker er ubrugelige';

  @override
  String opFailedTyped(String type) =>
      'Handlingen mislykkedes ($type)';

  @override
  String requestTimeoutDetail(String detail) =>
      'Anmodningen fik timeout: $detail';

  @override
  String opFailedDetail(String detail) =>
      'Handlingen mislykkedes: $detail';

  @override
  String unreachable(String authority, String detail) =>
      'Kan ikke forbinde til $authority: $detail';

  @override
  String connectionInterrupted(String detail) =>
      'Forbindelsen blev afbrudt: $detail';

  @override
  String tlsHandshakeFailed(String detail) =>
      'TLS-håndtryk mislykkedes: $detail';

  @override
  String get gatewayResponseNotJson =>
      'Gateway-svaret er ikke JSON';

  @override
  String get gatewayMissingToken =>
      'Gateway-svaret mangler en token';

  @override
  String get wrongPassword => 'Forkert adgangskode';

  @override
  String get passwordLoginDisabled =>
      'Adgangskodelogin er deaktiveret på gatewayen; brug parring i stedet';

  @override
  String get tooManyAttempts =>
      'For mange forsøg; prøv igen senere';

  @override
  String gatewayHttpError(int status) =>
      'Gateway-fejl (HTTP $status)';

  @override
  String get gatewayNotJsonObject =>
      'Gateway-svaret er ikke et JSON-objekt';

  @override
  String get pairCodeConflictRetry =>
      'Sammenstød af parringskode; prøv igen';

  @override
  String unknownCommandName(String name) =>
      'Ukendt kommando /$name';

  @override
  String commandDirectoryNotReady(String name) =>
      'Kommandokataloget er ikke klar; nægtede at køre /$name';

  @override
  String commandExecuteFailed(String detail) =>
      'Kommandoen mislykkedes: $detail';

  @override
  String get commandExecuteTimeout =>
      'Kommandoudførelsen fik timeout';

  @override
  String get ratingStale =>
      'Din vurdering er forældet; prøv igen';

  @override
  String noteTooLarge(int maxBytes) =>
      'Bemærkningen er for lang (grænsen er $maxBytes tegn)';

  @override
  String get feedbackReadTimeout =>
      'Timeout ved læsning af feedback';

  @override
  String get ratingSubmitTimeout =>
      'Timeout ved afsendelse af vurderingen';

  @override
  String get ratingWithdrawTimeout =>
      'Timeout ved tilbagetrækning af vurderingen';

  @override
  String imageCountExceeded(int count, int max) =>
      'For mange billeder ($count > $max)';

  @override
  String mediaTypeUnsupported(String mediaType) =>
      'Medietypen understøttes ikke: $mediaType';

  @override
  String imageTooLarge(int bytes, int max) =>
      'Billedet er for stort ($bytes > $max byte)';

  @override
  String pixelsExceeded(int pixels, int max) =>
      'Pixelbudget overskredet ($pixels > $max)';

  @override
  String messageImageBytesExceeded(int total, int max) =>
      'Meddelelsens billeder overskrider den samlede byte-grænse ($total > $max)';
}
