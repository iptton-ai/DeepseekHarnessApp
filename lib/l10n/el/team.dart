import 'package:singleman/l10n/sections/team.dart';

// team namespace, ελληνικά.
class TeamEl implements TeamL10n {
  const TeamEl();

  @override
  String get teamTitle => 'Συνεργασία πρακτόρων';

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

  // ── 模式开关(dsh 0.3.0;web client-ui-agent-team 0.3.0 词条对齐)──

  @override
  String get modeLabel => 'Ενεργοποίηση συνεργασίας πρακτόρων';

  @override
  String get modeDescription =>
      'Συντονίζει την εργασία και την πρόοδο πολλών πρακτόρων μέσω κοινού πίνακα εργασιών για καλύτερα αποτελέσματα σε σύνθετες εργασίες, με αντίστοιχα υψηλότερο κόστος token.';

  @override
  String get modeOn => 'Ενεργό';

  @override
  String get modeOff => 'Ανενεργό';

  @override
  String get disableTitle => 'Απενεργοποίηση συνεργασίας πρακτόρων;';

  @override
  String get disableDescription =>
      'Η απενεργοποίηση της συνεργασίας πρακτόρων κατά τη διάρκεια μιας συνομιλίας σταματά τη χρήση κοινών εργαλείων εργασιών και οδηγιών συντονισμού της ομάδας.';

  @override
  String get disableWarning =>
      'Η απενεργοποίηση μπορεί να επηρεάσει την επαναχρήση της μνήμης cache, να αυξήσει την επακόλουθη χρήση και το κόστος token και να επηρεάσει τη συνεργασία στην τρέχουσα εργασία.';

  @override
  String get disableConfirm => 'Απενεργοποίηση';

  @override
  String get disabledHint =>
      'Η συνεργασία πρακτόρων είναι ανενεργή. Όταν ενεργοποιηθεί, οι πράκτορες συντονίζουν την εργασία και την πρόοδο μέσω κοινού πίνακα εργασιών.';

  @override
  String modeSaveFailed(String message) =>
      'Δεν ήταν δυνατή η επιβεβαίωση αποθήκευσης της ρύθμισης συνεργασίας πρακτόρων. Δοκιμάστε ξανά: $message';

  @override
  String failureLine(String message) =>
      'Μη έγκυρη αποθηκευμένη εγγραφή εργασίας: $message';
}
