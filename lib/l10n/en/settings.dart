import 'package:singleman/l10n/sections/settings.dart';

// settings 命名空间 en 实现(协议词 provider/model-unavailable/danger-full-access
// 与命令样例原样保留;复数走简单分支,不引 ICU)。
class SettingsEn implements SettingsL10n {
  const SettingsEn();

  @override
  String get language => 'Language';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get refreshing => 'Refreshing…';

  @override
  String get refreshTooltip => 'Refresh';

  @override
  String get sectionSession => 'Session';

  @override
  String get sectionConnection => 'Connection';

  @override
  String get sectionAppearance => 'Appearance';

  @override
  String get sectionProviders => 'Model providers';

  @override
  String get sectionGeneral => 'General';

  @override
  String get noProviders => 'No providers available';

  @override
  String reloadFailed(String detail) => 'Failed to refresh: $detail';

  @override
  String operationFailed(String detail) => 'Operation failed: $detail';

  @override
  String get conflictReloaded =>
      'Configuration changed elsewhere; reloaded the latest version';

  @override
  String get pickModel => 'Model selection';

  @override
  String get pickModelSubtitle =>
      'Choose the model and reasoning effort for the current session';

  @override
  String get startPairing => 'Start pairing';

  @override
  String get startPairingSubtitle =>
      'Generate a pairing code to pair with a computer running DSH';

  @override
  String get addHost => 'Add host (pair)';

  @override
  String get addHostSubtitle =>
      'Generate a pairing code to pair with another computer running DSH';

  @override
  String get deviceNameTitle => 'Device name';

  @override
  String deviceNameWithValue(String value) => 'Device name · $value';

  @override
  String get deviceNameSubtitle => 'Shown to the computer during pairing';

  @override
  String get connected => 'Connected';

  @override
  String connectedWith(String machine) => 'Connected · $machine';

  @override
  String get connectedSessionsAvailable => 'Connected · sessions available';

  @override
  String get disconnected => 'Not connected';

  @override
  String disconnectedWith(String machine) => '$machine · disconnected';

  @override
  String get reconnectingLost => 'Connection lost, reconnecting automatically';

  @override
  String get dshOnline => 'DSH service online, sessions available';

  @override
  String get tapToSwitchHost => 'Tap to switch to this host';

  @override
  String get reconnect => 'Reconnect';

  @override
  String get removeHost => 'Remove host';

  @override
  String removeHostActiveBody(String name) =>
      'This will remove the pairing credentials for "$name"; '
      'the current connection will switch to another paired host. '
      'This action cannot be undone.';

  @override
  String removeHostInactiveBody(String name) =>
      'This will remove the pairing credentials for "$name". '
      'This action cannot be undone.';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get routableBadge => 'Routable';

  @override
  String get notConfigured => 'Not configured';

  @override
  String get customBadge => 'Custom';

  @override
  String get defaultPermissionPreset => 'Default permission preset';

  @override
  String permissionUpdatedTo(String preset) =>
      'Default permission preset updated to $preset';

  @override
  String get notSet => 'Not set';

  @override
  String get dangerConfirmTitle => 'Risk confirmation: full access';

  @override
  String get dangerConfirmBody =>
      'Full access (danger-full-access) grants tools unrestricted file system '
      'and command execution permissions, affecting all sessions created '
      'afterwards. Confirm that you understand and accept this risk.';

  @override
  String get dangerConfirmAccept => 'I understand the risk, continue';

  @override
  String get apiKeyRequired => 'Enter an API key';

  @override
  String get credentialRefMissing =>
      'This provider has no associated credential reference; the key cannot be written';

  @override
  String get keySaved => 'Key saved';

  @override
  String get invalidBaseUrl => 'Enter a valid HTTP or HTTPS URL';

  @override
  String get baseUrlSaved => 'Base URL saved';

  @override
  String get modelsUpdated => 'Model list updated';

  @override
  String get deleteProvider => 'Delete provider';

  @override
  String deleteProviderBody(String name, String? credentialRef) {
    final refNote = credentialRef != null
        ? ', and clear its credential ref $credentialRef'
        : '';
    return 'This will delete the configuration of "$name"$refNote. '
        'This action cannot be undone.';
  }

  @override
  String get deleted => 'Deleted';

  @override
  String get apiKeyLabel => 'API key';

  @override
  String get configuredBadge => 'Configured';

  @override
  String get apiKeyHint =>
      'Enter a key to override (write-only, never shown in clear)';

  @override
  String get showKeyTooltip => 'Show key';

  @override
  String get hideKeyTooltip => 'Hide key';

  @override
  String get saving => 'Saving…';

  @override
  String get saveKey => 'Save key';

  @override
  String get baseUrlLabel => 'Base URL';

  @override
  String get saveBaseUrl => 'Save Base URL';

  @override
  String get modelsLabel => 'Models';

  @override
  String get noModels => 'No models yet';

  @override
  String get discovering => 'Fetching…';

  @override
  String get discoverModelsAction => 'Fetch available models';

  @override
  String discoverFailed(String detail) => 'Fetch failed: $detail';

  @override
  String get discoveredEmpty =>
      'Request succeeded, but no usable models were found';

  @override
  String get availableModelsLabel => 'Available models (check, then apply)';

  @override
  String get applying => 'Applying…';

  @override
  String get applySelectedModels => 'Apply selected models';

  @override
  String get deleting => 'Deleting…';

  @override
  String get providerKeyConfigured => 'Key configured';

  @override
  String get credentialsMissing => 'Credential missing';

  @override
  String get credentialsNoRef => 'No credential reference';

  @override
  String get semanticCredentialsConfigured => 'Credential configured';

  @override
  String get semanticCredentialsNone => 'No credential configured';

  @override
  String get readOnlyNotice =>
      'The current configuration is read-only; you can view it but cannot save or delete.';

  @override
  String get privilegeNote =>
      'Provider and general settings are only available on desktop-same-machine '
      '(loopback) or authenticated remote connections';

  @override
  String get retry => 'Retry';

  @override
  String get connectHostTitle => 'Connect to DSH host';

  @override
  String get connectLanHelper =>
      'LAN hosts require dsh web --host <IP> --trusted-host <authority>';

  @override
  String get connectAction => 'Connect';

  @override
  String get privilegeHiddenNote =>
      'This feature is only available on desktop-same-machine (loopback) connections';

  @override
  String loadFailed(String error) => 'Failed to load: $error';

  @override
  String get unroutableWarning =>
      'The current provider is not routable: sends will return model-unavailable';

  @override
  String get reasoningEffortLabel => 'Reasoning effort';

  @override
  String get selectModel => 'Choose model';

  @override
  String get apply => 'Apply';

  @override
  String get deviceNameInvalid =>
      'Name cannot be empty or "localhost" (1-32 characters)';

  @override
  String get deviceNameFieldLabel => 'Device name';

  @override
  String get deviceNameHint => 'e.g. iPhone-Study or Android-Pixel8';

  @override
  String get save => 'Save';

  @override
  String get themeSaveFailedRestored =>
      'Failed to save the theme; restored your previous choice';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String themeSegmentSemantics(String label) => '$label theme';

  @override
  String get welcomeEyebrow => 'Your AI workbench';

  @override
  String get welcomeTitle => 'Welcome to DshAPP';

  @override
  String get welcomeBody =>
      'DshAPP is the Flutter client for the dsh desktop GUI, in desktop and '
      'mobile form factors. Desktop offers the full workspace and settings '
      'capabilities; mobile is touch-optimized with everyday actions one '
      'tap away — both share the same sessions and configuration.';

  @override
  List<String> get welcomeTags => [
    'Desktop + mobile',
    'Session sync',
    'Touch optimized',
  ];

  @override
  String get connectStepEyebrow => 'Connections, clear and controlled';

  @override
  String get connectStepTitle => 'Connection modes';

  @override
  String get connectStepBody =>
      'Loopback or authenticated remote connections unlock full settings, '
      'credential and model configuration. Unauthenticated LAN connections '
      'keep core chat, approval and queue capabilities; privileged panels '
      'hide automatically. Make sure you trust the host before connecting.';

  @override
  List<String> get connectStepTags => [
    'Loopback · full features',
    'Auth remote · full features',
    'LAN · core features',
  ];

  @override
  String get readyEyebrow => 'All set';

  @override
  String get readyTitle => 'Get started';

  @override
  String get readyBody =>
      'Create or pick a session to start chatting; switch workspaces from the '
      'sidebar, and reach Settings anytime at the bottom of the sidebar to '
      'adjust appearance, connection and models. Enjoy!';

  @override
  List<String> get readyTags => [
    'Pick a session',
    'Switch workspace',
    'Adjust anytime',
  ];

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingFinish => 'Done';

  @override
  String get attentionTitle => 'Needs your attention';

  @override
  String get attentionEmpty => 'Nothing pending';

  @override
  String get attendLater => 'Later';

  @override
  String get awaitingApprovalAndAnswer => 'Waiting for approval and answer';

  @override
  String get awaitingApproval => 'Waiting for approval';

  @override
  String get awaitingAnswer => 'Waiting for answer';

  @override
  String get todoPanelTitle => 'Tasks';

  @override
  String todoDone(int n) => '$n completed';

  @override
  String todoInProgress(int n) => '$n in progress';

  @override
  String todoPending(int n) => '$n pending';

  @override
  String get todoSummaryEmpty => '0 items';

  @override
  String statsTurnsSteps(int turns, int steps) =>
      '${_count(turns, 'turn')} · ${_count(steps, 'step')}';

  @override
  String statsLlmDuration(String duration) => 'LLM $duration';

  @override
  String statsToolDuration(String duration) => 'Tools $duration';

  @override
  String statsTtftMean(String duration) => 'TTFT avg $duration';

  @override
  String statsCacheHit(int percent) => 'cache hit $percent%';

  @override
  String statsTokensIO(String input, String output) =>
      'in $input · out $output';

  @override
  String get chooseDirectory => 'Choose directory';

  @override
  String get closeTooltip => 'Close';

  @override
  String get homeCrumb => 'Home';

  @override
  String get showHiddenEntries => 'Show hidden items';

  @override
  String get folderNameHint => 'New folder name';

  @override
  String get createFolder => 'Create';

  @override
  String get chooseThisDirectory => 'Use this directory';

  @override
  String get directoryEmpty => 'This directory is empty';

  /// `1 turn` / `3 turns` 简单复数。
  static String _count(int n, String unit) =>
      n == 1 ? '$n $unit' : '$n ${unit}s';
  // ---- 消息多选 ----
  @override
  String get selectAuxiliaryTitle => 'Include thinking and tools';
  @override
  String get selectAuxiliarySubtitle =>
      'When on, selections can include thinking process and tool call text';

  // ---- transcript view (work details) ----
  @override
  String get transcriptViewTitle => 'Work details';

  @override
  String get transcriptViewSubtitle =>
      'Choose how much detail to show for tool calls';

  @override
  String get transcriptModeCompact => 'Compact';

  @override
  String get transcriptModeStandard => 'Standard';

  @override
  String get transcriptModeDetailed => 'Detailed';

  @override
  String get transcriptModeVerbose => 'Verbose';
}
