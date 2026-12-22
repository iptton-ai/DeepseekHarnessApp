// 门面组装:el(希腊语)全部命名空间实现。
import 'package:singleman/l10n/tr.dart';
import 'package:singleman/l10n/sections/common.dart';
import 'package:singleman/l10n/sections/chat.dart';
import 'package:singleman/l10n/sections/connection.dart';
import 'package:singleman/l10n/sections/cordis.dart';
import 'package:singleman/l10n/sections/pairing.dart';
import 'package:singleman/l10n/sections/settings.dart';
import 'package:singleman/l10n/sections/trajectory.dart';
import 'package:singleman/l10n/sections/workspace.dart';
import 'package:singleman/l10n/sections/team.dart';
import 'package:singleman/l10n/sections/worktree.dart';
import 'package:singleman/l10n/el/common.dart';
import 'package:singleman/l10n/el/chat.dart';
import 'package:singleman/l10n/el/connection.dart';
import 'package:singleman/l10n/el/cordis.dart';
import 'package:singleman/l10n/el/pairing.dart';
import 'package:singleman/l10n/el/settings.dart';
import 'package:singleman/l10n/el/trajectory.dart';
import 'package:singleman/l10n/el/workspace.dart';
import 'package:singleman/l10n/el/team.dart';
import 'package:singleman/l10n/el/worktree.dart';

/// 希腊语门面:10 节齐全即语言完整(缺节编译失败)。
class StringsEl implements AppStrings {
  const StringsEl();

  @override
  final CommonL10n common = const CommonEl();

  @override
  final ChatL10n chat = const ChatEl();

  @override
  final ConnectionL10n connection = const ConnectionEl();

  @override
  final CordisL10n cordis = const CordisEl();

  @override
  final PairingL10n pairing = const PairingEl();

  @override
  final SettingsL10n settings = const SettingsEl();

  @override
  final TrajectoryL10n trajectory = const TrajectoryEl();

  @override
  final WorkspaceL10n workspace = const WorkspaceEl();

  @override
  final TeamL10n team = const TeamEl();

  @override
  final WorktreeL10n worktree = const WorktreeEl();
}
