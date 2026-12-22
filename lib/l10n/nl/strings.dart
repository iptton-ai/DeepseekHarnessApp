// 门面组装:nl(荷兰语)全部命名空间实现。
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
import 'package:singleman/l10n/nl/common.dart';
import 'package:singleman/l10n/nl/chat.dart';
import 'package:singleman/l10n/nl/connection.dart';
import 'package:singleman/l10n/nl/cordis.dart';
import 'package:singleman/l10n/nl/pairing.dart';
import 'package:singleman/l10n/nl/settings.dart';
import 'package:singleman/l10n/nl/trajectory.dart';
import 'package:singleman/l10n/nl/workspace.dart';
import 'package:singleman/l10n/nl/team.dart';
import 'package:singleman/l10n/nl/worktree.dart';

/// 荷兰语门面:10 节齐全即语言完整(缺节编译失败)。
class StringsNl implements AppStrings {
  const StringsNl();

  @override
  final CommonL10n common = const CommonNl();

  @override
  final ChatL10n chat = const ChatNl();

  @override
  final ConnectionL10n connection = const ConnectionNl();

  @override
  final CordisL10n cordis = const CordisNl();

  @override
  final PairingL10n pairing = const PairingNl();

  @override
  final SettingsL10n settings = const SettingsNl();

  @override
  final TrajectoryL10n trajectory = const TrajectoryNl();

  @override
  final WorkspaceL10n workspace = const WorkspaceNl();

  @override
  final TeamL10n team = const TeamNl();

  @override
  final WorktreeL10n worktree = const WorktreeNl();
}
