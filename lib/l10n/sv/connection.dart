import 'package:singleman/l10n/sections/connection.dart';

// connection — svenska (sv) implementation (felkoder i parentes behålls oförändrade).
class ConnectionSv implements ConnectionL10n {
  const ConnectionSv();

  @override
  String get cordisAwaitingApproval => 'Väntar på godkännande';

  @override
  String get cordisStarting => 'Startar';

  @override
  String get cordisRunning => 'Kör';

  @override
  String get cordisClientPending => 'Väntar på webbklient';

  @override
  String get cordisStopped => 'Stoppad';

  @override
  String get cordisFailed => 'Misslyckades';

  @override
  String get approvalNotPending =>
      'Godkännandebegäran är inte längre väntande';

  @override
  String get approvalAlreadyResolved =>
      'Godkännandebegäran har redan hanterats';

  @override
  String get pluginMissingFromInventory =>
      'Insticksprogrammet finns inte i listan (det kan ha tagits bort)';

  @override
  String get pluginNoRunnableVersion =>
      'Insticksprogrammet har ingen körbar version';

  @override
  String get malformedActionResponse => 'Oväntat svarsformat';

  @override
  String get noRunningInstance => 'Ingen körande instans';

  @override
  String actionFailedReason(String reason) => 'Misslyckades ($reason)';

  @override
  String get actionFailedFallback => 'Åtgärden misslyckades';

  @override
  String get actionTimedOut => 'Tidsgränsen löpt ut för åtgärden';

  @override
  String get fetchTimedOut => 'Tidsgränsen löpt ut vid hämtning';

  @override
  String transportFailed(String detail) => 'Transporten misslyckades: $detail';

  @override
  String get presetStandardName => 'Standardläge';

  @override
  String get presetStandardDescription =>
      'En funktionsrik kodningsagent med filredigering, shell, fil- och '
      'webbsökning, färdigheter, planer, mål, underagenter och arbetsflöden.';

  @override
  String get presetCodeName => 'PTC-läge';

  @override
  String get presetCodeDescription =>
      'Allt som standardläget erbjuder, med verktyg exponerade via Code Mode '
      'SDK så att modellen kan kombinera flerstegsåtgärder i ett '
      'TypeScript-program.';

  @override
  String get presetMinimalName => 'Minimalistläge';

  @override
  String get presetMinimalDescription =>
      'En kodningsagent med bara två verktyg: beständig bash och '
      'str_replace_editor.';

  @override
  String get presetCordisName => 'Skaparläge';

  @override
  String get presetCordisDescription =>
      'För att skapa egna agentförinställningar: allt som standardläget '
      'erbjuder plus runtime-inspektion, pluginexperiment och vägledning i '
      'förinställningsskapande.';

  @override
  String get presetErrInvalid =>
      'Det gick inte att läsa in läget på värden (agent-preset-invalid)';

  @override
  String get presetErrLocked =>
      'Sessionen har redan börjat; arbetsläget är låst (agent-preset-locked)';

  @override
  String get presetErrNotFound =>
      'Läget finns inte; katalogen kan ha ändrats (agent-preset-not-found)';

  @override
  String get presetErrConflict =>
      'Sessionen är knuten till ett annat arbetsläge (agent-preset-conflict)';

  @override
  String get presetErrReadOnly =>
      'Läget stödjer inte den här åtgärden (agent-preset-read-only)';

  @override
  String get presetErrBusy =>
      'Sessionen är upptagen; försök igen strax (agent-busy)';

  @override
  String get presetErrSessionNotFound =>
      'Sessionen finns inte eller är borttagen (session-not-found)';

  @override
  String get presetSwitchFailedFallback => 'Växlingen misslyckades';

  @override
  String presetSwitchFailedCode(String code) =>
      'Växlingen misslyckades ($code)';

  @override
  String get presetStaleMountHint =>
      'Lägets kompositionsfil ändrades medan värden körde (ofta en '
      'dsh-uppdatering utan omstart); gamla och nya versioner står i konflikt '
      'och försök hjälper inte — starta om dsh-värden för att återställa';

  @override
  String hostUnreachable(String reason) => 'Kan inte nå värden: $reason';

  @override
  String get dirListTimeout => 'Tidsgränsen löpt ut när katalogen lästes in';

  @override
  String get dirListFailedFallback => 'Kunde inte läsa in katalogen';

  @override
  String get dirUnreadableFallback =>
      'Katalogen är oläsbar (ingen behörighet eller ingen mapp)';

  @override
  String get pickerModeBrowse =>
      'Värden använder sin egen filväljare; fjärrbläddring i kataloger är inte tillgänglig';

  @override
  String get pathInvalidFallback => 'Ogiltig sökväg';

  @override
  String dirListFailedAt(String path, String base) =>
      'Kan inte läsa ”$path”: $base';

  @override
  String get dirExistsFallback => 'Det finns redan en mapp med det namnet';

  @override
  String get dirCreateFailedFallback => 'Kunde inte skapa mappen';

  @override
  String get pickerModeOperate =>
      'Värden använder sin egen filväljare; fjärråtgärder på katalogen är inte tillgängliga';

  @override
  String get folderNameInvalidFallback => 'Ogiltigt mappnamn';

  @override
  String subagentDiagnosticTitle(String reason) => 'Diagnostik ($reason)';

  @override
  String get subagentNotFound => 'Underagenten finns inte eller har upphört';

  @override
  String get subagentParentUnavailable =>
      'Föräldrasessionen är inte tillgänglig; underagenten kan inte hanteras';

  @override
  String get subagentNotResumable =>
      'Underagenten kan inte fortsätta (engångskörning eller avslutad)';

  @override
  String get subagentUnauthorized => 'Ingen åtkomst till underagenten';

  @override
  String get subagentDeliveryUnavailable =>
      'Underagentens meddelandeleverans är tillfälligt otillgänglig; försök igen strax';

  @override
  String get subagentCatalogDiagnostic =>
      'Underagentkatalogen har diagnostikproblem; vissa rader är oanvändbara';

  @override
  String opFailedTyped(String type) => 'Åtgärden misslyckades ($type)';

  @override
  String requestTimeoutDetail(String detail) =>
      'Tidsgränsen löpt ut för begäran: $detail';

  @override
  String opFailedDetail(String detail) => 'Åtgärden misslyckades: $detail';

  @override
  String unreachable(String authority, String detail) =>
      'Kan inte ansluta till $authority: $detail';

  @override
  String connectionInterrupted(String detail) =>
      'Anslutningen avbröts: $detail';

  @override
  String tlsHandshakeFailed(String detail) =>
      'TLS-handskakningen misslyckades: $detail';

  @override
  String get gatewayResponseNotJson => 'Gateway-svaret är inte JSON';

  @override
  String get gatewayMissingToken => 'Gateway-svaret saknar token';

  @override
  String get wrongPassword => 'Felaktigt lösenord';

  @override
  String get passwordLoginDisabled =>
      'Lösenordsinloggning är avstängd på gatewayen; använd parkoppling i stället';

  @override
  String get tooManyAttempts => 'För många försök; försök igen senare';

  @override
  String gatewayHttpError(int status) => 'Gateway-fel (HTTP $status)';

  @override
  String get gatewayNotJsonObject => 'Gateway-svaret är inte ett JSON-objekt';

  @override
  String get pairCodeConflictRetry =>
      'Kollision på parkopplingskoden; försök igen';

  @override
  String unknownCommandName(String name) => 'Okänt kommando /$name';

  @override
  String commandDirectoryNotReady(String name) =>
      'Kommandokatalogen är inte redo; vägrade köra /$name';

  @override
  String commandExecuteFailed(String detail) =>
      'Kommandot misslyckades: $detail';

  @override
  String get commandExecuteTimeout =>
      'Tidsgränsen för kommandokörningen löpt ut';

  @override
  String get ratingStale => 'Ditt betyg är inaktuellt; försök igen';

  @override
  String noteTooLarge(int maxBytes) =>
      'Anteckningen är för lång (gränsen är $maxBytes tecken)';

  @override
  String get feedbackReadTimeout =>
      'Tidsgränsen löpt ut vid läsning av feedback';

  @override
  String get ratingSubmitTimeout =>
      'Tidsgränsen löpt ut när betyget skulle skickas';

  @override
  String get ratingWithdrawTimeout =>
      'Tidsgränsen löpt ut när betyget skulle återkallas';

  @override
  String imageCountExceeded(int count, int max) =>
      'För många bilder ($count > $max)';

  @override
  String mediaTypeUnsupported(String mediaType) =>
      'Medietypen stöds inte: $mediaType';

  @override
  String imageTooLarge(int bytes, int max) =>
      'Bilden är för stor ($bytes > $max byte)';

  @override
  String pixelsExceeded(int pixels, int max) =>
      'Pixelbudgeten överskriden ($pixels > $max)';

  @override
  String messageImageBytesExceeded(int total, int max) =>
      'Meddelandets bilder överskrider den totala bytegränsen ($total > $max)';
}
