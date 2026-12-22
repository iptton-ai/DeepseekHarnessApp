import 'package:singleman/l10n/sections/chat.dart';

// chat — ελληνική (el) υλοποίηση (ερωτηματικό «;», εισαγωγικά « », ορολογία
// κατά το λεξικό dsh web: Ακύρωση/Αντιγράφηκε/Δοκιμή ξανά/Διαγραφή/Αποθήκευση).
class ChatEl implements ChatL10n {
  const ChatEl();

  // ── 审批/问答应答 ──
  @override
  String get approvalChannelUnavailable =>
      'Το κανάλι έγκρισης δεν είναι διαθέσιμο';
  @override
  String get approvalLateProcessed =>
      'Αυτή η έγκριση έχει ήδη διεκπεραιωθεί (καθυστερημένη απάντηση)';
  @override
  String get approvalRejectedFormat =>
      'Η απάντηση έγκρισης απορρίφθηκε: κακοδιατυπωμένη απόκριση';
  @override
  String approvalSendFailed(Object error) =>
      'Αποτυχία αποστολής απάντησης έγκρισης: $error';
  @override
  String get questionChannelUnavailable =>
      'Το κανάλι αλληλεπίδρασης δεν είναι διαθέσιμο';
  @override
  String answerIncomplete(String detail) => 'Η απάντηση είναι ελλιπής: $detail';
  @override
  String get questionLateProcessed =>
      'Αυτή η ερώτηση έχει ήδη διεκπεραιωθεί (καθυστερημένη απάντηση)';
  @override
  String get answerRejectedFormat =>
      'Η απάντηση απορρίφθηκε: κακοδιατυπωμένη απόκριση';
  @override
  String answerSendFailed(Object error) =>
      'Αποτυχία αποστολής απάντησης: $error';
  @override
  String get queueRemoveFailed =>
      'Δεν μπόρεσε να αφαιρεθεί: το μήνυμα ενδέχεται να έχει ήδη αρχίσει να αποστέλλεται';
  @override
  String get steerApplyFailed =>
      'Η παρέμβαση απέτυχε: το μήνυμα ενδέχεται να έχει ήδη αρχίσει να αποστέλλεται';
  @override
  String get imagesNotSupported => 'Η σύνδεση δεν υποστηρίζει αποστολή εικόνων';

  // ── 侧栏与标题栏动作 ──
  @override
  String get settingsTooltip => 'Ρυθμίσεις';
  @override
  String get newSessionTooltip => 'Νέα συνεδρία';
  @override
  String get sessionListTooltip => 'Λίστα συνεδριών';
  @override
  String get expandSidebarTooltip => 'Ανάπτυξη πλευρικής μπάρας';
  @override
  String get collapseSidebarTooltip => 'Σύμπτυξη πλευρικής μπάρας';
  @override
  String get newSessionHereTooltip => 'Νέα συνεδρία (τρέχων χώρος εργασίας)';
  @override
  String get newWorkspaceTooltip => 'Νέος χώρος εργασίας';
  @override
  String get selectSessionFirst => 'Επιλέξτε πρώτα μια συνεδρία';
  @override
  String get searchHint => 'Αναζήτηση σε συνεδρίες ή χώρους εργασίας';
  @override
  String get closeSearchTooltip => 'Κλείσιμο αναζήτησης';
  @override
  String get addWorkspaceTooltip => 'Προσθήκη χώρου εργασίας';
  @override
  String orderModeTooltip(String modeLabel) => 'Ταξινόμηση: $modeLabel';
  @override
  String groupModeTooltip(String modeLabel) => 'Ομαδοποίηση: $modeLabel';

  // ── 远端内容搜索状态行 ──
  @override
  String get searchingStatus => 'Αναζήτηση…';
  @override
  String get remoteSearchUnavailable =>
      'Η αναζήτηση περιεχομένου δεν είναι διαθέσιμη· εμφανίζονται μόνο αντιστοιχίες τίτλων';
  @override
  String searchResultLimit(int count) => count == 1
      ? 'Εμφανίζεται μόνο το πρώτο αποτέλεσμα'
      : 'Εμφανίζονται τα πρώτα $count αποτελέσματα';

  // ── 连接状态横幅与徽标 ──
  @override
  String disconnectReason(String reason) => 'Αποσυνδέθηκε: $reason';
  @override
  String get connectionDownNotice =>
      'Η σύνδεση διακόπηκε. Το προσχέδιο αποθηκεύτηκε· στείλτε ξανά μόλις επανέλθει';
  @override
  String get connectionConnectingNotice =>
      'Σύνδεση στον υπολογιστή· μπορείτε ακόμη να επεξεργαστείτε το προσχέδιο';
  @override
  String get reconnectNow => 'Επανασύνδεση τώρα';
  @override
  String get phaseConnected => 'Συνδέθηκε';
  @override
  String get phaseConnecting => 'Σύνδεση σε εξέλιξη';
  @override
  String get phaseDisconnected => 'Αποσυνδέθηκε · νέα δοκιμή';
  @override
  String connectedGeneration(int generation) =>
      'Συνδέθηκε · γενιά σύνδεσης $generation';

  // ── 历史装载与会话分叉错误 ──
  @override
  String get historyLoadFailedTitle =>
      'Δεν είναι δυνατή η φόρτωση του ιστορικού αυτή τη στιγμή';
  @override
  String get reloadAction => 'Επαναφόρτωση';
  @override
  String historyLoadFailed(Object error) =>
      'Αποτυχία φόρτωσης ιστορικού: $error';
  @override
  String get historyLoadFailedPrefix => 'Αποτυχία φόρτωσης ιστορικού:';
  @override
  String forkFailed(Object error) => 'Η διακλάδωση απέτυχε: $error';

  // ── 会话行菜单与重命名对话框 ──
  @override
  String get renameAction => 'Μετονομασία';
  @override
  String get forkHereAction => 'Διακλάδωση εδώ';
  @override
  String get exportZipAction => 'Εξαγωγή ZIP';
  @override
  String get renameSessionTitle => 'Μετονομασία συνεδρίας';
  @override
  String get newTitleHint => 'Νέος τίτλος';
  @override
  String get cancelAction => 'Ακύρωση';
  @override
  String get confirmAction => 'ΟΚ';
  @override
  String get closeAction => 'Κλείσιμο';
  @override
  String get saveAction => 'Αποθήκευση';
  @override
  String get retryAction => 'Δοκιμή ξανά';
  @override
  String get brandSubtitle => 'Σταθμός εργασίας AI';

  // ── 主机切换 ──
  @override
  String get switchHostTooltip => 'Αλλαγή υπολογιστή';
  @override
  String get addHostPairAction => 'Προσθήκη υπολογιστή (σύζευξη)';

  // ── 空态引导 ──
  @override
  String get emptyHeroImageLabel => 'Εικονογράφηση σταθμού εργασίας DshAPP';
  @override
  String get readyToStartTitle => 'Έτοιμοι να ξεκινήσετε;';
  @override
  String get emptyConversationGuide =>
      'Επιλέξτε μια συνεδρία ή δημιουργήστε μία από την πλευρική μπάρα.\n'
      'Περιγράψτε έναν στόχο, επικολλήστε κώδικα ή χρησιμοποιήστε εντολή /.';
  @override
  String get hintPillCode => 'Συνεργασία σε κώδικα';
  @override
  String get hintPillIdeas => 'Οργάνωση ιδεών';
  @override
  String get hintPillTasks => 'Εκτέλεση εργασιών';
  @override
  String get emptyConversationFooter =>
      'Επιλέξτε ή δημιουργήστε μια συνεδρία για να ξεκινήσετε τη συνομιλία';
  @override
  String get noMatchingSessions => 'Καμία συνεδρία δεν ταιριάζει';
  @override
  String get tryAnotherKeyword => 'Δοκιμάστε άλλη λέξη-κλειδί';
  @override
  String get noSessionsYet => 'Δεν υπάρχουν ακόμη συνεδρίες';
  @override
  String get startWithPlusHint =>
      'Πατήστε + δίπλα σε έναν χώρο εργασίας για να ξεκινήσετε συνομιλία';

  // ── 工作区/工作模式/访问模式选择 ──
  @override
  String get ungroupedLabel => 'Χωρίς ομάδα';
  @override
  String get switchWorkspaceTitle => 'Αλλαγή χώρου εργασίας';
  @override
  String get workModeSheetTitle => 'Λειτουργία εργασίας';
  @override
  String get switchingNow => 'Γίνεται αλλαγή';
  @override
  String get noWorkModesAvailable =>
      'Δεν υπάρχουν διαθέσιμες λειτουργίες εργασίας σε αυτόν τον υπολογιστή';
  @override
  String get defaultLabel => 'Προεπιλογή';
  @override
  String get standardModeLabel => 'Τυπική λειτουργία';
  @override
  String get modelCommandDescription => 'Αλλαγή μοντέλου για αυτή τη συνεδρία';
  @override
  String presetCatalogLoadFailed(String detail) =>
      'Αποτυχία φόρτωσης καταλόγου προεπιλογών: $detail';
  @override
  String workModeSwitchFailed(Object error) => 'Η αλλαγή απέτυχε: $error';
  @override
  String accessSwitchFailed(Object error) => 'Η αλλαγή απέτυχε: $error';
  @override
  String get accessModeSheetTitle => 'Λειτουργία πρόσβασης';
  @override
  String get permissionReadOnly => 'Μόνο ανάγνωση';
  @override
  String get permissionWorkspaceWrite => 'Εγγραφή σε χώρο εργασίας';
  @override
  String get permissionFullAccess => 'Πλήρης πρόσβαση';
  @override
  String get confirmFullAccessTitle => 'Ενεργοποίηση πλήρους πρόσβασης;';
  @override
  String get fullAccessWarningBody =>
      'Η «πλήρης πρόσβαση» (danger-full-access) παρέχει στα εργαλεία '
      'απεριόριστη εξουσιοδότηση στο σύστημα αρχείων και στην εκτέλεση '
      'εντολών.';
  @override
  String get riskAcceptContinue => 'Κατανοώ τον κίνδυνο, συνέχεια';

  // ── goal 面板 dock 与标题栏 ──
  @override
  String get createGoalTitle => 'Νέος στόχος';
  @override
  String get editGoalTitle => 'Επεξεργασία στόχου';
  @override
  String get objectiveHint => 'Περιγραφή στόχου';
  @override
  String goalOperationFailed(Object error) =>
      'Η ενέργεια στόχου απέτυχε: $error';
  @override
  String get trajectoryTooltip => 'Πορεία';
  @override
  String get dismissErrorTooltip => 'Απόρριψη σφάλματος';
  @override
  String commandDirectoryNotReady(String name) =>
      'Ο κατάλογος εντολών δεν είναι έτοιμος· δεν μπορεί ακόμη να εκτιμηθεί '
      '/$name, δοκιμάστε ξανά σε λίγο';
  @override
  String commandExecuteFailed(Object error) => 'Η εντολή απέτυχε: $error';

  // ── composer ──
  @override
  String get composerPlaceholder => 'Γράψτε ένα μήνυμα';
  @override
  String sendFailedFallback(Object error) => 'Αποτυχία αποστολής: $error';
  @override
  String get commandsTooltip => 'Εντολές';
  @override
  String get addImageTooltip => 'Προσθήκη εικόνων';
  @override
  String get modelChipPlaceholder => 'Μοντέλο';
  @override
  String get sendLabel => 'Αποστολή';
  @override
  String get stopLabel => 'Διακοπή';

  // ── 节点流公共控件 ──
  @override
  String get scrollToBottomTooltip => 'Κύλιση στο τέλος';
  @override
  String get loadEarlierLabel => 'Φόρτωση παλαιότερων';
  @override
  String get loadingEarlierLabel => 'Φόρτωση…';

  // ── 用户/助手气泡 ──
  @override
  String get steeringBadge => 'Παρέμβαση';
  @override
  String get copyMessageTooltip => 'Αντιγραφή μηνύματος';
  @override
  String get generatingBadge => 'Δημιουργία';
  @override
  String get copiedTooltip => 'Αντιγράφηκε';
  @override
  String get copyFullTextTooltip => 'Αντιγραφή όλου του κειμένου';
  @override
  String get forkFromHereTooltip => 'Διακλάδωση νέας συνεδρίας από εδώ';

  // ── think 折叠块 ──
  @override
  String get thinkingTitle => 'Διαδικασία σκέψης';
  @override
  String get thinkingEllipsis => 'Σκέφτεται…';
  @override
  String get thinkingBadge => 'Σκέφτεται';
  @override
  String thinkTruncatedSuffix(int total) =>
      '…(περικομμένο· $total χαρακτήρες σύνολο)';
  @override
  String get thinkFullTextTitle => 'Πλήρες κείμενο σκέψης';
  @override
  String get viewFullThinkingLabel => 'Προβολή ολόκληρης της σκέψης';

  // ── κάρτα ομάδας διαδικασίας & έλεγχος γύρου (προβολή βημάτων) ──
  @override
  String get processKindThinking => 'Σκέψη';

  @override
  String get processSummarySeparator => ', ';

  @override
  String processStepsCount(int count) =>
      count == 1 ? '1 βήμα' : '$count βήματα';

  @override
  String turnCompletedTook(String duration) => 'Ολοκληρώθηκε σε $duration';

  @override
  String get turnCompletedLabel => 'Ολοκληρώθηκε';

  @override
  String get turnStoppedLabel => 'Σταματήθηκε';

  @override
  String get turnFailedLabel => 'Αποτυχία';

  @override
  String turnDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds ~/ 60) % 60;
    final s = seconds % 60;
    final parts = <String>[
      if (h > 0) '$h ώ',
      if (seconds >= 60) '$m λεπ',
      '$s δ',
    ];
    return parts.join(' ');
  }

  // ── 工具卡 ──
  @override
  String toolErrorLine(Object error) => 'Σφάλμα: $error';
  @override
  String get toolInputLabel => 'Είσοδος';
  @override
  String get toolOutputLabel => 'Έξοδος';
  @override
  String get clipboardCopiedToast => 'Αντιγράφηκε στο πρόχειρο';
  @override
  String get copyButtonLabel => 'Αντιγραφή';
  @override
  String get viewFullscreenButtonLabel => 'Προβολή σε πλήρη οθόνη';
  @override
  String get copyAllTooltip => 'Αντιγραφή όλων';
  @override
  String get fullscreenCloseTooltip => 'Κλείσιμο';
  @override
  String toolHeaderLine(String toolName) => 'Εργαλείο: $toolName';
  @override
  String callIdLine(String callId) => 'ID κλήσης: $callId';
  @override
  String toolInputBlock(String input) => '\nΕίσοδος:\n$input';
  @override
  String toolOutputBlock(String output) => '\nΈξοδος:\n$output';
  @override
  String toolErrorBlock(String error) => '\nΣφάλμα:\n$error';
  @override
  String displayTruncatedSuffix(int total) =>
      '…(περικομμένο· $total χαρακτήρες σύνολο — προβολή σε πλήρη οθόνη '
      'για τα υπόλοιπα)';
  @override
  String get statusRunning => 'Εκτελείται';
  @override
  String get statusSuccess => 'Επιτυχία';
  @override
  String get statusFailed => 'Αποτυχία';
  @override
  String get statusInterrupted => 'Διακόπηκε';
  @override
  String get toolNameTerminal => 'Εντολή τερματικού';
  @override
  String get toolNameReadFile => 'Ανάγνωση αρχείου';
  @override
  String get toolNameWriteFile => 'Εγγραφή αρχείου';
  @override
  String get toolNameEditFile => 'Επεξεργασία αρχείου';
  @override
  String get toolNameFindFiles => 'Εύρεση αρχείων';
  @override
  String get toolNameSearchContent => 'Αναζήτηση περιεχομένου';
  @override
  String get toolNameUpdateTodos => 'Ενημέρωση λίστας εργασιών';
  @override
  String get toolNameWebSearch => 'Αναζήτηση στον ιστό';
  @override
  String get toolNameRunCode => 'Εκτέλεση κώδικα';
  @override
  String get toolNameAskUser => 'Σας κάνει ερώτηση';
  @override
  String get toolNameManageGoals => 'Διαχείριση στόχων';
  @override
  String get toolNameInvokeSkill => 'Κλήση δεξιότητας';
  @override
  String get toolNameWorkflowCard => 'Ροή εργασίας';
  @override
  String get toolNameSubagent => 'Υποπράκτορας';
  @override
  String get codeCopyTooltip => 'Αντιγραφή κώδικα';

  // ── todo 快照卡 ──
  @override
  String todoAllDone(int total) => total == 1
      ? 'Το πλάνο ολοκληρώθηκε (1 σημείο)'
      : 'Το πλάνο ολοκληρώθηκε ($total σημεία)';
  @override
  String todoProgress(int total, int done) =>
      'Πλάνο: ${total == 1 ? '1 σημείο' : '$total σημεία'} · '
      'ολοκληρωμένα: $done';

  // ── 压缩检查点行 ──
  @override
  String get compactionStartLabel => 'Η συμπύκνωση ξεκίνησε';
  @override
  String get compactionEndLabel => 'Η συμπύκνωση ολοκληρώθηκε';
  @override
  String get compactionSummaryLabel => 'Σύνοψη συμπύκνωσης';
  @override
  String get compactionPruneLabel => 'Καθάρισμα συμπύκνωσης';
  @override
  String get compactionGenericLabel => 'Συμπύκνωση';
  @override
  String compactionMessagesDetail(int count) =>
      count == 1 ? 'Συμπυκνώθηκε 1 μήνυμα' : 'Συμπυκνώθηκαν $count μηνύματα';

  // ── 重试/错误内联细行 ──
  @override
  String retryAttemptRange(int attempt, int maxRetries) =>
      '(προσπάθεια $attempt/$maxRetries)';
  @override
  String retryAttemptSingle(int attempt) => '(προσπάθεια $attempt)';
  @override
  String retryTitle(String attemptSuffix) =>
      attemptSuffix.isEmpty ? 'Δοκιμή ξανά' : 'Δοκιμή ξανά $attemptSuffix';

  // ── 注入上下文行 ──
  @override
  String get contextRecallLabel => 'Ανάκληση πλαισίου';
  @override
  String get contextInjectLabel => 'Έγχυση πλαισίου';

  // ── 命令卡 ──
  @override
  String get commandCardTitle => 'Εντολή';
  @override
  String get commandRunningStatus => 'Εκτέλεση…';

  // ── workflow 运行卡 ──
  @override
  String get workflowCompletedStatus => 'Ολοκληρώθηκε';
  @override
  String get workflowCancelledStatus => 'Ακυρώθηκε';
  @override
  String get workflowInterruptedStatus => 'Διακόπηκε';
  @override
  String get workflowMemberDone => 'Ολοκληρώθηκε';
  @override
  String get workflowMemberCancelled => 'Ακυρώθηκε';
  @override
  String workflowTitled(String name) => 'Ροή εργασίας · $name';
  @override
  String get workflowDefaultPhase => 'Προεπιλεγμένη φάση';
  @override
  String workflowPhaseHeader(String phase) => 'Φάση $phase';
  @override
  String unknownEventLine(String type) => 'Άγνωστο συμβάν: $type';

  // ── 消息反馈(feedback) ──
  @override
  String get feedbackLoadFailed => 'Αποτυχία φόρτωσης σχολίων';
  @override
  String noteTooLarge(int limit) =>
      'Η σημείωση είναι υπερβολικά μεγάλη (όριο $limit χαρακτήρες, '
      'note-too-large)';
  @override
  String get ratingFailed => 'Η αξιολόγηση απέτυχε';
  @override
  String get ratingWithdrawFailed => 'Αποτυχία ανάκλησης της αξιολόγησης';
  @override
  String get rateBeforeNoteError =>
      'Επιλέξτε 👍/👎 πριν αποθηκεύσετε τη σημείωση';
  @override
  String get helpfulTooltip => 'Χρήσιμο';
  @override
  String get notHelpfulTooltip => 'Όχι χρήσιμο';
  @override
  String get noteTooltip => 'Σημείωση';
  @override
  String get feedbackNoteSheetTitle => 'Σημείωση σχολίων μηνύματος';
  @override
  String get currentRatingPositive => 'Τρέχουσα αξιολόγηση: 👍 Χρήσιμο';
  @override
  String get currentRatingNegative => 'Τρέχουσα αξιολόγηση: 👎 Όχι χρήσιμο';
  @override
  String get noteFieldHint => 'Συμπληρωματική σημείωση (προαιρετικό)';

  // ── goal 面板与技能菜单 ──
  @override
  String get goalPhaseActive => 'Ενεργός';
  @override
  String get goalPhasePaused => 'Σε παύση';
  @override
  String get goalPhaseBlocked => 'Μπλοκαρισμένος';
  @override
  String get goalPhaseComplete => 'Ολοκληρώθηκε';
  @override
  String get goalPanelTitle => 'Στόχοι';
  @override
  String goalRoundsStarted(int rounds) =>
      rounds == 1 ? 'Ξεκίνησε 1 γύρος' : 'Ξεκίνησαν $rounds γύροι';
  @override
  String get goalEditChip => 'Επεξεργασία';
  @override
  String get goalPauseChip => 'Παύση';
  @override
  String get goalResumeChip => 'Συνέχιση';
  @override
  String get goalCompleteChip => 'Ολοκλήρωση';
  @override
  String get skillSheetHeader =>
      'Δεξιότητες (το /name αποστέλλεται ως απλό prompt)';
  @override
  String skillCatalogLoadFailed(Object error) => 'Αποτυχία φόρτωσης: $error';

  // ── 图片附件视图与灯箱 ──
  @override
  String get viewFullImageSemantics => 'Προβολή πλήρους εικόνας';
  @override
  String viewImageSemantics(int index) => 'Προβολή εικόνας $index';
  @override
  String get closePreviewSemantics => 'Κλείσιμο';
  @override
  String get imageRetryTapSemantics =>
      'Η εικόνα δεν φορτώθηκε· πατήστε για επαναληπτική δοκιμή';
  @override
  String get retryLoadTooltip => 'Νέα δοκιμή φόρτωσης';

  // ── 会话行状态点 ──
  @override
  String get sessionDotIdle => 'Κατάσταση συνεδρίας: ανενεργή';
  @override
  String get sessionDotRunning => 'Κατάσταση συνεδρίας: εκτελείται';
  @override
  String get sessionDotUnread => 'Κατάσταση συνεδρίας: μη αναγνωσμένα μηνύματα';
  @override
  String get sessionDotNeedsInput => 'Κατάσταση συνεδρίας: αναμονή εισόδου';
  @override
  String get sessionDotError => 'Κατάσταση συνεδρίας: σφάλμα';

  // ── markdown 内嵌图 ──
  @override
  String get markdownImageRetryPrompt =>
      'Η εικόνα δεν φορτώθηκε· πατήστε για επαναληπτική δοκιμή';
  @override
  String get imageAltPlaceholder => '[Εικόνα]';

  // ── 链接外开 ──
  @override
  String get unsupportedLinkMessage =>
      'Αυτός ο τύπος συνδέσμου δεν μπορεί να ανοίξει';
  @override
  String get linkCopiedFallback =>
      'Δεν ήταν δυνατό το άνοιγμα του συνδέσμου· η διεύθυνση αντιγράφηκε';

  // ── 文件查看器 ──
  @override
  String fileLoadFailed(Object error) => 'Αποτυχία φόρτωσης αρχείου: $error';
  @override
  String get fileEmptyLabel => 'Κενό αρχείο';
  @override
  String get fileCopyTooltip => 'Αντιγραφή όλων';
  @override
  String get fileCopiedToast => 'Το περιεχόμενο του αρχείου αντιγράφηκε';
  @override
  String get fileReloadTooltip => 'Ανανέωση';
  @override
  String get fileLoadEarlier => 'Φόρτωση παλαιότερων';
  @override
  String get fileLoadMore => 'Φόρτωση περισσότερων';
  @override
  String get fileEofLabel => 'Τέλος αρχείου';

  // ── 图片拾取 ──
  @override
  String imagePickerOpenFailed(Object error) =>
      'Δεν ήταν δυνατό το άνοιγμα του επιλογέα εικόνων: $error';

  // ── 草稿图缩略图栏 ──
  @override
  String get previewImageSemantics => 'Προεπισκόπηση εικόνας';

  // ── 产出文件行 ──
  @override
  String deliverablesMore(int more) =>
      more == 1 ? '+1 αρχείο' : '+$more αρχεία';
  // ── 一次性操作失败兜底(网络断开时的用户可见反馈)──
  @override
  String actionFailed(Object error) => 'Η ενέργεια απέτυχε: $error';

  @override
  String loadOlderFailed(Object error) =>
      'Αποτυχία φόρτωσης προηγούμενων μηνυμάτων: $error';

  // ── 多选复制 ──
  @override
  String get selectMessagesTooltip => 'Επιλογή μηνυμάτων';
  @override
  String selectedCount(int count) =>
      count == 1 ? '1 επιλεγμένο' : '$count επιλεγμένα';
  @override
  String get copySelectedTooltip => 'Αντιγραφή επιλεγμένων';
  @override
  String copySelectedDone(int count) =>
      count == 1 ? 'Αντιγράφηκε 1 μήνυμα' : 'Αντιγράφηκαν $count μηνύματα';
  @override
  String get copySelectedEmpty => 'Δεν υπάρχει περιεχόμενο για αντιγραφή';
  @override
  String get cancelSelectionTooltip => 'Έξοδος από την επιλογή';

  // ── 会话标题栏 ──
  @override
  String get sessionActionsTooltip => 'Περισσότερες ενέργειες';

  // ── 上下文占用环 ──
  @override
  String contextUsedSemantics(int percent) =>
      'Το πλαίσιο χρησιμοποιείται κατά $percent%';
  @override
  String get contextDetailTitle => 'Χρήση πλαισίου';
  @override
  String get contextSystemLabel => 'Προτροπή συστήματος';
  @override
  String get contextToolsLabel => 'Εργαλεία';
  @override
  String get contextMessagesLabel => 'Μηνύματα';
  @override
  String contextFigures(String used, String total) => '~$used / $total';

  @override
  String get connectionHostOfflineNotice => "Ο κεντρικός υπολογιστής είναι εκτός σύνδεσης, γίνεται επανάληψη";

  @override
  String get connectionNetworkUnreachableNotice => "Αδυναμία σύνδεσης στην πύλη· ελέγξτε το δίκτυο";

  @override
  String get connectionDirectUnreachableNotice => "Η απευθείας σύνδεση LAN έληξε· ελέγξτε Wi-Fi ή Tailscale";

  @override
  String get connectionLocalPluginMissingNotice => "Λείπει το πρόσθετο dsh-mobile από το τοπικό DSH";

  @override
  String get copyCommandAction => "Αντιγραφή εντολής";

  @override
  String exportSucceeded(String path) => 'Εξήχθη σε $path';

  @override
  String get copyPathAction => 'Αντιγραφή διαδρομής';

  @override
  String get pendingSendQueued => 'Σε ουρά (θα σταλεί μόλις επανασυνδεθεί)';

  @override
  String get cancelPendingSend => 'Αναίρεση';
}
