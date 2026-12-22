// 门面组装:sv(瑞典语)全部命名空间实现。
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
import 'package:singleman/l10n/sv/common.dart';
import 'package:singleman/l10n/sv/chat.dart';
import 'package:singleman/l10n/sv/connection.dart';
import 'package:singleman/l10n/sv/cordis.dart';
import 'package:singleman/l10n/sv/pairing.dart';
import 'package:singleman/l10n/sv/settings.dart';
import 'package:singleman/l10n/sv/trajectory.dart';
import 'package:singleman/l10n/sv/workspace.dart';
import 'package:singleman/l10n/sv/team.dart';
import 'package:singleman/l10n/sv/worktree.dart';

/// 瑞典语门面:10 节齐全即语言完整(缺节编译失败)。
class StringsSv implements AppStrings {
  const StringsSv();

  @override
  final CommonL10n common = const CommonSv();

  @override
  final ChatL10n chat = const ChatSv();

  @override
  final ConnectionL10n connection = const ConnectionSv();

  @override
  final CordisL10n cordis = const CordisSv();

  @override
  final PairingL10n pairing = const PairingSv();

  @override
  final SettingsL10n settings = const SettingsSv();

  @override
  final TrajectoryL10n trajectory = const TrajectorySv();

  @override
  final WorkspaceL10n workspace = const WorkspaceSv();

  @override
  final TeamL10n team = const TeamSv();

  @override
  final WorktreeL10n worktree = const WorktreeSv();
}
