// 网络可达性变化 → 立即唤醒连接(P2;调用方:main._LifecycleHost)。
//
// 动机:断网恢复(WiFi 重连/飞行模式关闭/蜂窝↔WiFi 切换)后,旧连接
// 的 TCP 半开错误可能长时间不浮现,退避重连要等下一个计时(最长 mux
// 8s / relay 10s)。平台网络栈的可达性事件比两者都快一个数量级,且
// wake() 本身幂等(down 清退避立即重建 / ready 活性探测 / 连接中
// no-op),误触发无害。
//
// 降级:OHOS 无 connectivity_plus 实现(平台通道缺席)→ 流式错误被
// 捕获后自禁用,一次报错后不再尝试;恢复检测由 relay 入站看门狗兜底。
import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

class ConnectivityWake {
  ConnectivityWake({
    required this.onNetworkChange,
    this.debounce = const Duration(milliseconds: 500),
    Stream<List<ConnectivityResult>>? changes,
  }) : _changes = changes ?? Connectivity().onConnectivityChanged;

  /// 事件防抖窗:可达性事件常成串爆发(切换网络 = down+up 多条),
  /// 静默 debounce 后统一唤醒一次。
  final Duration debounce;
  final VoidCallback onNetworkChange;
  final Stream<List<ConnectivityResult>> _changes;

  StreamSubscription<List<ConnectivityResult>>? _sub;
  Timer? _debounceTimer;
  bool _disabled = false;

  void start() {
    if (_disabled || _sub != null) return;
    _sub = _changes.listen(
      (List<ConnectivityResult> _) => _bump(),
      onError: (Object e) {
        // 插件缺席(OHOS MissingPluginException 等):自禁用并退订 ——
        // 只置标志不退订的话,后续数据事件仍会触发唤醒。
        debugPrint('ConnectivityWake disabled: $e');
        _disabled = true;
        unawaited(_sub?.cancel());
        _sub = null;
      },
      onDone: () => _disabled = true,
    );
  }

  void _bump() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () {
      _debounceTimer = null;
      onNetworkChange();
    });
  }

  Future<void> dispose() async {
    _debounceTimer?.cancel();
    _debounceTimer = null;
    await _sub?.cancel();
    _sub = null;
  }
}
