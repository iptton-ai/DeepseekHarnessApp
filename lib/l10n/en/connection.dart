import 'package:singleman/l10n/sections/connection.dart';

// connection 命名空间 en 实现(错误码括号保留,便于对照协议排查)。
class ConnectionEn implements ConnectionL10n {
  const ConnectionEn();

  @override
  String get cordisAwaitingApproval => 'Pending approval';

  @override
  String get cordisStarting => 'Starting';

  @override
  String get cordisRunning => 'Running';

  @override
  String get cordisClientPending => 'Waiting for web client';

  @override
  String get cordisStopped => 'Stopped';

  @override
  String get cordisFailed => 'Failed';

  @override
  String get approvalNotPending =>
      'That approval request is no longer pending';

  @override
  String get approvalAlreadyResolved =>
      'That approval request was already handled';

  @override
  String get pluginMissingFromInventory =>
      'Plugin is not in the inventory (it may have been deleted)';

  @override
  String get pluginNoRunnableVersion =>
      'This plugin has no runnable version';

  @override
  String get malformedActionResponse => 'Unexpected response format';

  @override
  String get noRunningInstance => 'No running instance';

  @override
  String actionFailedReason(String reason) => 'Failed ($reason)';

  @override
  String get actionFailedFallback => 'Action failed';

  @override
  String get actionTimedOut => 'Action timed out';

  @override
  String get fetchTimedOut => 'Fetch timed out';

  @override
  String transportFailed(String detail) => 'Transport failed: $detail';

  @override
  String get presetStandardName => 'Standard mode';

  @override
  String get presetStandardDescription =>
      'A full-featured coding Agent with file editing, shell, file and web '
      'retrieval, Skills, plan, goal, subagents, and workflows.';

  @override
  String get presetCodeName => 'PTC mode';

  @override
  String get presetCodeDescription =>
      'Everything in Standard mode, with tools surfaced through the Code Mode '
      'SDK so the model composes multi-step operations in one TypeScript '
      'program.';

  @override
  String get presetMinimalName => 'Minimal mode';

  @override
  String get presetMinimalDescription =>
      'A dual-tool coding Agent providing only persistent bash and '
      'str_replace_editor.';

  @override
  String get presetCordisName => 'Creator mode';

  @override
  String get presetCordisDescription =>
      'For creating custom agent presets: everything in Standard mode plus '
      'runtime inspection, plugin experiments, and preset authoring guidance.';

  @override
  String get presetErrInvalid =>
      'Failed to load this mode on the host (agent-preset-invalid)';

  @override
  String get presetErrLocked =>
      'Session already started; the work mode is locked (agent-preset-locked)';

  @override
  String get presetErrNotFound =>
      'This mode does not exist; the catalog may have changed '
      '(agent-preset-not-found)';

  @override
  String get presetErrConflict =>
      'Session is bound to a different work mode (agent-preset-conflict)';

  @override
  String get presetErrReadOnly =>
      'This mode does not support this operation (agent-preset-read-only)';

  @override
  String get presetErrBusy => 'Session is busy; try again shortly (agent-busy)';

  @override
  String get presetErrSessionNotFound =>
      'Session not found or deleted (session-not-found)';

  @override
  String get presetSwitchFailedFallback => 'Switch failed';

  @override
  String presetSwitchFailedCode(String code) => 'Switch failed ($code)';

  @override
  String get presetStaleMountHint =>
      'The composition file of this mode changed while the host was running '
      '(often a dsh upgrade without restart); old and new versions conflict '
      'and retrying cannot help — restart the dsh host to recover';

  @override
  String hostUnreachable(String reason) => 'Cannot reach the host: $reason';

  @override
  String get dirListTimeout => 'Timed out loading the directory';

  @override
  String get dirListFailedFallback => 'Failed to load directory';

  @override
  String get dirUnreadableFallback =>
      'This directory is unreadable (no permission or not a folder)';

  @override
  String get pickerModeBrowse =>
      'Host uses its native picker; remote directory browsing is unavailable';

  @override
  String get pathInvalidFallback => 'Invalid path';

  @override
  String dirListFailedAt(String path, String base) =>
      'Cannot read "$path": $base';

  @override
  String get dirExistsFallback => 'A folder with that name already exists';

  @override
  String get dirCreateFailedFallback => 'Failed to create folder';

  @override
  String get pickerModeOperate =>
      'Host uses its native picker; remote directory operations are unavailable';

  @override
  String get folderNameInvalidFallback => 'Invalid folder name';

  @override
  String subagentDiagnosticTitle(String reason) => 'Diagnostic ($reason)';

  @override
  String get subagentNotFound => 'Subagent does not exist or has expired';

  @override
  String get subagentParentUnavailable =>
      'Parent session is unavailable; cannot operate on this subagent';

  @override
  String get subagentNotResumable =>
      'This subagent cannot be resumed (one-shot or already finished)';

  @override
  String get subagentUnauthorized => 'No access to this subagent';

  @override
  String get subagentDeliveryUnavailable =>
      'Subagent message delivery is temporarily unavailable; try again shortly';

  @override
  String get subagentCatalogDiagnostic =>
      'The subagent catalog has diagnostic issues; some rows are unusable';

  @override
  String opFailedTyped(String type) => 'Operation failed ($type)';

  @override
  String requestTimeoutDetail(String detail) => 'Request timed out: $detail';

  @override
  String opFailedDetail(String detail) => 'Operation failed: $detail';

  @override
  String unreachable(String authority, String detail) =>
      'Cannot connect to $authority: $detail';

  @override
  String connectionInterrupted(String detail) =>
      'Connection interrupted: $detail';

  @override
  String tlsHandshakeFailed(String detail) => 'TLS handshake failed: $detail';

  @override
  String get gatewayResponseNotJson => 'Gateway response is not JSON';

  @override
  String get gatewayMissingToken => 'Gateway response is missing a token';

  @override
  String get wrongPassword => 'Incorrect password';

  @override
  String get passwordLoginDisabled =>
      'Password login is disabled on this gateway; use pairing instead';

  @override
  String get tooManyAttempts => 'Too many attempts; try again later';

  @override
  String gatewayHttpError(int status) => 'Gateway error (HTTP $status)';

  @override
  String get gatewayNotJsonObject =>
      'Gateway response is not a JSON object';

  @override
  String get pairCodeConflictRetry =>
      'Pairing code collision; please retry';

  @override
  String unknownCommandName(String name) => 'Unknown command /$name';

  @override
  String commandDirectoryNotReady(String name) =>
      'Command catalog not ready; refused to run /$name';

  @override
  String commandExecuteFailed(String detail) =>
      'Command execution failed: $detail';

  @override
  String get commandExecuteTimeout => 'Command execution timed out';

  @override
  String get ratingStale => 'Your rating is stale; please retry';

  @override
  String noteTooLarge(int maxBytes) =>
      'Note too long (limit is $maxBytes characters)';

  @override
  String get feedbackReadTimeout => 'Timed out reading feedback';

  @override
  String get ratingSubmitTimeout => 'Timed out submitting the rating';

  @override
  String get ratingWithdrawTimeout => 'Timed out withdrawing the rating';

  @override
  String imageCountExceeded(int count, int max) =>
      'Too many images ($count > $max)';

  @override
  String mediaTypeUnsupported(String mediaType) =>
      'Unsupported media type: $mediaType';

  @override
  String imageTooLarge(int bytes, int max) =>
      'Image too large ($bytes > $max bytes)';

  @override
  String pixelsExceeded(int pixels, int max) =>
      'Pixel budget exceeded ($pixels > $max)';

  @override
  String messageImageBytesExceeded(int total, int max) =>
      'Message images exceed total byte limit ($total > $max)';
}
