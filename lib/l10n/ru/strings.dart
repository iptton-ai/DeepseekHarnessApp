// 门面组装:ru(俄语)全部命名空间实现。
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
import 'package:singleman/l10n/ru/common.dart';
import 'package:singleman/l10n/ru/chat.dart';
import 'package:singleman/l10n/ru/connection.dart';
import 'package:singleman/l10n/ru/cordis.dart';
import 'package:singleman/l10n/ru/pairing.dart';
import 'package:singleman/l10n/ru/settings.dart';
import 'package:singleman/l10n/ru/trajectory.dart';
import 'package:singleman/l10n/ru/workspace.dart';
import 'package:singleman/l10n/ru/team.dart';
import 'package:singleman/l10n/ru/worktree.dart';

/// 俄语门面:10 节齐全即语言完整(缺节编译失败)。
class StringsRu implements AppStrings {
  const StringsRu();

  @override
  final CommonL10n common = const CommonRu();

  @override
  final ChatL10n chat = const ChatRu();

  @override
  final ConnectionL10n connection = const ConnectionRu();

  @override
  final CordisL10n cordis = const CordisRu();

  @override
  final PairingL10n pairing = const PairingRu();

  @override
  final SettingsL10n settings = const SettingsRu();

  @override
  final TrajectoryL10n trajectory = const TrajectoryRu();

  @override
  final WorkspaceL10n workspace = const WorkspaceRu();

  @override
  final TeamL10n team = const TeamRu();

  @override
  final WorktreeL10n worktree = const WorktreeRu();
}
