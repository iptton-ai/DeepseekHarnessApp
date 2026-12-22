// ConnectionNoticeBar(connecting 宽限期)测试:瞬时重连不闪横幅,
// down 立即可见。
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/ui/connection_notice.dart';

const _noticeKey = ValueKey('conversation-connection-notice');

Widget _host(ConnectionPhase phase) => MaterialApp(
      home: Scaffold(
        body: ConnectionNoticeBar(phase: phase),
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
}
