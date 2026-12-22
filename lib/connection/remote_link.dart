// RemoteLink —— 远程数据链路的统一接口(中转 relay / P2P 直连共用)。
//
// 上层(ConnectionPlan / main 装配 / 状态条)只关心:
// - proxyBase:App 业务 baseUri(本地回环代理,端口在链路代内恒定)
// - states:链路状态流(tunnelUp/rejected 等相位;与具体载体无关)
// - dispose:整代重装时释放
//
// 实现面:
// - relay/relay_link.dart —— vstream 帧经网关 WS 中转(默认链路,
//   2026-09-10 还原:P2P 在办公网/蜂窝不可用)
// - p2p/p2p_link.dart —— WebRTC DataChannel 直连(备选,信令面保留)
import 'dart:async';

/// 链路状态(设置页/连接门卫的「移动接入」状态条数据源)。
enum LinkPhase { connecting, signaling, tunnelUp, down, rejected, disposed }

class LinkState {
  const LinkState(this.phase, {this.detail});
  final LinkPhase phase;
  final String? detail;
  @override
  String toString() => 'LinkState($phase${detail == null ? '' : ': $detail'})';
}

/// 远程链路契约。baseUri 恒定 → 未就绪期间的表现就是握手失败 →
/// 控制器退避重试,上层对「隧道是否在线」无感。
abstract class RemoteLink {
  /// App 侧业务 baseUri(http://127.0.0.1:<port>;恒定)。
  Uri get proxyBase;

  Stream<LinkState> get states;

  /// 最近一次发射的链路状态(新订阅者补判用;默认 null)。
  LinkState? get currentState => null;

  /// 回前台快连(AppLifecycle resumed):取消退避计时立即重试。
  /// 无退避计时器的实现保持 no-op(默认)。
  void wake() {}

  Future<void> dispose();
}
