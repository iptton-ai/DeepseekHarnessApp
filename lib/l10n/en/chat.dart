import 'package:singleman/l10n/sections/chat.dart';

// 抽取批次填充:chat 命名空间 en 实现(术语沿用 dsh web 客户端 common 词表)。
class ChatEn implements ChatL10n {
  const ChatEn();

  // ── 审批/问答应答 ──
  @override
  String get approvalChannelUnavailable => 'Approval channel is unavailable';
  @override
  String get approvalLateProcessed =>
      'This approval was already handled (late reply)';
  @override
  String get approvalRejectedFormat =>
      'Approval reply rejected: malformed response';
  @override
  String approvalSendFailed(Object error) =>
      'Failed to send approval reply: $error';
  @override
  String get questionChannelUnavailable => 'Interaction channel unavailable';
  @override
  String answerIncomplete(String detail) => 'Answer incomplete: $detail';
  @override
  String get questionLateProcessed =>
      'This question was already handled (late reply)';
  @override
  String get answerRejectedFormat => 'Answer rejected: malformed response';
  @override
  String answerSendFailed(Object error) => 'Failed to send answer: $error';
  @override
  String get queueRemoveFailed =>
      "Couldn't remove it: this message may already be sending";
  @override
  String get steerApplyFailed =>
      "Couldn't steer: this message may already be sending";
  @override
  String get imagesNotSupported =>
      'Sending images is not supported on this connection';

  // ── 侧栏与标题栏动作 ──
  @override
  String get settingsTooltip => 'Settings';
  @override
  String get newSessionTooltip => 'New session';
  @override
  String get sessionListTooltip => 'Session list';
  @override
  String get expandSidebarTooltip => 'Expand sidebar';
  @override
  String get collapseSidebarTooltip => 'Collapse sidebar';
  @override
  String get newSessionHereTooltip => 'New session (current workspace)';
  @override
  String get newWorkspaceTooltip => 'New workspace';
  @override
  String get selectSessionFirst => 'Select a session first';
  @override
  String get searchHint => 'Search sessions or workspaces';
  @override
  String get closeSearchTooltip => 'Close search';
  @override
  String get addWorkspaceTooltip => 'Add workspace';
  @override
  String orderModeTooltip(String modeLabel) => 'Sort order: $modeLabel';
  @override
  String groupModeTooltip(String modeLabel) => 'Grouping: $modeLabel';

  // ── 远端内容搜索状态行 ──
  @override
  String get searchingStatus => 'Searching…';
  @override
  String get remoteSearchUnavailable =>
      'Content search unavailable; showing title matches only';
  @override
  String searchResultLimit(int count) => 'Showing first $count results';

  // ── 连接状态横幅与徽标 ──
  @override
  String disconnectReason(String reason) => 'Disconnected: $reason';
  @override
  String get connectionDownNotice =>
      'Connection lost. Draft saved; send again once reconnected';
  @override
  String get connectionConnectingNotice =>
      'Connecting to host; you can still edit your draft';
  @override
  String get reconnectNow => 'Reconnect now';
  @override
  String get phaseConnected => 'Connected';
  @override
  String get phaseConnecting => 'Connecting';
  @override
  String get phaseDisconnected => 'Disconnected · retrying';
  @override
  String connectedGeneration(int generation) =>
      'Connected · connection generation $generation';

  // ── 历史装载与会话分叉错误 ──
  @override
  String get historyLoadFailedTitle => "Can't load history right now";
  @override
  String get reloadAction => 'Reload';
  @override
  String historyLoadFailed(Object error) => 'Failed to load history: $error';
  @override
  String get historyLoadFailedPrefix => 'Failed to load history:';
  @override
  String forkFailed(Object error) => 'Fork failed: $error';

  // ── 会话行菜单与重命名对话框 ──
  @override
  String get renameAction => 'Rename';
  @override
  String get forkHereAction => 'Fork here';
  @override
  String get exportZipAction => 'Export ZIP';
  @override
  String get renameSessionTitle => 'Rename session';
  @override
  String get newTitleHint => 'New title';
  @override
  String get cancelAction => 'Cancel';
  @override
  String get confirmAction => 'OK';
  @override
  String get closeAction => 'Close';
  @override
  String get saveAction => 'Save';
  @override
  String get retryAction => 'Retry';
  @override
  String get brandSubtitle => 'AI workbench';

  // ── 主机切换 ──
  @override
  String get switchHostTooltip => 'Switch host';
  @override
  String get addHostPairAction => 'Add host (pair)';

  // ── 空态引导 ──
  @override
  String get emptyHeroImageLabel => 'DshAPP workspace illustration';
  @override
  String get readyToStartTitle => 'Ready to get started?';
  @override
  String get emptyConversationGuide =>
      'Pick a session, or create one from the sidebar.\n'
      'Describe a goal, paste code, or use a / command.';
  @override
  String get hintPillCode => 'Code collaboration';
  @override
  String get hintPillIdeas => 'Organize ideas';
  @override
  String get hintPillTasks => 'Run tasks';
  @override
  String get emptyConversationFooter =>
      'Select or create a session to start chatting';
  @override
  String get noMatchingSessions => 'No matching sessions';
  @override
  String get tryAnotherKeyword => 'Try different keywords';
  @override
  String get noSessionsYet => 'No sessions yet';
  @override
  String get startWithPlusHint =>
      'Tap + next to a workspace to start a conversation';

  // ── 工作区/工作模式/访问模式选择 ──
  @override
  String get ungroupedLabel => 'Ungrouped';
  @override
  String get switchWorkspaceTitle => 'Switch workspace';
  @override
  String get workModeSheetTitle => 'Work mode';
  @override
  String get switchingNow => 'Switching';
  @override
  String get noWorkModesAvailable => 'No work modes available on this host';
  @override
  String get defaultLabel => 'Default';
  @override
  String get standardModeLabel => 'Standard';
  @override
  String get modelCommandDescription => 'Switch the model for this session';
  @override
  String presetCatalogLoadFailed(String detail) =>
      'Failed to load preset catalog: $detail';
  @override
  String workModeSwitchFailed(Object error) => 'Switch failed: $error';
  @override
  String accessSwitchFailed(Object error) => 'Switch failed: $error';
  @override
  String get accessModeSheetTitle => 'Access mode';
  @override
  String get permissionReadOnly => 'Read-only';
  @override
  String get permissionWorkspaceWrite => 'Workspace write';
  @override
  String get permissionFullAccess => 'Full access';
  @override
  String get confirmFullAccessTitle => 'Enable full access?';
  @override
  String get fullAccessWarningBody =>
      '"Full access" (danger-full-access) grants tools unrestricted file '
      'system and command execution permissions.';
  @override
  String get riskAcceptContinue => "I understand the risk, continue";

  // ── goal 面板 dock 与标题栏 ──
  @override
  String get createGoalTitle => 'New goal';
  @override
  String get editGoalTitle => 'Edit goal';
  @override
  String get objectiveHint => 'Goal description';
  @override
  String goalOperationFailed(Object error) => 'Goal action failed: $error';
  @override
  String get trajectoryTooltip => 'Trajectory';
  @override
  String get dismissErrorTooltip => 'Dismiss error';
  @override
  String commandDirectoryNotReady(String name) =>
      'Command catalog not ready; cannot resolve /$name yet, try again shortly';
  @override
  String commandExecuteFailed(Object error) => 'Command failed: $error';

  // ── composer ──
  @override
  String get composerPlaceholder => 'Type a message';
  @override
  String sendFailedFallback(Object error) => 'Send failed: $error';
  @override
  String get commandsTooltip => 'Commands';
  @override
  String get addImageTooltip => 'Add images';
  @override
  String get modelChipPlaceholder => 'Model';
  @override
  String get sendLabel => 'Send';
  @override
  String get stopLabel => 'Stop';

  // ── 节点流公共控件 ──
  @override
  String get scrollToBottomTooltip => 'Scroll to bottom';
  @override
  String get loadEarlierLabel => 'Load earlier';
  @override
  String get loadingEarlierLabel => 'Loading…';

  // ── 用户/助手气泡 ──
  @override
  String get steeringBadge => 'Steering';
  @override
  String get copyMessageTooltip => 'Copy message';
  @override
  String get generatingBadge => 'Generating';
  @override
  String get copiedTooltip => 'Copied';
  @override
  String get copyFullTextTooltip => 'Copy all text';
  @override
  String get forkFromHereTooltip => 'Fork a new session from here';

  // ── think 折叠块 ──
  @override
  String get thinkingTitle => 'Thinking process';
  @override
  String get thinkingEllipsis => 'Thinking…';
  @override
  String get thinkingBadge => 'Thinking';
  @override
  String thinkTruncatedSuffix(int total) =>
      '…(truncated from $total characters)';
  @override
  String get thinkFullTextTitle => 'Full thinking text';
  @override
  String get viewFullThinkingLabel => 'View full thinking';

  // ── process group card & turn control (transcript view) ──
  @override
  String get processKindThinking => 'Thinking';

  @override
  String get processSummarySeparator => ', ';

  @override
  String processStepsCount(int count) => count == 1 ? '1 step' : '$count steps';

  @override
  String turnCompletedTook(String duration) => 'Completed in $duration';

  @override
  String get turnCompletedLabel => 'Completed';

  @override
  String get turnStoppedLabel => 'Stopped';

  @override
  String get turnFailedLabel => 'Failed';

  @override
  String turnDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds ~/ 60) % 60;
    final s = seconds % 60;
    final parts = <String>[
      if (h > 0) '${h}h',
      if (seconds >= 60) '${m}m',
      '${s}s',
    ];
    return parts.join(' ');
  }

  // ── 工具卡 ──
  @override
  String toolErrorLine(Object error) => 'Error: $error';
  @override
  String get toolInputLabel => 'Input';
  @override
  String get toolOutputLabel => 'Output';
  @override
  String get clipboardCopiedToast => 'Copied to clipboard';
  @override
  String get copyButtonLabel => 'Copy';
  @override
  String get viewFullscreenButtonLabel => 'View fullscreen';
  @override
  String get copyAllTooltip => 'Copy all';
  @override
  String get fullscreenCloseTooltip => 'Close';
  @override
  String toolHeaderLine(String toolName) => 'Tool: $toolName';
  @override
  String callIdLine(String callId) => 'Call ID: $callId';
  @override
  String toolInputBlock(String input) => '\nInput:\n$input';
  @override
  String toolOutputBlock(String output) => '\nOutput:\n$output';
  @override
  String toolErrorBlock(String error) => '\nError:\n$error';
  @override
  String displayTruncatedSuffix(int total) =>
      '…(truncated from $total characters — view fullscreen for the rest)';
  @override
  String get statusRunning => 'Running';
  @override
  String get statusSuccess => 'Success';
  @override
  String get statusFailed => 'Failed';
  @override
  String get statusInterrupted => 'Interrupted';
  @override
  String get toolNameTerminal => 'Terminal command';
  @override
  String get toolNameReadFile => 'Read file';
  @override
  String get toolNameWriteFile => 'Write file';
  @override
  String get toolNameEditFile => 'Edit file';
  @override
  String get toolNameFindFiles => 'Find files';
  @override
  String get toolNameSearchContent => 'Search content';
  @override
  String get toolNameUpdateTodos => 'Update todo list';
  @override
  String get toolNameWebSearch => 'Web search';
  @override
  String get toolNameRunCode => 'Run code';
  @override
  String get toolNameAskUser => 'Ask you a question';
  @override
  String get toolNameManageGoals => 'Goal management';
  @override
  String get toolNameInvokeSkill => 'Skill invocation';
  @override
  String get toolNameWorkflowCard => 'Workflow';
  @override
  String get toolNameSubagent => 'Subagent';
  @override
  String get codeCopyTooltip => 'Copy code';

  // ── todo 快照卡 ──
  @override
  String todoAllDone(int total) => 'Plan complete ($total items)';
  @override
  String todoProgress(int total, int done) =>
      'Plan: $total items · done: $done';

  // ── 压缩检查点行 ──
  @override
  String get compactionStartLabel => 'Compaction started';
  @override
  String get compactionEndLabel => 'Compaction finished';
  @override
  String get compactionSummaryLabel => 'Compaction summary';
  @override
  String get compactionPruneLabel => 'Compaction prune';
  @override
  String get compactionGenericLabel => 'Compaction';
  @override
  String compactionMessagesDetail(int count) => 'Compacted $count messages';

  // ── 重试/错误内联细行 ──
  @override
  String retryAttemptRange(int attempt, int maxRetries) =>
      '(attempt $attempt/$maxRetries)';
  @override
  String retryAttemptSingle(int attempt) => '(attempt $attempt)';
  @override
  String retryTitle(String attemptSuffix) =>
      attemptSuffix.isEmpty ? 'Retry' : 'Retry $attemptSuffix';

  // ── 注入上下文行 ──
  @override
  String get contextRecallLabel => 'Context recall';
  @override
  String get contextInjectLabel => 'Context injection';

  // ── 命令卡 ──
  @override
  String get commandCardTitle => 'Command';
  @override
  String get commandRunningStatus => 'Executing…';

  // ── workflow 运行卡 ──
  @override
  String get workflowCompletedStatus => 'Completed';
  @override
  String get workflowCancelledStatus => 'Cancelled';
  @override
  String get workflowInterruptedStatus => 'Interrupted';
  @override
  String get workflowMemberDone => 'Done';
  @override
  String get workflowMemberCancelled => 'Cancelled';
  @override
  String workflowTitled(String name) => 'Workflow · $name';
  @override
  String get workflowDefaultPhase => 'Default phase';
  @override
  String workflowPhaseHeader(String phase) => 'Phase $phase';
  @override
  String unknownEventLine(String type) => 'Unknown event: $type';

  // ── 消息反馈(feedback) ──
  @override
  String get feedbackLoadFailed => 'Failed to load feedback';
  @override
  String noteTooLarge(int limit) =>
      'Note too long (limit is $limit characters, note-too-large)';
  @override
  String get ratingFailed => 'Rating failed';
  @override
  String get ratingWithdrawFailed => 'Failed to withdraw rating';
  @override
  String get rateBeforeNoteError => 'Pick 👍/👎 before saving a note';
  @override
  String get helpfulTooltip => 'Helpful';
  @override
  String get notHelpfulTooltip => 'Not helpful';
  @override
  String get noteTooltip => 'Note';
  @override
  String get feedbackNoteSheetTitle => 'Message feedback note';
  @override
  String get currentRatingPositive => 'Current rating: 👍 Helpful';
  @override
  String get currentRatingNegative => 'Current rating: 👎 Not helpful';
  @override
  String get noteFieldHint => 'Additional note (optional)';

  // ── goal 面板与技能菜单 ──
  @override
  String get goalPhaseActive => 'Active';
  @override
  String get goalPhasePaused => 'Paused';
  @override
  String get goalPhaseBlocked => 'Blocked';
  @override
  String get goalPhaseComplete => 'Completed';
  @override
  String get goalPanelTitle => 'Goal';
  @override
  String goalRoundsStarted(int rounds) => '$rounds rounds started';
  @override
  String get goalEditChip => 'Edit';
  @override
  String get goalPauseChip => 'Pause';
  @override
  String get goalResumeChip => 'Resume';
  @override
  String get goalCompleteChip => 'Complete';
  @override
  String get skillSheetHeader => 'Skills (/name sends as plain prompt)';
  @override
  String skillCatalogLoadFailed(Object error) => 'Load failed: $error';

  // ── 图片附件视图与灯箱 ──
  @override
  String get viewFullImageSemantics => 'View full image';
  @override
  String viewImageSemantics(int index) => 'View image $index';
  @override
  String get closePreviewSemantics => 'Close';
  @override
  String get imageRetryTapSemantics => 'Image failed to load; tap to retry';
  @override
  String get retryLoadTooltip => 'Retry loading';

  // ── 会话行状态点 ──
  @override
  String get sessionDotIdle => 'Session status: idle';
  @override
  String get sessionDotRunning => 'Session status: running';
  @override
  String get sessionDotUnread => 'Session status: unread messages';
  @override
  String get sessionDotNeedsInput => 'Session status: waiting for input';
  @override
  String get sessionDotError => 'Session status: error';

  // ── markdown 内嵌图 ──
  @override
  String get markdownImageRetryPrompt => 'Image failed to load; tap to retry';
  @override
  String get imageAltPlaceholder => '[Image]';

  // ── 链接外开 ──
  @override
  String get unsupportedLinkMessage => "This type of link can't be opened";
  @override
  String get linkCopiedFallback => "Couldn't open the link; address copied";

  // ── 图片拾取 ──
  @override
  String imagePickerOpenFailed(Object error) =>
      "Couldn't open the image picker: $error";

  // ── 草稿图缩略图栏 ──
  @override
  String get previewImageSemantics => 'Preview image';

  // ── Deliverables row ──
  @override
  String deliverablesMore(int more) => "+$more files";
  // ── 一次性操作失败兜底(网络断开时的用户可见反馈)──
  @override
  String actionFailed(Object error) => 'Operation failed: $error';

  @override
  String loadOlderFailed(Object error) =>
      'Failed to load earlier messages: $error';

  // ── File viewer ──
  @override
  String fileLoadFailed(Object error) => 'Failed to load file: $error';
  @override
  String get fileEmptyLabel => 'Empty file';
  @override
  String get fileCopyTooltip => 'Copy all';
  @override
  String get fileCopiedToast => 'File content copied';
  @override
  String get fileReloadTooltip => 'Reload';
  @override
  String get fileLoadEarlier => 'Load earlier';
  @override
  String get fileLoadMore => 'Load more';
  @override
  String get fileEofLabel => 'End of file';

  // ── 多选复制 ──
  @override
  String get selectMessagesTooltip => 'Select messages';
  @override
  String selectedCount(int count) =>
      count == 1 ? '1 selected' : '$count selected';
  @override
  String get copySelectedTooltip => 'Copy selected';
  @override
  String copySelectedDone(int count) =>
      count == 1 ? 'Copied 1 message' : 'Copied $count messages';
  @override
  String get copySelectedEmpty => 'Nothing to copy';
  @override
  String get cancelSelectionTooltip => 'Exit selection';

  // ── 会话标题栏 ──
  @override
  String get sessionActionsTooltip => 'More actions';

  // ── 上下文占用环 ──
  @override
  String contextUsedSemantics(int percent) => 'Context $percent% used';
  @override
  String get contextDetailTitle => 'Context usage';
  @override
  String get contextSystemLabel => 'System prompt';
  @override
  String get contextToolsLabel => 'Tools';
  @override
  String get contextMessagesLabel => 'Messages';
  @override
  String contextFigures(String used, String total) => '~$used / $total';

  @override
  String get connectionHostOfflineNotice => "Host is offline (computer may be asleep or dsh web is stopped), retrying";

  @override
  String get connectionNetworkUnreachableNotice => "Cannot reach gateway; check your network connection";

  @override
  String get connectionDirectUnreachableNotice => "Direct LAN connection timed out; verify Wi-Fi or Tailscale";

  @override
  String get connectionLocalPluginMissingNotice => "Local DSH is missing the dsh-mobile plugin; install it to connect";

  @override
  String get copyCommandAction => "Copy command";

  @override
  String exportSucceeded(String path) => 'Exported to $path';

  @override
  String get copyPathAction => 'Copy path';

  @override
  String get pendingSendQueued => 'Queued (will send when reconnected)';

  @override
  String get cancelPendingSend => 'Undo';
}
