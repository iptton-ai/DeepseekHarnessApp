// 门面组装:it(意大利语)全部命名空间实现。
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
import 'package:singleman/l10n/it/common.dart';
import 'package:singleman/l10n/it/chat.dart';
import 'package:singleman/l10n/it/connection.dart';
import 'package:singleman/l10n/it/cordis.dart';
import 'package:singleman/l10n/it/pairing.dart';
import 'package:singleman/l10n/it/settings.dart';
import 'package:singleman/l10n/it/trajectory.dart';
import 'package:singleman/l10n/it/workspace.dart';
import 'package:singleman/l10n/it/team.dart';
import 'package:singleman/l10n/it/worktree.dart';

/// 意大利语门面:10 节齐全即语言完整(缺节编译失败)。
class StringsIt implements AppStrings {
  const StringsIt();

  @override
  final CommonL10n common = const CommonIt();

  @override
  final ChatL10n chat = const ChatIt();

  @override
  final ConnectionL10n connection = const ConnectionIt();

  @override
  final CordisL10n cordis = const CordisIt();

  @override
  final PairingL10n pairing = const PairingIt();

  @override
  final SettingsL10n settings = const SettingsIt();

  @override
  final TrajectoryL10n trajectory = const TrajectoryIt();

  @override
  final WorkspaceL10n workspace = const WorkspaceIt();

  @override
  final TeamL10n team = const TeamIt();

  @override
  final WorktreeL10n worktree = const WorktreeIt();
}
