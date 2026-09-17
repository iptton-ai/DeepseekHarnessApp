// ConnectionController 故障注入测试(PLAN M1 验收:拔线/杀主机/超时)。
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

import '../helpers/fake_dsh_host.dart';

void main() {
  late FakeDshHost host;
  late ConnectionController controller;

  setUp(() async {
    host = await FakeDshHost.start();
    controller = ConnectionController(
      baseUri: host.baseUri,
      initialBackoff: const Duration(milliseconds: 40),
      maxBackoff: const Duration(milliseconds: 200),
      probeTimeout: const Duration(milliseconds: 400),
    );
  });

  tearDown(() async {
    await controller.dispose();
    await host.stop();
  });

  test(r'ready handshake: remote.mux + $events ready → ready snapshot', () async {
    controller.start();
    final snap = await controller.snapshots
        .firstWhere((s) => s.phase == ConnectionPhase.ready)
        .timeout(const Duration(seconds: 3));
    expect(snap.describe, isNotNull);
    expect(snap.describe!.home, '/home/fake');
    expect(snap.generation, 1);
  });

  test('frames flow: control queue frame synthesizes mux broadcast', () async {
    controller.start();
    await controller.snapshots
        .firstWhere((s) => s.phase == ConnectionPhase.ready)
        .timeout(const Duration(seconds: 3));
    final frameFuture = controller.muxFrames.first.timeout(const Duration(seconds: 3));
    host.pushQueueFrame(sessionId: 'session-frame-test', items: const [
      {'id': 'q1', 'placement': 'queued', 'message': {
        'id': 'm1', 'content': [
          {'type': 'text', 'text': '排队消息'},
        ],
      }},
    ]);
    final frame = await frameFuture;
    expect(frame, isA<MuxFrameSessionQueue>());
    expect((frame as MuxFrameSessionQueue).items, hasLength(1));
  });

  test(r'dsh 0.1.6-alpha.2: inbox 投影合成旧 queue 帧(next-turn=queued / next-step=steering)',
      () async {
    controller.start();
    await controller.snapshots
        .firstWhere((s) => s.phase == ConnectionPhase.ready)
        .timeout(const Duration(seconds: 3));
    final frameFuture = controller.muxFrames
        .firstWhere((f) => f is MuxFrameSessionQueue)
        .timeout(const Duration(seconds: 3));
    // alpha.2 起宿主不再发 type:'queue' 控制帧,pending 输入走持久
    // 'inbox' 投影({'next-turn','next-step'});connection 合成层映射回旧
    // MuxFrameSessionQueue(整值收敛,空 inbox 也发 = 清场)。
    host.pushProjectionFrame(
      sessionId: 'session-inbox-test',
      key: 'inbox',
      seq: 7,
      value: <String, dynamic>{
        'next-turn': <Map<String, dynamic>>[
          {
            'id': 'i1',
            'role': 'user',
            'content': [
              {'type': 'text', 'text': '排队的输入'},
            ],
          },
        ],
        'next-step': <Map<String, dynamic>>[
          {
            'id': 'i2',
            'role': 'user',
            'content': [
              {'type': 'text', 'text': '插话'},
            ],
          },
        ],
      },
    );
    final frame = (await frameFuture) as MuxFrameSessionQueue;
    expect(frame.sessionId, 'session-inbox-test');
    expect(frame.items, hasLength(2));
    expect(frame.items[0]['placement'], 'queued');
    expect(frame.items[0]['id'], 'i1');
    expect(frame.items[1]['placement'], 'steering');
    expect(frame.items[1]['id'], 'i2');
    // item.message 保持原 UserMessage(预览读 message.content)。
    expect(
      ((frame.items[0]['message'] as Map)['content'] as List).first['type'],
      'text',
    );
  });

  test('unplug one socket: generation invalidates and rebuilds', () async {
    controller.start();
    final ready1 = await controller.snapshots
        .firstWhere((s) => s.phase == ConnectionPhase.ready)
        .timeout(const Duration(seconds: 3));
    expect(ready1.generation, 1);

    // 拔 mux 线:必须先 down(同一代),再 ready(新代,gen=2)。
    final downFuture = controller.snapshots
        .firstWhere((s) => s.phase == ConnectionPhase.down)
        .timeout(const Duration(seconds: 3));
    final ready2Future = controller.snapshots
        .firstWhere((s) => s.generation > ready1.generation && s.phase == ConnectionPhase.ready)
        .timeout(const Duration(seconds: 5));
    host.unplugMux();
    final down = await downFuture;
    expect(down.generation, 1);
    expect(down.failureReason, contains('mux'));
    final ready2 = await ready2Future;
    expect(ready2.generation, 2);
    expect(ready2.describe, isNotNull);
  });

  test('host killed: down + retry; host back: ready again', () async {
    controller.start();
    await controller.snapshots
        .firstWhere((s) => s.phase == ConnectionPhase.ready)
        .timeout(const Duration(seconds: 3));
    final port = host.port;
    await host.stop();

    final down = await controller.snapshots
        .firstWhere((s) => s.phase == ConnectionPhase.down)
        .timeout(const Duration(seconds: 5));
    expect(down.failureReason, isNotNull);

    // 主机在同一个端口复活;控制器应靠退避重试拿到新代 ready。
    host = await FakeDshHost.startOnPort(port);
    final ready = await controller.snapshots
        .firstWhere((s) => s.phase == ConnectionPhase.ready && s.generation > down.generation)
        .timeout(const Duration(seconds: 10));
    expect(ready.describe!.home, '/home/fake');
  });

  test('handshake timeout counts as invalidation and retries', () async {
    host.hangDescribe = true;
    controller.start();
    // describe 挂起 → 握手不成功 → 永远不 ready;停止挂起后应转 ready。
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final connecting = controller.current;
    expect(connecting, isNotNull);
    expect(connecting!.phase == ConnectionPhase.connecting || connecting.phase == ConnectionPhase.down, isTrue);
    host.hangDescribe = false;
    final ready = await controller.snapshots
        .firstWhere((s) => s.phase == ConnectionPhase.ready)
        .timeout(const Duration(seconds: 10));
    expect(ready.describe, isNotNull);
  });

  // ── wake:回前台快连(AppLifecycle resumed 驱动) ─────────────────────

  test('wake: down + 退避挂起 → 取消计时立即重建代际', () async {
    // 本地慢退避控制器(5s):不 wake 就绝无第二次重建 —— 150ms 内
    // 出现新代 connecting 只能归因于 wake 抢跑了退避计时。
    final slow = ConnectionController(
      baseUri: host.baseUri,
      initialBackoff: const Duration(seconds: 5),
      maxBackoff: const Duration(seconds: 5),
      probeTimeout: const Duration(milliseconds: 400),
    );
    addTearDown(() => slow.dispose());
    slow.start();
    final ready = await slow.snapshots
        .firstWhere((s) => s.phase == ConnectionPhase.ready)
        .timeout(const Duration(seconds: 3));

    // 先订 down 再杀主机(广播流:晚订会错过首个 down 快照)。
    final downFuture = slow.snapshots
        .firstWhere((s) => s.phase == ConnectionPhase.down)
        .timeout(const Duration(seconds: 5));
    await host.stop();
    final down = await downFuture;
    expect(down.generation, ready.generation);

    final next = slow.snapshots
        .firstWhere((s) => s.generation > down.generation)
        .timeout(const Duration(milliseconds: 150));
    slow.wake();
    final snap = await next;
    expect(snap.phase, ConnectionPhase.connecting);
  });

  test('wake: ready + 探测失败 → 代际失效并恢复', () async {
    controller.start();
    await controller.snapshots
        .firstWhere((s) => s.phase == ConnectionPhase.ready)
        .timeout(const Duration(seconds: 3));

    // 探测腿改业务错误:WS 仍活(无 socket.done),只有探测能暴露
    // 半开/僵死 —— 这正是 ready 态 wake 探测的存在意义。
    host.businessError = true;
    final downFuture = controller.snapshots
        .firstWhere((s) => s.phase == ConnectionPhase.down)
        .timeout(const Duration(seconds: 5));
    controller.wake();
    final down = await downFuture;
    expect(down.failureReason, contains('liveness'));

    // 恢复探测腿 → 退避重建拿回 ready。
    host.businessError = false;
    final ready = await controller.snapshots
        .firstWhere(
            (s) => s.phase == ConnectionPhase.ready && s.generation > down.generation)
        .timeout(const Duration(seconds: 5));
    expect(ready.describe, isNotNull);
  });

  test('wake: ready + 探测成功 → 连接不动(零重建)', () async {
    controller.start();
    final ready = await controller.snapshots
        .firstWhere((s) => s.phase == ConnectionPhase.ready)
        .timeout(const Duration(seconds: 3));
    final describeBefore = host.describeCalls;
    final gen = ready.generation;

    controller.wake();
    await Future<void>.delayed(const Duration(milliseconds: 300));

    // 探测腿确实打了(只读 RPC),但代际不动、仍 ready。
    expect(host.describeCalls, greaterThan(describeBefore));
    expect(controller.current!.generation, gen);
    expect(controller.current!.phase, ConnectionPhase.ready);
  });

  test('wake: connecting(在飞握手)→ no-op,不叠代际', () async {
    host.hangDescribe = true;
    controller.start();
    await controller.snapshots
        .firstWhere((s) => s.phase == ConnectionPhase.connecting)
        .timeout(const Duration(seconds: 3));
    final gen = controller.current!.generation;

    controller.wake();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(controller.current!.generation, gen,
        reason: 'connecting 态 wake 不得触发新代际(在飞握手自会出结果)');
    expect(controller.current!.phase, ConnectionPhase.connecting);
  });
}
