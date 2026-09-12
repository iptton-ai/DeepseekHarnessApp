import 'package:singleman/l10n/sections/team.dart';

// team namespace, English (aligned with dsh web client-ui-agent-team).
class TeamEn implements TeamL10n {
  const TeamEn();

  @override
  String get teamTitle => 'Agent Team';

  @override
  String get refreshTooltip => 'Refresh team';

  @override
  String get errorFallback => 'Failed to load';

  @override
  String get retryAction => 'Retry';

  @override
  String get sectionMembers => 'Members';

  @override
  String get roleLead => 'Lead';

  @override
  String memberStatus(String status) => switch (status) {
        'running' => 'Running',
        'idle' => 'Idle',
        'inactive' => 'Inactive',
        'provisioning' => 'Provisioning',
        'failed' => 'Failed',
        _ => status,
      };

  @override
  String get openTranscriptTooltip => 'Open teammate conversation';

  @override
  String modelLine(String model) => 'Model $model';

  @override
  String get sectionTasks => 'Shared tasks';

  @override
  String get tasksEmpty => 'No shared tasks yet';

  @override
  String get unowned => 'Unowned';

  @override
  String taskOwnerLine(String name) => 'Owner $name';

  @override
  String taskBlockedLine(int count) => 'Blocked by $count task(s)';

  @override
  String get taskBlockedShort => 'Blocked by dependencies';

  @override
  String taskStatus(String status) => switch (status) {
        'pending' => 'Pending',
        'in_progress' => 'In progress',
        'completed' => 'Completed',
        _ => 'Completed',
      };

  @override
  String get newTaskAction => 'New task';

  @override
  String get subjectLabel => 'Task subject';

  @override
  String get subjectRequired => 'Subject is required';

  @override
  String get descriptionLabel => 'Task description';

  @override
  String get blockersLabel => 'Blocking task ids (comma separated)';

  @override
  String get scopesLabel => 'Write scopes (comma separated)';

  @override
  String get createAction => 'Create';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get claimAction => 'Claim';

  @override
  String get releaseAction => 'Release';

  @override
  String get completeAction => 'Complete';

  @override
  String get reopenAction => 'Reopen';

  @override
  String get editAction => 'Edit';

  @override
  String get deleteAction => 'Delete';

  @override
  String get reassignAction => 'Reassign';

  @override
  String get reassignTitle => 'Reassign to';

  @override
  String get unassignAction => 'Unassign';

  @override
  String get editTaskTitle => 'Edit task';

  @override
  String get saveAction => 'Save';

  @override
  String get deleteTaskTitle => 'Delete task';

  @override
  String deleteTaskBody(String subject) => 'Delete "$subject"?';

  @override
  String get conflictToast => 'Task changed elsewhere; reloaded';

  @override
  String get rejectedFallback => 'Action rejected';
}
