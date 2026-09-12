import 'package:singleman/l10n/sections/team.dart';

// team namespace, polski.
class TeamPl implements TeamL10n {
  const TeamPl();

  @override
  String get teamTitle => 'Zespół agentów';

  @override
  String get refreshTooltip => 'Odśwież zespół';

  @override
  String get errorFallback => 'Nie udało się wczytać';

  @override
  String get retryAction => 'Ponów';

  @override
  String get sectionMembers => 'Członkowie';

  @override
  String get roleLead => 'Lider';

  @override
  String memberStatus(String status) => switch (status) {
        'running' => 'Działa',
        'idle' => 'Wolny',
        'inactive' => 'Nieaktywny',
        'provisioning' => 'Uruchamianie',
        'failed' => 'Niepowodzenie',
        _ => status,
      };

  @override
  String get openTranscriptTooltip => 'Otwórz rozmowę członka';

  @override
  String modelLine(String model) => 'Model $model';

  @override
  String get sectionTasks => 'Wspólne zadania';

  @override
  String get tasksEmpty => 'Brak wspólnych zadań';

  @override
  String get unowned => 'Bez właściciela';

  @override
  String taskOwnerLine(String name) => 'Właściciel $name';

  @override
  String taskBlockedLine(int count) => 'Zablokowane przez $count zadanie/zadań';

  @override
  String get taskBlockedShort => 'Zablokowane przez zależności';

  @override
  String taskStatus(String status) => switch (status) {
        'pending' => 'Oczekuje',
        'in_progress' => 'W toku',
        'completed' => 'Zakończone',
        _ => 'Zakończone',
      };

  @override
  String get newTaskAction => 'Nowe zadanie';

  @override
  String get subjectLabel => 'Tytuł';

  @override
  String get subjectRequired => 'Podaj tytuł';

  @override
  String get descriptionLabel => 'Opis';

  @override
  String get blockersLabel => 'Identyfikatory zadań blokujących (po przecinku)';

  @override
  String get scopesLabel => 'Zakresy zapisu (po przecinku)';

  @override
  String get createAction => 'Utwórz';

  @override
  String get cancelAction => 'Anuluj';

  @override
  String get claimAction => 'Podejmij';

  @override
  String get releaseAction => 'Zwolnij';

  @override
  String get completeAction => 'Zakończ';

  @override
  String get reopenAction => 'Otwórz ponownie';

  @override
  String get editAction => 'Edytuj';

  @override
  String get deleteAction => 'Usuń';

  @override
  String get reassignAction => 'Przypisz ponownie';

  @override
  String get reassignTitle => 'Przypisz ponownie do';

  @override
  String get unassignAction => 'Usuń właściciela';

  @override
  String get editTaskTitle => 'Edytuj zadanie';

  @override
  String get saveAction => 'Zapisz';

  @override
  String get deleteTaskTitle => 'Usuń zadanie';

  @override
  String deleteTaskBody(String subject) => 'Usunąć „$subject”?';

  @override
  String get conflictToast => 'Zadanie zostało zaktualizowane przez kogoś innego; wczytano ponownie';

  @override
  String get rejectedFallback => 'Działanie odrzucone';
}
