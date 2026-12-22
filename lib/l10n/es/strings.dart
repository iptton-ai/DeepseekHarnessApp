// 门面组装:es(西班牙语)全部命名空间实现。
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
import 'package:singleman/l10n/es/common.dart';
import 'package:singleman/l10n/es/chat.dart';
import 'package:singleman/l10n/es/connection.dart';
import 'package:singleman/l10n/es/cordis.dart';
import 'package:singleman/l10n/es/pairing.dart';
import 'package:singleman/l10n/es/settings.dart';
import 'package:singleman/l10n/es/trajectory.dart';
import 'package:singleman/l10n/es/workspace.dart';
import 'package:singleman/l10n/es/team.dart';
import 'package:singleman/l10n/es/worktree.dart';

/// 西班牙语门面:10 节齐全即语言完整(缺节编译失败)。
class StringsEs implements AppStrings {
  const StringsEs();

  @override
  final CommonL10n common = const CommonEs();

  @override
  final ChatL10n chat = const ChatEs();

  @override
  final ConnectionL10n connection = const ConnectionEs();

  @override
  final CordisL10n cordis = const CordisEs();

  @override
  final PairingL10n pairing = const PairingEs();

  @override
  final SettingsL10n settings = const SettingsEs();

  @override
  final TrajectoryL10n trajectory = const TrajectoryEs();

  @override
  final WorkspaceL10n workspace = const WorkspaceEs();

  @override
  final TeamL10n team = const TeamEs();

  @override
  final WorktreeL10n worktree = const WorktreeEs();
}
