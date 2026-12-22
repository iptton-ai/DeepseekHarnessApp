// MessageSelectionController — 会话流气泡多选(选定气泡 → 复制文本)。
//
// 职责边界:只持「选择态」与「节点可选中判定/文本提取」;勾选渲染在
// node_widgets,操作条与剪贴板在 chat_screen。选择身份用
// [nodeSelectionKey](seq + type):节点 key 同源,前插/重排不串位。
//
// 辅助内容(思考/工具/命令卡/注入上下文)默认**不可选**;
// [UiPrefsStore.selectAuxiliary] 打开后可选(设置页开关)。
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:singleman/sessions/event_nodes.dart';
import 'package:singleman/sessions/ui_prefs_store.dart';

/// 节点选择身份(与会话流节点 key 同源:[ChatNodeList] 的 node-<sid>-<seq>-<type>)。
String nodeSelectionKey(ChatNode node) => '${node.seq}:${node.type}';

/// 节点可复制文本;不可选中(或辅助内容未开关)返回 null。
String? selectableTextOf(ChatNode node, {required bool includeAuxiliary}) {
  final text = switch (node) {
    ChatNodeUser() => node.text,
    ChatNodeAssistant() => node.text,
    ChatNodeThink() => includeAuxiliary ? node.text : null,
    ChatNodeTool() => includeAuxiliary ? _toolText(node) : null,
    ChatNodeCommand() => includeAuxiliary ? _commandText(node) : null,
    ChatNodeContextRow() => includeAuxiliary ? (node.text ?? '') : null,
    _ => null,
  };
  if (text == null || text.trim().isEmpty) return null;
  return text;
}

/// 按节点顺序拼接所选文本(空行分隔);不可选中/未选中项跳过。
String composeSelectionText(
  List<ChatNode> nodes,
  Set<String> keys, {
  required bool includeAuxiliary,
}) {
  final parts = <String>[];
  for (final n in nodes) {
    if (!keys.contains(nodeSelectionKey(n))) continue;
    final t = selectableTextOf(n, includeAuxiliary: includeAuxiliary);
    if (t == null) continue;
    parts.add(t);
  }
  return parts.join('\n\n');
}

String _toolText(ChatNodeTool node) {
  final buf = StringBuffer(node.toolName);
  final input = _asText(node.input);
  if (input != null) buf.write('\n$input');
  final output = _asText(node.output);
  if (output != null) buf.write('\n$output');
  final error = node.error;
  if (error != null && error.isNotEmpty) buf.write('\n$error');
  return buf.toString();
}

String _commandText(ChatNodeCommand node) {
  final head = [node.name, node.args]
      .where((s) => s != null && s.isNotEmpty)
      .join(' ');
  final tail = node.outcomeText ?? '';
  return tail.isEmpty ? head : '$head\n$tail';
}

/// 任意 tool input/output → 可复制文本(map/list 走缩进 JSON,其余 toString)。
String? _asText(dynamic value) {
  if (value == null) return null;
  if (value is String) return value.isEmpty ? null : value;
  if (value is Map || value is List) {
    try {
      return const JsonEncoder.withIndent('  ').convert(value);
    } on Object {
      return value.toString();
    }
  }
  return value.toString();
}

/// 多选控制器(ChangeNotifier:UI 用 AnimatedBuilder 订阅)。
class MessageSelectionController extends ChangeNotifier {
  MessageSelectionController({UiPrefsStore? prefs})
    : _prefs = prefs ?? uiPrefsStore {
    _prefs?.addListener(_onPrefsChanged);
  }

  final UiPrefsStore? _prefs;
  bool _active = false;

  /// 选择集:key → 是否辅助内容(思考/工具/命令/注入上下文)。
  /// 存布尔是为了「关闭辅助开关」时能精确摘除辅助项。
  final Map<String, bool> _selected = <String, bool>{};

  /// 是否处于多选模式。
  bool get active => _active;

  /// 多选是否包含思考/工具内容(设置项;缺 store 时恒 false)。
  bool get includeAuxiliary => _prefs?.selectAuxiliary ?? false;

  int get count => _selected.length;

  Set<String> get selectedKeys => Set<String>.unmodifiable(_selected.keys);

  bool isSelected(ChatNode node) => _selected.containsKey(nodeSelectionKey(node));

  /// 辅助内容(思考/工具/命令卡/注入上下文):未开关时不可选。
  static bool _isAuxiliary(ChatNode node) =>
      node is ChatNodeThink ||
      node is ChatNodeTool ||
      node is ChatNodeCommand ||
      node is ChatNodeContextRow;

  /// 该节点当前是否可选中(与设置项联动)。
  bool canSelect(ChatNode node) =>
      selectableTextOf(node, includeAuxiliary: includeAuxiliary) != null;

  /// 进入多选模式(空选择;工具栏「多选」入口用,长按气泡走 [begin])。
  void enter() {
    if (_active) return;
    _active = true;
    notifyListeners();
  }

  /// 长按气泡进入多选并选中它(长按不可选中节点 = no-op)。
  void begin(ChatNode node) {
    if (!canSelect(node)) return;
    _active = true;
    _selected
      ..clear()
      ..[nodeSelectionKey(node)] = _isAuxiliary(node);
    notifyListeners();
  }

  /// 多选态下点按气泡:切换选中。
  void toggle(ChatNode node) {
    if (!_active) return;
    if (!canSelect(node)) return;
    final key = nodeSelectionKey(node);
    if (_selected.remove(key) == null) {
      _selected[key] = _isAuxiliary(node);
    }
    notifyListeners();
  }

  /// 退出多选并清空选择。
  void exit() {
    if (!_active && _selected.isEmpty) return;
    _active = false;
    _selected.clear();
    notifyListeners();
  }

  /// 清空选择但保持多选模式。
  void clear() {
    if (_selected.isEmpty) return;
    _selected.clear();
    notifyListeners();
  }

  void _onPrefsChanged() {
    // 关掉辅助开关时,已选中的辅助节点不再可复制 → 直接摘掉,免出现
    // 「勾着但复制不到」的错觉。
    if (!includeAuxiliary) _selected.removeWhere((_, aux) => aux);
    notifyListeners();
  }

  @override
  void dispose() {
    _prefs?.removeListener(_onPrefsChanged);
    super.dispose();
  }
}
