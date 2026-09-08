import 'package:singleman/l10n/sections/workspace.dart';

// workspace — ελληνική (el) υλοποίηση (συμπαγή χρονικά διαστήματα, ορολογία
// κατά dsh web ui-workspace).
class WorkspaceEl implements WorkspaceL10n {
  const WorkspaceEl();

  @override
  String get groupByWorkspace => 'Κατά χώρο εργασίας';

  @override
  String get groupByFlat => 'Σε μία λίστα';

  @override
  String get orderByUpdated => 'Πιο πρόσφατη ενημέρωση';

  @override
  String get orderByManual => 'Χειροκίνητη σειρά';

  @override
  String get newSession => 'Νέα συνεδρία';

  @override
  String get blankSessionTitle => 'Νέα συνεδρία';

  @override
  String get ungroupedTitle => 'Χωρίς ομάδα';

  @override
  String sessionCountLabel(int count) => count == 1
      ? '1 συνεδρία'
      : '$count συνεδρίες';

  @override
  String get newSessionInGroupTooltip =>
      'Νέα συνεδρία σε αυτήν την ομάδα';

  @override
  String get moreActionsTooltip =>
      'Περισσότερες ενέργειες';

  @override
  String get renameAction => 'Μετονομασία';

  @override
  String get forkHere => 'Διακλάδωση εδώ';

  @override
  String get archiveAction => 'Αρχειοθέτηση';

  @override
  String get deleteAction => 'Διαγραφή';

  @override
  String subagentsRunningTooltip(int count) => count == 1
      ? '1 υποπράκτορας εκτελείται'
      : '$count υποπράκτορες εκτελούνται';

  @override
  String get collapse => 'Σύμπτυξη';

  @override
  String expandRemaining(int count) => count == 1
      ? 'Εμφάνιση 1 ακόμη'
      : 'Εμφάνιση $count ακόμη';

  @override
  String get renameWorkspaceTitle =>
      'Μετονομασία χώρου εργασίας';

  @override
  String get renameSessionTitle =>
      'Μετονομασία συνεδρίας';

  @override
  String get newTitleHint => 'Νέος τίτλος';

  @override
  String get okAction => 'ΟΚ';

  @override
  String get cancelAction => 'Ακύρωση';

  @override
  String deleteWorkspaceTitle(String name) =>
      'Να διαγραφεί ο χώρος εργασίας «$name»;';

  @override
  String get deleteWorkspaceBody =>
      'Οι συνεδρίες του χώρου εργασίας δεν διαγράφονται· μετακινούνται στην '
      'ομάδα «Χωρίς ομάδα».';

  @override
  String get loadingSessions =>
      'Φόρτωση συνεδριών…';

  @override
  String get justNow => 'μόλις τώρα';

  @override
  String minutesAgo(int minutes) => '$minutes λ';

  @override
  String hoursAgo(int hours) => '$hours ώ';

  @override
  String daysAgo(int days) => '$days η';

  @override
  String monthsAgo(int months) => '$months μην';

  @override
  String yearsAgo(int years) => '$years χρ';

  @override
  String get jobsTitle => 'Εργασίες παρασκηνίου';

  @override
  String jobsCount(int count) =>
      'Εργασίες παρασκηνίου ($count)';

  @override
  String get noJobs => 'Χωρίς εργασίες παρασκηνίου';
  @override
  String get loadFailedSessions => 'Η λίστα συνεδριών δεν είναι διαθέσιμη αυτή τη στιγμή';

}
