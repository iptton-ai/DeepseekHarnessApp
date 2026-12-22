// 门面组装:en(英语)全部命名空间实现。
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
import 'package:singleman/l10n/en/common.dart';
import 'package:singleman/l10n/en/chat.dart';
import 'package:singleman/l10n/en/connection.dart';
import 'package:singleman/l10n/en/cordis.dart';
import 'package:singleman/l10n/en/pairing.dart';
import 'package:singleman/l10n/en/settings.dart';
import 'package:singleman/l10n/en/trajectory.dart';
import 'package:singleman/l10n/en/workspace.dart';
import 'package:singleman/l10n/en/team.dart';
import 'package:singleman/l10n/en/worktree.dart';

/// 英语门面:10 节齐全即语言完整(缺节编译失败)。
class StringsEn implements AppStrings {
  const StringsEn();

  @override
  final CommonL10n common = const CommonEn();

  @override
  final ChatL10n chat = const ChatEn();

  @override
  final ConnectionL10n connection = const ConnectionEn();

  @override
  final CordisL10n cordis = const CordisEn();

  @override
  final PairingL10n pairing = const PairingEn();

  @override
  final SettingsL10n settings = const SettingsEn();

  @override
  final TrajectoryL10n trajectory = const TrajectoryEn();

  @override
  final WorkspaceL10n workspace = const WorkspaceEn();

  @override
  final TeamL10n team = const TeamEn();

  @override
  final WorktreeL10n worktree = const WorktreeEn();
}
