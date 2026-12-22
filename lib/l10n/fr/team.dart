import 'package:singleman/l10n/sections/team.dart';

// team namespace, français.
class TeamFr implements TeamL10n {
  const TeamFr();

  @override
  String get teamTitle => 'Travail d\'équipe des agents';

  @override
  String get refreshTooltip => 'Actualiser l’équipe';

  @override
  String get errorFallback => 'Échec du chargement';

  @override
  String get retryAction => 'Réessayer';

  @override
  String get sectionMembers => 'Membres';

  @override
  String get roleLead => 'Responsable';

  @override
  String memberStatus(String status) => switch (status) {
    'running' => 'En cours',
    'idle' => 'Libre',
    'inactive' => 'Non chargé',
    'provisioning' => 'Préparation',
    'failed' => 'Échec',
    _ => status,
  };

  @override
  String get openTranscriptTooltip => 'Ouvrir la conversation du coéquipier';

  @override
  String modelLine(String model) => 'Modèle $model';

  @override
  String get sectionTasks => 'Tâches partagées';

  @override
  String get tasksEmpty => 'Aucune tâche partagée';

  @override
  String get unowned => 'Non attribuée';

  @override
  String taskOwnerLine(String name) => 'Responsable $name';

  @override
  String taskBlockedLine(int count) => 'Bloquée par $count tâche(s)';

  @override
  String get taskBlockedShort => 'Bloquée par des dépendances';

  @override
  String taskStatus(String status) => switch (status) {
    'pending' => 'À faire',
    'in_progress' => 'En cours',
    'completed' => 'Terminée',
    _ => 'Terminée',
  };

  @override
  String get newTaskAction => 'Nouvelle tâche';

  @override
  String get subjectLabel => 'Titre';

  @override
  String get subjectRequired => 'Veuillez saisir un titre';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get blockersLabel =>
      'ID des tâches bloquantes (séparés par des virgules)';

  @override
  String get scopesLabel => 'Périmètres d’écriture (séparés par des virgules)';

  @override
  String get createAction => 'Créer';

  @override
  String get cancelAction => 'Annuler';

  @override
  String get claimAction => 'Prendre en charge';

  @override
  String get releaseAction => 'Libérer';

  @override
  String get completeAction => 'Terminer';

  @override
  String get reopenAction => 'Rouvrir';

  @override
  String get editAction => 'Modifier';

  @override
  String get deleteAction => 'Supprimer';

  @override
  String get reassignAction => 'Réaffecter';

  @override
  String get reassignTitle => 'Réaffecter à';

  @override
  String get unassignAction => 'Retirer le responsable';

  @override
  String get editTaskTitle => 'Modifier la tâche';

  @override
  String get saveAction => 'Enregistrer';

  @override
  String get deleteTaskTitle => 'Supprimer la tâche';

  @override
  String deleteTaskBody(String subject) => 'Supprimer « $subject » ?';

  @override
  String get conflictToast => 'Tâche mise à jour par ailleurs ; rechargée';

  @override
  String get rejectedFallback => 'Action refusée';

  // ── 模式开关(dsh 0.3.0;web client-ui-agent-team 0.3.0 词条对齐)──

  @override
  String get modeLabel => 'Activer le travail d\'équipe des agents';

  @override
  String get modeDescription =>
      'Coordonne le travail et la progression de plusieurs agents via un tableau de tâches partagé pour de meilleurs résultats sur les tâches complexes, avec un coût en jetons correspondant plus élevé.';

  @override
  String get modeOn => 'Activé';

  @override
  String get modeOff => 'Désactivé';

  @override
  String get disableTitle => 'Désactiver le travail d\'équipe des agents ?';

  @override
  String get disableDescription =>
      'Désactiver le travail d\'équipe des agents pendant une conversation arrête l\'utilisation des outils de tâches partagés et des instructions de coordination d\'équipe.';

  @override
  String get disableWarning =>
      'Cela peut affecter la réutilisation du cache, augmenter l\'utilisation et le coût des jetons suivants et affecter la collaboration sur la tâche en cours.';

  @override
  String get disableConfirm => 'Désactiver';

  @override
  String get disabledHint =>
      'Le travail d\'équipe des agents est désactivé. Une fois activé, les agents coordonnent le travail et la progression via un tableau de tâches partagé.';

  @override
  String modeSaveFailed(String message) =>
      'Impossible de confirmer l\'enregistrement du paramètre de travail d\'équipe des agents. Réessayez : $message';

  @override
  String failureLine(String message) =>
      'Enregistrement de tâche persisté non valide : $message';
}
