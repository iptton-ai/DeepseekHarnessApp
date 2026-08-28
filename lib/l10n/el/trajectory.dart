import 'package:singleman/l10n/sections/trajectory.dart';

// trajectory — ελληνική (el) υλοποίηση (οι κωδικοί σφαλμάτων σε παρενθέσεις
// παραμένουν αμετάβλητοι).
class TrajectoryEl implements TrajectoryL10n {
  const TrajectoryEl();

  @override
  String get pageTitle => 'Πορεία';

  @override
  String turnsSummary(int turns, int between) =>
      '${_turns(turns)} · ${_between(between)}';

  @override
  String get scrollToTail => 'Μετάβαση στο τέλος';

  @override
  String get collapseAll => 'Σύμπτυξη όλων';

  @override
  String get expandAll => 'Ανάπτυξη όλων';

  @override
  String get searchHint =>
      'Αναζήτηση (τύπος/περίληψη)';

  @override
  String get clearFilter => 'Καθαρισμός';

  @override
  String get emptyEvents =>
      'Δεν υπάρχουν συμβάντα πορείας ακόμη';

  @override
  String get noMatchingEvents =>
      'Κανένα συμβάν δεν ταιριάζει';

  @override
  String get loadingOlder => 'Φόρτωση…';

  @override
  String get loadOlder => 'Φόρτωση παλαιότερων';

  @override
  String turnAt(int turn) => 'Γύρος $turn';

  @override
  String get turnFallback => 'Γύρος';

  @override
  String get statusInProgress => 'Σε εξέλιξη';

  @override
  String get statusEnded => 'Ολοκληρώθηκε';

  @override
  String rowCount(int rows) =>
      rows == 1 ? '1 γραμμή' : '$rows γραμμές';

  @override
  String betweenEvents(int count) => count == 1
      ? 'Συμβάν εκτός γύρου (1)'
      : 'Συμβάντα εκτός γύρων ($count)';

  @override
  String jsonTruncated(int chars) =>
      '…($chars χαρακτήρες σύνολο, περικομμένο — χρησιμοποιήστε «Αντιγραφή '
      'όλων» για ολόκληρο το JSON)';

  @override
  String get timeLabel => 'Ώρα';

  @override
  String get elapsedLabel => 'Διάρκεια';

  @override
  String get summaryLabel => 'Περίληψη';

  @override
  String get rawJsonLabel => 'Ακατέργαστο JSON';

  @override
  String get copiedFullJson =>
      'Ολόκληρο το JSON αντιγράφηκε';

  @override
  String get copyAllLabel => 'Αντιγραφή όλων';

  @override
  String get roleUser => 'Χρήστης';

  @override
  String get roleAssistant => 'Βοηθός';

  @override
  String get roleTool => 'Εργαλείο';

  @override
  String get roleCompaction => 'Συμπύκνωση';

  @override
  String get roleRetry => 'Επανάληψη';

  @override
  String get roleError => 'Σφάλμα';

  @override
  String get roleOther => 'Λοιπά';

  @override
  String get workflowMemberFallback => 'Μέλος';

  @override
  String get turnAbortedTitle =>
      'Ο γύρος σταμάτησε';

  @override
  String get maxTokensTitle =>
      'Η έξοδος έφτασε το όριο μήκους';

  @override
  String get sessionInterruptedTitle =>
      'Η συνεδρία διακόπηκε απρόσμενα';

  @override
  String get hostCrashedDetail =>
      'Ο υπολογιστής τερματίστηκε ανώμαλα· ο γύρος δεν έκλεισε κανονικά';

  @override
  String get abortedByUser =>
      'Σταμάτησε από τον χρήστη';

  @override
  String get abortedByParent =>
      'Σταμάτησε από τη γονική συνεδρία';

  @override
  String get hookStopped => 'Σταμάτησε από hook';

  @override
  String hookStoppedReason(String reason) =>
      'Σταμάτησε από hook: $reason';

  @override
  String get sessionDisposedDetail =>
      'Η συνεδρία αποδεσμεύτηκε';

  @override
  String get turnFailedFallback =>
      'Ο γύρος απέτυχε';

  @override
  String get untitledTodo => '(χωρίς τίτλο)';

  @override
  String get modeSendLabel => 'Αποστολή';

  @override
  String get modeSteerLabel => 'Παρέμβαση';

  @override
  String get errSteerUnavailable =>
      'Δεν είναι δυνατή η παρέμβαση: ο τρέχων γύρος έχει λήξει ή η συνεδρία '
      'δεν δέχεται παρεμβολές (steer-unavailable)';

  @override
  String get errAgentBusy =>
      'Η συνεδρία είναι απασχολημένη· δοκιμάστε ξανά σε λίγο (agent-busy)';

  @override
  String get errUnknownCommand =>
      'Άγνωστη εντολή: υποστηρίζονται μόνο εντολές του καταλόγου '
      '(unknown-command)';

  @override
  String get errCommandError =>
      'Η εκτέλεση της εντολής απέτυχε (command-error)';

  @override
  String get errModelUnavailable =>
      'Το τρέχον μοντέλο δεν μπορεί να δρομολογηθεί· δεν είναι δυνατή η '
      'αποστολή (model-unavailable)';

  @override
  String get errSessionNotFound =>
      'Η συνεδρία δεν υπάρχει ή έχει διαγραφεί (session-not-found)';

  @override
  String get errQueueItemNotFound =>
      'Το στοιχείο ουράς δεν υπάρχει· ενδέχεται να έχει ήδη διεκπεραιωθεί '
      '(queue-item-not-found)';

  @override
  String get errCancelled =>
      'Η ενέργεια ακυρώθηκε (cancelled)';

  @override
  String get errInternal =>
      'Εσωτερικό σφάλμα· δοκιμάστε ξανά αργότερα (internal)';

  @override
  String get errSendFailedFallback =>
      'Αποτυχία αποστολής';

  @override
  String errSendFailedCode(String code) =>
      'Αποτυχία αποστολής ($code)';

  static String _turns(int n) => n == 1 ? '1 γύρος' : '$n γύροι';

  static String _between(int n) =>
      n == 1 ? '1 εκτός γύρου' : '$n εκτός γύρων';
}
