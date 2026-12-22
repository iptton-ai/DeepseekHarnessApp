// 门面组装:pt(欧洲葡语 pt-PT)全部命名空间实现。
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
import 'package:singleman/l10n/pt/common.dart';
import 'package:singleman/l10n/pt/chat.dart';
import 'package:singleman/l10n/pt/connection.dart';
import 'package:singleman/l10n/pt/cordis.dart';
import 'package:singleman/l10n/pt/pairing.dart';
import 'package:singleman/l10n/pt/settings.dart';
import 'package:singleman/l10n/pt/trajectory.dart';
import 'package:singleman/l10n/pt/workspace.dart';
import 'package:singleman/l10n/pt/team.dart';
import 'package:singleman/l10n/pt/worktree.dart';

/// 欧洲葡语门面:10 节齐全即语言完整(缺节编译失败)。
class StringsPt implements AppStrings {
  const StringsPt();

  @override
  final CommonL10n common = const CommonPt();

  @override
  final ChatL10n chat = const ChatPt();

  @override
  final ConnectionL10n connection = const ConnectionPt();

  @override
  final CordisL10n cordis = const CordisPt();

  @override
  final PairingL10n pairing = const PairingPt();

  @override
  final SettingsL10n settings = const SettingsPt();

  @override
  final TrajectoryL10n trajectory = const TrajectoryPt();

  @override
  final WorkspaceL10n workspace = const WorkspacePt();

  @override
  final TeamL10n team = const TeamPt();

  @override
  final WorktreeL10n worktree = const WorktreePt();
}
