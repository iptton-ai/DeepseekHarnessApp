import 'package:singleman/l10n/sections/workspace.dart';

// es 语言实现:workspace 命名空间(工作区=espacio de trabajo;
// 相对时间用紧凑桶: min/h/d + meses/años 完整词避免歧义)。
class WorkspaceEs implements WorkspaceL10n {
  const WorkspaceEs();

  @override
  String get groupByWorkspace => 'Por espacio de trabajo';

  @override
  String get groupByFlat => 'En una sola lista';

  @override
  String get orderByUpdated => 'Última actualización';

  @override
  String get orderByManual => 'Orden manual';

  @override
  String get newSession => 'Nueva sesión';

  @override
  String get blankSessionTitle => 'Nueva sesión';

  @override
  String get ungroupedTitle => 'Sin agrupar';

  @override
  String sessionCountLabel(int count) =>
      '$count ${count == 1 ? 'sesión' : 'sesiones'}';

  @override
  String get newSessionInGroupTooltip => 'Nueva sesión en este grupo';

  @override
  String get moreActionsTooltip => 'Más acciones';

  @override
  String get renameAction => 'Cambiar nombre';

  @override
  String get forkHere => 'Bifurcar aquí';

  @override
  String get archiveAction => 'Archivar';

  @override
  String get deleteAction => 'Eliminar';

  @override
  String subagentsRunningTooltip(int count) =>
      count == 1
          ? '$count subagente en ejecución'
          : '$count subagentes en ejecución';

  @override
  String get collapse => 'Contraer';

  @override
  String expandRemaining(int count) => 'Mostrar $count más';

  @override
  String get renameWorkspaceTitle =>
      'Cambiar nombre del espacio de trabajo';

  @override
  String get renameSessionTitle => 'Cambiar nombre de la sesión';

  @override
  String get newTitleHint => 'Nuevo título';

  @override
  String get okAction => 'Aceptar';

  @override
  String get cancelAction => 'Cancelar';

  @override
  String deleteWorkspaceTitle(String name) =>
      '¿Eliminar el espacio de trabajo «$name»?';

  @override
  String get deleteWorkspaceBody =>
      'Las sesiones de este espacio de trabajo no se eliminan; pasan a «Sin agrupar».';

  @override
  String get loadingSessions => 'Cargando sesiones…';

  @override
  String get justNow => 'ahora mismo';

  @override
  String minutesAgo(int minutes) => '$minutes min';

  @override
  String hoursAgo(int hours) => '$hours h';

  @override
  String daysAgo(int days) => '$days d';

  @override
  String monthsAgo(int months) => months == 1 ? '1 mes' : '$months meses';

  @override
  String yearsAgo(int years) => years == 1 ? '1 año' : '$years años';

  @override
  String get jobsTitle => 'Tareas en segundo plano';

  @override
  String jobsCount(int count) => 'Tareas en segundo plano ($count)';

  @override
  String get noJobs => 'No hay tareas en segundo plano';
  @override
  String get loadFailedSessions => 'La lista de sesiones no está disponible ahora mismo';

}
