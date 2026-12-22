// 门面组装:da(丹麦语)全部命名空间实现。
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
import 'package:singleman/l10n/da/common.dart';
import 'package:singleman/l10n/da/chat.dart';
import 'package:singleman/l10n/da/connection.dart';
import 'package:singleman/l10n/da/cordis.dart';
import 'package:singleman/l10n/da/pairing.dart';
import 'package:singleman/l10n/da/settings.dart';
import 'package:singleman/l10n/da/trajectory.dart';
import 'package:singleman/l10n/da/workspace.dart';
import 'package:singleman/l10n/da/team.dart';
import 'package:singleman/l10n/da/worktree.dart';

/// 丹麦语门面:10 节齐全即语言完整(缺节编译失败)。
class StringsDa implements AppStrings {
  const StringsDa();

  @override
  final CommonL10n common = const CommonDa();

  @override
  final ChatL10n chat = const ChatDa();

  @override
  final ConnectionL10n connection = const ConnectionDa();

  @override
  final CordisL10n cordis = const CordisDa();

  @override
  final PairingL10n pairing = const PairingDa();

  @override
  final SettingsL10n settings = const SettingsDa();

  @override
  final TrajectoryL10n trajectory = const TrajectoryDa();

  @override
  final WorkspaceL10n workspace = const WorkspaceDa();

  @override
  final TeamL10n team = const TeamDa();

  @override
  final WorktreeL10n worktree = const WorktreeDa();
}
