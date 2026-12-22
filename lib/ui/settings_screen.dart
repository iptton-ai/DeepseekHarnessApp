// SettingsScreen — 设置中心(全屏页面,移动优先;入口常驻不门控)。
//
// 结构(重构:模型选择/发起配对等收进设置作子菜单):
// - 会话:模型选择(showModelPicker 经回调注入;未选会话时回调内提示)
// - 连接(方案 A 多主机):主机簿列表 —— 活动主机行(实时相位;未连接
//   给手动重连按钮)+ 其他主机行(点击切换,整代重装)+ 每行可删除
//   (确认弹窗;删活动主机自动切到剩余首条)+ 添加主机(发起配对);
//   未注入 hosts 时保持旧形态(authed ? 状态行 : 发起配对)
// - 外观:主题三选一(ThemeModeRow,从侧栏移入)
// - 特权分区(loopback 或已鉴权远程;非特权整段隐藏 + 锁形说明,
//   入口本身不再隐藏 —— 手机也要能进设置发起配对):
//   模型提供方(状态点+名称+自定义标签)→ 整卡推入二级页编辑
//   (API 密钥只写输入、baseURL、模型列表、获取可用模型、删除提供方确认)
//   + 通用:默认权限预设(schema 动态读,读不到整卡隐藏;danger-full-access
//   需显式风险确认,不可跳过)
// - 契约(docs/audit/conversation.md §1/2/3/6/7 + DSH-PROTOCOL §6):
//   settings/credentials/llm.discoverModels 仅特权形态可用(LAN 403)
// - revision 冲突(settings-conflict):snackBar「配置已在别处修改,已重新加载」
// - 移动可用性:列表行/按钮触控区 ≥44dp;弹层用 showModalBottomSheet;
//   hover 语义改为常显按钮;宽内容(baseURL/容量)横向可滚/截断
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:singleman/connection/api_client.dart';
import 'package:singleman/connection/credentials.dart';
import 'package:singleman/connection/host_info.dart';
import 'package:singleman/l10n/tr.dart';
import 'package:singleman/ui/device_name_dialog.dart';
import 'package:singleman/sessions/settings_store.dart';
import 'package:singleman/sessions/theme_store.dart';
import 'package:singleman/sessions/transcript_view.dart';
import 'package:singleman/sessions/ui_prefs_store.dart';
import 'package:singleman/ui/connect_config.dart';
import 'package:singleman/ui/language_row.dart';
import 'package:singleman/ui/theme_mode_row.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

/// 设置入口构件:集成方放侧栏底部,常驻不门控 —— 发起配对
/// 是手机形态的必备入口,特权分区(提供方/通用)在页内按 scope 隐藏。
class SettingsEntryButton extends StatelessWidget {
  const SettingsEntryButton({
    super.key,
    required this.scope,
    required this.store,
    this.onPickModel,
    this.onOpenPairing,
    this.hostStatus,
    this.hosts,
    this.onSwitchHost,
    this.onRemoveHost,
    this.onReconnect,
    this.deviceName,
    this.onSetDeviceName,
    this.theme,
  });

  final PrivilegeScope scope;
  final SettingsStoreView store;

  /// 模型选择子菜单(打开 showModelPicker;由集成方注入,通常含会话校验)。
  final VoidCallback? onPickModel;

  /// 发起配对子菜单(PairingPage)。
  final VoidCallback? onOpenPairing;

  /// 宿主状态(已配对时「连接」分区用「已连接 <机器名>」替换「发起配对」)。
  final ValueListenable<HostStatus>? hostStatus;

  /// 主机簿(注入即启用多主机「连接」分区;缺席保持旧形态)。
  final ValueListenable<HostBook>? hosts;
  final Future<void> Function(String hostId)? onSwitchHost;
  final Future<void> Function(String hostId)? onRemoveHost;
  final VoidCallback? onReconnect;

  /// 本机设备名(配对时上报给宿主「已配对设备」表;可改)。
  final ValueListenable<String?>? deviceName;
  final Future<bool> Function(String)? onSetDeviceName;

  /// 主题 store;缺席时设置页不渲染「外观」分区。
  final ThemeStoreView? theme;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      // 触控区 ≥44dp(ListTile 默认 56)。
      leading: const Icon(Icons.settings_outlined, size: 20),
      title: Text(
        tr.settings.settingsTitle,
        style: const TextStyle(fontSize: 14),
      ),
      trailing: const Icon(Icons.chevron_right, size: 18),
      onTap: () => showSettingsHub(
        context,
        store: store,
        scope: scope,
        onPickModel: onPickModel,
        onOpenPairing: onOpenPairing,
        hostStatus: hostStatus,
        hosts: hosts,
        onSwitchHost: onSwitchHost,
        onRemoveHost: onRemoveHost,
        onReconnect: onReconnect,
        deviceName: deviceName,
        onSetDeviceName: onSetDeviceName,
        theme: theme,
      ),
    );
  }
}

/// 打开设置中心(侧栏常规行与宽屏折叠轨道图标共用的入口)。
void showSettingsHub(
  BuildContext context, {
  required SettingsStoreView store,
  required PrivilegeScope scope,
  VoidCallback? onPickModel,
  VoidCallback? onOpenPairing,
  ValueListenable<HostStatus>? hostStatus,
  ValueListenable<HostBook>? hosts,
  Future<void> Function(String hostId)? onSwitchHost,
  Future<void> Function(String hostId)? onRemoveHost,
  VoidCallback? onReconnect,
  ValueListenable<String?>? deviceName,
  Future<bool> Function(String)? onSetDeviceName,
  ThemeStoreView? theme,
}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => SettingsScreen(
        store: store,
        scope: scope,
        onPickModel: onPickModel,
        onOpenPairing: onOpenPairing,
        hostStatus: hostStatus,
        hosts: hosts,
        onSwitchHost: onSwitchHost,
        onRemoveHost: onRemoveHost,
        onReconnect: onReconnect,
        deviceName: deviceName,
        onSetDeviceName: onSetDeviceName,
        theme: theme,
      ),
    ),
  );
}

/// 设置中心全屏页(移动优先):会话/连接/外观分区 + 特权(提供方/通用)分区。
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.store,
    required this.scope,
    this.onPickModel,
    this.onOpenPairing,
    this.hostStatus,
    this.hosts,
    this.onSwitchHost,
    this.onRemoveHost,
    this.onReconnect,
    this.deviceName,
    this.onSetDeviceName,
    this.theme,
  });

  final SettingsStoreView store;
  final PrivilegeScope scope;
  final VoidCallback? onPickModel;
  final VoidCallback? onOpenPairing;

  /// 宿主状态(实时;缺席时保持旧行为 —— 始终显示「发起配对」)。
  final ValueListenable<HostStatus>? hostStatus;

  /// 主机簿(注入即启用多主机「连接」分区;缺席保持旧形态)。
  final ValueListenable<HostBook>? hosts;
  final Future<void> Function(String hostId)? onSwitchHost;
  final Future<void> Function(String hostId)? onRemoveHost;

  /// 未连接的活动主机行「重连」按钮(触发 connection.resume)。
  final VoidCallback? onReconnect;

  /// 本机设备名(连接分区首行,可改;缺席不渲染)。
  final ValueListenable<String?>? deviceName;
  final Future<bool> Function(String)? onSetDeviceName;
  final ThemeStoreView? theme;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  StreamSubscription<SettingsSnapshot>? _sub;
  bool _settingsLoading = false;
  bool _settingsLoaded = false;
  String? _settingsError;

  @override
  void initState() {
    super.initState();
    final seed = widget.store.current;
    _settingsLoaded = seed.providers.isNotEmpty || seed.namespaces.isNotEmpty;
    _sub = widget.store.snapshots.listen((_) {
      if (!mounted) return;
      setState(() {
        _settingsLoaded = true;
        _settingsLoading = false;
        _settingsError = null;
      });
    });
    widget.hostStatus?.addListener(_onHostStatus);
    widget.hosts?.addListener(_onHosts);
    if (widget.scope.showPrivilegedPanels && !_settingsLoaded) {
      unawaited(_reload(announceError: false));
    }
  }

  void _onHostStatus() {
    if (mounted) setState(() {});
  }

  void _onHosts() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.hostStatus?.removeListener(_onHostStatus);
    widget.hosts?.removeListener(_onHosts);
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _reload({bool announceError = true}) async {
    if (_settingsLoading) return;
    setState(() {
      _settingsLoading = true;
      _settingsError = null;
    });
    try {
      await widget.store.refresh();
      if (!mounted) return;
      setState(() {
        // 空 provider/namespace 也是合法的已加载快照。
        _settingsLoaded = true;
        _settingsLoading = false;
      });
    } on Object catch (e) {
      if (!mounted) return;
      final message = tr.settings.reloadFailed(_errorText(e));
      setState(() {
        _settingsLoading = false;
        _settingsError = message;
      });
      if (announceError) _showError(context, message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final snap = widget.store.current;
    final privileged = widget.scope.showPrivilegedPanels;
    // 权限预设选项读自 describe schema(特权数据源)—— 非特权形态不读。
    final presetOptions = privileged
        ? widget.store.permissionPresetOptions
        : null;
    final loaded =
        _settingsLoaded ||
        snap.providers.isNotEmpty ||
        snap.namespaces.isNotEmpty;
    final hasConnection = widget.onOpenPairing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(tr.settings.settingsTitle),
        actions: [
          // 刷新只作用于特权分区(settings.* 读取);非特权形态点了必 403。
          if (privileged)
            IconButton(
              tooltip: _settingsLoading
                  ? tr.settings.refreshing
                  : tr.settings.refreshTooltip,
              icon: _settingsLoading
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh),
              onPressed: _settingsLoading ? null : _reload,
            ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _SectionHeader(tr.settings.sectionSession),
              _SettingsCard(
                children: [
                  _modelTile(context),
                  // 消息多选:辅助内容(思考/工具)是否可选(设备级偏好,
                  // 与 MessageSelectionController 共享同名全局单例)。
                  const _SelectAuxiliaryTile(),
                  // 工作步骤展示:过程(思考/工具)在会话流中的折叠密度
                  //(设备级偏好;与 ChatNodeList 共享同一单例,切换即时生效)。
                  const _TranscriptViewRow(),
                ],
              ),
              if (hasConnection) ...[
                _SectionHeader(tr.settings.sectionConnection),
                _SettingsCard(children: _connectionSection(context)),
              ],
              if (widget.theme != null) ...[
                _SectionHeader(tr.settings.sectionAppearance),
                _SettingsCard(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                      child: ThemeModeRow(
                        store: widget.theme!,
                        showTitle: false,
                      ),
                    ),
                    // 语言切换(紧邻主题行;选择即生效,根壳整树重挂)。
                    const LanguageRow(),
                  ],
                ),
              ],
              if (privileged) ...[
                _SectionHeader(tr.settings.sectionProviders),
                _SettingsCard(
                  children: [
                    if (_settingsError != null && !loaded)
                      _SettingsLoadError(
                        message: _settingsError!,
                        onRetry: _reload,
                      )
                    else if (!loaded)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (snap.providers.isEmpty)
                      ListTile(title: Text(tr.settings.noProviders))
                    else
                      for (final p in snap.providers) _providerTile(context, p),
                  ],
                ),
                // 通用分区(「打开配置文件」行已移除,仅剩权限预设;
                // schema 读不到时仅该行隐藏,分区标题保留)。
                _SectionHeader(tr.settings.sectionGeneral),
                _SettingsCard(
                  children: [
                    if (presetOptions != null)
                      _permissionPresetTile(context, presetOptions),
                  ],
                ),
              ] else ...[
                const SizedBox(height: 12),
                const _SettingsCard(children: [_PrivilegeNote()]),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// 模型选择子菜单:为当前会话挑选模型/推理力度(选择器经回调打开)。
  Widget _modelTile(BuildContext context) {
    return ListTile(
      // ≥44dp 触控区(ListTile 默认 56)。
      leading: const Icon(Icons.tune, size: 20),
      title: Text(tr.settings.pickModel),
      subtitle: Text(
        tr.settings.pickModelSubtitle,
        style: const TextStyle(fontSize: 12),
      ),
      trailing: const Icon(Icons.chevron_right, size: 18),
      onTap: widget.onPickModel,
    );
  }

  /// 发起配对子菜单:生成亮码,与运行 DSH 的电脑配对(主鉴权入口)。
  Widget _pairingTile(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.phonelink_ring_outlined, size: 20),
      title: Text(tr.settings.startPairing),
      subtitle: Text(
        tr.settings.startPairingSubtitle,
        style: const TextStyle(fontSize: 12),
      ),
      trailing: const Icon(Icons.chevron_right, size: 18),
      onTap: widget.onOpenPairing,
    );
  }

  /// 已配对时 _paired = 持令牌(远程形态);此时「发起配对」让位给状态行。
  bool get _paired => widget.hostStatus?.value.authed ?? false;

  /// 「连接」分区:注入 hosts 即多主机形态 —— **稳定主机列表**(全部
  /// 条目一行一台、位置不随切换重排;活动行带选中态与实时相位,其余行
  /// 点击切换)+ 添加主机;缺席保持旧形态(authed ? 状态行 : 发起配对)。
  List<Widget> _connectionSection(BuildContext context) {
    final book = widget.hosts?.value;
    final deviceTile = _deviceNameTile(context);
    if (book == null) {
      return [
        if (deviceTile != null) deviceTile,
        if (_paired)
          _connectedTile(context) //
        else if (widget.onOpenPairing != null)
          _pairingTile(context),
      ];
    }
    final active = book.active;
    if (active == null) {
      return [
        if (deviceTile != null) deviceTile,
        if (widget.onOpenPairing != null) _pairingTile(context),
      ];
    }
    return [
      if (deviceTile != null) deviceTile,
      for (final h in book.hosts)
        _hostTile(context, h, isActive: h.id == active.id),
      if (widget.onOpenPairing != null) _addHostTile(context),
    ];
  }

  /// 本机名称行:配对/登录时上报给网关的 device 字段(宿主设备表展示)。
  /// 默认「设备类型-无权限机器特征」,随时可改(持久化,下次配对即用新名)。
  Widget? _deviceNameTile(BuildContext context) {
    final name = widget.deviceName;
    final onSet = widget.onSetDeviceName;
    if (name == null || onSet == null) return null;
    return ValueListenableBuilder<String?>(
      valueListenable: name,
      builder: (context, value, _) => ListTile(
        leading: const Icon(Icons.smartphone, size: 20),
        title: Text(
          value == null || value.isEmpty
              ? tr.settings.deviceNameTitle
              : tr.settings.deviceNameWithValue(value),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          tr.settings.deviceNameSubtitle,
          style: const TextStyle(fontSize: 12),
        ),
        trailing: const Icon(Icons.edit_outlined, size: 18),
        onTap: () =>
            showDeviceNameDialog(context, current: value ?? '', onSet: onSet),
      ),
    );
  }

  /// 主机行(稳定列表):全部主机一行一台,位置不随切换重排 —— 点选
  /// 哪台切哪台,活动行以选中图标显式标记。标题 = 簿内标识(hostLabel >
  /// 网关地址,切换即随簿翻转);活动行副标题带实时相位(断线给「重连」
  /// 按钮,authBlocked 亦复位重启);每行可删除(删活动主机自动切到
  /// 剩余首条)。
  Widget _hostTile(
    BuildContext context,
    StoredCredentials host, {
    required bool isActive,
  }) {
    final colors = Theme.of(context).colorScheme;
    final status = widget.hostStatus?.value;
    final up = status?.up ?? false;
    final machine = status?.machine ?? '';
    final label = host.hostLabel.isEmpty
        ? host.baseUri.authority
        : host.hostLabel;
    final String subtitle;
    if (isActive) {
      subtitle = up
          ? (machine.isEmpty
                ? tr.settings.connectedSessionsAvailable
                : tr.settings.connectedWith(machine))
          : tr.settings.reconnectingLost;
    } else {
      subtitle = host.hostLabel.isEmpty
          ? tr.settings.tapToSwitchHost
          : host.baseUri.authority;
    }
    return ListTile(
      leading: Icon(
        isActive ? Icons.check_circle : Icons.radio_button_unchecked,
        size: 20,
        color: isActive ? colors.primary : colors.onSurfaceVariant,
      ),
      title: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isActive && !up && widget.onReconnect != null)
            IconButton(
              tooltip: tr.settings.reconnect,
              icon: const Icon(Icons.refresh, size: 20),
              onPressed: widget.onReconnect,
            ),
          if (widget.onRemoveHost != null)
            IconButton(
              tooltip: tr.settings.removeHost,
              icon: Icon(
                Icons.delete_outline,
                size: 20,
                color: Theme.of(context).colorScheme.error,
              ),
              onPressed: () =>
                  _confirmRemoveHost(context, host, isActive: isActive),
            ),
        ],
      ),
      onTap: !isActive && widget.onSwitchHost != null
          ? () => widget.onSwitchHost!(host.id)
          : null,
    );
  }

  /// 添加主机行:多主机形态下的「发起配对」(向簿追加而非替换)。
  Widget _addHostTile(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.add, size: 20),
      title: Text(tr.settings.addHost),
      subtitle: Text(
        tr.settings.addHostSubtitle,
        style: const TextStyle(fontSize: 12),
      ),
      onTap: widget.onOpenPairing,
    );
  }

  /// 删除主机确认(参照提供方删除;活动主机额外说明切换去向)。
  Future<void> _confirmRemoveHost(
    BuildContext context,
    StoredCredentials host, {
    required bool isActive,
  }) async {
    final name = host.hostLabel.isEmpty
        ? host.baseUri.authority
        : host.hostLabel;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr.settings.removeHost),
        content: Text(
          isActive
              ? tr.settings.removeHostActiveBody(name)
              : tr.settings.removeHostInactiveBody(name),
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr.settings.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              minimumSize: const Size(96, 44),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.settings.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await widget.onRemoveHost?.call(host.id);
  }

  /// 旧形态(hosts 未注入)的状态行,语义同主机行但无操作按钮。
  Widget _connectedTile(BuildContext context) {
    final status = widget.hostStatus!.value;
    final machine = status.machine;
    final title;
    if (status.up) {
      title = machine.isEmpty
          ? tr.settings.connected
          : tr.settings.connectedWith(machine);
    } else {
      title = machine.isEmpty
          ? tr.settings.disconnected
          : tr.settings.disconnectedWith(machine);
    }
    return ListTile(
      leading: Icon(
        Icons.dns_outlined,
        size: 20,
        color: status.up
            ? Theme.of(context).colorScheme.tertiary
            : Theme.of(context).colorScheme.outline,
      ),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        status.up ? tr.settings.dshOnline : tr.settings.reconnectingLost,
        style: const TextStyle(fontSize: 12),
      ),
      trailing: Icon(
        status.up ? Icons.check_circle : Icons.sync,
        size: 18,
        color: status.up ? Theme.of(context).colorScheme.tertiary : null,
      ),
    );
  }

  Widget _providerTile(BuildContext context, ProviderEntry p) {
    String subtitle;
    if (p.credentialRef != null) {
      subtitle = p.credentialRef!;
    } else if (p.routable) {
      subtitle = tr.settings.routableBadge;
    } else {
      subtitle = tr.settings.notConfigured;
    }

    return ListTile(
      // ≥44dp 触控区。
      leading: _StatusDot(status: p.credentialStatus),
      title: Row(
        children: [
          Flexible(
            child: Text(
              p.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (p.custom) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                tr.settings.customBadge,
                style: const TextStyle(fontSize: 10),
              ),
            ),
          ],
        ],
      ),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: Icon(
        p.routable ? Icons.bolt : Icons.chevron_right,
        size: 18,
        color: p.routable ? Theme.of(context).colorScheme.tertiary : null,
      ),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => _ProviderEditPage(store: widget.store, entry: p),
          ),
        );
      },
    );
  }

  /// 默认权限预设行:底部选择器(schema 动态读);danger-full-access 需
  /// 显式风险确认对话框(不可跳过)。
  Future<void> _pickPreset(BuildContext context, List<String> options) async {
    final current = widget.store.currentPermissionPreset;
    final picked = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                tr.settings.defaultPermissionPreset,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            for (final o in options)
              ListTile(
                leading: o == current ? const Icon(Icons.check) : null,
                title: Text(_titleCase(o)),
                onTap: () => Navigator.pop(context, o),
              ),
          ],
        ),
      ),
    );
    if (picked == null || picked == current) return;
    if (!context.mounted) return;
    if (picked == 'danger-full-access') {
      final ok = await _confirmDanger(context);
      if (ok != true) return;
    }
    if (!context.mounted) return;
    final ns = widget.store.permissionNamespace;
    if (ns == null) return; // schema 读不到(已降级隐藏),防御。
    await _runSafe(
      context,
      () => widget.store.scope(ns).setField(['defaultPreset'], picked),
      success: tr.settings.permissionUpdatedTo(_titleCase(picked)),
    );
  }

  Widget _permissionPresetTile(BuildContext context, List<String> options) {
    final current = widget.store.currentPermissionPreset;
    final writable = widget.store.current.writable;
    return ListTile(
      leading: const Icon(Icons.lock_outline, size: 20),
      title: Text(tr.settings.defaultPermissionPreset),
      subtitle: Text(
        current == null ? tr.settings.notSet : _titleCase(current),
      ),
      trailing: const Icon(Icons.expand_more),
      enabled: writable,
      onTap: writable ? () => _pickPreset(context, options) : null,
    );
  }

  /// 显式风险确认:danger-full-access 不可跳过(barrierDismissible: false)。
  Future<bool?> _confirmDanger(BuildContext context) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(tr.settings.dangerConfirmTitle),
        content: Text(
          tr.settings.dangerConfirmBody,
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr.settings.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              minimumSize: const Size(96, 44),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.settings.dangerConfirmAccept),
          ),
        ],
      ),
    );
  }
}

/// 提供方编辑二级页(移动:整卡推入全屏页)。
/// 字段:API 密钥(只写,已配置显示徽标不清显值)、baseURL、模型列表、
/// 获取可用模型(discoverModels 带草稿端点/密钥)、删除提供方(确认)。
class _ProviderEditPage extends StatefulWidget {
  const _ProviderEditPage({required this.store, required this.entry});

  final SettingsStoreView store;
  final ProviderEntry entry;

  @override
  State<_ProviderEditPage> createState() => _ProviderEditPageState();
}

class _ProviderEditPageState extends State<_ProviderEditPage> {
  final _keyController = TextEditingController();
  final _baseURLController = TextEditingController();
  bool _obscureKey = true;
  bool _savingKey = false;
  bool _savingBaseURL = false;
  bool _applyingModels = false;
  bool _deleting = false;
  String? _keyError;
  String? _baseURLError;
  bool _discovering = false;
  List<DiscoveredModelView>? _discovered;
  final Set<int> _selectedModels = <int>{};
  String? _discoverError;
  @override
  void initState() {
    super.initState();
    _baseURLController.text = widget.entry.field('baseURL') ?? '';
  }

  @override
  void dispose() {
    _keyController.dispose();
    _baseURLController.dispose();
    super.dispose();
  }

  Future<void> _saveKey() async {
    if (_savingKey || !widget.store.current.writable) return;
    final value = _keyController.text.trim();
    if (value.isEmpty) {
      setState(() => _keyError = tr.settings.apiKeyRequired);
      return;
    }
    final ref = widget.entry.credentialRef;
    if (ref == null) {
      setState(() => _keyError = tr.settings.credentialRefMissing);
      return;
    }
    setState(() {
      _savingKey = true;
      _keyError = null;
    });
    try {
      final ok = await _runSafe(
        context,
        () => widget.store.setCredential(ref, value),
        success: tr.settings.keySaved,
      );
      // 请求期间用户若已输入下一份密钥，不得把新草稿一起清掉。
      if (ok && mounted && _keyController.text.trim() == value) {
        _keyController.clear();
      }
    } finally {
      if (mounted) setState(() => _savingKey = false);
    }
  }

  Future<void> _saveBaseURL() async {
    if (_savingBaseURL || !widget.store.current.writable) return;
    final value = _baseURLController.text.trim();
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !uri.hasAuthority ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      setState(() => _baseURLError = tr.settings.invalidBaseUrl);
      return;
    }
    setState(() {
      _savingBaseURL = true;
      _baseURLError = null;
    });
    try {
      await _runSafe(
        context,
        () => widget.store.scope(widget.entry.namespace).setField([
          ...widget.entry.settingsPath,
          'baseURL',
        ], value),
        success: tr.settings.baseUrlSaved,
      );
    } finally {
      if (mounted) setState(() => _savingBaseURL = false);
    }
  }

  /// 获取可用模型:按当前草稿(未保存的 baseURL/密钥)询问主机。
  Future<void> _discover() async {
    setState(() {
      _discovering = true;
      _discoverError = null;
    });
    try {
      final result = await widget.store.discoverModels(
        settingsNs: widget.entry.namespace,
        provider: widget.entry.providerId,
        baseURL: _trimOrNull(_baseURLController.text),
        apiKey: _trimOrNull(_keyController.text),
      );
      if (mounted) {
        setState(() {
          _discovered = result.models;
          _selectedModels.clear();
        });
      }
    } on Object catch (e) {
      if (mounted) setState(() => _discoverError = _errorText(e));
    } finally {
      if (mounted) setState(() => _discovering = false);
    }
  }

  /// 应用勾选的可用模型(整体替换 models 数组,web 同款语义)。
  Future<void> _applyDiscovered() async {
    if (_applyingModels || !widget.store.current.writable) return;
    final selected = [
      for (final i in _selectedModels) _discovered![i].toJson(),
    ];
    setState(() => _applyingModels = true);
    try {
      await _runSafe(
        context,
        () => widget.store.scope(widget.entry.namespace).setField([
          ...widget.entry.settingsPath,
          'models',
        ], selected),
        success: tr.settings.modelsUpdated,
      );
    } finally {
      if (mounted) setState(() => _applyingModels = false);
    }
  }

  Future<void> _confirmDelete() async {
    if (_deleting || !widget.store.current.writable) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr.settings.deleteProvider),
        content: Text(
          tr.settings.deleteProviderBody(
            widget.entry.displayName,
            widget.entry.credentialRef,
          ),
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr.settings.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              minimumSize: const Size(96, 44),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.settings.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _deleting = true);
    try {
      final ok = await _runSafe(context, () async {
        await widget.store
            .scope(widget.entry.namespace)
            .unsetField(widget.entry.settingsPath);
        final ref = widget.entry.credentialRef;
        if (ref != null) await widget.store.unsetCredential(ref);
      }, success: tr.settings.deleted);
      if (ok && mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final writable = widget.store.current.writable;
    final transactionBusy =
        _savingKey || _savingBaseURL || _applyingModels || _deleting;
    return PopScope(
      canPop: !transactionBusy,
      child: Scaffold(
        appBar: AppBar(title: Text(entry.displayName)),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _statusRow(context, entry),
            if (!writable) ...[
              const SizedBox(height: 12),
              const _ReadOnlySettingsNotice(),
            ],
            const SizedBox(height: 16),
            _fieldLabel(
              context,
              tr.settings.apiKeyLabel,
              badge: entry.configured ? tr.settings.configuredBadge : null,
            ),
            TextField(
              controller: _keyController,
              obscureText: _obscureKey,
              autocorrect: false,
              enableSuggestions: false,
              onChanged: (_) {
                if (_keyError != null) setState(() => _keyError = null);
              },
              decoration: InputDecoration(
                hintText: tr.settings.apiKeyHint,
                errorText: _keyError,
                suffixIcon: IconButton(
                  tooltip: _obscureKey
                      ? tr.settings.showKeyTooltip
                      : tr.settings.hideKeyTooltip,
                  onPressed: () => setState(() => _obscureKey = !_obscureKey),
                  icon: Icon(
                    _obscureKey
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 8),
            _fullButton(
              onPressed: !writable || _savingKey ? null : _saveKey,
              label: _savingKey ? tr.settings.saving : tr.settings.saveKey,
            ),
            const SizedBox(height: 20),
            _fieldLabel(context, tr.settings.baseUrlLabel),
            TextField(
              controller: _baseURLController,
              keyboardType: TextInputType.url,
              onChanged: (_) {
                if (_baseURLError != null) {
                  setState(() => _baseURLError = null);
                }
              },
              decoration: InputDecoration(
                hintText: 'https://api.example.com/v1',
                errorText: _baseURLError,
              ),
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 8),
            _fullButton(
              onPressed: !writable || _savingBaseURL ? null : _saveBaseURL,
              label: _savingBaseURL
                  ? tr.settings.saving
                  : tr.settings.saveBaseUrl,
            ),
            const SizedBox(height: 20),
            _fieldLabel(context, tr.settings.modelsLabel),
            if (entry.models.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  tr.settings.noModels,
                  style: const TextStyle(fontSize: 12),
                ),
              )
            else
              for (final m in entry.models) _modelRow(m),
            const SizedBox(height: 12),
            _fullButton(
              onPressed: _discovering ? null : _discover,
              label: _discovering
                  ? tr.settings.discovering
                  : tr.settings.discoverModelsAction,
              icon: Icons.cloud_download_outlined,
            ),
            if (_discovering) const LinearProgressIndicator(minHeight: 2),
            if (_discoverError != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  tr.settings.discoverFailed(_discoverError!),
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
            if (_discovered != null && _discovered!.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(tr.settings.discoveredEmpty),
              ),
            if (_discovered != null && _discovered!.isNotEmpty) ...[
              const SizedBox(height: 12),
              _fieldLabel(context, tr.settings.availableModelsLabel),
              for (var i = 0; i < _discovered!.length; i++)
                CheckboxListTile(
                  dense: true,
                  value: _selectedModels.contains(i),
                  title: Text(
                    _discovered![i].name ?? _discovered![i].id,
                    style: const TextStyle(fontSize: 13),
                  ),
                  subtitle: Text(
                    _discovered![i].id +
                        (_discovered![i].contextWindow != null
                            ? ' · ctx ${_formatCapacity(_discovered![i].contextWindow)}'
                            : ''),
                    style: const TextStyle(fontSize: 11),
                  ),
                  onChanged: (v) {
                    setState(() {
                      if (v == true) {
                        _selectedModels.add(i);
                      } else {
                        _selectedModels.remove(i);
                      }
                    });
                  },
                ),
              const SizedBox(height: 8),
              _fullButton(
                onPressed:
                    !writable || _selectedModels.isEmpty || _applyingModels
                    ? null
                    : _applyDiscovered,
                label: _applyingModels
                    ? tr.settings.applying
                    : tr.settings.applySelectedModels,
              ),
            ],
            const Divider(height: 32),
            _fullButton(
              onPressed: !writable || _deleting ? null : _confirmDelete,
              label: _deleting
                  ? tr.settings.deleting
                  : tr.settings.deleteProvider,
              icon: Icons.delete_outline,
              destructive: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusRow(BuildContext context, ProviderEntry entry) {
    final (dot, label) = switch (entry.credentialStatus) {
      CredentialStatus.configured => (
        Colors.green,
        tr.settings.providerKeyConfigured,
      ),
      CredentialStatus.missing => (Colors.red, tr.settings.credentialsMissing),
      CredentialStatus.none => (Colors.grey, tr.settings.credentialsNoRef),
    };
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 13)),
        if (entry.routable) ...[
          const SizedBox(width: 8),
          Text(
            tr.settings.routableBadge,
            style: const TextStyle(fontSize: 12, color: Colors.green),
          ),
        ],
      ],
    );
  }

  Widget _modelRow(Map<String, dynamic> m) {
    final id = (m['id'] as String?) ?? '';
    final name = (m['name'] as String?) ?? id;
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(name, style: const TextStyle(fontSize: 13)),
      subtitle: Text(
        '$id · ctx ${_formatCapacity(m['contextWindow'] as int?)} / out '
        '${_formatCapacity(m['maxTokens'] as int?)}',
        style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
        maxLines: 1,
        overflow: TextOverflow.ellipsis, // 宽容量文本截断,不破行
      ),
    );
  }

  Widget _fieldLabel(BuildContext context, String text, {String? badge}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(
            text,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          if (badge != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                badge,
                style: const TextStyle(fontSize: 10, color: Colors.green),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _fullButton({
    required VoidCallback? onPressed,
    required String label,
    IconData? icon,
    bool destructive = false,
  }) {
    final style = FilledButton.styleFrom(
      // 触控区 ≥44dp。
      minimumSize: const Size(double.infinity, 48),
      backgroundColor: destructive ? Theme.of(context).colorScheme.error : null,
    );
    final child = icon == null
        ? FilledButton(style: style, onPressed: onPressed, child: Text(label))
        : FilledButton.icon(
            style: style,
            onPressed: onPressed,
            icon: Icon(icon, size: 18),
            label: Text(label),
          );
    return SizedBox(width: double.infinity, child: child);
  }
}

// ---- 小组件与工具 ----

/// 「多选包含思考与工具」开关(设备级偏好;消息多选控制器读同一单例,
/// 打开后多选模式才能勾选思考过程/工具调用/命令卡/注入上下文)。
class _SelectAuxiliaryTile extends StatefulWidget {
  const _SelectAuxiliaryTile();

  @override
  State<_SelectAuxiliaryTile> createState() => _SelectAuxiliaryTileState();
}

class _SelectAuxiliaryTileState extends State<_SelectAuxiliaryTile> {
  @override
  void initState() {
    super.initState();
    uiPrefsStore.addListener(_onChanged);
    // 幂等装载:设置页显示的必须是磁盘真值(冷启动已 load 过 = no-op)。
    unawaited(uiPrefsStore.load());
  }

  @override
  void dispose() {
    uiPrefsStore.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      key: const ValueKey('select-auxiliary-switch'),
      value: uiPrefsStore.selectAuxiliary,
      secondary: const Icon(Icons.checklist_rtl, size: 20),
      title: Text(tr.settings.selectAuxiliaryTitle),
      subtitle: Text(
        tr.settings.selectAuxiliarySubtitle,
        style: const TextStyle(fontSize: 12),
      ),
      onChanged: (v) => unawaited(uiPrefsStore.setSelectAuxiliary(v)),
    );
  }
}

/// 「工作步骤展示」四选一行(设备级偏好,对齐 dsh web ui-chat.transcriptView):
/// 简洁/标准/详细/完全展开。ChatNodeList 监听同一单例,选择即时生效。
class _TranscriptViewRow extends StatefulWidget {
  const _TranscriptViewRow();

  @override
  State<_TranscriptViewRow> createState() => _TranscriptViewRowState();
}

class _TranscriptViewRowState extends State<_TranscriptViewRow> {
  @override
  void initState() {
    super.initState();
    uiPrefsStore.addListener(_onChanged);
    // 幂等装载:设置页显示的必须是磁盘真值(冷启动已 load 过 = no-op)。
    unawaited(uiPrefsStore.load());
  }

  @override
  void dispose() {
    uiPrefsStore.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  static const _modes = TranscriptViewMode.values;

  String _modeLabel(TranscriptViewMode mode) => switch (mode) {
    TranscriptViewMode.compact => tr.settings.transcriptModeCompact,
    TranscriptViewMode.standard => tr.settings.transcriptModeStandard,
    TranscriptViewMode.detailed => tr.settings.transcriptModeDetailed,
    TranscriptViewMode.verbose => tr.settings.transcriptModeVerbose,
  };

  void _pick() {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final mode in _modes)
              ListTile(
                key: ValueKey('transcript-mode-${mode.name}'),
                title: Text(_modeLabel(mode)),
                minTileHeight: 48,
                trailing: uiPrefsStore.transcriptView == mode
                    ? const Icon(Icons.check, size: 20)
                    : null,
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  unawaited(uiPrefsStore.setTranscriptView(mode));
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      key: const ValueKey('transcript-view-row'),
      leading: const Icon(Icons.format_list_numbered, size: 20),
      title: Text(
        tr.settings.transcriptViewTitle,
        style: const TextStyle(fontSize: 14),
      ),
      subtitle: Text(
        tr.settings.transcriptViewSubtitle,
        style: const TextStyle(fontSize: 12),
      ),
      // 当前档名挂在尾部(web PreferenceRow selectedLabel 同位)。
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _modeLabel(uiPrefsStore.transcriptView),
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 2),
          const Icon(Icons.chevron_right, size: 18),
        ],
      ),
      onTap: _pick,
    );
  }
}

class _SettingsLoadError extends StatelessWidget {
  const _SettingsLoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Icon(
            Icons.cloud_off_rounded,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(tr.settings.retry),
          ),
        ],
      ),
    ),
  );
}

class _ReadOnlySettingsNotice extends StatelessWidget {
  const _ReadOnlySettingsNotice();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.secondaryContainer,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        const Icon(Icons.lock_outline_rounded, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            tr.settings.readOnlyNotice,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    ),
  );
}

/// 非特权形态的特权分区占位说明(入口本身常驻,只有特权段隐藏)。
class _PrivilegeNote extends StatelessWidget {
  const _PrivilegeNote();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(12),
    child: Row(
      children: [
        const Icon(Icons.lock_outline, size: 16),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            tr.settings.privilegeNote,
            style: const TextStyle(fontSize: 12),
          ),
        ),
      ],
    ),
  );
}

/// 设置分区统一使用有边界的 surface card；内容仍是标准 ListTile，保持
/// 键盘、读屏和 48dp 触控行为。
class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
          children[i],
        ],
      ],
    ),
  );
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    ),
  );
}

/// 提供方状态点:绿=已配置,红=引用缺失,灰=无引用(web 同款)。
class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.status});
  final CredentialStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (IconData, Color, String) presentation = switch (status) {
      CredentialStatus.configured => (
        Icons.check_circle_rounded,
        colors.tertiary,
        tr.settings.semanticCredentialsConfigured,
      ),
      CredentialStatus.missing => (
        Icons.error_rounded,
        colors.error,
        tr.settings.credentialsMissing,
      ),
      CredentialStatus.none => (
        Icons.remove_circle_outline_rounded,
        colors.onSurfaceVariant,
        tr.settings.semanticCredentialsNone,
      ),
    };
    return Semantics(
      label: presentation.$3,
      child: Icon(presentation.$1, size: 20, color: presentation.$2),
    );
  }
}

/// kebab-case → Title Case(workspace-write → Workspace Write)。
String _titleCase(String s) => s
    .split('-')
    .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
    .join(' ');

/// 容量后缀:256000 → 256K,1000000 → 1M。
String _formatCapacity(int? n) {
  if (n == null) return '—';
  if (n >= 1000000 && n % 1000000 == 0) return '${n ~/ 1000000}M';
  if (n >= 1000 && n % 1000 == 0) return '${n ~/ 1000}K';
  return n.toString();
}

String? _trimOrNull(String s) {
  final t = s.trim();
  return t.isEmpty ? null : t;
}

/// 统一错误呈现:冲突走固定文案,其余显示业务消息,不许静默吞。
String _errorText(Object e) {
  if (e is RpcBusinessError) {
    try {
      final json = e.error.toJson();
      final message = json['message'];
      if (message is String && message.isNotEmpty) return message;
      final code = json['code'];
      if (code is String) return code;
    } on Object {
      // toJson 兜底失败退化为 toString。
    }
    return e.toString();
  }
  return e.toString();
}

void _showError(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

/// 执行写操作:成功可选提示;SettingsConflictError → 固定冲突文案(已自动重读);
/// 其他错误 → 业务消息。返回是否成功。
Future<bool> _runSafe(
  BuildContext context,
  Future<void> Function() action, {
  String? success,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
    if (success != null) {
      messenger.showSnackBar(SnackBar(content: Text(success)));
    }
    return true;
  } on SettingsConflictError {
    messenger.showSnackBar(
      SnackBar(content: Text(tr.settings.conflictReloaded)),
    );
    return false;
  } on Object catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text(tr.settings.operationFailed(_errorText(e)))),
    );
    return false;
  }
}
