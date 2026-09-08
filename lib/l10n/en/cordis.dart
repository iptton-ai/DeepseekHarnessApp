import 'package:singleman/l10n/sections/cordis.dart';

// 抽取批次填充:cordis 命名空间 en 实现(术语对齐 dsh web ui-subagent /
// ui-commands / ui-cordis 词表:one-shot、continuable、subagents running)。
class CordisEn implements CordisL10n {
  const CordisEn();

  @override
  String get pluginsTitle => 'Plugins';

  @override
  String runningCountShort(int count) => '$count running';

  @override
  String get pendingApprovalChip => 'Pending approval';

  @override
  String get approvalRunAction => 'Run';

  @override
  String get approvalUpdateAction => 'Update';

  @override
  String approvalLine(String pluginId, String action) =>
      '$pluginId · $action awaiting your approval';

  @override
  String get declineAction => 'Decline';

  @override
  String get trustAndApprove => 'Trust and approve';

  @override
  String get approveAction => 'Approve';

  @override
  String headerCounts(int approvals, int running) =>
      '$approvals pending · $running running';

  @override
  String get refreshTooltip => 'Refresh';

  @override
  String get fetchFailedFallback => 'Failed to fetch';

  @override
  String get sectionThisSession => 'This session';

  @override
  String get sectionOtherSessions => 'Other sessions';

  @override
  String get sectionAllPlugins => 'All plugins';

  @override
  String sessionOwnerLine(String shortId) => 'Session $shortId';

  @override
  String get emptyInventory => 'No dynamic plugins on this host';

  @override
  String get runAction => 'Run';

  @override
  String get updateAction => 'Update';

  @override
  String get stopAction => 'Stop';

  @override
  String get removePluginTitle => 'Remove plugin';

  @override
  String removePluginBody(String pluginId, int versionCount) =>
      'Removes $pluginId and all $versionCount of its versions. This cannot be undone.';

  @override
  String get removeAction => 'Remove';

  @override
  String get cancelAction => 'Cancel';

  @override
  String approvalToast(String name) =>
      'Plugin "$name" is requesting approval';

  @override
  String get viewAction => 'View';

  @override
  String subagentsTotal(int count) => '$count subagents';

  @override
  String subagentsRunning(int count, int running) =>
      '$count subagents, $running running';

  @override
  String get catalogTitle => 'Subagents';

  @override
  String get parentUnavailableBanner =>
      'Parent session has ended; subagents are read-only and cannot continue';

  @override
  String get refreshFailedNote =>
      'Catalog refresh failed — showing the last known content below';

  @override
  String get loadingSubagentsRow => 'Loading subagents…';

  @override
  String get emptySubagentsRow => 'No subagents';

  @override
  String diagnosticLine(Object reason) => 'Diagnostic ($reason)';

  @override
  String get diagnosticUnavailableSubtitle => 'This subagent is unavailable';

  @override
  String get modeContinuable => 'Continuable';

  @override
  String get modeOneShot => 'One-shot';

  @override
  String get statusRunning => 'Running';

  @override
  String get collapseBranchTooltip => 'Collapse';

  @override
  String get expandBranchTooltip => 'Expand children';

  @override
  String get sentToast => 'Sent';

  @override
  String get interruptRequestedToast => 'Interrupt requested';

  @override
  String get loadOlderButton => 'Load earlier';

  @override
  String partialEventsError(String error) =>
      'Some events not loaded: $error';

  @override
  String get noEventsYet => 'This subagent has no events yet';

  @override
  String get viewRawEventsButton => 'View raw events';

  @override
  String get rawEventsTitle => 'Raw events';

  @override
  String get closeTooltip => 'Close';

  @override
  String get emptyEventText => '(no text content)';

  @override
  String truncatedEventText(int total) =>
      '…(truncated; $total characters in total)';

  @override
  String get roleUser => 'User';

  @override
  String get roleAssistant => 'Assistant';

  @override
  String get retryAction => 'Retry';

  @override
  String get composerRunningDisabled =>
      'Subagent is running — input is disabled';

  @override
  String get interruptingLabel => 'Interrupting…';

  @override
  String get oneShotEndedNote =>
      'A one-shot execution record. It has ended and cannot continue';

  @override
  String get parentGoneNote =>
      'Parent session is unavailable; cannot continue this subagent';

  @override
  String get continueInputHint => 'Follow-up message…';

  @override
  String get sendAction => 'Send';

  @override
  String get menuTitleCommandsSkills => 'Commands & Skills';

  @override
  String get menuTitleAll => 'Commands, Skills & Plugins';

  @override
  String get searchCommandsSkillsHint => 'Search commands or skills';

  @override
  String get searchAllHint => 'Search commands, skills, or plugins';

  @override
  String loadFailedMessage(String? detail) =>
      'Failed to load: ${detail ?? 'unknown error'}';

  @override
  String get groupCommandsHeader => 'Commands';

  @override
  String get groupSkillsHeader => 'Skills';

  @override
  String get groupPluginsHeader => 'Plugins';

  @override
  String get emptyNoCommands => 'No commands or skills available';

  @override
  String get emptyNoMatches => 'No matches';

  @override
  String inputHintSuffix(String hint) => 'Input: $hint';

  @override
  String get degradedAgentBusy =>
      'This session provides no commands (subagent session)';

  @override
  String get degradedCatalogPrefix => 'Command catalog failed to load';

  @override
  String get approvalRespondFailed =>
      'Failed to process the approval. Please retry';

  @override
  String get approvalCardTitle => 'Approval request';

  @override
  String get processingLabel => 'Processing…';

  @override
  String get allowOnceAction => 'Allow once';

  @override
  String get questionFormTitle => 'Agent question';

  @override
  String get laterAction => 'Later';

  @override
  String get submitAction => 'Submit';

  @override
  String get customAnswerHint => 'Add a custom answer (optional)';

  @override
  String queueDockTitle(int count) => 'Queued messages ($count)';

  @override
  String get removeItemTooltip => 'Remove';

  @override
  String get steerTooltip => 'Send as steer';

  @override
  String get steerDisabledTooltip =>
      'Steering is only available while running';

  @override
  String get previewEmptyMessage => '(empty message body)';

  @override
  String get previewNonTextMessage => '(non-text message)';
  @override
  String get degradedSkills => 'Skill catalog failed to load; showing commands only';

}
