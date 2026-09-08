import 'package:singleman/l10n/sections/cordis.dart';

// cordis — ελληνική (el) υλοποίηση (όροι: πρόσθετο, υποπράκτορας, δεξιότητα,
// παρέμβαση).
class CordisEl implements CordisL10n {
  const CordisEl();

  @override
  String get pluginsTitle => 'Πρόσθετα';

  @override
  String runningCountShort(int count) =>
      count == 1 ? '1 εκτελείται' : '$count εκτελούνται';

  @override
  String get pendingApprovalChip => 'Σε αναμονή έγκρισης';

  @override
  String get approvalRunAction => 'Εκτέλεση';

  @override
  String get approvalUpdateAction => 'Ενημέρωση';

  @override
  String approvalLine(String pluginId, String action) =>
      '$pluginId · η ενέργεια «$action» ζητά έγκριση';

  @override
  String get declineAction => 'Απόρριψη';

  @override
  String get trustAndApprove => 'Εμπιστοσύνη και έγκριση';

  @override
  String get approveAction => 'Έγκριση';

  @override
  String headerCounts(int approvals, int running) =>
      '$approvals σε εκκρεμότητα · $running εκτελούνται';

  @override
  String get refreshTooltip => 'Ανανέωση';

  @override
  String get fetchFailedFallback => 'Αποτυχία λήψης';

  @override
  String get sectionThisSession => 'Αυτή η συνεδρία';

  @override
  String get sectionOtherSessions => 'Άλλες συνεδρίες';

  @override
  String get sectionAllPlugins => 'Όλα τα πρόσθετα';

  @override
  String sessionOwnerLine(String shortId) =>
      'Συνεδρία $shortId';

  @override
  String get emptyInventory =>
      'Δεν υπάρχουν δυναμικά πρόσθετα σε αυτόν τον υπολογιστή';

  @override
  String get runAction => 'Εκτέλεση';

  @override
  String get updateAction => 'Ενημέρωση';

  @override
  String get stopAction => 'Διακοπή';

  @override
  String get removePluginTitle => 'Αφαίρεση πρόσθετου';

  @override
  String removePluginBody(String pluginId, int versionCount) {
    final versionWord =
        versionCount == 1 ? 'έκδοση' : 'εκδόσεις';
    return 'Αφαιρεί το $pluginId και όλες τις $versionCount $versionWord. '
        'Η πράξη δεν μπορεί να αναιρεθεί.';
  }

  @override
  String get removeAction => 'Αφαίρεση';

  @override
  String get cancelAction => 'Ακύρωση';

  @override
  String approvalToast(String name) =>
      'Το πρόσθετο «$name» ζητά έγκριση';

  @override
  String get viewAction => 'Προβολή';

  @override
  String subagentsTotal(int count) => count == 1
      ? '1 υποπράκτορας'
      : '$count υποπράκτορες';

  @override
  String subagentsRunning(int count, int running) =>
      '${count == 1 ? '1 υποπράκτορας' : '$count υποπράκτορες'}, '
      '${running == 1 ? '1 εκτελείται' : '$running εκτελούνται'}';

  @override
  String get catalogTitle => 'Υποπράκτορες';

  @override
  String get parentUnavailableBanner =>
      'Η γονική συνεδρία τελείωσε· οι υποπράκτορες είναι μόνο για προβολή και '
      'δεν μπορούν να συνεχίσουν';

  @override
  String get refreshFailedNote =>
      'Ο κατάλογος δεν κατάφερε να ανανεωθεί — παρακάτω εμφανίζεται το τελευταίο '
      'γνωστό περιεχόμενο';

  @override
  String get loadingSubagentsRow =>
      'Φόρτωση υποπρακτόρων…';

  @override
  String get emptySubagentsRow =>
      'Δεν υπάρχουν υποπράκτορες';

  @override
  String diagnosticLine(Object reason) =>
      'Διαγνωστικά ($reason)';

  @override
  String get diagnosticUnavailableSubtitle =>
      'Αυτός ο υποπράκτορας δεν είναι διαθέσιμος';

  @override
  String get modeContinuable => 'Μπορεί να συνεχιστεί';

  @override
  String get modeOneShot => 'Μονής χρήσης';

  @override
  String get statusRunning => 'Εκτελείται';

  @override
  String get collapseBranchTooltip => 'Σύμπτυξη';

  @override
  String get expandBranchTooltip =>
      'Ανάπτυξη υποεπίπεδων';

  @override
  String get sentToast => 'Απεστάλη';

  @override
  String get interruptRequestedToast =>
      'Ζητήθηκε διακοπή';

  @override
  String get loadOlderButton =>
      'Φόρτωση παλαιότερων';

  @override
  String partialEventsError(String error) =>
      'Ορισμένα συμβάντα δεν φορτώθηκαν: $error';

  @override
  String get noEventsYet =>
      'Αυτός ο υποπράκτορας δεν έχει συμβάντα ακόμη';

  @override
  String get viewRawEventsButton =>
      'Προβολή ακατέργαστων συμβάντων';

  @override
  String get rawEventsTitle => 'Ακατέργαστα συμβάντα';

  @override
  String get closeTooltip => 'Κλείσιμο';

  @override
  String get emptyEventText => '(χωρίς κείμενο)';

  @override
  String truncatedEventText(int total) =>
      '…(περικομμένο· $total χαρακτήρες σύνολο)';

  @override
  String get roleUser => 'Χρήστης';

  @override
  String get roleAssistant => 'Βοηθός';

  @override
  String get retryAction => 'Δοκιμή ξανά';

  @override
  String get composerRunningDisabled =>
      'Ο υποπράκτορας εκτελείται — η εισαγωγή είναι απενεργοποιημένη';

  @override
  String get interruptingLabel => 'Γίνεται διακοπή…';

  @override
  String get oneShotEndedNote =>
      'Εκτέλεση μονής χρήσης. Έχει τελειώσει και δεν μπορεί να συνεχίσει';

  @override
  String get parentGoneNote =>
      'Η γονική συνεδρία δεν είναι διαθέσιμη· ο υποπράκτορας δεν μπορεί να '
      'συνεχίσει';

  @override
  String get continueInputHint =>
      'Μήνυμα συνέχισης…';

  @override
  String get sendAction => 'Αποστολή';

  @override
  String get menuTitleCommandsSkills =>
      'Εντολές και δεξιότητες';

  @override
  String get menuTitleAll =>
      'Εντολές, δεξιότητες και πρόσθετα';

  @override
  String get searchCommandsSkillsHint =>
      'Αναζήτηση σε εντολές ή δεξιότητες';

  @override
  String get searchAllHint =>
      'Αναζήτηση σε εντολές, δεξιότητες ή πρόσθετα';

  @override
  String loadFailedMessage(String? detail) =>
      'Αποτυχία φόρτωσης: ${detail ?? 'άγνωστο σφάλμα'}';

  @override
  String get groupCommandsHeader => 'Εντολές';

  @override
  String get groupSkillsHeader => 'Δεξιότητες';

  @override
  String get groupPluginsHeader => 'Πρόσθετα';

  @override
  String get emptyNoCommands =>
      'Δεν υπάρχουν διαθέσιμες εντολές ή δεξιότητες';

  @override
  String get emptyNoMatches => 'Καμία αντιστοιχία';

  @override
  String inputHintSuffix(String hint) =>
      'Είσοδος: $hint';

  @override
  String get degradedAgentBusy =>
      'Αυτή η συνεδρία δεν παρέχει εντολές (συνεδρία υποπρακτόρου)';

  @override
  String get degradedCatalogPrefix =>
      'Αποτυχία φόρτωσης καταλόγου εντολών';

  @override
  String get approvalRespondFailed =>
      'Αποτυχία διεκπεραίωσης της έγκρισης. Δοκιμάστε ξανά';

  @override
  String get approvalCardTitle => 'Αίτημα έγκρισης';

  @override
  String get processingLabel => 'Διεκπεραίωση…';

  @override
  String get allowOnceAction => 'Να επιτραπεί μία φορά';

  @override
  String get questionFormTitle =>
      'Ερώτηση του πράκτορα';

  @override
  String get laterAction => 'Αργότερα';

  @override
  String get submitAction => 'Υποβολή';

  @override
  String get customAnswerHint =>
      'Προσθέστε δική σας απάντηση (προαιρετικό)';

  @override
  String queueDockTitle(int count) =>
      'Μηνύματα σε αναμονή ($count)';

  @override
  String get removeItemTooltip => 'Αφαίρεση';

  @override
  String get steerTooltip =>
      'Αποστολή ως παρέμβαση';

  @override
  String get steerDisabledTooltip =>
      'Οι παρεμβολές επιτρέπονται μόνο κατά την εκτέλεση';

  @override
  String get previewEmptyMessage =>
      '(κενό περιεχόμενο μηνύματος)';

  @override
  String get previewNonTextMessage =>
      '(μήνυμα μη κειμένου)';
  @override
  String get degradedSkills => 'Αποτυχία φόρτωσης καταλόγου δεξιοτήτων· μόνο εντολές';

}
