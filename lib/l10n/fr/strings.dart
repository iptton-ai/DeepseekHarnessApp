// 门面组装:fr(法语)全部命名空间实现。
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
import 'package:singleman/l10n/fr/common.dart';
import 'package:singleman/l10n/fr/chat.dart';
import 'package:singleman/l10n/fr/connection.dart';
import 'package:singleman/l10n/fr/cordis.dart';
import 'package:singleman/l10n/fr/pairing.dart';
import 'package:singleman/l10n/fr/settings.dart';
import 'package:singleman/l10n/fr/trajectory.dart';
import 'package:singleman/l10n/fr/workspace.dart';
import 'package:singleman/l10n/fr/team.dart';
import 'package:singleman/l10n/fr/worktree.dart';

/// 法语门面:10 节齐全即语言完整(缺节编译失败)。
class StringsFr implements AppStrings {
  const StringsFr();

  @override
  final CommonL10n common = const CommonFr();

  @override
  final ChatL10n chat = const ChatFr();

  @override
  final ConnectionL10n connection = const ConnectionFr();

  @override
  final CordisL10n cordis = const CordisFr();

  @override
  final PairingL10n pairing = const PairingFr();

  @override
  final SettingsL10n settings = const SettingsFr();

  @override
  final TrajectoryL10n trajectory = const TrajectoryFr();

  @override
  final WorkspaceL10n workspace = const WorkspaceFr();

  @override
  final TeamL10n team = const TeamFr();

  @override
  final WorktreeL10n worktree = const WorktreeFr();
}
