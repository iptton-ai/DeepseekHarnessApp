// WebRTC answerer 会话抽象:把 flutter_webrtc 的原生面挡在接口后面。
//
// 手机是 answerer(Mac 是 offerer,DataChannel 创建方);实现方职责:
// - setRemote(offer) → createAnswer → setLocal → 经 onAnswer 交付本地 answer
//   (libwebrtc 的 answer a=setup 已是 passive,无需 munge —— PROTOCOL §1 的
//   actpass 兼容针对 libdatachannel 系,Mac 侧已带)
// - 本地 ICE candidate 经 onLocalCandidate 上抛(由 P2pLink 走信令发出)
// - 对端 candidate(非 trickle 下 Mac gather 完成才发 offer,candidate 随后
//   经信令补投)经 [RtcSession.addRemoteCandidate] 注入,实现方自行排队到
//   远端描述就绪之后
// - DataChannel 打开后从 [RtcSession.channel] 取桥接面
import 'package:singleman/connection/p2p/vstream_proxy.dart';

/// 一次 P2P 会话的 answerer 半边。
abstract class RtcSession {
  /// 交付本地 answer SDP(每会话恰一次)。
  Future<void> answer(String offerSdp, List<Map<String, dynamic>> iceServers);

  /// 注入对端 ICE candidate(实现方排队到远端描述就绪后)。
  Future<void> addRemoteCandidate(Map<String, dynamic> candidate);

  /// 完成 = DataChannel 已打开。会话被替换/关闭时以错误完成。
  Future<VstreamChannel> get channel;

  Future<void> close();
}

/// 工厂:每个 offer 建一个新会话。
typedef RtcSessionFactory = RtcSession Function({
  required void Function(String sdp) onAnswer,
  required void Function(Map<String, dynamic> candidate) onLocalCandidate,
});
