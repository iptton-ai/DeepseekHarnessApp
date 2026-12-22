// 门面组装:uk(乌克兰语)全部命名空间实现。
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
import 'package:singleman/l10n/uk/common.dart';
import 'package:singleman/l10n/uk/chat.dart';
import 'package:singleman/l10n/uk/connection.dart';
import 'package:singleman/l10n/uk/cordis.dart';
import 'package:singleman/l10n/uk/pairing.dart';
import 'package:singleman/l10n/uk/settings.dart';
import 'package:singleman/l10n/uk/trajectory.dart';
import 'package:singleman/l10n/uk/workspace.dart';
import 'package:singleman/l10n/uk/team.dart';
import 'package:singleman/l10n/uk/worktree.dart';

/// 乌克兰语门面:10 节齐全即语言完整(缺节编译失败)。
class StringsUk implements AppStrings {
  const StringsUk();

  @override
  final CommonL10n common = const CommonUk();

  @override
  final ChatL10n chat = const ChatUk();

  @override
  final ConnectionL10n connection = const ConnectionUk();

  @override
  final CordisL10n cordis = const CordisUk();

  @override
  final PairingL10n pairing = const PairingUk();

  @override
  final SettingsL10n settings = const SettingsUk();

  @override
  final TrajectoryL10n trajectory = const TrajectoryUk();

  @override
  final WorkspaceL10n workspace = const WorkspaceUk();

  @override
  final TeamL10n team = const TeamUk();

  @override
  final WorktreeL10n worktree = const WorktreeUk();
}
