import 'package:singleman/l10n/sections/connection.dart';

// connection 命名空间 de 语言实现(错误码括号保留,便于对照协议排查)。
class ConnectionDe implements ConnectionL10n {
  const ConnectionDe();

  @override
  String get cordisAwaitingApproval => 'Wartet auf Genehmigung';

  @override
  String get cordisStarting => 'Wird gestartet';

  @override
  String get cordisRunning => 'Läuft';

  @override
  String get cordisClientPending => 'Wartet auf Web-Client';

  @override
  String get cordisStopped => 'Gestoppt';

  @override
  String get cordisFailed => 'Fehlgeschlagen';

  @override
  String get approvalNotPending =>
      'Diese Genehmigungsanfrage ist nicht mehr ausstehend';

  @override
  String get approvalAlreadyResolved =>
      'Diese Genehmigungsanfrage wurde bereits bearbeitet';

  @override
  String get pluginMissingFromInventory =>
      'Plugin ist nicht im Inventar (möglicherweise gelöscht)';

  @override
  String get pluginNoRunnableVersion =>
      'Dieses Plugin hat keine ausführbare Version';

  @override
  String get malformedActionResponse =>
      'Unerwartetes Antwortformat';

  @override
  String get noRunningInstance => 'Keine laufende Instanz';

  @override
  String actionFailedReason(String reason) => 'Fehlgeschlagen ($reason)';

  @override
  String get actionFailedFallback => 'Aktion fehlgeschlagen';

  @override
  String get actionTimedOut => 'Zeitüberschreitung bei der Aktion';

  @override
  String get fetchTimedOut =>
      'Zeitüberschreitung beim Abrufen';

  @override
  String transportFailed(String detail) =>
      'Übertragung fehlgeschlagen: $detail';

  @override
  String get presetStandardName => 'Standardmodus';

  @override
  String get presetStandardDescription =>
      'Vollwertiger Coding-Agent mit Dateibearbeitung, Shell, Datei- und '
          'Websuche, Skills, Planung, Zielen, Subagenten und Workflows.';

  @override
  String get presetCodeName => 'PTC-Modus';

  @override
  String get presetCodeDescription =>
      'Alle Fähigkeiten des Standardmodus, wobei die Werkzeuge über das Code '
          'Mode SDK bereitgestellt werden, damit das Modell mehrstufige Abläufe '
          'in einem einzigen TypeScript-Programm kombinieren kann.';

  @override
  String get presetMinimalName => 'Minimalmodus';

  @override
  String get presetMinimalDescription =>
      'Coding-Agent mit nur zwei Werkzeugen: persistentem Bash und '
          'str_replace_editor.';

  @override
  String get presetCordisName => 'Creator-Modus';

  @override
  String get presetCordisDescription =>
      'Für das Erstellen eigener Agent-Presets gedacht, mit allen Fähigkeiten '
          'des Standardmodus plus Laufzeitinspektion, Plugin-Experimenten und '
          'Anleitung zum Schreiben von Presets.';

  @override
  String get presetErrInvalid =>
      'Dieser Modus ließ sich auf dem Host nicht laden (agent-preset-invalid)';

  @override
  String get presetErrLocked =>
      'Sitzung bereits gestartet; der Arbeitsmodus ist festgelegt '
          '(agent-preset-locked)';

  @override
  String get presetErrNotFound =>
      'Dieser Modus existiert nicht; der Katalog hat sich möglicherweise '
          'geändert (agent-preset-not-found)';

  @override
  String get presetErrConflict =>
      'Die Sitzung ist an einen anderen Arbeitsmodus gebunden '
          '(agent-preset-conflict)';

  @override
  String get presetErrReadOnly =>
      'Dieser Modus unterstützt diese Operation nicht '
          '(agent-preset-read-only)';

  @override
  String get presetErrBusy =>
      'Die Sitzung ist beschäftigt; bitte gleich erneut versuchen '
          '(agent-busy)';

  @override
  String get presetErrSessionNotFound =>
      'Sitzung nicht gefunden oder gelöscht (session-not-found)';

  @override
  String get presetSwitchFailedFallback => 'Wechsel fehlgeschlagen';

  @override
  String presetSwitchFailedCode(String code) =>
      'Wechsel fehlgeschlagen ($code)';

  @override
  String get presetStaleMountHint =>
      'Die Kompositionsdatei dieses Modus wurde bei laufendem Host geändert '
          '(häufig nach einem dsh-Upgrade ohne Neustart); alte und neue Version '
          'widersprechen sich, und erneute Versuche bleiben erfolglos — der '
          'dsh-Host muss neu gestartet werden';

  @override
  String hostUnreachable(String reason) =>
      'Host nicht erreichbar: $reason';

  @override
  String get dirListTimeout =>
      'Zeitüberschreitung beim Laden des Verzeichnisses';

  @override
  String get dirListFailedFallback =>
      'Verzeichnis konnte nicht geladen werden';

  @override
  String get dirUnreadableFallback =>
      'Dieses Verzeichnis ist nicht lesbar (keine Berechtigung oder kein Ordner)';

  @override
  String get pickerModeBrowse =>
      'Der Host nutzt seinen nativen Auswahldialog; entferntes Durchsuchen von '
          'Verzeichnissen ist nicht möglich';

  @override
  String get pathInvalidFallback => 'Ungültiger Pfad';

  @override
  String dirListFailedAt(String path, String base) =>
      '„$path“ konnte nicht gelesen werden: $base';

  @override
  String get dirExistsFallback =>
      'Ein Ordner mit diesem Namen existiert bereits';

  @override
  String get dirCreateFailedFallback =>
      'Ordner konnte nicht erstellt werden';

  @override
  String get pickerModeOperate =>
      'Der Host nutzt seinen nativen Auswahldialog; entfernte '
          'Verzeichnisoperationen sind nicht möglich';

  @override
  String get folderNameInvalidFallback => 'Ungültiger Ordnername';

  @override
  String subagentDiagnosticTitle(String reason) =>
      'Diagnose ($reason)';

  @override
  String get subagentNotFound =>
      'Subagent existiert nicht oder ist abgelaufen';

  @override
  String get subagentParentUnavailable =>
      'Übergeordnete Sitzung nicht verfügbar; dieser Subagent lässt sich '
          'nicht bedienen';

  @override
  String get subagentNotResumable =>
      'Dieser Subagent kann nicht fortgeführt werden (einmalig oder bereits '
          'beendet)';

  @override
  String get subagentUnauthorized =>
      'Kein Zugriff auf diesen Subagenten';

  @override
  String get subagentDeliveryUnavailable =>
      'Nachrichtenzustellung an Subagenten ist vorübergehend nicht möglich; '
          'bitte gleich erneut versuchen';

  @override
  String get subagentCatalogDiagnostic =>
      'Der Subagent-Katalog hat Diagnoseprobleme; einige Einträge sind '
          'unbrauchbar';

  @override
  String opFailedTyped(String type) =>
      'Operation fehlgeschlagen ($type)';

  @override
  String requestTimeoutDetail(String detail) =>
      'Zeitüberschreitung bei der Anfrage: $detail';

  @override
  String opFailedDetail(String detail) =>
      'Operation fehlgeschlagen: $detail';

  @override
  String unreachable(String authority, String detail) =>
      'Verbindung zu $authority nicht möglich: $detail';

  @override
  String connectionInterrupted(String detail) =>
      'Verbindung unterbrochen: $detail';

  @override
  String tlsHandshakeFailed(String detail) =>
      'TLS-Handshake fehlgeschlagen: $detail';

  @override
  String get gatewayResponseNotJson =>
      'Die Gateway-Antwort ist kein JSON';

  @override
  String get gatewayMissingToken =>
      'In der Gateway-Antwort fehlt ein Token';

  @override
  String get wrongPassword => 'Falsches Passwort';

  @override
  String get passwordLoginDisabled =>
      'Passwort-Login ist an diesem Gateway deaktiviert; bitte Kopplung '
          'verwenden';

  @override
  String get tooManyAttempts =>
      'Zu viele Versuche; bitte später erneut versuchen';

  @override
  String gatewayHttpError(int status) =>
      'Gateway-Fehler (HTTP $status)';

  @override
  String get gatewayNotJsonObject =>
      'Die Gateway-Antwort ist kein JSON-Objekt';

  @override
  String get pairCodeConflictRetry =>
      'Konflikt beim Erzeugen des Kopplungscodes; bitte erneut versuchen';

  @override
  String unknownCommandName(String name) =>
      'Unbekannter Befehl /$name';

  @override
  String commandDirectoryNotReady(String name) =>
      'Befehlskatalog noch nicht bereit; /$name wird nicht ausgeführt';

  @override
  String commandExecuteFailed(String detail) =>
      'Befehlsausführung fehlgeschlagen: $detail';

  @override
  String get commandExecuteTimeout =>
      'Zeitüberschreitung bei der Befehlsausführung';

  @override
  String get ratingStale =>
      'Bewertung ist veraltet; bitte erneut versuchen';

  @override
  String noteTooLarge(int maxBytes) =>
      'Notiz zu lang (Limit $maxBytes Zeichen)';

  @override
  String get feedbackReadTimeout =>
      'Zeitüberschreitung beim Lesen des Feedbacks';

  @override
  String get ratingSubmitTimeout =>
      'Zeitüberschreitung beim Senden der Bewertung';

  @override
  String get ratingWithdrawTimeout =>
      'Zeitüberschreitung beim Zurücknehmen der Bewertung';

  @override
  String imageCountExceeded(int count, int max) =>
      'Zu viele Bilder ($count > $max)';

  @override
  String mediaTypeUnsupported(String mediaType) =>
      'Nicht unterstützter Medientyp: $mediaType';

  @override
  String imageTooLarge(int bytes, int max) =>
      'Bild zu groß ($bytes > $max Bytes)';

  @override
  String pixelsExceeded(int pixels, int max) =>
      'Pixel-Budget überschritten ($pixels > $max)';

  @override
  String messageImageBytesExceeded(int total, int max) =>
      'Gesamtgröße der Nachrichtbilder überschritten ($total > $max)';
}
