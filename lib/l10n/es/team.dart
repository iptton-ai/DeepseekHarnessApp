import 'package:singleman/l10n/sections/team.dart';

// team namespace, español.
class TeamEs implements TeamL10n {
  const TeamEs();

  @override
  String get teamTitle => 'Equipo de agentes';

  @override
  String get refreshTooltip => 'Actualizar equipo';

  @override
  String get errorFallback => 'Error al cargar';

  @override
  String get retryAction => 'Reintentar';

  @override
  String get sectionMembers => 'Miembros';

  @override
  String get roleLead => 'Responsable';

  @override
  String memberStatus(String status) => switch (status) {
        'running' => 'En curso',
        'idle' => 'Libre',
        'inactive' => 'Inactivo',
        'provisioning' => 'Preparando',
        'failed' => 'Fallido',
        _ => status,
      };

  @override
  String get openTranscriptTooltip => 'Abrir conversación del compañero';

  @override
  String modelLine(String model) => 'Modelo $model';

  @override
  String get sectionTasks => 'Tareas compartidas';

  @override
  String get tasksEmpty => 'Aún no hay tareas compartidas';

  @override
  String get unowned => 'Sin asignar';

  @override
  String taskOwnerLine(String name) => 'Responsable $name';

  @override
  String taskBlockedLine(int count) => 'Bloqueada por $count tarea(s)';

  @override
  String get taskBlockedShort => 'Bloqueada por dependencias';

  @override
  String taskStatus(String status) => switch (status) {
        'pending' => 'Pendiente',
        'in_progress' => 'En curso',
        'completed' => 'Completada',
        _ => 'Completada',
      };

  @override
  String get newTaskAction => 'Nueva tarea';

  @override
  String get subjectLabel => 'Título';

  @override
  String get subjectRequired => 'Introduce un título';

  @override
  String get descriptionLabel => 'Descripción';

  @override
  String get blockersLabel => 'ID de tareas bloqueantes (separados por comas)';

  @override
  String get scopesLabel => 'Ámbitos de escritura (separados por comas)';

  @override
  String get createAction => 'Crear';

  @override
  String get cancelAction => 'Cancelar';

  @override
  String get claimAction => 'Reclamar';

  @override
  String get releaseAction => 'Liberar';

  @override
  String get completeAction => 'Completar';

  @override
  String get reopenAction => 'Reabrir';

  @override
  String get editAction => 'Editar';

  @override
  String get deleteAction => 'Eliminar';

  @override
  String get reassignAction => 'Reasignar';

  @override
  String get reassignTitle => 'Reasignar a';

  @override
  String get unassignAction => 'Quitar responsable';

  @override
  String get editTaskTitle => 'Editar tarea';

  @override
  String get saveAction => 'Guardar';

  @override
  String get deleteTaskTitle => 'Eliminar tarea';

  @override
  String deleteTaskBody(String subject) => '¿Eliminar «$subject»?';

  @override
  String get conflictToast => 'La tarea fue actualizada por otra persona; recargada';

  @override
  String get rejectedFallback => 'Acción rechazada';
}
