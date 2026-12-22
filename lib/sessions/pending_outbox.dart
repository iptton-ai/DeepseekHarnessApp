// PendingOutbox — 离线发送排队与重连自动冲刷(FIFO,防重入)。
//
// 当连接处于 connecting/down 时,用户点击发送不阻塞:消息立即入队并展示
// 「待发送(恢复后自动发出)· 撤销」卡片;一旦 ConnectionPhase.ready 到来,
// 按入队顺序逐条调用真实发送回调,成功移除,失败保留 lastError 供重试。
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/sessions/attachments.dart';

typedef OutboxSender = Future<void> Function(
  String sessionId,
  String text,
  List<PendingImage> images,
  bool steer,
);

/// 一条待发送消息。
class PendingMessage {
  PendingMessage({
    required this.id,
    required this.sessionId,
    required this.text,
    this.images = const <PendingImage>[],
    this.steer = false,
    DateTime? createdAt,
    this.lastError,
    this.sending = false,
  }) : createdAt = createdAt ?? DateTime.now();

  final String id;
  final String sessionId;
  final String text;
  final List<PendingImage> images;
  final bool steer;
  final DateTime createdAt;
  String? lastError;
  bool sending;
}

class PendingOutbox extends ChangeNotifier {
  final List<PendingMessage> _items = <PendingMessage>[];
  int _seq = 0;
  bool _flushing = false;
  StreamSubscription<ConnectionSnapshot>? _connSub;
  OutboxSender? _boundSender;

  List<PendingMessage> get items => List<PendingMessage>.unmodifiable(_items);

  List<PendingMessage> forSession(String sessionId) => _items
      .where((m) => m.sessionId == sessionId)
      .toList(growable: false);

  bool get isEmpty => _items.isEmpty;

  /// 绑定连接状态流与发送回调;每当进入 ConnectionPhase.ready 自动冲刷。
  void bind({
    required ConnectionController connection,
    required OutboxSender sender,
  }) {
    _boundSender = sender;
    _connSub?.cancel();
    _connSub = connection.snapshots.listen((snap) {
      if (snap.phase == ConnectionPhase.ready && _items.isNotEmpty) {
        unawaited(flush());
      }
    });
  }

  PendingMessage enqueue({
    required String sessionId,
    required String text,
    List<PendingImage> images = const <PendingImage>[],
    bool steer = false,
  }) {
    final msg = PendingMessage(
      id: 'outbox-${++_seq}-${DateTime.now().microsecondsSinceEpoch}',
      sessionId: sessionId,
      text: text,
      images: List<PendingImage>.of(images),
      steer: steer,
    );
    _items.add(msg);
    notifyListeners();
    return msg;
  }

  /// 撤销待发送消息(正在飞的请求不强制中断)。
  bool cancel(String id) {
    final idx = _items.indexWhere((m) => m.id == id);
    if (idx == -1 || _items[idx].sending) return false;
    _items.removeAt(idx);
    notifyListeners();
    return true;
  }

  /// 按 FIFO 顺序冲刷所有待发送消息(防重入)。
  /// 若 [sender] 为空则使用 [bind] 绑定的发送器。
  Future<void> flush({OutboxSender? sender}) async {
    final send = sender ?? _boundSender;
    if (send == null || _flushing || _items.isEmpty) return;
    _flushing = true;
    try {
      while (_items.isNotEmpty) {
        // 挑第一条尚未报错等待手动重试的,或按调用顺序从头重试。
        final msg = _items.first;
        msg.sending = true;
        msg.lastError = null;
        notifyListeners();
        try {
          await send(msg.sessionId, msg.text, msg.images, msg.steer);
          // 用户可能在发送期间撤销了其他项,按 id 安全移除。
          _items.removeWhere((m) => m.id == msg.id);
          notifyListeners();
        } on Object catch (e) {
          msg.sending = false;
          msg.lastError = e.toString();
          notifyListeners();
          break; // 保留队头与顺序,等待下次 ready 或手动重试。
        }
      }
    } finally {
      _flushing = false;
    }
  }

  @override
  void dispose() {
    _connSub?.cancel();
    super.dispose();
  }
}
