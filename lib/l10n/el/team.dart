import 'package:singleman/l10n/sections/team.dart';

// team namespace, ελληνικά.
class TeamEl implements TeamL10n {
  const TeamEl();

  @override
  String get teamTitle => 'Ομάδα πρακτόρων';

  @override
  String get refreshTooltip => 'Ανανέωση ομάδας';

  @override
  String get errorFallback => 'Αποτυχία φόρτωσης';

  @override
  String get retryAction => 'Δοκιμή ξανά';

  @override
  String get sectionMembers => 'Μέλη';

  @override
  String get roleLead => 'Επικεφαλής';

  @override
  String memberStatus(String status) => switch (status) {
        'running' => 'Εκτελείται',
        'idle' => 'Ελεύθερο',
        'inactive' => 'Μη φορτωμένο',
        'provisioning' => 'Εκκίνηση',
        'failed' => 'Αποτυχία',
        _ => status,
      };

  @override
  String get openTranscriptTooltip => 'Άνοιγμα συνομιλίας μέλους';

  @override
  String modelLine(String model) => 'Μοντέλο $model';

  @override
  String get sectionTasks => 'Κοινές εργασίες';

  @override
  String get tasksEmpty => 'Δεν υπάρχουν κοινές εργασίες';

  @override
  String get unowned => 'Χωρίς υπεύθυνο';

  @override
  String taskOwnerLine(String name) => 'Υπεύθυνος $name';

  @override
  String taskBlockedLine(int count) => 'Μπλοκαρισμένη από $count εργασία/ες';

  @override
  String get taskBlockedShort => 'Μπλοκαρισμένη από εξαρτήσεις';

  @override
  String taskStatus(String status) => switch (status) {
        'pending' => 'Σε αναμονή',
        'in_progress' => 'Σε εξέλιξη',
        'completed' => 'Ολοκληρώθηκε',
        _ => 'Ολοκληρώθηκε',
      };

  @override
  String get newTaskAction => 'Νέα εργασία';

  @override
  String get subjectLabel => 'Τίτλος';

  @override
  String get subjectRequired => 'Συμπληρώστε τίτλο';

  @override
  String get descriptionLabel => 'Περιγραφή';

  @override
  String get blockersLabel => 'ID εργασιών που μπλοκάρουν (με κόμμα)';

  @override
  String get scopesLabel => 'Πεδία εγγραφής (με κόμμα)';

  @override
  String get createAction => 'Δημιουργία';

  @override
  String get cancelAction => 'Ακύρωση';

  @override
  String get claimAction => 'Ανάληψη';

  @override
  String get releaseAction => 'Αποδέσμευση';

  @override
  String get completeAction => 'Ολοκλήρωση';

  @override
  String get reopenAction => 'Επαναφορά';

  @override
  String get editAction => 'Επεξεργασία';

  @override
  String get deleteAction => 'Διαγραφή';

  @override
  String get reassignAction => 'Επαναανάθεση';

  @override
  String get reassignTitle => 'Επαναανάθεση σε';

  @override
  String get unassignAction => 'Αφαίρεση υπευθύνου';

  @override
  String get editTaskTitle => 'Επεξεργασία εργασίας';

  @override
  String get saveAction => 'Αποθήκευση';

  @override
  String get deleteTaskTitle => 'Διαγραφή εργασίας';

  @override
  String deleteTaskBody(String subject) => 'Διαγραφή «$subject»;';

  @override
  String get conflictToast => 'Η εργασία ενημερώθηκε από άλλον· φορτώθηκε ξανά';

  @override
  String get rejectedFallback => 'Η ενέργεια απορρίφθηκε';
}
