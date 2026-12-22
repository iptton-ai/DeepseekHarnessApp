// 门面组装:pl(波兰语)全部命名空间实现。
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
import 'package:singleman/l10n/pl/common.dart';
import 'package:singleman/l10n/pl/chat.dart';
import 'package:singleman/l10n/pl/connection.dart';
import 'package:singleman/l10n/pl/cordis.dart';
import 'package:singleman/l10n/pl/pairing.dart';
import 'package:singleman/l10n/pl/settings.dart';
import 'package:singleman/l10n/pl/trajectory.dart';
import 'package:singleman/l10n/pl/workspace.dart';
import 'package:singleman/l10n/pl/team.dart';
import 'package:singleman/l10n/pl/worktree.dart';

/// 波兰语门面:10 节齐全即语言完整(缺节编译失败)。
class StringsPl implements AppStrings {
  const StringsPl();

  @override
  final CommonL10n common = const CommonPl();

  @override
  final ChatL10n chat = const ChatPl();

  @override
  final ConnectionL10n connection = const ConnectionPl();

  @override
  final CordisL10n cordis = const CordisPl();

  @override
  final PairingL10n pairing = const PairingPl();

  @override
  final SettingsL10n settings = const SettingsPl();

  @override
  final TrajectoryL10n trajectory = const TrajectoryPl();

  @override
  final WorkspaceL10n workspace = const WorkspacePl();

  @override
  final TeamL10n team = const TeamPl();

  @override
  final WorktreeL10n worktree = const WorktreePl();
}
