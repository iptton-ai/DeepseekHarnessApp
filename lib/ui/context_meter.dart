// ContextMeter — 会话上下文占用环 + 明细面板 + 会话标题行(SessionHeaderTitle)。
//
// 对齐 dsh web(packages/client/ui-conversation/src/client):
// - context-occupancy.ts:占用 = projectedTokens ?? pressureTokens 与 contextWindow
//   齐备才算得出(任一缺失 → null,零渲染);
// - skeleton/ContextMeter.tsx:环几何 viewBox 14 / r 5.5 / stroke 2 / -90° 起画;
//   明细面板 = 百分比 + 已用/上限 + contextBreakdown 三段(系统/工具/对话)。
//
// 数据来源:选中会话日志的 projections['contextPressure'|'contextBreakdown']。
// 宿主未装 token-meter 插件(投影整块缺席)→ 环与明细整块零渲染,不报错、
// 不留空壳。本文件只读投影,不发起任何 RPC。
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:singleman/l10n/tr.dart';
import 'package:singleman/sessions/agent_preset_store.dart';
import 'package:singleman/sessions/session_stats.dart';
import 'package:singleman/sessions/worktree_store.dart';
import 'package:singleman/ui/chat_view_model.dart';
import 'package:singleman/ui/worktree_sheet.dart';

// ── 投影解析(纯函数,可单测) ─────────────────────────────────────────

/// 上下文占用(与 web ContextOccupancy 同形;percent 已钳到 0..100)。
class ContextOccupancy {
  const ContextOccupancy({
    required this.percent,
    required this.usedTokens,
    required this.contextWindow,
  });

  /// 0..100 的整数百分比(向下游只暴露已钳值)。
  final int percent;
  final int usedTokens;
  final int contextWindow;
}

/// contextPressure 投影 → 占用;分子(projectedTokens ?? pressureTokens)或
/// 分母(contextWindow)缺失/非法时返回 null(web contextOccupancy 同语义)。
///
/// 注:web 对 contextWindow===0 会算出 Infinity → min(100, Infinity) = 100;
/// Dart 的 double.round() 对 Infinity 抛错,故此处按「容量未知」处理返回 null
/// —— 0 容量本就是「没有可用容量信息」,不画环比画满环更诚实。
ContextOccupancy? contextOccupancyOf(Map<String, dynamic>? pressure) {
  if (pressure == null) return null;
  final used = pressure['projectedTokens'] ?? pressure['pressureTokens'];
  final window = pressure['contextWindow'];
  if (used is! num || window is! num) return null;
  if (window <= 0 || used < 0) return null;
  final usedTokens = used.round();
  final windowTokens = window.round();
  final percent = (usedTokens / windowTokens * 100).round().clamp(0, 100);
  return ContextOccupancy(
    percent: percent,
    usedTokens: usedTokens,
    contextWindow: windowTokens,
  );
}

/// 上下文构成(web ContextBreakdownProjection:启发式、三桶互斥、仅供参考)。
class ContextBreakdown {
  const ContextBreakdown({
    required this.systemTokens,
    required this.toolsTokens,
    required this.messageTokens,
  });

  final int systemTokens;
  final int toolsTokens;
  final int messageTokens;

  int get total => systemTokens + toolsTokens + messageTokens;
}

/// contextBreakdown 投影 → 构成;字段缺失/非法返回 null(整块零渲染)。
ContextBreakdown? contextBreakdownOf(Map<String, dynamic>? raw) {
  if (raw == null) return null;
  final system = raw['systemTokens'];
  final tools = raw['toolsTokens'];
  final messages = raw['messageTokens'];
  if (system is! num || tools is! num || messages is! num) return null;
  int clampNonNegative(num v) => v.round().clamp(0, 9007199254740991);
  return ContextBreakdown(
    systemTokens: clampNonNegative(system),
    toolsTokens: clampNonNegative(tools),
    messageTokens: clampNonNegative(messages),
  );
}

// ── 环 ────────────────────────────────────────────────────────────────

/// 上下文占用环:web 同几何(14 视框、半径 5.5、描边 2、-90° 起画)。
class ContextUsageRing extends StatelessWidget {
  const ContextUsageRing({
    super.key,
    required this.percent,
    this.size = 14,
    this.trackColor,
    this.fillColor,
  });

  /// 0..100(越界自动钳位,防脏投影画出越界弧)。
  final int percent;
  final double size;
  final Color? trackColor;
  final Color? fillColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(
          percent: percent.clamp(0, 100),
          trackColor: trackColor ?? colors.outlineVariant,
          fillColor: fillColor ?? colors.primary,
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.percent,
    required this.trackColor,
    required this.fillColor,
  });

  final int percent;
  final Color trackColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    // viewBox 14 等比映射到实际尺寸(默认 14 → 比例 1)。
    final scale = size.shortestSide / 14.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = 5.5 * scale;
    final stroke = 2.0 * scale;
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = trackColor,
    );
    if (percent <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * percent / 100,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = fillColor,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.percent != percent ||
      old.trackColor != trackColor ||
      old.fillColor != fillColor;
}

// ── 环 + 百分比按钮(点击开明细) ──────────────────────────────────────

/// 环 + 百分比;点击弹出明细面板(contextPressure/contextBreakdown)。
class ContextMeterButton extends StatelessWidget {
  const ContextMeterButton({
    super.key,
    required this.occupancy,
    this.breakdown,
  });

  final ContextOccupancy occupancy;

  /// 构成投影;null(宿主未装 token-meter / 尚无请求)= 明细里该块零渲染。
  final ContextBreakdown? breakdown;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final label = tr.chat.contextUsedSemantics(occupancy.percent);
    return Tooltip(
      message: label,
      child: InkWell(
        key: const ValueKey('context-meter'),
        borderRadius: BorderRadius.circular(8),
        onTap: () => showContextDetailSheet(
          context,
          occupancy: occupancy,
          breakdown: breakdown,
        ),
        child: Semantics(
          button: true,
          label: label,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ContextUsageRing(percent: occupancy.percent),
                const SizedBox(width: 4),
                Text(
                  '${occupancy.percent}%',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 明细面板:标题 + 百分比 + 已用/上限 + 构成分段条与三行。
/// [breakdown] 缺席时构成整块零渲染(只有占用读数)。
Future<void> showContextDetailSheet(
  BuildContext context, {
  required ContextOccupancy occupancy,
  ContextBreakdown? breakdown,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => _ContextDetailBody(
      occupancy: occupancy,
      breakdown: breakdown,
    ),
  );
}

class _ContextDetailBody extends StatelessWidget {
  const _ContextDetailBody({required this.occupancy, this.breakdown});

  final ContextOccupancy occupancy;
  final ContextBreakdown? breakdown;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final b = breakdown;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr.chat.contextDetailTitle,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '${occupancy.percent}%',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  tr.chat.contextFigures(
                    formatTokens(occupancy.usedTokens),
                    formatTokens(occupancy.contextWindow),
                  ),
                  style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
                ),
              ],
            ),
            if (b != null) ...[
              const SizedBox(height: 14),
              _BreakdownBar(
                occupancy: occupancy,
                breakdown: b,
                systemColor: colors.primary,
                toolsColor: colors.tertiary,
                messagesColor: colors.secondary,
              ),
              const SizedBox(height: 12),
              _BreakdownRow(
                color: colors.primary,
                label: tr.chat.contextSystemLabel,
                value: formatTokens(b.systemTokens),
              ),
              _BreakdownRow(
                color: colors.tertiary,
                label: tr.chat.contextToolsLabel,
                value: formatTokens(b.toolsTokens),
              ),
              _BreakdownRow(
                color: colors.secondary,
                label: tr.chat.contextMessagesLabel,
                value: formatTokens(b.messageTokens),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 分段条:整体长度 = 占用百分比(provider 锚定),各段只按启发式构成占比切分;
/// 构成总量为 0 时退化成一条中性满段(web parts 同款)。
class _BreakdownBar extends StatelessWidget {
  const _BreakdownBar({
    required this.occupancy,
    required this.breakdown,
    required this.systemColor,
    required this.toolsColor,
    required this.messagesColor,
  });

  final ContextOccupancy occupancy;
  final ContextBreakdown breakdown;
  final Color systemColor;
  final Color toolsColor;
  final Color messagesColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final total = breakdown.total;
    final barWidth = (occupancy.percent / 100).clamp(0.0, 1.0);
    final segments = <(Color, double)>[];
    if (total <= 0) {
      segments.add((colors.outlineVariant, 1));
    } else {
      // 宽度为 0 的段直接丢弃(web 的 width > 0 过滤;否则 0% 会画出假满条)。
      for (final (color, tokens) in <(Color, int)>[
        (systemColor, breakdown.systemTokens),
        (toolsColor, breakdown.toolsTokens),
        (messagesColor, breakdown.messageTokens),
      ]) {
        if (tokens <= 0) continue;
        segments.add((color, tokens / total));
      }
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        height: 8,
        child: Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: barWidth,
            child: Row(
              children: [
                for (final (color, weight) in segments)
                  Expanded(
                    flex: math.max(1, (weight * 1000).round()),
                    child: ColoredBox(color: color),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: colors.onSurface),
            ),
          ),
          Text(
            '~$value',
            style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

// ── 会话标题行(标题 + preset + 上下文环) ────────────────────────────

/// 会话标题行:上 = 会话标题(单行省略);下 = preset 显示名 + 上下文占用环。
///
/// preset 名解析顺序(对齐 composer 工作模式 chip 的语义):选中 preset id →
/// 目录缓存名 → presetDisplayName 内置兜底;未选 preset 时取目录默认项,
/// 目录也未就绪则显示「标准模式」。
///
/// 上下文数据 = vm.logForSelected 的 contextPressure / contextBreakdown
/// 投影;宿主未装 token-meter → 投影缺席 → 只显标题与 preset(不留空壳)。
/// 未选会话保持「仅标题」形态(与既有窄屏 AppBar 一致)。
class SessionHeaderTitle extends StatefulWidget {
  const SessionHeaderTitle({
    super.key,
    required this.title,
    required this.vm,
    this.presets,
  });

  /// 会话显示标题(web displayTitle 链的结果,调用方算好)。
  final String title;
  final ChatViewModel vm;

  /// 预设目录(preset 显示名解析;null = 只用内置兜底名)。
  final AgentPresetStoreView? presets;

  @override
  State<SessionHeaderTitle> createState() => _SessionHeaderTitleState();
}

class _SessionHeaderTitleState extends State<SessionHeaderTitle> {
  /// preset id → 显示名(目录缓存;拉取失败保持空表走内置兜底)。
  Map<String, String> _names = const <String, String>{};
  String? _defaultPresetId;
  String? _loadedForSid;

  @override
  void initState() {
    super.initState();
    _ensureRoster();
  }

  @override
  void didUpdateWidget(covariant SessionHeaderTitle oldWidget) {
    super.didUpdateWidget(oldWidget);
    _ensureRoster();
  }

  /// 会话切换才重拉一次(目录 store 自带缓存;失败静默走内置兜底名)。
  void _ensureRoster() {
    final store = widget.presets;
    final sid = widget.vm.selectedId;
    if (store == null || sid == null || sid == _loadedForSid) return;
    _loadedForSid = sid;
    unawaited(_loadRoster(store, sid));
  }

  Future<void> _loadRoster(AgentPresetStoreView store, String sid) async {
    try {
      final roster = await store.list();
      if (!mounted || widget.vm.selectedId != sid) return;
      setState(() {
        _names = <String, String>{
          for (final p in roster.presets)
            p.id: presetDisplayName(p.id, trust: p.trust, name: p.name),
        };
        _defaultPresetId = roster.presets.isEmpty
            ? null
            : roster.presets
                  .firstWhere((p) => p.isDefault, orElse: () => roster.presets.first)
                  .id;
      });
    } on Object {
      // 目录拉不到:preset 退化为内置兜底名/裸 id,不阻塞标题行。
    }
  }

  /// preset 显示名(选中 id → 缓存 → 内置兜底;无选中取目录默认项)。
  String _presetLabel() {
    final selected = widget.vm.selectedAgentPreset;
    if (selected != null) {
      return _names[selected] ?? presetDisplayName(selected);
    }
    final def = _defaultPresetId;
    if (def != null) return _names[def] ?? presetDisplayName(def);
    return tr.chat.standardModeLabel;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final sid = widget.vm.selectedId;
    final title = Text(
      widget.title,
      key: const ValueKey('pane-title'),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    // 未选会话:保持既有「仅标题」形态(不显 preset/环)。
    if (sid == null) return title;

    final log = widget.vm.logForSelected;
    final pressure = log?.projections['contextPressure'];
    final rawBreakdown = log?.projections['contextBreakdown'];
    // Git 工作树徽标:会话在已记录的工作树内工作时出「⎇ 分支名」(web
    // 会话列表标记「在自己的工作树中」的标题行对应物;点开工作树弹层)。
    final checkout = sessionCheckoutOf(log?.projections);
    final occupancy = contextOccupancyOf(
      pressure is Map ? Map<String, dynamic>.from(pressure) : null,
    );
    final breakdown = contextBreakdownOf(
      rawBreakdown is Map ? Map<String, dynamic>.from(rawBreakdown) : null,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        title,
        const SizedBox(height: 1),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                _presetLabel(),
                key: const ValueKey('header-preset'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
            if (occupancy != null) ...[
              const SizedBox(width: 6),
              ContextMeterButton(
                occupancy: occupancy,
                breakdown: breakdown,
              ),
            ],
            if (checkout.inWorktree) ...[
              const SizedBox(width: 6),
              WorktreeHeaderChip(
                state: checkout,
                onTap: () => showWorktreeSheet(context, log: log),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
