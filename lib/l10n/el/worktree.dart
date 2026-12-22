import 'package:singleman/l10n/sections/worktree.dart';

// worktree 命名空间 el 实现(web forge 面板 checkout.* 词条对齐)。
class WorktreeEl implements WorktreeL10n {
  const WorktreeEl();

  @override
  String get title => 'Worktree';

  @override
  String get kindWorktree => 'Worktree';

  @override
  String get kindProject => 'Φάκελος έργου';

  @override
  String get sectionCheckouts => 'Δημιουργημένα worktree';

  @override
  String get currentBadge => 'Τρέχον';

  @override
  String get inheritedBadge => 'Κληρονομημένο';

  @override
  String get emptyCheckouts =>
      'Αυτή η συνεδρία δεν έχει δημιουργήσει ακόμα worktree.';

  @override
  String get note =>
      'Τα worktree δημιουργούνται από τον πράκτορα μέσω του πρόσθετου Git worktree· όταν αποχωρείτε από ένα worktree, τα αρχεία και ο κλάδος του διατηρούνται.';

  @override
  String get copyPathTooltip => 'Αντιγραφή διαδρομής';

  @override
  String get inWorktreeTooltip => 'Στο δικό του worktree';

  @override
  String get noDirectory => 'Δεν έχει καταγραφεί κατάλογος εργασίας';

  @override
  String kindWorktreeFrom(String base) => 'Worktree · από $base';

  @override
  String branchLine(String branch) => 'Κλάδος $branch';

  @override
  String baseCommitLine(String commit) => 'Βασική υποβολή $commit';

  @override
  String repositoryLine(String root) => 'Αποθετήριο $root';
}
