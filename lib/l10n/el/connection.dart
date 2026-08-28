import 'package:singleman/l10n/sections/connection.dart';

// connection — ελληνική (el) υλοποίηση (οι κωδικοί σφαλμάτων σε παρενθέσεις
// παραμένουν αμετάβλητοι).
class ConnectionEl implements ConnectionL10n {
  const ConnectionEl();

  @override
  String get cordisAwaitingApproval =>
      'Σε αναμονή έγκρισης';

  @override
  String get cordisStarting => 'Ξεκινά';

  @override
  String get cordisRunning => 'Εκτελείται';

  @override
  String get cordisClientPending =>
      'Αναμονή για web πελάτη';

  @override
  String get cordisStopped => 'Σταμάτησε';

  @override
  String get cordisFailed => 'Απέτυχε';

  @override
  String get approvalNotPending =>
      'Το αίτημα έγκρισης δεν βρίσκεται πλέον σε εκκρεμότητα';

  @override
  String get approvalAlreadyResolved =>
      'Το αίτημα έγκρισης έχει ήδη διεκπεραιωθεί';

  @override
  String get pluginMissingFromInventory =>
      'Το πρόσθετο δεν βρίσκεται στη λίστα (ενδέχεται να έχει διαγραφεί)';

  @override
  String get pluginNoRunnableVersion =>
      'Το πρόσθετο δεν έχει εκτελέσιμη έκδοση';

  @override
  String get malformedActionResponse =>
      'Μη αναμενόμενη μορφή απόκρισης';

  @override
  String get noRunningInstance => 'Δεν υπάρχει εκτελούμενη παρουσία';

  @override
  String actionFailedReason(String reason) =>
      'Αποτυχία ($reason)';

  @override
  String get actionFailedFallback => 'Η ενέργεια απέτυχε';

  @override
  String get actionTimedOut =>
      'Λήξη χρονικού ορίου της ενέργειας';

  @override
  String get fetchTimedOut =>
      'Λήξη χρονικού ορίου στη λήψη';

  @override
  String transportFailed(String detail) =>
      'Αποτυχία μεταφοράς: $detail';

  @override
  String get presetStandardName => 'Τυπική λειτουργία';

  @override
  String get presetStandardDescription =>
      'Ένας πράκτορας προγραμματισμού με πλήρη δυνατότητες: επεξεργασία '
      'αρχείων, shell, ανάκτηση αρχείων και ιστού, δεξιότητες, σχέδια, στόχοι, '
      'υποπράκτορες και ροές εργασίας.';

  @override
  String get presetCodeName => 'Λειτουργία PTC';

  @override
  String get presetCodeDescription =>
      'Ό,τι προσφέρει η Τυπική λειτουργία, με τα εργαλεία διαθέσιμα μέσω του '
      'Code Mode SDK, ώστε το μοντέλο να συνδυάζει ενέργειες πολλών βημάτων '
      'σε ένα πρόγραμμα TypeScript.';

  @override
  String get presetMinimalName => 'Ελάχιστη λειτουργία';

  @override
  String get presetMinimalDescription =>
      'Πράκτορας προγραμματισμού με μόνο δύο εργαλεία: μόνιμο bash και '
      'str_replace_editor.';

  @override
  String get presetCordisName => 'Λειτουργία δημιουργού';

  @override
  String get presetCordisDescription =>
      'Για τη δημιουργία προσαρμοσμένων προεπιλογών πράκτορα: ό,τι προσφέρει '
      'η Τυπική λειτουργία συν επιθεώρηση runtime, πειράματα με πρόσθετα και '
      'καθοδήγηση συγγραφής προεπιλογών.';

  @override
  String get presetErrInvalid =>
      'Αποτυχία φόρτωσης της λειτουργίας στον υπολογιστή (agent-preset-invalid)';

  @override
  String get presetErrLocked =>
      'Η συνεδρία έχει ήδη ξεκινήσει· η λειτουργία εργασίας είναι κλειδωμένη '
      '(agent-preset-locked)';

  @override
  String get presetErrNotFound =>
      'Η λειτουργία δεν υπάρχει· ο κατάλογος ενδέχεται να άλλαξε '
      '(agent-preset-not-found)';

  @override
  String get presetErrConflict =>
      'Η συνεδρία είναι συνδεδεμένη με άλλη λειτουργία εργασίας '
      '(agent-preset-conflict)';

  @override
  String get presetErrReadOnly =>
      'Αυτή η λειτουργία δεν υποστηρίζει την ενέργεια '
      '(agent-preset-read-only)';

  @override
  String get presetErrBusy =>
      'Η συνεδρία είναι απασχολημένη· δοκιμάστε ξανά σε λίγο (agent-busy)';

  @override
  String get presetErrSessionNotFound =>
      'Η συνεδρία δεν υπάρχει ή έχει διαγραφεί (session-not-found)';

  @override
  String get presetSwitchFailedFallback =>
      'Η αλλαγή απέτυχε';

  @override
  String presetSwitchFailedCode(String code) =>
      'Η αλλαγή απέτυχε ($code)';

  @override
  String get presetStaleMountHint =>
      'Το αρχείο σύνθεσης αυτής της λειτουργίας άλλαξε όσο έτρεχε ο '
      'υπολογιστής (συχνά αναβάθμιση dsh χωρίς επανεκκίνηση)· παλιά και νέα '
      'έκδοση συγκρούονται και οι επαναλήψεις δεν βοηθούν — επανεκκινήστε τον '
      'υπολογιστή dsh για αποκατάσταση';

  @override
  String hostUnreachable(String reason) =>
      'Δεν είναι δυνατή η πρόσβαση στον υπολογιστή: $reason';

  @override
  String get dirListTimeout =>
      'Λήξη χρονικού ορίου στη φόρτωση του καταλόγου';

  @override
  String get dirListFailedFallback =>
      'Αποτυχία φόρτωσης καταλόγου';

  @override
  String get dirUnreadableFallback =>
      'Ο κατάλογος δεν είναι αναγνώσιμος (χωρίς εξουσιοδότηση ή δεν είναι φάκελος)';

  @override
  String get pickerModeBrowse =>
      'Ο υπολογιστής χρησιμοποιεί τον δικό του επιλογέα· η απομακρυσμένη '
      'περιήγηση σε καταλόγους δεν είναι διαθέσιμη';

  @override
  String get pathInvalidFallback => 'Μη έγκυρη διαδρομή';

  @override
  String dirListFailedAt(String path, String base) =>
      'Δεν είναι δυνατή η ανάγνωση «$path»: $base';

  @override
  String get dirExistsFallback =>
      'Υπάρχει ήδη φάκελος με αυτό το όνομα';

  @override
  String get dirCreateFailedFallback =>
      'Αποτυχία δημιουργίας φακέλου';

  @override
  String get pickerModeOperate =>
      'Ο υπολογιστής χρησιμοποιεί τον δικό του επιλογέα· οι απομακρυσμένες '
      'ενέργειες σε καταλόγους δεν είναι διαθέσιμες';

  @override
  String get folderNameInvalidFallback =>
      'Μη έγκυρο όνομα φακέλου';

  @override
  String subagentDiagnosticTitle(String reason) =>
      'Διαγνωστικά ($reason)';

  @override
  String get subagentNotFound =>
      'Ο υποπράκτορας δεν υπάρχει ή έχει λήξει';

  @override
  String get subagentParentUnavailable =>
      'Η γονική συνεδρία δεν είναι διαθέσιμη· δεν μπορεί να γίνει ενέργεια σε '
      'αυτόν τον υποπράκτορα';

  @override
  String get subagentNotResumable =>
      'Ο υποπράκτορας δεν μπορεί να συνεχίσει (μονής χρήσης ή έχει τελειώσει)';

  @override
  String get subagentUnauthorized =>
      'Χωρίς πρόσβαση σε αυτόν τον υποπράκτορα';

  @override
  String get subagentDeliveryUnavailable =>
      'Η παράδοση μηνυμάτων υποπράκτορα είναι προσωρινά μη διαθέσιμη· δοκιμάστε ξανά σε λίγο';

  @override
  String get subagentCatalogDiagnostic =>
      'Ο κατάλογος υποπρακτόρων έχει διαγνωστικά προβλήματα· ορισμένες γραμμές '
      'δεν είναι χρησιμοποιήσιμες';

  @override
  String opFailedTyped(String type) =>
      'Η ενέργεια απέτυχε ($type)';

  @override
  String requestTimeoutDetail(String detail) =>
      'Λήξη χρονικού ορίου αιτήματος: $detail';

  @override
  String opFailedDetail(String detail) =>
      'Η ενέργεια απέτυχε: $detail';

  @override
  String unreachable(String authority, String detail) =>
      'Δεν είναι δυνατή η σύνδεση με $authority: $detail';

  @override
  String connectionInterrupted(String detail) =>
      'Η σύνδεση διακόπηκε: $detail';

  @override
  String tlsHandshakeFailed(String detail) =>
      'Η χειραψία TLS απέτυχε: $detail';

  @override
  String get gatewayResponseNotJson =>
      'Η απόκριση gateway δεν είναι JSON';

  @override
  String get gatewayMissingToken =>
      'Η απόκριση gateway δεν περιλαμβάνει token';

  @override
  String get wrongPassword => 'Εσφαλμένος κωδικός πρόσβασης';

  @override
  String get passwordLoginDisabled =>
      'Η σύνδεση με κωδικό πρόσβασης είναι ανενεργή στο gateway· '
      'χρησιμοποιήστε σύζευξη';

  @override
  String get tooManyAttempts =>
      'Πολλές προσπάθειες· δοκιμάστε ξανά αργότερα';

  @override
  String gatewayHttpError(int status) =>
      'Σφάλμα gateway (HTTP $status)';

  @override
  String get gatewayNotJsonObject =>
      'Η απόκριση gateway δεν είναι αντικείμενο JSON';

  @override
  String get pairCodeConflictRetry =>
      'Σύγκρουση κωδικού σύζευξης· δοκιμάστε ξανά';

  @override
  String unknownCommandName(String name) =>
      'Άγνωστη εντολή /$name';

  @override
  String commandDirectoryNotReady(String name) =>
      'Ο κατάλογος εντολών δεν είναι έτοιμος· αρνήθηκε την εκτέλεση /$name';

  @override
  String commandExecuteFailed(String detail) =>
      'Η εντολή απέτυχε: $detail';

  @override
  String get commandExecuteTimeout =>
      'Λήξη χρονικού ορίου εκτέλεσης εντολής';

  @override
  String get ratingStale =>
      'Η αξιολόγησή σας είναι παρωχημένη· δοκιμάστε ξανά';

  @override
  String noteTooLarge(int maxBytes) =>
      'Η σημείωση είναι υπερβολικά μεγάλη (όριο $maxBytes χαρακτήρες)';

  @override
  String get feedbackReadTimeout =>
      'Λήξη χρονικού ορίου στην ανάγνωση σχολίων';

  @override
  String get ratingSubmitTimeout =>
      'Λήξη χρονικού ορίου στην υποβολή της αξιολόγησης';

  @override
  String get ratingWithdrawTimeout =>
      'Λήξη χρονικού ορίου στην ανάκληση της αξιολόγησης';

  @override
  String imageCountExceeded(int count, int max) =>
      'Πάρα πολλές εικόνες ($count > $max)';

  @override
  String mediaTypeUnsupported(String mediaType) =>
      'Ο τύπος μέσου δεν υποστηρίζεται: $mediaType';

  @override
  String imageTooLarge(int bytes, int max) =>
      'Η εικόνα υπερβαίνει το μέγεθος ($bytes > $max byte)';

  @override
  String pixelsExceeded(int pixels, int max) =>
      'Υπέρβαση πλαισίου pixel ($pixels > $max)';

  @override
  String messageImageBytesExceeded(int total, int max) =>
      'Οι εικόνες του μηνύματος υπερβαίνουν το συνολικό όριο byte ($total > $max)';
}
