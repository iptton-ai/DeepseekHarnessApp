import 'package:singleman/l10n/sections/trajectory.dart';

// trajectory 命名空间 en 实现(术语对齐 dsh web client locale)。
class TrajectoryEn implements TrajectoryL10n {
  const TrajectoryEn();

  @override
  String get pageTitle => 'Trajectory';

  @override
  String turnsSummary(int turns, int between) =>
      '$turns turns · $between out-of-turn';

  @override
  String get scrollToTail => 'Jump to latest';

  @override
  String get collapseAll => 'Collapse all';

  @override
  String get expandAll => 'Expand all';

  @override
  String get searchHint => 'Search (type/summary)';

  @override
  String get clearFilter => 'Clear';

  @override
  String get emptyEvents => 'No trajectory events yet';

  @override
  String get noMatchingEvents => 'No matching events';

  @override
  String get loadingOlder => 'Loading…';

  @override
  String get loadOlder => 'Load earlier';

  @override
  String turnAt(int turn) => 'Turn $turn';

  @override
  String get turnFallback => 'Turn';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusEnded => 'Ended';

  @override
  String rowCount(int rows) => '$rows rows';

  @override
  String betweenEvents(int count) => 'Out-of-turn events ($count)';

  @override
  String jsonTruncated(int chars) =>
      '…($chars characters total, truncated — use "Copy all" for the full JSON)';

  @override
  String get timeLabel => 'Time';

  @override
  String get elapsedLabel => 'Duration';

  @override
  String get summaryLabel => 'Summary';

  @override
  String get rawJsonLabel => 'Raw JSON';

  @override
  String get copiedFullJson => 'Full JSON copied';

  @override
  String get copyAllLabel => 'Copy all';

  @override
  String get roleUser => 'User';

  @override
  String get roleAssistant => 'Assistant';

  @override
  String get roleTool => 'Tool';

  @override
  String get roleCompaction => 'Compaction';

  @override
  String get roleRetry => 'Retry';

  @override
  String get roleError => 'Error';

  @override
  String get roleOther => 'Other';

  @override
  String get workflowMemberFallback => 'Member';

  @override
  String get turnAbortedTitle => 'Turn stopped';

  @override
  String get maxTokensTitle => 'Output reached the length limit';

  @override
  String get sessionInterruptedTitle => 'Session interrupted unexpectedly';

  @override
  String get hostCrashedDetail =>
      'Host exited abnormally; the turn did not end cleanly';

  @override
  String get abortedByUser => 'Stopped by user';

  @override
  String get abortedByParent => 'Stopped by parent session';

  @override
  String get hookStopped => 'Stopped by hook';

  @override
  String hookStoppedReason(String reason) => 'Stopped by hook: $reason';

  @override
  String get sessionDisposedDetail => 'Session disposed';

  @override
  String get turnFailedFallback => 'Turn failed';

  @override
  String get untitledTodo => '(untitled)';

  @override
  String get modeSendLabel => 'Send';

  @override
  String get modeSteerLabel => 'Steer';

  @override
  String get errSteerUnavailable =>
      'Cannot steer: the current turn has ended or the session does not '
      'accept steering (steer-unavailable)';

  @override
  String get errAgentBusy => 'Session is busy; try again shortly (agent-busy)';

  @override
  String get errUnknownCommand =>
      'Unknown command: only commands in the catalog are supported '
      '(unknown-command)';

  @override
  String get errCommandError => 'Command execution failed (command-error)';

  @override
  String get errModelUnavailable =>
      'The current model is not routable; cannot send (model-unavailable)';

  @override
  String get errSessionNotFound =>
      'Session not found or deleted (session-not-found)';

  @override
  String get errQueueItemNotFound =>
      'Queue item not found; it may have been processed already '
      '(queue-item-not-found)';

  @override
  String get errCancelled => 'Operation cancelled (cancelled)';

  @override
  String get errInternal => 'Internal error; try again later (internal)';

  @override
  String get errSendFailedFallback => 'Failed to send';

  @override
  String errSendFailedCode(String code) => 'Failed to send ($code)';
}
