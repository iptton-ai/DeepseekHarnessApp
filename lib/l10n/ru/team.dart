import 'package:singleman/l10n/sections/team.dart';

// team namespace, русский.
class TeamRu implements TeamL10n {
  const TeamRu();

  @override
  String get teamTitle => 'Совместная работа агентов';

  @override
  String get refreshTooltip => 'Обновить команду';

  @override
  String get errorFallback => 'Не удалось загрузить';

  @override
  String get retryAction => 'Повторить';

  @override
  String get sectionMembers => 'Участники';

  @override
  String get roleLead => 'Ведущий';

  @override
  String memberStatus(String status) => switch (status) {
    'running' => 'Работает',
    'idle' => 'Свободен',
    'inactive' => 'Не загружен',
    'provisioning' => 'Запускается',
    'failed' => 'Сбой',
    _ => status,
  };

  @override
  String get openTranscriptTooltip => 'Открыть переписку участника';

  @override
  String modelLine(String model) => 'Модель $model';

  @override
  String get sectionTasks => 'Общие задачи';

  @override
  String get tasksEmpty => 'Общих задач пока нет';

  @override
  String get unowned => 'Без исполнителя';

  @override
  String taskOwnerLine(String name) => 'Исполнитель $name';

  @override
  String taskBlockedLine(int count) => 'Заблокировано задачами: $count';

  @override
  String get taskBlockedShort => 'Заблокировано зависимостями';

  @override
  String taskStatus(String status) => switch (status) {
    'pending' => 'Ожидает',
    'in_progress' => 'Выполняется',
    'completed' => 'Завершено',
    _ => 'Завершено',
  };

  @override
  String get newTaskAction => 'Новая задача';

  @override
  String get subjectLabel => 'Заголовок';

  @override
  String get subjectRequired => 'Укажите заголовок';

  @override
  String get descriptionLabel => 'Описание';

  @override
  String get blockersLabel => 'ID блокирующих задач (через запятую)';

  @override
  String get scopesLabel => 'Области записи (через запятую)';

  @override
  String get createAction => 'Создать';

  @override
  String get cancelAction => 'Отмена';

  @override
  String get claimAction => 'Взять';

  @override
  String get releaseAction => 'Освободить';

  @override
  String get completeAction => 'Завершить';

  @override
  String get reopenAction => 'Возобновить';

  @override
  String get editAction => 'Изменить';

  @override
  String get deleteAction => 'Удалить';

  @override
  String get reassignAction => 'Переназначить';

  @override
  String get reassignTitle => 'Переназначить';

  @override
  String get unassignAction => 'Снять исполнителя';

  @override
  String get editTaskTitle => 'Изменить задачу';

  @override
  String get saveAction => 'Сохранить';

  @override
  String get deleteTaskTitle => 'Удалить задачу';

  @override
  String deleteTaskBody(String subject) => 'Удалить «$subject»?';

  @override
  String get conflictToast =>
      'Задача обновлена другим участником; загружено заново';

  @override
  String get rejectedFallback => 'Действие отклонено';

  // ── 模式开关(dsh 0.3.0;web client-ui-agent-team 0.3.0 词条对齐)──

  @override
  String get modeLabel => 'Включить совместную работу агентов';

  @override
  String get modeDescription =>
      'Координирует работу и прогресс нескольких агентов через общую доску задач — лучшие результаты на сложных задачах при соответственно более высоких затратах токенов.';

  @override
  String get modeOn => 'Включено';

  @override
  String get modeOff => 'Выключено';

  @override
  String get disableTitle => 'Отключить совместную работу агентов?';

  @override
  String get disableDescription =>
      'Отключение совместной работы агентов во время беседы прекращает использование общих инструментов задач и инструкций координации команды.';

  @override
  String get disableWarning =>
      'Отключение может повлиять на повторное использование кэша, увеличить последующий расход и стоимость токенов и повлиять на совместную работу над текущей задачей.';

  @override
  String get disableConfirm => 'Отключить';

  @override
  String get disabledHint =>
      'Совместная работа агентов выключена. После включения агенты координируют работу и прогресс через общую доску задач.';

  @override
  String modeSaveFailed(String message) =>
      'Не удалось подтвердить сохранение настройки совместной работы агентов. Повторите попытку: $message';

  @override
  String failureLine(String message) =>
      'Недопустимая сохранённая запись задачи: $message';
}
