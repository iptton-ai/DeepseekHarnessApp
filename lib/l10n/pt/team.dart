import 'package:singleman/l10n/sections/team.dart';

// team namespace, português europeu.
class TeamPt implements TeamL10n {
  const TeamPt();

  @override
  String get teamTitle => 'Equipa de agentes';

  @override
  String get refreshTooltip => 'Atualizar equipa';

  @override
  String get errorFallback => 'Falha ao carregar';

  @override
  String get retryAction => 'Repetir';

  @override
  String get sectionMembers => 'Membros';

  @override
  String get roleLead => 'Coordenador';

  @override
  String memberStatus(String status) => switch (status) {
        'running' => 'Em execução',
        'idle' => 'Livre',
        'inactive' => 'Inativo',
        'provisioning' => 'A preparar',
        'failed' => 'Falhou',
        _ => status,
      };

  @override
  String get openTranscriptTooltip => 'Abrir conversa do membro';

  @override
  String modelLine(String model) => 'Modelo $model';

  @override
  String get sectionTasks => 'Tarefas partilhadas';

  @override
  String get tasksEmpty => 'Ainda não há tarefas partilhadas';

  @override
  String get unowned => 'Sem responsável';

  @override
  String taskOwnerLine(String name) => 'Responsável $name';

  @override
  String taskBlockedLine(int count) => 'Bloqueada por $count tarefa(s)';

  @override
  String get taskBlockedShort => 'Bloqueada por dependências';

  @override
  String taskStatus(String status) => switch (status) {
        'pending' => 'Pendente',
        'in_progress' => 'Em curso',
        'completed' => 'Concluída',
        _ => 'Concluída',
      };

  @override
  String get newTaskAction => 'Nova tarefa';

  @override
  String get subjectLabel => 'Título';

  @override
  String get subjectRequired => 'Introduza um título';

  @override
  String get descriptionLabel => 'Descrição';

  @override
  String get blockersLabel => 'IDs de tarefas bloqueantes (separados por vírgulas)';

  @override
  String get scopesLabel => 'Âmbitos de escrita (separados por vírgulas)';

  @override
  String get createAction => 'Criar';

  @override
  String get cancelAction => 'Cancelar';

  @override
  String get claimAction => 'Reivindicar';

  @override
  String get releaseAction => 'Libertar';

  @override
  String get completeAction => 'Concluir';

  @override
  String get reopenAction => 'Reabrir';

  @override
  String get editAction => 'Editar';

  @override
  String get deleteAction => 'Eliminar';

  @override
  String get reassignAction => 'Reatribuir';

  @override
  String get reassignTitle => 'Reatribuir a';

  @override
  String get unassignAction => 'Remover responsável';

  @override
  String get editTaskTitle => 'Editar tarefa';

  @override
  String get saveAction => 'Guardar';

  @override
  String get deleteTaskTitle => 'Eliminar tarefa';

  @override
  String deleteTaskBody(String subject) => 'Eliminar «$subject»?';

  @override
  String get conflictToast => 'A tarefa foi atualizada por outra pessoa; recarregada';

  @override
  String get rejectedFallback => 'Ação recusada';
}
