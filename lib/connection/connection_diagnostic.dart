// ConnectionDiagnostic — 把底层连接/中转故障归因为用户可理解的操作指引。
//
// 纯 Dart,无 Flutter 依赖,便于在控制器、VM 与单元测试中直接复用。
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/connection/remote_link.dart';

/// 连接状态诊断分类(对应 ConnectionNoticeBar 的文案与操作按钮)。
enum ConnectionDiagnosticKind {
  connecting,
  hostOffline,
  networkUnreachable,
  directUnreachable,
  localPluginMissing,
  disconnected,
}

/// 一条结构化连接诊断结果。
class ConnectionDiagnostic {
  const ConnectionDiagnostic({required this.kind, this.detail});

  final ConnectionDiagnosticKind kind;
  final String? detail;

  /// 安装本机 dsh-mobile 插件的命令(loopback 401 诊断条一键复制)。
  static const String localPluginInstallCommand =
      'dsh plugin --profile web add github:iptton-ai/dsh-mobile';

  @override
  bool operator ==(Object other) =>
      other is ConnectionDiagnostic &&
      other.kind == kind &&
      other.detail == detail;

  @override
  int get hashCode => Object.hash(kind, detail);
}

/// 根据连接相位、故障原因、远程链路状态与连接形态归纳用户可读诊断。
ConnectionDiagnostic diagnoseConnection({
  required ConnectionPhase phase,
  String? failureReason,
  LinkState? linkState,
  bool isDirect = false,
  bool isLoopback = false,
}) {
  if (phase == ConnectionPhase.connecting) {
    final linkDetail = linkState?.detail?.toLowerCase() ?? '';
    if (linkDetail.contains('503') || linkDetail.contains('host-offline')) {
      return ConnectionDiagnostic(
        kind: ConnectionDiagnosticKind.hostOffline,
        detail: linkState?.detail,
      );
    }
    return ConnectionDiagnostic(
      kind: ConnectionDiagnosticKind.connecting,
      detail: failureReason ?? linkState?.detail,
    );
  }

  final reason = (failureReason ?? '').toLowerCase();
  final linkDetail = (linkState?.detail ?? '').toLowerCase();
  final combined = '$reason $linkDetail';

  if (isLoopback && reason.contains('unauthorized')) {
    return ConnectionDiagnostic(
      kind: ConnectionDiagnosticKind.localPluginMissing,
      detail: failureReason,
    );
  }

  if (combined.contains('503') || combined.contains('host-offline')) {
    return ConnectionDiagnostic(
      kind: ConnectionDiagnosticKind.hostOffline,
      detail: linkState?.detail ?? failureReason,
    );
  }

  if (isDirect && phase == ConnectionPhase.down) {
    return ConnectionDiagnostic(
      kind: ConnectionDiagnosticKind.directUnreachable,
      detail: failureReason ?? linkState?.detail,
    );
  }

  if (combined.contains('socketexception') ||
      combined.contains('handshakeexception') ||
      combined.contains('timeoutexception') ||
      combined.contains('connect failed') ||
      combined.contains('failed host lookup') ||
      combined.contains('connection refused')) {
    return ConnectionDiagnostic(
      kind: ConnectionDiagnosticKind.networkUnreachable,
      detail: linkState?.detail ?? failureReason,
    );
  }

  return ConnectionDiagnostic(
    kind: ConnectionDiagnosticKind.disconnected,
    detail: failureReason ?? linkState?.detail,
  );
}
