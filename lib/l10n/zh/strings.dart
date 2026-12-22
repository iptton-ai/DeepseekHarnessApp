// 门面组装:zh(中文,产品发源语言)全部命名空间实现。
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
import 'package:singleman/l10n/zh/common.dart';
import 'package:singleman/l10n/zh/chat.dart';
import 'package:singleman/l10n/zh/connection.dart';
import 'package:singleman/l10n/zh/cordis.dart';
import 'package:singleman/l10n/zh/pairing.dart';
import 'package:singleman/l10n/zh/settings.dart';
import 'package:singleman/l10n/zh/trajectory.dart';
import 'package:singleman/l10n/zh/workspace.dart';
import 'package:singleman/l10n/zh/team.dart';
import 'package:singleman/l10n/zh/worktree.dart';

/// 中文门面:10 节齐全即语言完整(缺节编译失败)。
class StringsZh implements AppStrings {
  const StringsZh();

  @override
  final CommonL10n common = const CommonZh();

  @override
  final ChatL10n chat = const ChatZh();

  @override
  final ConnectionL10n connection = const ConnectionZh();

  @override
  final CordisL10n cordis = const CordisZh();

  @override
  final PairingL10n pairing = const PairingZh();

  @override
  final SettingsL10n settings = const SettingsZh();

  @override
  final TrajectoryL10n trajectory = const TrajectoryZh();

  @override
  final WorkspaceL10n workspace = const WorkspaceZh();

  @override
  final TeamL10n team = const TeamZh();

  @override
  final WorktreeL10n worktree = const WorktreeZh();
}
