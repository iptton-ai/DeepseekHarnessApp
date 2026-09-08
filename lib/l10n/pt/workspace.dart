import 'package:singleman/l10n/sections/workspace.dart';

// pt 语言实现:workspace 命名空间。欧洲葡语(pt-PT):área de trabalho/
// Recolher/eliminar;相对时间用紧凑桶,min/h/d + meses/anos 完整词。
class WorkspacePt implements WorkspaceL10n {
  const WorkspacePt();

  @override
  String get groupByWorkspace => 'Por área de trabalho';

  @override
  String get groupByFlat => 'Numa só lista';

  @override
  String get orderByUpdated => 'Última atualização';

  @override
  String get orderByManual => 'Ordem manual';

  @override
  String get newSession => 'Nova sessão';

  @override
  String get blankSessionTitle => 'Nova sessão';

  @override
  String get ungroupedTitle => 'Sem agrupar';

  @override
  String sessionCountLabel(int count) =>
      '$count ${count == 1 ? 'sessão' : 'sessões'}';

  @override
  String get newSessionInGroupTooltip => 'Nova sessão neste grupo';

  @override
  String get moreActionsTooltip => 'Mais ações';

  @override
  String get renameAction => 'Mudar nome';

  @override
  String get forkHere => 'Bifurcar aqui';

  @override
  String get archiveAction => 'Arquivar';

  @override
  String get deleteAction => 'Eliminar';

  @override
  String subagentsRunningTooltip(int count) =>
      count == 1
          ? '$count subagente em execução'
          : '$count subagentes em execução';

  @override
  String get collapse => 'Recolher';

  @override
  String expandRemaining(int count) => 'Mostrar mais $count';

  @override
  String get renameWorkspaceTitle => 'Mudar nome da área de trabalho';

  @override
  String get renameSessionTitle => 'Mudar nome da sessão';

  @override
  String get newTitleHint => 'Novo título';

  @override
  String get okAction => 'OK';

  @override
  String get cancelAction => 'Cancelar';

  @override
  String deleteWorkspaceTitle(String name) =>
      'Eliminar a área de trabalho «$name»?';

  @override
  String get deleteWorkspaceBody =>
      'As sessões desta área de trabalho não são eliminadas; passam para «Sem agrupar».';

  @override
  String get loadingSessions => 'A carregar sessões…';

  @override
  String get justNow => 'agora mesmo';

  @override
  String minutesAgo(int minutes) => '$minutes min';

  @override
  String hoursAgo(int hours) => '$hours h';

  @override
  String daysAgo(int days) => '$days d';

  @override
  String monthsAgo(int months) => months == 1 ? '1 mês' : '$months meses';

  @override
  String yearsAgo(int years) => years == 1 ? '1 ano' : '$years anos';

  @override
  String get jobsTitle => 'Tarefas em segundo plano';

  @override
  String jobsCount(int count) => 'Tarefas em segundo plano ($count)';

  @override
  String get noJobs => 'Sem tarefas em segundo plano';
  @override
  String get loadFailedSessions => 'A lista de sessões está temporariamente indisponível';

}
