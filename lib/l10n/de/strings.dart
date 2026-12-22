// 门面组装:de(德语)全部命名空间实现。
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
import 'package:singleman/l10n/de/common.dart';
import 'package:singleman/l10n/de/chat.dart';
import 'package:singleman/l10n/de/connection.dart';
import 'package:singleman/l10n/de/cordis.dart';
import 'package:singleman/l10n/de/pairing.dart';
import 'package:singleman/l10n/de/settings.dart';
import 'package:singleman/l10n/de/trajectory.dart';
import 'package:singleman/l10n/de/workspace.dart';
import 'package:singleman/l10n/de/team.dart';
import 'package:singleman/l10n/de/worktree.dart';

/// 德语门面:10 节齐全即语言完整(缺节编译失败)。
class StringsDe implements AppStrings {
  const StringsDe();

  @override
  final CommonL10n common = const CommonDe();

  @override
  final ChatL10n chat = const ChatDe();

  @override
  final ConnectionL10n connection = const ConnectionDe();

  @override
  final CordisL10n cordis = const CordisDe();

  @override
  final PairingL10n pairing = const PairingDe();

  @override
  final SettingsL10n settings = const SettingsDe();

  @override
  final TrajectoryL10n trajectory = const TrajectoryDe();

  @override
  final WorkspaceL10n workspace = const WorkspaceDe();

  @override
  final TeamL10n team = const TeamDe();

  @override
  final WorktreeL10n worktree = const WorktreeDe();
}
