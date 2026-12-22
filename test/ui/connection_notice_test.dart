// ConnectionNoticeBar(connecting 宽限期)测试:瞬时重连不闪横幅,
// down 立即可见。
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/connection/connection_diagnostic.dart';
import 'package:singleman/connection/remote_link.dart';
import 'package:singleman/ui/connection_notice.dart';

const _noticeKey = ValueKey('conversation-connection-notice');

Widget _host(ConnectionPhase phase, {ConnectionDiagnostic? diagnostic}) =>
    MaterialApp(
      home: Scaffold(
        body: ConnectionNoticeBar(phase: phase, diagnostic: diagnostic),
      ),
    );

void main() {
  testWidgets('connecting:宽限期内零渲染,1.5s 后显示', (tester) async {
    await tester.pumpWidget(_host(ConnectionPhase.connecting));
    expect(find.byKey(_noticeKey), findsNothing,
        reason: '瞬时重连(<1.5s)不应闪横幅');

    await tester.pump(const Duration(milliseconds: 1400));
    expect(find.byKey(_noticeKey), findsNothing,
        reason: '宽限期内(1.4s)仍未显示');

    await tester.pump(const Duration(milliseconds: 150));
    expect(find.byKey(_noticeKey), findsOneWidget);
    expect(find.text('正在连接主机，仍可继续编辑草稿'), findsOneWidget);
  });

  testWidgets('down:立即可见(带立即重连入口)', (tester) async {
    await tester.pumpWidget(_host(ConnectionPhase.down));
    expect(find.byKey(_noticeKey), findsOneWidget);
  });

  testWidgets('宽限期内 connecting→down:立即转为可见', (tester) async {
    await tester.pumpWidget(_host(ConnectionPhase.connecting));
    expect(find.byKey(_noticeKey), findsNothing);

    // 宽限期未满即转真断线:横幅必须立刻出现,不等计时。
    await tester.pumpWidget(_host(ConnectionPhase.down));
    await tester.pump();
    expect(find.byKey(_noticeKey), findsOneWidget);
  });

  testWidgets('已可见后 connecting→connecting(代际翻转):维持可见', (tester) async {
    await tester.pumpWidget(_host(ConnectionPhase.connecting));
    await tester.pump(const Duration(milliseconds: 1600));
    expect(find.byKey(_noticeKey), findsOneWidget);

    // 长断线后的重连代际:不回退进宽限期再闪一次。
    await tester.pumpWidget(_host(ConnectionPhase.connecting));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(_noticeKey), findsOneWidget);
  });

  testWidgets('hostOffline(503): 立即可见并显示电脑端离线文案', (tester) async {
    final diag = diagnoseConnection(
      phase: ConnectionPhase.connecting,
      linkState: const LinkState(LinkPhase.down, detail: 'HTTP 503'),
    );
    await tester.pumpWidget(_host(ConnectionPhase.connecting, diagnostic: diag));
    expect(find.byKey(_noticeKey), findsOneWidget);
    expect(find.textContaining('电脑端离线'), findsOneWidget);
  });

  testWidgets('networkUnreachable: 显示网关不可达文案', (tester) async {
    final diag = diagnoseConnection(
      phase: ConnectionPhase.down,
      failureReason: 'SocketException: Failed host lookup',
    );
    await tester.pumpWidget(_host(ConnectionPhase.down, diagnostic: diag));
    expect(find.textContaining('无法连接网关'), findsOneWidget);
  });

  testWidgets('directUnreachable: 显示直连超时文案', (tester) async {
    final diag = diagnoseConnection(
      phase: ConnectionPhase.down,
      isDirect: true,
    );
    await tester.pumpWidget(_host(ConnectionPhase.down, diagnostic: diag));
    expect(find.textContaining('局域网直连超时'), findsOneWidget);
  });

  testWidgets('localPluginMissing: 立即可见并提供一键复制安装命令', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          final args = call.arguments as Map<dynamic, dynamic>;
          copied = args['text'] as String?;
        }
        return null;
      },
    );
    final diag = diagnoseConnection(
      phase: ConnectionPhase.down,
      failureReason: 'unauthorized',
      isLoopback: true,
    );
    await tester.pumpWidget(_host(ConnectionPhase.down, diagnostic: diag));
    expect(find.textContaining('缺少 dsh-mobile 插件'), findsOneWidget);
    await tester.tap(find.text('复制命令'));
    await tester.pump();
    expect(copied, ConnectionDiagnostic.localPluginInstallCommand);
  });
}
