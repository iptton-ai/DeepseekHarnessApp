import 'package:singleman/l10n/sections/settings.dart';

// settings — ελληνική (el) υλοποίηση (οι λέξεις πρωτοκόλλου provider/
// model-unavailable/danger-full-access και τα παραδείγματα εντολών μένουν ως
// έχουν· απλός πληθυντικός με μικρές διακλαδώσεις, χωρίς ICU).
class SettingsEl implements SettingsL10n {
  const SettingsEl();

  @override
  String get language => 'Γλώσσα';

  @override
  String get settingsTitle => 'Ρυθμίσεις';

  @override
  String get refreshing => 'Ανανέωση σε εξέλιξη…';

  @override
  String get refreshTooltip => 'Ανανέωση';

  @override
  String get sectionSession => 'Συνεδρία';

  @override
  String get sectionConnection => 'Σύνδεση';

  @override
  String get sectionAppearance => 'Εμφάνιση';

  @override
  String get sectionProviders => 'Πάροχοι μοντέλων';

  @override
  String get sectionGeneral => 'Γενικά';

  @override
  String get noProviders => 'Δεν υπάρχουν διαθέσιμοι πάροχοι';

  @override
  String reloadFailed(String detail) => 'Η ανανέωση απέτυχε: $detail';

  @override
  String operationFailed(String detail) => 'Η ενέργεια απέτυχε: $detail';

  @override
  String get conflictReloaded =>
      'Η διαμόρφωση άλλαξε αλλού· φορτώθηκε η πιο πρόσφατη έκδοση';

  @override
  String get pickModel => 'Επιλογή μοντέλου';

  @override
  String get pickModelSubtitle =>
      'Επιλέξτε μοντέλο και προσπάθεια συλλογισμού για την τρέχουσα συνεδρία';

  @override
  String get startPairing => 'Έναρξη σύζευξης';

  @override
  String get startPairingSubtitle =>
      'Δημιουργήστε κωδικό σύζευξης με υπολογιστή που εκτελεί DSH';

  @override
  String get addHost => 'Προσθήκη υπολογιστή (σύζευξη)';

  @override
  String get addHostSubtitle =>
      'Δημιουργήστε κωδικό σύζευξης με άλλον υπολογιστή που εκτελεί DSH';

  @override
  String get deviceNameTitle => 'Όνομα συσκευής';

  @override
  String deviceNameWithValue(String value) => 'Όνομα συσκευής · $value';

  @override
  String get deviceNameSubtitle =>
      'Εμφανίζεται στον υπολογιστή κατά τη σύζευξη';

  @override
  String get connected => 'Συνδεδεμένο';

  @override
  String connectedWith(String machine) => 'Συνδεδεμένο · $machine';

  @override
  String get connectedSessionsAvailable => 'Συνδεδεμένο · διαθέσιμες συνεδρίες';

  @override
  String get disconnected => 'Μη συνδεδεμένο';

  @override
  String disconnectedWith(String machine) => '$machine · μη συνδεδεμένο';

  @override
  String get reconnectingLost =>
      'Η σύνδεση χάθηκε, γίνεται αυτόματη επανασύνδεση';

  @override
  String get dshOnline =>
      'Η υπηρεσία DSH είναι συνδεδεμένη, διαθέσιμες συνεδρίες';

  @override
  String get tapToSwitchHost => 'Πατήστε για αλλαγή σε αυτόν τον υπολογιστή';

  @override
  String get reconnect => 'Επανασύνδεση';

  @override
  String get removeHost => 'Αφαίρεση υπολογιστή';

  @override
  String removeHostActiveBody(String name) =>
      'Τα διαπιστευτήρια σύζευξης του «$name» θα αφαιρεθούν· η τρέχουσα '
      'σύνδεση θα αλλάξει σε άλλον συνδυασμένο υπολογιστή. Η πράξη δεν '
      'μπορεί να αναιρεθεί.';

  @override
  String removeHostInactiveBody(String name) =>
      'Τα διαπιστευτήρια σύζευξης του «$name» θα αφαιρεθούν. Η πράξη δεν '
      'μπορεί να αναιρεθεί.';

  @override
  String get delete => 'Διαγραφή';

  @override
  String get cancel => 'Ακύρωση';

  @override
  String get routableBadge => 'Δρομολογήσιμο';

  @override
  String get notConfigured => 'Χωρίς διαμόρφωση';

  @override
  String get customBadge => 'Προσαρμοσμένο';

  @override
  String get defaultPermissionPreset =>
      'Προεπιλεγμένη προεπιλογή εξουσιοδοτήσεων';

  @override
  String permissionUpdatedTo(String preset) =>
      'Η προεπιλεγμένη εξουσιοδότηση ενημερώθηκε σε $preset';

  @override
  String get notSet => 'Δεν έχει οριστεί';

  @override
  String get dangerConfirmTitle => 'Επιβεβαίωση κινδύνου: πλήρης πρόσβαση';

  @override
  String get dangerConfirmBody =>
      'Η πλήρης πρόσβαση (danger-full-access) παρέχει στα εργαλεία '
      'απεριόριστη εξουσιοδότηση στο σύστημα αρχείων και στην εκτέλεση '
      'εντολών, επηρεάζοντας όλες τις συνεδρίες που δημιουργούνται στη '
      'συνέχεια. Επιβεβαιώστε ότι κατανοείτε και αποδέχεστε τον κίνδυνο.';

  @override
  String get dangerConfirmAccept => 'Κατανοώ τον κίνδυνο, συνέχεια';

  @override
  String get apiKeyRequired => 'Εισάγετε κλειδί API';

  @override
  String get credentialRefMissing =>
      'Ο πάροχος δεν έχει συσχετισμένη αναφορά διαπιστευτηρίων· το κλειδί δεν '
      'μπορεί να γραφτεί';

  @override
  String get keySaved => 'Το κλειδί αποθηκεύτηκε';

  @override
  String get invalidBaseUrl => 'Εισάγετε έγκυρη διεύθυνση HTTP ή HTTPS';

  @override
  String get baseUrlSaved => 'Το Base URL αποθηκεύτηκε';

  @override
  String get modelsUpdated => 'Η λίστα μοντέλων ενημερώθηκε';

  @override
  String get deleteProvider => 'Διαγραφή παρόχου';

  @override
  String deleteProviderBody(String name, String? credentialRef) {
    final refNote = credentialRef != null
        ? ', καθώς και τη συσχετισμένη αναφορά διαπιστευτηρίων του '
              '$credentialRef'
        : '';
    return 'Η διαμόρφωση του «$name» θα διαγραφεί$refNote. '
        'Η πράξη δεν μπορεί να αναιρεθεί.';
  }

  @override
  String get deleted => 'Διαγράφηκε';

  @override
  String get apiKeyLabel => 'Κλειδί API';

  @override
  String get configuredBadge => 'Ρυθμισμένο';

  @override
  String get apiKeyHint =>
      'Εισάγετε κλειδί για παράκαμψη (μόνο εγγραφή, δεν εμφανίζεται ποτέ '
      'ευκρινώς)';

  @override
  String get showKeyTooltip => 'Εμφάνιση κλειδιού';

  @override
  String get hideKeyTooltip => 'Απόκρυψη κλειδιού';

  @override
  String get saving => 'Αποθήκευση…';

  @override
  String get saveKey => 'Αποθήκευση κλειδιού';

  @override
  String get baseUrlLabel => 'Base URL';

  @override
  String get saveBaseUrl => 'Αποθήκευση Base URL';

  @override
  String get modelsLabel => 'Μοντέλα';

  @override
  String get noModels => 'Δεν υπάρχουν μοντέλα ακόμη';

  @override
  String get discovering => 'Λήψη…';

  @override
  String get discoverModelsAction => 'Λήψη διαθέσιμων μοντέλων';

  @override
  String discoverFailed(String detail) => 'Η λήψη απέτυχε: $detail';

  @override
  String get discoveredEmpty =>
      'Το αίτημα στάθηκε επιτυχές, αλλά δεν βρέθηκαν χρησιμοποιήσιμα μοντέλα';

  @override
  String get availableModelsLabel =>
      'Διαθέσιμα μοντέλα (επιλέξτε και εφαρμόστε)';

  @override
  String get applying => 'Εφαρμογή…';

  @override
  String get applySelectedModels => 'Εφαρμογή επιλεγμένων μοντέλων';

  @override
  String get deleting => 'Διαγραφή…';

  @override
  String get providerKeyConfigured => 'Το κλειδί είναι ρυθμισμένο';

  @override
  String get credentialsMissing => 'Λείπουν διαπιστευτήρια';

  @override
  String get credentialsNoRef => 'Χωρίς αναφορά διαπιστευτηρίων';

  @override
  String get semanticCredentialsConfigured => 'Διαπιστευτήρια ρυθμισμένα';

  @override
  String get semanticCredentialsNone => 'Χωρίς ρυθμισμένα διαπιστευτήρια';

  @override
  String get readOnlyNotice =>
      'Η τρέχουσα διαμόρφωση είναι μόνο για ανάγνωση· μπορείτε να δείτε το '
      'περιεχόμενο αλλά όχι να αποθηκεύσετε ή να διαγράψετε.';

  @override
  String get privilegeNote =>
      'Οι πάροχοι μοντέλων και οι γενικές ρυθμίσεις είναι διαθέσιμες μόνο σε '
      'επιτραπέζια σύνδεση ίδιας μηχανής (loopback) ή σε πιστοποιημένη '
      'απομακρυσμένη σύνδεση';

  @override
  String get retry => 'Δοκιμή ξανά';

  @override
  String get connectHostTitle => 'Σύνδεση με υπολογιστή DSH';

  @override
  String get connectLanHelper =>
      'Οι υπολογιστές LAN απαιτούν dsh web --host <IP> --trusted-host <authority>';

  @override
  String get connectAction => 'Σύνδεση';

  @override
  String get privilegeHiddenNote =>
      'Αυτή η λειτουργία είναι διαθέσιμη μόνο σε επιτραπέζια σύνδεση ίδιας '
      'μηχανής (loopback)';

  @override
  String loadFailed(String error) => 'Αποτυχία φόρτωσης: $error';

  @override
  String get unroutableWarning =>
      'Ο τρέχων provider δεν μπορεί να δρομολογηθεί: οι αποστολές θα '
      'επιστρέφουν model-unavailable';

  @override
  String get reasoningEffortLabel => 'Προσπάθεια συλλογισμού';

  @override
  String get selectModel => 'Επιλογή μοντέλου';

  @override
  String get apply => 'Εφαρμογή';

  @override
  String get deviceNameInvalid =>
      'Το όνομα δεν μπορεί να είναι κενό ή «localhost» (1–32 χαρακτήρες)';

  @override
  String get deviceNameFieldLabel => 'Όνομα συσκευής';

  @override
  String get deviceNameHint => 'π.χ. iPhone-Μελέτη ή Android-Pixel8';

  @override
  String get save => 'Αποθήκευση';

  @override
  String get themeSaveFailedRestored =>
      'Αποτυχία αποθήκευσης θέματος· επαναφέρθηκε η προηγούμενη επιλογή σας';

  @override
  String get themeLight => 'Φωτεινό';

  @override
  String get themeDark => 'Σκούρο';

  @override
  String get themeSystem => 'Σύστημα';

  @override
  String themeSegmentSemantics(String label) => 'Θέμα: $label';

  @override
  String get welcomeEyebrow => 'Ο σταθμός εργασίας AI σου';

  @override
  String get welcomeTitle => 'Καλώς ήρθατε στη DshAPP';

  @override
  String get welcomeBody =>
      'Η DshAPP είναι το πρόγραμμα-πελάτης Flutter του GUI dsh για την '
      'επιφάνεια εργασίας, σε δύο μορφές: επιτραπέζια και κινητή. Η '
      'επιτραπέζια προσφέρει πλήρεις δυνατότητες χώρου εργασίας και '
      'ρυθμίσεων· η κινητή είναι βελτιστοποιημένη για οθόνη αφής με τις '
      'καθημερινές ενέργειες ένα πάτημα μακριά — οι δύο μορφές '
      'μοιράζονται τις ίδιες συνεδρίες και τη βάση διαμόρφωσης.';

  @override
  List<String> get welcomeTags => const <String>[
    'Επιτραπέζιο + κινητό',
    'Συγχρονισμός συνεδριών',
    'Βελτιστοποιημένο για οθόνη αφής',
  ];

  @override
  String get connectStepEyebrow => 'Συνδέσεις — ξεκάθαρες και ελεγχόμενες';

  @override
  String get connectStepTitle => 'Μορφές σύνδεσης';

  @override
  String get connectStepBody =>
      'Οι συνδέσεις loopback ή πιστοποιημένες απομακρυσμένες ξεκλειδώνουν '
      'πλήρεις ρυθμίσεις, διαπιστευτήρια και διαμόρφωση μοντέλων. Οι μη '
      'πιστοποιημένες συνδέσεις LAN διατηρούν τις βασικές δυνατότητες '
      'συνομιλίας, έγκρισης και ουράς· τα προνομιούχα πάνελ κρύβονται '
      'αυτόματα. Βεβαιωθείτε ότι εμπιστεύεστε τον υπολογιστή πριν '
      'συνδεθείτε.';

  @override
  List<String> get connectStepTags => const <String>[
    'Loopback · πλήρης λειτουργικότητα',
    'Πιστοποιημένη απομακρυσμένη · πλήρης λειτουργικότητα',
    'LAN · βασική λειτουργικότητα',
  ];

  @override
  String get readyEyebrow => 'Όλα έτοιμα';

  @override
  String get readyTitle => 'Ξεκινήστε';

  @override
  String get readyBody =>
      'Δημιουργήστε ή επιλέξτε μια συνεδρία για να ξεκινήσετε συνομιλία· '
      'αλλάξτε χώρο εργασίας από την πλευρική μπάρα, και ανοίξτε τις '
      'Ρυθμίσεις όποτε θέλετε στο κάτω μέρος της για εμφάνιση, σύνδεση '
      'και μοντέλα. Καλή συνέχεια!';

  @override
  List<String> get readyTags => const <String>[
    'Επιλέξτε συνεδρία',
    'Αλλάξτε χώρο εργασίας',
    'Προσαρμογή ανά πάσα στιγμή',
  ];

  @override
  String get onboardingBack => 'Πίσω';

  @override
  String get onboardingNext => 'Επόμενο';

  @override
  String get onboardingFinish => 'Τέλος';

  @override
  String get attentionTitle => 'Χρειάζεται την προσοχή σας';

  @override
  String get attentionEmpty => 'Τίποτα σε εκκρεμότητα';

  @override
  String get attendLater => 'Αργότερα';

  @override
  String get awaitingApprovalAndAnswer => 'Σε αναμονή έγκρισης και απάντησης';

  @override
  String get awaitingApproval => 'Σε αναμονή έγκρισης';

  @override
  String get awaitingAnswer => 'Σε αναμονή απάντησης';

  @override
  String get todoPanelTitle => 'Εργασίες';

  @override
  String todoDone(int n) => n == 1 ? '$n ολοκληρωμένη' : '$n ολοκληρωμένες';

  @override
  String todoInProgress(int n) => '$n σε εξέλιξη';

  @override
  String todoPending(int n) => '$n σε εκκρεμότητα';

  @override
  String get todoSummaryEmpty => '0 σημεία';

  @override
  String statsTurnsSteps(int turns, int steps) =>
      '${_count(turns, 'γύρος', 'γύροι')} · '
      '${_count(steps, 'βήμα', 'βήματα')}';

  @override
  String statsLlmDuration(String duration) => 'LLM $duration';

  @override
  String statsToolDuration(String duration) => 'Εργαλεία $duration';

  @override
  String statsTtftMean(String duration) => 'Μέσος TTFT $duration';

  @override
  String statsCacheHit(int percent) => 'Επιτυχίες cache $percent%';

  @override
  String statsTokensIO(String input, String output) =>
      'είσοδος $input · έξοδος $output';

  @override
  String get chooseDirectory => 'Επιλογή καταλόγου';

  @override
  String get closeTooltip => 'Κλείσιμο';

  @override
  String get homeCrumb => 'Αρχική';

  @override
  String get showHiddenEntries => 'Εμφάνιση κρυφών στοιχείων';

  @override
  String get folderNameHint => 'Νέο όνομα φακέλου';

  @override
  String get createFolder => 'Δημιουργία';

  @override
  String get chooseThisDirectory => 'Χρήση αυτού του καταλόγου';

  @override
  String get directoryEmpty => 'Ο κατάλογος είναι κενός';

  /// `1 γύρος` / `3 γύροι` απλός πληθυντικός.
  static String _count(int n, String one, String many) =>
      n == 1 ? '$n $one' : '$n $many';
  // ---- 消息多选 ----
  @override
  String get selectAuxiliaryTitle => 'Να περιλαμβάνονται σκέψη και εργαλεία';
  @override
  String get selectAuxiliarySubtitle =>
      'Όταν είναι ενεργή, η επιλογή μπορεί να περιλαμβάνει το κείμενο της σκέψης και των κλήσεων εργαλείων';

  // ---- προβολή βημάτων εργασίας ----
  @override
  String get transcriptViewTitle => 'Λεπτομέρειες εργασίας';

  @override
  String get transcriptViewSubtitle =>
      'Επιλέξτε πόσες λεπτομέρειες για τις κλήσεις εργαλείων θα εμφανίζονται';

  @override
  String get transcriptModeCompact => 'Συμπαγής';

  @override
  String get transcriptModeStandard => 'Κανονικό';

  @override
  String get transcriptModeDetailed => 'Αναλυτικό';

  @override
  String get transcriptModeVerbose => 'Πλήρως αναπτυγμένο';
}
