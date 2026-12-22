import 'package:singleman/l10n/sections/pairing.dart';

// pairing — ελληνική (el) υλοποίηση (σύζευξη, «Πρόσβαση από κινητό»· το
// νομικό κείμενο της πύλης απορρήτου μεταφράστηκε χωρίς εξομαλυντική
// αναδιατύπωση).
class PairingEl implements PairingL10n {
  const PairingEl();

  @override
  String get title => 'Σύζευξη';

  @override
  String get heroSemantics =>
      'Εικονογράφηση τηλεφώνου που συνδέεται με ασφάλεια σε υπολογιστή';

  @override
  String get chooseMethodHint =>
      'Συνδεθείτε με έναν υπολογιστή που εκτελεί DSH — επιλέξτε όποια μέθοδο θέλετε';

  @override
  String get scanPairRecommended => 'Σάρωση QR (προτεινόμενο)';

  @override
  String get pasteInviteRecommended => 'Επικόλληση πρόσκλησης (προτεινόμενο)';

  @override
  String get scanInviteHint =>
      'Σαρώστε τον κωδικό QR στο παράθυρο «Πρόσβαση από κινητό» του Mac — η '
      'διεύθυνση gateway συνοδεύει τον κωδικό· η διεύθυνση που πληκτρολογείται '
      'παρακάτω δεν χρησιμοποιείται';

  @override
  String get pasteInviteHint =>
      'Επικολλήστε τον σύνδεσμο πρόσκλησης που αντιγράφηκε από το παράθυρο '
      '«Πρόσβαση από κινητό» του Mac — η διεύθυνση gateway συνοδεύει την '
      'πρόσκληση· η διεύθυνση που πληκτρολογείται παρακάτω δεν χρησιμοποιείται';

  @override
  String get orManualPairing => 'Ή χειροκίνητη σύζευξη';

  @override
  String detectedInviteHint(String target) => 'Εντοπίστηκε πρόσκληση · $target';

  @override
  String get detectedInviteAction => 'Σύνδεση';

  @override
  String get gatewayLabel => 'Διεύθυνση gateway (χειροκίνητη σύζευξη)';

  @override
  String get gatewayHelper =>
      'Συμπληρώστε τη διεύθυνση gateway → δημιουργήστε κωδικό σύζευξης → '
      'πληκτρολογήστε τον στο παράθυρο «Πρόσβαση από κινητό» του Mac· ένας '
      'γυμνός 10ψήφιος κωδικός επίσης χρησιμοποιεί αυτή τη διεύθυνση';

  @override
  String deviceNameLabel(String name) => 'Αυτή η συσκευή · $name';

  @override
  String get localDeviceName => 'Αυτή η συσκευή';

  @override
  String get namePlaceholder => '…';

  @override
  String invalidInvite(String origin) =>
      '$origin δεν περιέχει έγκυρη πρόσκληση σύζευξης'
      '(σαρώστε τον κωδικό QR από dsh web «Πρόσβαση από κινητό», ή σαρώστε με '
      'την κάμερα συστήματος, πατήστε «Αντιγραφή» στη σελίδα προορισμού και '
      'επικολλήστε εδώ)';

  @override
  String get scanOrigin => 'Σαρωμένο περιεχόμενο';

  @override
  String get clipboardOrigin => 'Περιεχόμενο προχείρου';

  @override
  String get directConnectTitle => "Απευθείας";

  @override
  String directConnectHint(String label) =>
      'Απευθείας σύνδεση με $label (ίδιο LAN / Tailscale, χωρίς πύλη αναμετάδοσης)';

  @override
  String get directConnectAction => "Άμεση σύνδεση";

  @override
  String directConnectFailed(String detail) =>
      'Η άμεση σύνδεση απέτυχε: $detail';

  @override
  String get badAddressFormat =>
      'Μη έγκυρη μορφή διεύθυνσης — υποστηρίζονται μόνο http:// ή https://';

  @override
  String pairStartFailed(String detail) => 'Αποτυχία έναρξης σύζευξης: $detail';

  @override
  String pollFailed(String message) => 'Το polling απέτυχε: $message';

  @override
  String get codeAlreadyUsed =>
      'Αυτός ο κωδικός σύζευξης έχει ήδη χρησιμοποιηθεί. Ξεκινήστε ξανά';

  @override
  String tokenExpiredNotice(String date) =>
      'Το διακριτικό σύζευξης έληξε στις $date. Συνζεύξτε ξανά σαρώνοντας τον κωδικό QR';

  @override
  String get tokenRejectedNotice =>
      'Αυτή η σύζευξη δεν είναι πλέον έγκυρη (το gateway απέρριψε το διακριτικό). Συνζεύξτε ξανά';

  @override
  String get codeExpired => 'Ο κωδικός σύζευξης έληξε. Ξεκινήστε ξανά';

  @override
  String confirmFailed(String detail) =>
      'Αποτυχία επιβεβαίωσης σύζευξης: $detail';

  @override
  String selfCode(String code) => 'Ο κωδικός σας $code';

  @override
  String get waitingNoInvite =>
      'Πληκτρολογήστε αυτόν τον κωδικό στο dsh web «Πρόσβαση από κινητό» του '
      'Mac σας (ή στο pair.sh του τερματικού):';

  @override
  String waitingWithInvite(String label, String authority) =>
      'Η πρόσκληση σάρωσης από $label είναι έτοιμη (gateway $authority)· το '
      'Mac θα αποδεχθεί αυτόματα:';

  @override
  String get codeValidDuration => 'Ισχύει για 10 λεπτά';

  @override
  String get waitingForHost => 'Αναμονή για αποδοχή από τον υπολογιστή…';

  @override
  String get cancelAction => 'Ακύρωση';

  @override
  String get pickMatchingHostCode =>
      'Επιλέξτε τον κωδικό υπολογιστή που ταιριάζει με αυτόν στο τερματικό '
      'του Mac σας';

  @override
  String anchoredHostCode(String formatted) =>
      'Το Mac με οποίο συνδέεστε πρέπει να εμφανίζει κωδικό υπολογιστή '
      '$formatted';

  @override
  String inviteOfferHint(String label) =>
      'Από $label — η πράσινη κάρτα είναι το Mac που σαρώσατε';

  @override
  String get verifyMatchGuidance =>
      'Οι κωδικοί ταιριάζουν με αυτόν που εμφανίζει το Mac-στόχος → πατήστε '
      'το εικονίδιο ✓ σε αυτήν την κάρτα για επιβεβαίωση';

  @override
  String get verifyMismatchWarning =>
      'Εμφανίστηκε κωδικός που δεν ταιριάζει → πιθανώς κακόβουλη σύνδεση: ο '
      'διακομιστής gateway ενδέχεται να έχει παραβιαστεί. Μην τον επιλέξετε';

  @override
  String get scanMatchedBadge => 'Ταίριασμα σάρωσης';

  @override
  String offerSubtitle(String hostLabel, int port) =>
      '$hostLabel · Σήραγγα $port';

  @override
  String get defaultHostName => 'Mac';

  @override
  String get confirming => 'Γίνεται επιβεβαίωση σύζευξης…';

  @override
  String get switchPairedHost => 'Αλλαγή σε συνδυασμένο υπολογιστή';

  @override
  String get tapToSwitchHost => 'Πατήστε για αλλαγή σε αυτόν τον υπολογιστή';

  @override
  String get generatePairingCode => 'Δημιουργία κωδικού σύζευξης';

  @override
  String get qrScanTitle => 'Σάρωση για σύζευξη';

  @override
  String get aimAtQrHint =>
      'Στρέψτε την κάμερα στον κωδικό QR του dsh web «Πρόσβαση από κινητό» στο Mac';

  @override
  String get torchOffTooltip => 'Απενεργοποίηση φακού';

  @override
  String get torchOnTooltip => 'Ενεργοποίηση φακού';

  @override
  String get pasteFromClipboard => 'Επικόλληση από το πρόχειρο';

  @override
  String get cameraDeniedMessage =>
      'Η άδεια κάμερας απορρίφθηκε.\nΔώστε στην DshAPP πρόσβαση στην κάμερα '
      'στις ρυθμίσεις συστήματος και δοκιμάστε ξανά, ή σαρώστε με την κάμερα '
      'συστήματος, πατήστε «Αντιγραφή» στη σελίδα προορισμού και επικολλήστε εδώ.';

  @override
  String cameraUnavailable(String code) =>
      'Η κάμερα δεν είναι διαθέσιμη ($code).\nΜπορείτε να δοκιμάσετε ξανά ή να '
      'επικολλήσετε την πρόσκληση από το πρόχειρο.';

  @override
  String get retryAction => 'Δοκιμή ξανά';

  @override
  String get communityDisclaimer =>
      'Η εφαρμογή είναι έκδοση της κοινότητας χωρίς άμεση σχέση με το επίσημο '
      'έργο DeepSeek Harness· υπάρχει για να καθιστά βολική την πρόσβαση από '
      'κινητό στο DeepSeek Harness υπολογιστών μέσω συσκευών HarmonyOS.';

  @override
  List<String> get summaryPoints => const <String>[
    'Εργαλείο ελέγχου τερματικού για προγραμματιστές του DeepSeek Harness (dsh), φτιαγμένο για προγραμματιστές',
    'Δεν συλλέγει κανένα δεδομένο — χωρίς λογαριασμούς, χωρίς διαφημίσεις, χωρίς στατιστικά, χωρίς ιχνηλάτηση',
    'Δεν παρέχει υπηρεσίες backend ή LLM· οι υπηρεσίες προέρχονται από τον υπολογιστή στον οποίο συνδέεστε εσείς',
    'Οι συνδέσεις δικτύου ξεκινούν μόνο αφού πατήσετε «Αποδοχή»· οι προορισμοί ορίζονται εξ ολοκλήρου από εσάς',
  ];

  @override
  List<PolicySection> get policySections => const <PolicySection>[
    PolicySection('1. Πώς συλλέγουμε και χρησιμοποιούμε πληροφορίες', <String>[
      'Η DshAPP δεν συλλέγει προσωπικά δεδομένα: χωρίς σύστημα λογαριασμών, '
          'χωρίς ταυτοποίηση συσκευής, χωρίς SDK στατιστικών/διαφημίσεων/'
          'ιχνηλάτησης, χωρίς αναφορά καταρρεύσεων.',
      'Το περιεχόμενο των συνεδριών σας μεταφέρεται μόνο μεταξύ της συσκευής '
          'σας και του υπολογιστή που ρυθμίζετε εσείς· δεν μετέχουμε και δεν '
          'το βλέπουμε.',
    ]),
    PolicySection('2. Πώς παρέχονται οι υπηρεσίες', <String>[
      'Η εφαρμογή είναι εργαλείο ελέγχου τερματικού για το εργαλείο '
          'προγραμματισμού DeepSeek Harness (dsh)· δεν παρέχει ίδια υπηρεσίες '
          'backend ή LLM.',
      'Όλες οι υπηρεσίες προέρχονται από το backend με το οποίο συνδέεστε '
          '(εσείς, ο προγραμματιστής) και από το DeepSeek Harness.',
    ]),
    PolicySection('3. Τοπικά δεδομένα και αποθήκευση', <String>[
      'Η εφαρμογή αποθηκεύει μόνο σε αυτή τη συσκευή: διαπιστευτήρια σύζευξης '
          '(token συσκευής), όνομα συσκευής και προτιμήσεις διεπαφής· η '
          'απεγκατάσταση διαγράφει τα πάντα.',
      'Το όνομα συσκευής αποστέλλεται μόνο στο δικό σας gateway κατά τη '
          'σύζευξη/σύνδεση, για τη λίστα «συνδυασμένων συσκευών» στην πλευρά '
          'του υπολογιστή.',
    ]),
    PolicySection('4. Άδειες συστήματος', <String>[
      'Άδεια δικτύου: συνδέεται στους υπολογιστές και το gateway που '
          'ρυθμίζετε, μεταφέροντας συνεδρίες και εντολές ελέγχου.',
      'Άδεια κάμερας (κινητά Android/iOS/OHOS): μόνο για σάρωση QR σύζευξης· '
          'καμία φωτογραφία, καμία βιντεοσκόπηση. Η άρνηση δεν επηρεάζει άλλες '
          'λειτουργίες — παραμένουν διαθέσιμες η χειροκίνητη εισαγωγή και η '
          'σύζευξη μέσω προχείρου. Η έκδοση γραφείου δεν ζητά ποτέ κάμερα.',
    ]),
    PolicySection('5. Τα δικαιώματά σας', <String>[
      'Μπορείτε ανά πάσα στιγμή να ανακαλέσετε άδειες στις ρυθμίσεις '
          'συστήματος· η απεγκατάσταση διαγράφει όλα τα τοπικά δεδομένα· αν '
          'δεν συμφωνείτε με την πολιτική, μπορείτε να κλείσετε την εφαρμογή '
          'οποτεδήποτε.',
    ]),
    PolicySection('6. Ενημερώσεις πολιτικής και επικοινωνία', <String>[
      'Όταν η πολιτική αλλάξει ουσιαστικά, θα ζητήσουμε ξανά τη συγκατάθεσή '
          'σας μέσα στην εφαρμογή.',
      'Για ερωτήσεις ή άσκηση δικαιωμάτων δεδομένων: iptton@gmail.com',
    ]),
  ];

  @override
  String get declinedDialogTitle => 'Απόρριψη και έξοδος;';

  @override
  String get declinedDialogBody =>
      'Η DshAPP δεν μπορεί να χρησιμοποιηθεί χωρίς αποδοχή της Πολιτικής '
      'Απορρήτου. Αν έχετε επιφυλάξεις για συγκεκριμένους όρους, πατήστε '
      '«Ξανασκεφθείτε», ή επικοινωνήστε μαζί μας μέσω email.';

  @override
  String get declineReconsider => 'Ξανασκεφθείτε';

  @override
  String get declineAndExit => 'Απόρριψη και έξοδος';

  @override
  String fullPolicyLine(String url) => 'Πλήρης πολιτική απορρήτου: $url';

  @override
  String get declineAction => 'Απόρριψη';

  @override
  String get agreeAndContinue => 'Αποδοχή και συνέχεια';

  @override
  String get welcomeTitle => 'Καλώς ήρθατε στη DshAPP';

  @override
  String get welcomeSubtitle =>
      'Διαβάστε και αποδεχτείτε την Πολιτική Απορρήτου πριν χρησιμοποιήσετε '
      'την εφαρμογή';
}
