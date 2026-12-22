// ConnectivityWake(网络可达性变化 → 立即唤醒连接)测试:防抖收敛、
// 插件缺席自禁用、dispose 收尾。事件流经构造注入,不触平台通道。
import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/connectivity_wake.dart';

void main() {
  test('事件爆发 → 防抖静默后只唤醒一次', () async {
    final events = StreamController<List<ConnectivityResult>>();
    var wakes = 0;
    final wake = ConnectivityWake(
      onNetworkChange: () => wakes++,
      debounce: const Duration(milliseconds: 80),
      changes: events.stream,
    );
    addTearDown(wake.dispose);
    wake.start();

    // 网络切换典型形态:down + up 连串事件。
    events.add([ConnectivityResult.none]);
    events.add([ConnectivityResult.wifi]);
    events.add([ConnectivityResult.wifi]);
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(wakes, 0, reason: '防抖窗内不得唤醒');

    await Future<void>.delayed(const Duration(milliseconds: 120));
    expect(wakes, 1, reason: '爆发收敛为单次唤醒');

    // 再来一串:再次收敛为单次。
    events.add([ConnectivityResult.mobile]);
    await Future<void>.delayed(const Duration(milliseconds: 160));
    expect(wakes, 2);
    await events.close();
  });

  test('插件错误(MissingPluginException 等)→ 自禁用,不再唤醒', () async {
    final events = StreamController<List<ConnectivityResult>>();
    var wakes = 0;
    final wake = ConnectivityWake(
      onNetworkChange: () => wakes++,
      debounce: const Duration(milliseconds: 20),
      changes: events.stream,
    );
    addTearDown(wake.dispose);
    wake.start();

    events.addError(MissingPluginException());
    await Future<void>.delayed(const Duration(milliseconds: 60));

    events.add([ConnectivityResult.wifi]);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(wakes, 0, reason: '禁用后的事件不得再唤醒');
    await events.close();
  });

  test('dispose:挂起的防抖计时取消,不再唤醒', () async {
    final events = StreamController<List<ConnectivityResult>>();
    var wakes = 0;
    final wake = ConnectivityWake(
      onNetworkChange: () => wakes++,
      debounce: const Duration(milliseconds: 50),
      changes: events.stream,
    );
    wake.start();
    events.add([ConnectivityResult.wifi]);
    await wake.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 120));
    expect(wakes, 0);
    await events.close();
  });
}
