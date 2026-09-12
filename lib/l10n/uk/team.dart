import 'package:singleman/l10n/sections/team.dart';

// team namespace, українська.
class TeamUk implements TeamL10n {
  const TeamUk();

  @override
  String get teamTitle => 'Команда агентів';

  @override
  String get refreshTooltip => 'Оновити команду';

  @override
  String get errorFallback => 'Не вдалося завантажити';

  @override
  String get retryAction => 'Повторити';

  @override
  String get sectionMembers => 'Учасники';

  @override
  String get roleLead => 'Провідний';

  @override
  String memberStatus(String status) => switch (status) {
        'running' => 'Працює',
        'idle' => 'Вільний',
        'inactive' => 'Не завантажено',
        'provisioning' => 'Запускається',
        'failed' => 'Збій',
        _ => status,
      };

  @override
  String get openTranscriptTooltip => 'Відкрити листування учасника';

  @override
  String modelLine(String model) => 'Модель $model';

  @override
  String get sectionTasks => 'Спільні завдання';

  @override
  String get tasksEmpty => 'Спільних завдань ще немає';

  @override
  String get unowned => 'Без виконавця';

  @override
  String taskOwnerLine(String name) => 'Виконавець $name';

  @override
  String taskBlockedLine(int count) => 'Заблоковано завданнями: $count';

  @override
  String get taskBlockedShort => 'Заблоковано залежностями';

  @override
  String taskStatus(String status) => switch (status) {
        'pending' => 'Очікує',
        'in_progress' => 'Виконується',
        'completed' => 'Завершено',
        _ => 'Завершено',
      };

  @override
  String get newTaskAction => 'Нове завдання';

  @override
  String get subjectLabel => 'Заголовок';

  @override
  String get subjectRequired => 'Вкажіть заголовок';

  @override
  String get descriptionLabel => 'Опис';

  @override
  String get blockersLabel => 'ID блокувальних завдань (через кому)';

  @override
  String get scopesLabel => 'Області запису (через кому)';

  @override
  String get createAction => 'Створити';

  @override
  String get cancelAction => 'Скасувати';

  @override
  String get claimAction => 'Взяти';

  @override
  String get releaseAction => 'Звільнити';

  @override
  String get completeAction => 'Завершити';

  @override
  String get reopenAction => 'Відновити';

  @override
  String get editAction => 'Змінити';

  @override
  String get deleteAction => 'Видалити';

  @override
  String get reassignAction => 'Перепризначити';

  @override
  String get reassignTitle => 'Перепризначити';

  @override
  String get unassignAction => 'Зняти виконавця';

  @override
  String get editTaskTitle => 'Змінити завдання';

  @override
  String get saveAction => 'Зберегти';

  @override
  String get deleteTaskTitle => 'Видалити завдання';

  @override
  String deleteTaskBody(String subject) => 'Видалити «$subject»?';

  @override
  String get conflictToast => 'Завдання оновлено іншим учасником; завантажено знову';

  @override
  String get rejectedFallback => 'Дію відхилено';
}
