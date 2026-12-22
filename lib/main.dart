// singleman — DSH 原生客户端(M2 最小聊天环)。
// 桌面同机形态(ADR-0004):默认 loopback 3080,全功能。
// M6 远程形态:持久化网关地址 + 设备令牌,经 dsh-gateway 前置网关
// 鉴权中转接入;loopback 行为与旧版完全一致。
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:singleman/connection/api_client.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/connection/connectivity_wake.dart';
import 'package:singleman/connection/credentials.dart';
import 'package:singleman/connection/credentials_path.dart';
import 'package:singleman/connection/deep_link.dart';
import 'package:singleman/connection/device_identity.dart';
import 'package:singleman/connection/failover_probe.dart';
import 'package:singleman/connection/host_auth.dart';
import 'package:singleman/connection/host_book.dart';
import 'package:singleman/connection/host_info.dart';
import 'package:singleman/connection/relay/relay_link.dart';
import 'package:singleman/connection/remote_link.dart';
import 'package:singleman/connection/remote_auth.dart';
import 'package:singleman/connection/remote_token.dart';
import 'package:singleman/sessions/agent_preset_store.dart';
import 'package:singleman/sessions/attachment_fetch.dart';
import 'package:singleman/sessions/workspace_file_reader.dart';
import 'package:singleman/sessions/attachments.dart';
import 'package:singleman/sessions/client_timezone.dart';
import 'package:singleman/sessions/command_store.dart';
import 'package:singleman/sessions/cordis_store.dart';
import 'package:singleman/sessions/directory_store.dart';
import 'package:singleman/sessions/draft_store.dart';
import 'package:singleman/sessions/goal_store.dart';
import 'package:singleman/sessions/pending_outbox.dart';
import 'package:singleman/sessions/team_store.dart';
import 'package:singleman/sessions/interactor_store.dart';
import 'package:singleman/sessions/job_store.dart';
import 'package:singleman/sessions/session_attention_store.dart';
import 'package:singleman/sessions/session_store.dart';
import 'package:singleman/sessions/settings_store.dart';
import 'package:singleman/sessions/snapshot_cache.dart';
import 'package:singleman/sessions/subagent_store.dart';
import 'package:singleman/sessions/theme_store.dart';
import 'package:singleman/sessions/ui_prefs_store.dart';
import 'package:singleman/sessions/workspace_store.dart';
import 'package:singleman/l10n/tr.dart';
import 'package:singleman/ui/app_theme.dart';
import 'package:singleman/ui/chat_screen.dart';
import 'package:singleman/ui/chat_view_model.dart';
import 'package:singleman/ui/image_intake.dart';
import 'package:singleman/ui/markdown_image.dart';
import 'package:singleman/ui/connect_config.dart';
import 'package:singleman/ui/pairing_page.dart';
import 'package:singleman/wire/generated/wire_generated.dart';
import 'package:singleman/connection/privacy_consent.dart';
import 'package:singleman/ui/model_picker.dart';
import 'package:singleman/ui/privacy_gate.dart';
import 'package:singleman/ui/retry_toast.dart';
import 'package:singleman/ui/theme_mode_row.dart';

const kDefaultBase = 'http://127.0.0.1:3080';

/// 会话草稿存取(顶层全局单例):草稿必须跨主机存活 —— 切主机是整代
/// 重装(所有 per-代 store 释放重建),草稿挂 per-代树会被连带释放。
/// main() boot 前 load();经参数线程注入 SinglemanApp → ChatScreen →
/// _MessagePane(同 attachments 路径)。
final DraftStore drafts = DraftStore();

/// 本地快照缓存(顶层全局单例,同 drafts 论证:跨代存活,boot 每代
/// bind 重挂)。冷启动/回前台 stale-while-revalidate:水合只垫显示,
/// 网络对账永远权威(store 侧守卫);文件按主机键隔离。
final SnapshotCache snapshotCache = SnapshotCache();

/// 系统 Deep Link 通道(顶层单例,跨代接收热启动链接)。
final DeepLinkChannel deepLinks = DeepLinkChannel();
StreamSubscription<String>? _deepLinkSub;

/// App 生命周期宿主(全局唯一,main() 安装;此前全仓无任何生命周期
/// 观察者 —— 回前台与普通断网走同一条「socket 死亡检测 + 指数退避」
/// 路径,移动端典型代价 = 退避最长 8s + 中转 10s 的干等)。
/// - resumed:回前台快连 —— mux(controller.wake:down 清退避立即重建
///   / ready 只读活性探测防半开)+ relay(link.wake 同语义)。
/// - 网络可达性变化:同款双唤醒(P2;断网恢复即连,不等退避/看门狗;
///   OHOS 插件缺席自降级,relay 入站看门狗兜底)。
/// - paused/hidden/detached:快照缓存强制冲刷(进程可能即被杀/冻结,
///   防抖窗口不再可靠 —— 这是落盘的最后可靠窗口)。
class _LifecycleHost with WidgetsBindingObserver {
  _LifecycleHost._() {
    WidgetsBinding.instance.addObserver(this);
    if (Platform.operatingSystem != 'ohos') {
      connectivity = ConnectivityWake(onNetworkChange: _wakeActiveConnection)
        ..start();
    }
  }

  static _LifecycleHost? _instance;

  /// 可达性唤醒宿主引用(持引用 = 持订阅生命周期;App 进程级,不释放)。
  ConnectivityWake? connectivity;

  static void install() => _instance ??= _LifecycleHost._();

  void _wakeActiveConnection() {
    _activeConnection?.wake();
    _activePlan?.link?.wake();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _wakeActiveConnection();
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        snapshotCache.flush();
      case AppLifecycleState.inactive:
        break; // iOS 多任务切换器/键盘拉起:非离场,不动作
    }
  }
}

/// 每代 boot 各自的 Navigator 全局键(在 boot() 内创建,经 SinglemanApp
/// 注入 MaterialApp)。**严禁跨代共享**:换键整树重挂时,同键的新
/// MaterialApp 会把旧代已停用的 Navigator 元素经 GlobalKey 改宗机制
/// 「认领」回来 —— 旧路由与旧 home(旧 vm/store 的整个界面)过继到新
/// 树,重挂名存实亡(切主机界面不动、仅重启可见的根因)。

/// ThemeStore 的 SettingsStore 适配通道(ui-theme 命名空间 + host 帧失效转发)。
/// 照抄 test/sessions/theme_store_test.dart 的 _ScopeChannel。
class _ScopeThemeChannel implements ThemeSettingsChannel {
  _ScopeThemeChannel(this._settings, this._connection) {
    _sub = _connection.hostFrames.listen((frame) {
      if (frame is HostFrameHostRemoteEvent &&
          frame.event == 'settings/document-updated') {
        _inv.add(null);
      }
    });
  }

  final SettingsStoreView _settings;
  final ConnectionController _connection;
  final _inv = StreamController<void>.broadcast();
  StreamSubscription<HostFrame>? _sub;

  SettingsScope get _scope => _settings.scope('ui-theme');

  @override
  SettingsMutateValue? get snapshot => _scope.snapshot;

  @override
  Future<void> load() => _scope.load();

  @override
  Future<void> setPreference(String wireValue) =>
      _scope.setField(['preference'], wireValue);

  @override
  Stream<void> get invalidations => _inv.stream;

  void dispose() {
    _sub?.cancel();
    _inv.close();
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 回前台快连 + 退后台缓存冲刷(见 _LifecycleHost 注释)。
  _LifecycleHost.install();
  // 界面语言装载(隐私门之前:OHOS 首启政策页也要按语言渲染)。
  // 读不到持久化选择时按系统语言解析,zh 兜底。
  await LocaleController.instance.load();
  // OHOS 上架合规:首启隐私政策门,同意前不初始化任何网络连接
  // (门在 boot 之前,而非 UI 上盖一层)。其余平台无此门。
  if (Platform.operatingSystem == 'ohos') {
    final consent = PrivacyConsentStore();
    if (!await consent.isAgreed) {
      final agreed = await runPrivacyConsentGate(store: consent);
      if (!agreed) {
        await exitAfterPrivacyDecline();
      }
    }
  }
  // 主机簿(方案 A 多主机):启动载入,活动条目决定连接目标。
  final hosts = HostCoordinator(FileCredentialStore());
  await hosts.hydrate();
  // 本机设备名(配对时上报给宿主):文件优先,缺省生成默认并回写。
  final deviceNames = DeviceNameStore();
  await deviceNames.load();
  // 会话草稿装载(跨主机全局;位置对齐 deviceNames.load())。
  await drafts.load();
  // 设备级界面偏好(多选是否含思考/工具):同名全局单例,设置页开关即时生效。
  await uiPrefsStore.load();
  // 手机形态(Android/iOS/OHOS)首启即网关配对 —— loopback 默认地址在手机上
  // 永远不可达;桌面保持 loopback 直连零摩擦。
  // OHOS 判定必须走 operatingSystem 而非 Platform.isOhos:后者是 OHOS fork
  // 加的符号,非 OHOS 平台引擎的 dart:io 运行时没有它,直接调用会
  // NoSuchMethodError(fork 只重编 ohos 引擎,macOS 等复用上游产物)。
  final mobileFirst =
      Platform.isAndroid ||
      Platform.isIOS ||
      Platform.operatingSystem == 'ohos';
  unawaited(
    _reboot(
      planForBook(hosts.book.value, mobileFirst: mobileFirst),
      hosts,
      mobileFirst,
      deviceNames,
    ),
  );
}

/// 配对页顶部提示文案:按 plan 的挡回原因 + 令牌 exp 算出(在 boot 里算好
/// 传给门卫,门卫不碰凭证)。
String? loginNoticeText(ConnectionPlan plan) {
  switch (plan.loginBlock) {
    case LoginBlockReason.tokenExpired:
      final exp = tokenExpiry(plan.tokenProvider.token ?? '') ?? DateTime.now();
      return tr.pairing.tokenExpiredNotice(tokenExpiryLabel(exp));
    case LoginBlockReason.tokenRejected:
      return tr.pairing.tokenRejectedNotice;
    case null:
      return null;
  }
}

/// 上一次 boot 的活动连接(换 base 整代重装时释放,防旧退避循环永驻)。
ConnectionController? _activeConnection;

/// 上一次 boot 的 plan(持有 RemoteLink —— 隧道的中转客户端/本地代理宿主,
/// 整代重装时随旧 plan 释放)。
ConnectionPlan? _activePlan;

/// 链路被拒(令牌被吊销)过的网关:防「rejected→reboot→再 rejected」环。
/// 重配对成功(onLoginDone)后清除。
Uri? _linkRejectedFor;

/// 远程 plan 装配中转链路(网关 WS + 本地回环代理;默认链路,P2P 在
/// 办公网/蜂窝不可用,2026-09-10 还原):baseUri 换成本地代理地址(恒定
/// 端口),真实网关记入 gatewayUri。loopback 桌面/待配对 plan 原样返回;
/// 令牌已被拒的网关直接退配对页。
Future<ConnectionPlan> _withTunnel(
  ConnectionPlan plan,
  HostCoordinator hosts,
) async {
  if (plan.needsLogin || isLoopbackBase(plan.baseUri)) {
    return plan;
  }
  // 双端点主机:先探直连桥(1.5s);可达则直接走直连(免 RelayLink),
  // 不可达则清除 directKey 无缝回落中转网关。
  if (plan.hasDualEndpoints) {
    final directUri = plan.directUri!;
    final directKey = plan.tokenProvider.directKey!;
    final reachable = await probeDirectReachable(directUri, directKey);
    if (reachable) {
      debugPrint('failover: direct bridge reachable at $directUri');
      return ConnectionPlan(
        baseUri: directUri,
        directUri: directUri,
        tokenProvider: MutableTokenProvider(null)..directKey = directKey,
        needsLogin: false,
        seedMachine: plan.seedMachine,
      );
    }
    debugPrint('failover: direct unreachable, falling back to relay ${plan.baseUri}');
    plan.tokenProvider.directKey = null;
  } else if (plan.isDirect) {
    return plan;
  }
  // 令牌本地可判过期 → 不拨腿直接退配对页(省一轮握手 + reboot,且能给出
  // 「已过期」的明确提示而非只看网关 401)。
  final block =
      plan.loginBlock ?? tokenBlockReason(plan.tokenProvider.token ?? '');
  if (block != null) {
    debugPrint('relay: token blocked ($block), back to pairing');
    return plan.invalidated(reason: block);
  }
  if (_linkRejectedFor == plan.baseUri) {
    debugPrint(
      'relay: gateway $_linkRejectedFor rejected before, back to pairing',
    );
    return plan.invalidated(reason: LoginBlockReason.tokenRejected);
  }
  final gateway = plan.baseUri;
  final tokenProvider = plan.tokenProvider;
  final link = await RelayLink.start(
    gatewayBase: gateway,
    token: () => tokenProvider.token,
    // PSK 每腿现取:重配对(换 PSK)后下一条腿即用新钥;无 = 明文。
    psk: () => hosts.book.value.active?.psk,
  );
  debugPrint('relay: tunnel proxy at ${link.proxyBase} (gateway $gateway)');
  return plan.withTunnel(link.proxyBase, link);
}

/// 测试钩子:当前活动连接 —— boot×N 重挂测试的 teardown 释放用
/// (清 describe 超时/退避计时器;生产代码不得调用)。
@visibleForTesting
ConnectionController? get activeConnectionForTest => _activeConnection;

/// 整代重装:释放旧连接(退避 Timer/双 WS)与旧 P2P 隧道,装配新隧道后
/// 以新计划重跑 boot。配对到新网关 / 设置页切换主机 / 删除活动主机 /
/// 信令被拒回配对页 共用这一条路径。
///
/// 串行化(2026-08-29 审计):await _withTunnel 期间(ServerSocket.bind
/// 窗口)可插入第二次重启 —— 不排队时两次重装交叉执行,先完成一代的
/// ConnectionController(双 WS/退避 Timer)与 RemoteLink 永不 dispose。排队后
/// 逐代顺序执行,每代开头重读 _activeConnection/_activePlan,交叉不可能。
Future<void> _rebootQueue = Future<void>.value();

Future<void> _reboot(
  ConnectionPlan plan,
  HostCoordinator hosts,
  bool mobileFirst,
  DeviceNameStore deviceNames,
) {
  final run = _rebootQueue.then(
    (_) => _rebootGeneration(plan, hosts, mobileFirst, deviceNames),
  );
  // 队列自身吞错续行(一次装配失败不得卡死后续重启);错误照常抛给当次调用方。
  _rebootQueue = run.then<void>((_) {}, onError: (Object _) {});
  return run;
}

Future<void> _rebootGeneration(
  ConnectionPlan plan,
  HostCoordinator hosts,
  bool mobileFirst,
  DeviceNameStore deviceNames,
) async {
  final old = _activeConnection;
  _activeConnection = null;
  unawaited(old?.dispose());
  final oldLink = _activePlan?.link;
  _activePlan = null;
  unawaited(oldLink?.dispose());
  final prepared = await _withTunnel(plan, hosts);
  _activePlan = prepared;
  // 支持锚点(flutter run 控制台):整代重装是否真的发生、装到哪台。
  debugPrint(
    'reboot: active=${hosts.book.value.active?.id} '
    'base=${prepared.baseUri} tunnel=${prepared.needsTunnel}',
  );
  boot(
    plan: prepared,
    hosts: hosts,
    mobileFirst: mobileFirst,
    deviceNames: deviceNames,
  );
}

/// 一次性操作失败的用户可见反馈(替代静默 debugPrint):SnackBar 带
/// 「重试」动作;重试再失败会再次提示,由用户判断是否重复操作(创建类
/// 操作首次可能已在宿主侧生效,自动重发会重复 —— 手动重试把决定权
/// 留给用户,列表刷新即可看到首次结果)。
void _notifyActionError(
  GlobalKey<NavigatorState> navKey,
  Object error, {
  Future<void> Function()? onRetry,
}) {
  final ctx = navKey.currentContext;
  if (ctx == null) {
    debugPrint('action failed (no context): ' + error.toString());
    return;
  }
  showActionErrorSnackBar(ctx, error, onRetry: onRetry);
}

/// 新建会话回调工厂(web connectWorkspace 语义对齐):
/// - workspaceId 非空 = 归入该工作区(组头「+」/轨道「+」解析):先按
///   reusableBlankId 四条件扫描复用已有 blank,命中直接 select(草稿按
///   sessionId 跟随,天然带回);未命中/拿不到 workspace → session.create。
/// - 并发合并:同 workspaceId 在飞直接复用同一 Future(防双击 mint 两个
///   blank;完成后移除)。
/// - workspaceId null(未分组继承路径)→ 保持现状直接 create。
Future<void> Function(String? workspaceId) _makeOnNewSession({
  required SessionStore store,
  required ChatViewModel vm,
  required WorkspaceStoreView workspaces,
  required GlobalKey<NavigatorState> navKey,
}) {
  final inflight = <String, Future<void>>{};

  Future<void> create(String? workspaceId) async {
    try {
      final value = await store.createSession(workspaceId: workspaceId);
      // 创建即打开(web startSession 语义):否则轨道/组头「+」按下后
      // 界面毫无反馈,新会话只是侧栏里悄悄多出的一行。
      vm.select(value.sessionId);
    } on Object catch (e) {
      debugPrint('createSession failed: ' + e.toString());
      _notifyActionError(navKey, e, onRetry: () => create(workspaceId));
    }
  }

  return (workspaceId) async {
    if (workspaceId == null) return create(null);
    final running = inflight[workspaceId];
    if (running != null) return running;
    final future = () async {
      final ws = workspaces.currentWorkspaces
          .where((w) => w.workspaceId == workspaceId)
          .firstOrNull;
      final reused = reusableBlankId(
        sessions: vm.sessions,
        workspace: ws,
        archivedIds: workspaces.currentArchivedSessionIds.toSet(),
      );
      if (reused != null) {
        vm.select(reused);
        return;
      }
      await create(workspaceId);
    }().whenComplete(() => inflight.remove(workspaceId));
    inflight[workspaceId] = future;
    return future;
  };
}

/// 按既定计划装配并启动整个应用(登录后换 base / 主机切换会以新计划重跑)。
void boot({
  required ConnectionPlan plan,
  required HostCoordinator hosts,
  required bool mobileFirst,
  DeviceNameStore? deviceNames,
}) {
  final authHeaders = plan.tokenProvider.authHeaders;
  final base = plan.baseUri;
  // 本代专属 Navigator 键(见顶部注释:跨代共享会被 GlobalKey 改宗
  // 机制把旧界面整体过继回来,毁掉换键重挂)。
  final navKey = GlobalKey<NavigatorState>();

  // alpha cookie 铸造(HTTP/WS 共用同一把;代理端口代内恒定,authority 绑定稳定)。
  final hostAuth = HostAuth(baseUri: base, bearer: authHeaders);
  final api = ApiClient(
    baseUri: base,
    authHeaders: authHeaders,
    hostAuth: hostAuth,
  );
  final connection = ConnectionController(
    baseUri: base,
    authHeaders: authHeaders,
    hostAuth: hostAuth,
  );
  final store = SessionStore(api: api, connection: connection);
  final interactor = InteractorStore(api: api, connection: connection);
  final skills = SkillCatalog(api: api);
  // W1 集成:四个新域 store,共用 api + connection(见 PLAN「W1 集成规格」)。
  final workspaces = WorkspaceStore(api: api, connection: connection);
  final jobs = JobStore(api: api, connection: connection);
  // 子代理域注入会话摘要流:后代聚合(入口计数/可见性)+ 行内标题/指标。
  final subagents = SubagentStore(
    api: api,
    connection: connection,
    summaries: store.summaries,
  );
  final settings = SettingsStore(api: api, connection: connection);
  // 工作模式域(Agent 预设;composer 上方行 + web hero agentPreset 对齐)。
  // 缓存进程级常驻:不再接 connection(重连/事件均不失效,仅重启重拉)。
  final agentPresets = AgentPresetStore(api: api);
  // 围栏/特权面判定用真实连接身份(远程形态 baseUri 已是 127.0.0.1 代理,
  // isLoopbackBase(base) 恒真 —— 语义真相在 gatewayUri)。
  final remote = !isLoopbackBase(plan.remoteBase);
  // 直连形态:桥把 Host 头改写为 loopback,dsh 侧呈现同中转形态,特权面可用。
  final scope = scopeFor(
    plan.remoteBase,
    authenticatedRemote:
        remote && (plan.tokenProvider.hasToken || plan.isDirect),
  );
  // W2 集成:命令目录(斜杠菜单)/目录浏览(添加 workspace)/附件拉取(图片消息)。
  final commands = CommandStore(
    api: api,
    connection: connection,
    skills: skills,
  );
  final directory = DirectoryBrowserStore(api: api);
  final attachments = AttachmentFetcher(api: api);
  // 文件查看器下行(0.2.1 workspaceFiles/read;markdown 文件链接与
  // 产出文件 chip 的应用内查看)。
  final fileReader = WorkspaceFileReader(api: api);
  // markdown 内嵌图片取回门面(代际挂载:同源/宿主 loopback URL 经网关
  // 重放,真外网直连;见 ui/markdown_image.dart 头注)。
  // P2P 隧道形态:图片路由身份用真实网关(base 已是 127.0.0.1 代理)。
  markdownImages.attach(
    api,
    remoteBase: plan.needsTunnel ? plan.remoteBase : null,
  );
  // W4 动态 Cordis 插件域(web ui-cordis 面板对齐:侧栏底部入口 +
  // 弹层面板 + 会话内联审批卡;清单空/老主机(rc.6 无端点)零渲染)。
  final cordis = CordisStore(api: api, connection: connection);
  // Agent Teams 域(dsh 0.1.5 experimental;宿主未装 profile → 探测
  // missing → 入口零渲染)。事件触发重拉走 SessionStore 日志流。
  final team = TeamStore(api: api, connection: connection, sessions: store);
  // A8 goal 域(GoalPanel 动作;数据走会话 goal 投影)。
  final goals = GoalStore(api: api);
  // 离线发送排队域(本代连接恢复 ready 后自动按 FIFO 冲刷)。
  final outbox = PendingOutbox()
    ..bind(
      connection: connection,
      sender: (sessionId, text, images, steer) async {
        if (images.isNotEmpty) {
          await store.promptWithImages(
            sessionId,
            text,
            images,
            mode: steer ? 'steer' : 'queue',
            clientTimeZone: detectClientTimeZone(),
          );
        } else {
          await store.promptText(
            sessionId,
            text,
            mode: steer ? 'steer' : 'queue',
            clientTimeZone: detectClientTimeZone(),
          );
        }
      },
    );
  // W3 集成:主题(ui-theme 命名空间 CAS)。消息反馈(FeedbackStore)
  // 已从消息流移除 —— web 侧该功能走可选插件 slot,本机 web 未装,
  // 客户端不对齐出 web 没有的 UI;域与组件保留,web 启用后可再挂。
  final theme = ThemeStore(channel: _ScopeThemeChannel(settings, connection));

  void startConnected() {
    connection.start();
    store.start();
    workspaces.start();
  }

  if (!plan.needsLogin) startConnected();

  // 链路被拒(令牌被网关吊销):重试无意义,退回配对页重配。
  // _linkRejectedFor 防环(rejected→reboot→又 rejected);重配成功清除。
  if (plan.link != null) {
    final link = plan.link!;
    final gateway = plan.remoteBase;
    link.states.listen((s) {
      if (s.phase == LinkPhase.rejected && _linkRejectedFor != gateway) {
        _linkRejectedFor = gateway;
        // 401/403 不带原因:本地 exp 能证明过期就说过期,否则只能泛称被拒。
        final reason =
            tokenBlockReason(plan.tokenProvider.token ?? '') ??
            LoginBlockReason.tokenRejected;
        unawaited(
          _reboot(
            plan.invalidated(reason: reason),
            hosts,
            mobileFirst,
            deviceNames ?? DeviceNameStore(),
          ),
        );
      }
    });
  }

  // M6.4 宿主状态:设置页「已连接 <机器名>」。authed 动态读令牌供给
  // (首登后 refreshAuthed 翻转);机器名种子来自凭证,连接就绪后被
  // /pair/api/host(dsh-mobile plugin)的当前值覆盖。
  final hostStatus = HostStatusController(
    snapshots: connection.snapshots,
    current: () => connection.current,
    api: api,
    authed: () =>
        !isLoopbackBase(plan.remoteBase) &&
        (plan.tokenProvider.hasToken || plan.isDirect),
    seedMachine: plan.seedMachine,
  )..start();

  // M5 会话行状态域:未读/错误/待输入折叠 + 到达事件(振动/弹窗源)。
  final attention = SessionAttentionStore(
    sessions: store,
    interactor: interactor,
    connection: connection,
  );

  // workspaces 注入:归档清扫(选中会话被归档 → 清空选择,web project()
  // 单规则对齐)。
  final vm =
      ChatViewModel(
          store: store,
          connection: connection,
          workspaces: workspaces,
        )
        ..interactor = interactor
        ..attention = attention
        ..bindLinkContext(
          link: plan.link,
          isDirect: plan.isDirect,
          isLoopback: !remote,
        );

  // 登录成功(首登/手动配置/令牌失效后的重登):入簿(同宿主原地刷新
  // 令牌,新网关/新宿主追加)→ 激活。base 变化或活动条目变化 → 整代重装
  // (所有 store 持有旧 base 的 ApiClient;同网关不同宿主虽 base 相同,
  // 但令牌路由到不同上游,旧 store 的会话/历史不属于新宿主,必须重装),
  // 旧连接释放。
  Future<void> onLoginDone(RemoteLoginSuccess success) async {
    final previousActiveId = hosts.book.value.active?.id;
    await hosts.adopt(success);
    _linkRejectedFor = null;
    final activeChanged = hosts.book.value.active?.id != previousActiveId;
    plan.tokenProvider.token = success.token;
    // 直连重扫(同 base 无重装):把桥钥匙补给当前代际供给器。
    plan.tokenProvider.directKey ??= success.directKey;
    hostStatus.seedMachine(success.hostLabel);
    hostStatus.refreshAuthed();
    if (success.baseUri != plan.remoteBase || activeChanged) {
      await _reboot(
        planForBook(hosts.book.value, mobileFirst: mobileFirst),
        hosts,
        mobileFirst,
        deviceNames ?? DeviceNameStore(),
      );
      return;
    }
    if (plan.needsLogin) {
      startConnected();
    } else {
      connection.resume();
    }
  }

  // 设置页「连接」分区:切换主机(活动指针翻转 + 整代重装到目标宿主)。
  // 多宿主网关下同网关地址可有多条 —— 比较对象是条目 id(复合键)而非
  // 裸网关地址:同宿主重连不重装,同网关不同宿主(令牌/上游不同)要重装。
  Future<void> onSwitchHost(String hostId) async {
    final previousActiveId = hosts.book.value.active?.id;
    final target = await hosts.switchTo(hostId);
    if (target == null || hostId == previousActiveId) {
      debugPrint('host-switch: skip (target=$target, same=$previousActiveId)');
      return;
    }
    await _reboot(
      planForBook(hosts.book.value, mobileFirst: mobileFirst),
      hosts,
      mobileFirst,
      deviceNames ?? DeviceNameStore(),
    );
  }

  // 设置页「连接」分区:删除主机条目。删非活动条目只动簿(列表经
  // notifier 即时更新,当前连接不受影响);删活动条目 → 切到剩余首条,
  // 簿删空则落配对页(mobileFirst)/ loopback(桌面)。
  Future<void> onRemoveHost(String hostId) async {
    final wasActive = hosts.book.value.active?.id == hostId;
    await hosts.remove(hostId);
    if (!wasActive) return;
    await _reboot(
      planForBook(hosts.book.value, mobileFirst: mobileFirst),
      hosts,
      mobileFirst,
      deviceNames ?? DeviceNameStore(),
    );
  }

  // 设置页「连接」分区:未连接状态行的手动重连(authBlocked 亦复位重启)。
  void onReconnect() => connection.resume();

  _activeConnection = connection;

  // 配对是唯一远程鉴权渠道;密码登录兜底已拆除(2026-10-24:CF 网关对
  // /auth/login 恒 403,表单属中转时代死 UI,l10n 键一并清除)。
  // 手机首启后的配置处、桌面加远程/换网关处都在这里。
  final gatewayAuth = RemoteAuthClient();

  // 设置中心「连接」分区:发起配对(主鉴权入口)。
  void openPairing() {
    final ctx = navKey.currentContext;
    if (ctx == null) return;
    Navigator.of(ctx).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => PairingPage(
          pairing: gatewayAuth,
          initialUrl: isLoopbackBase(plan.remoteBase)
              ? kDefaultGatewayBase
              : plan.remoteBase.toString(),
          deviceName: deviceNames?.listenable,
          onSetDeviceName: deviceNames?.set,
          onDone: onLoginDone,
        ),
      ),
    );
  }

  // 系统 Deep Link(dshapp-direct:// 直达入簿连接;dshapp:// 打开配对页)。
  void handleDeepLink(String raw) {
    final parsed = parseAppDeepLink(raw);
    if (parsed == null) return;
    if (parsed.kind == DeepLinkKind.direct && parsed.directInvite != null) {
      final invite = parsed.directInvite!;
      unawaited(
        onLoginDone(
          RemoteLoginSuccess(
            baseUri: invite.base,
            token: '',
            hostLabel: invite.label,
            directKey: invite.key,
          ),
        ),
      );
      return;
    }
    if (parsed.kind == DeepLinkKind.pairing) {
      openPairing();
    }
  }

  unawaited(_deepLinkSub?.cancel());
  _deepLinkSub = deepLinks.links.listen(handleDeepLink);
  unawaited(
    deepLinks.start().then((initial) {
      if (initial != null) handleDeepLink(initial);
    }),
  );

  // 多宿主网关下同网关可有多条(复合键 id),排除当前连接用活动条目 id
  // 而非裸网关地址。
  final connectedHostId = hosts.book.value.active?.id;
  // 本地快照缓存:冷启动窗口先垫显示(水合只进未被网络落地的 store),
  // 代际 ready 后既有全量对账收敛一致性;缓存带回上次选中会话。
  // 键与 _ConnectionGate 同源(条目 id / remoteBase)→ 多主机天然隔离。
  unawaited(
    snapshotCache
        .bind(
          hostKey: connectedHostId ?? plan.remoteBase.toString(),
          sessions: store,
          workspaces: workspaces,
          selectionProvider: () => vm.selectedId,
        )
        .then((restored) {
          if (restored == null) return;
          if (vm.sessions.any((s) => s.sessionId == restored)) {
            vm.select(restored);
          }
        }),
  );
  runApp(
    // 键 = 本代连接的活动主机身份。二次 runApp 会按类型复用元素树:
    // 不换键的话,WorkspaceBrowser/主题壳/连接门卫等旧 State 会跨代存续,
    // 订阅仍挂在已释放的旧 store 流上 —— 切主机后会话列表永远停在旧
    // 主机的快照。键翻转 → 整树重挂,新 State 绑定新 store,侧栏经
    // loading 态过渡到新主机的会话列表。
    _ConnectionGate(
      key: ValueKey('boot-' + (connectedHostId ?? plan.remoteBase.toString())),
      connection: connection,
      baseUri: plan.remoteBase,
      needsLogin: plan.needsLogin,
      loginNotice: loginNoticeText(plan),
      onLoginDone: onLoginDone,
      // 令牌失效被配对页挡住时,其他已配对主机仍可一键切换(不必重配)。
      otherHosts: [
        for (final h in hosts.book.value.hosts)
          if (h.id != connectedHostId) h,
      ],
      onSwitchHost: onSwitchHost,
      deviceName: deviceNames?.listenable,
      onSetDeviceName: deviceNames?.set,
      child: SinglemanApp(
        // 侧栏远端内容搜索:只读包装 store.sessionSearch(不引 store 整体)。
        onSessionSearch: (q) => store.sessionSearch(q),
        navigatorKey: navKey,
        vm: vm,
        cordis: cordis,
        team: team,
        onNewSession: _makeOnNewSession(
          store: store,
          vm: vm,
          workspaces: workspaces,
          navKey: navKey,
        ),
        draftStore: drafts,
        outbox: outbox,
        actions: SessionActions(
          onLoadModelLabel: (sessionId) async {
            // composer 模型 chip:当前选择的显示名(组内找不到退回 model id)。
            try {
              final catalog = await store.sessionModels(sessionId);
              final cur = catalog.current;
              for (final g in catalog.groups) {
                if (g.id != cur.provider) continue;
                for (final m in g.models) {
                  if (m.id == cur.model) return m.name;
                }
              }
              return cur.model;
            } on Object {
              return null;
            }
          },
          onPickModel: () async {
            final sid = vm.selectedId;
            if (sid == null) return;
            final ctx = navKey.currentContext;
            if (ctx == null) return;
            final result = await showModelPicker(
              ctx,
              loadCatalog: () => store.sessionModels(sid),
            );
            if (result == null) return;
            Future<void> apply() => store.selectModel(
              sid,
              provider: result.provider,
              model: result.model,
              reasoningEffort: result.reasoningEffort,
            );
            try {
              await apply();
            } on Object catch (e) {
              debugPrint('selectModel failed: ' + e.toString());
              // picker 已关:失败必须可见,重试直接重发同一选择。
              _notifyActionError(navKey, e, onRetry: apply);
            }
          },
          onRename: (sessionId, title) async {
            try {
              await store.renameSession(sessionId, title);
            } on Object catch (e) {
              debugPrint('rename failed: ' + e.toString());
              _notifyActionError(
                navKey,
                e,
                onRetry: () => store.renameSession(sessionId, title),
              );
            }
          },
          onFork: (sessionId) async {
            Future<void> fork() => store.forkSession(sessionId);
            try {
              await fork();
            } on Object catch (e) {
              debugPrint('fork failed: ' + e.toString());
              // 首次 fork 可能已在宿主生效(响应丢失),手动重试由用户判断。
              _notifyActionError(navKey, e, onRetry: fork);
            }
          },
          onExport: (sessionId) async {
            String path;
            try {
              final home = Platform.environment['HOME'];
              final downloads = home != null && home.isNotEmpty
                  ? Directory('$home/Downloads')
                  : null;
              if (downloads != null && await downloads.exists()) {
                path = '${downloads.path}/dsh-$sessionId.zip';
              } else {
                final docs = await getApplicationDocumentsDirectory();
                path = '${docs.path}/dsh-$sessionId.zip';
              }
            } on Object {
              path = '${Directory.systemTemp.path}/dsh-$sessionId.zip';
            }
            Future<void> export() => store.exportSessionZip(sessionId, path);
            try {
              await export();
              debugPrint('exported to $path');
              final ctx = navKey.currentContext;
              if (ctx != null && ctx.mounted) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(
                    content: Text(tr.chat.exportSucceeded(path)),
                    action: SnackBarAction(
                      label: tr.chat.copyPathAction,
                      onPressed: () => unawaited(
                        Clipboard.setData(ClipboardData(text: path)),
                      ),
                    ),
                  ),
                );
              }
            } on Object catch (e) {
              debugPrint('export failed: $e');
              _notifyActionError(navKey, e, onRetry: export);
            }
          },
        ),
        sender: (sessionId, text) async {
          await store.promptText(
            sessionId,
            text,
            clientTimeZone: detectClientTimeZone(),
          );
        },
        steerSender: (sessionId, text, steer) async {
          // W2:插话 = mode 'steer'(DSH-PROTOCOL §9);静止会话会收 steer-unavailable。
          await store.promptText(
            sessionId,
            text,
            mode: steer ? 'steer' : 'queue',
            clientTimeZone: detectClientTimeZone(),
          );
        },
        // 带图发送(M4):session.prompt 图片块(base64 上行)+ 本地预拒;
        // 无图路径不进这里(promptText 保持原签名)。
        imageSender: (sessionId, text, images, steer) async {
          await store.promptWithImages(
            sessionId,
            text,
            images,
            mode: steer ? 'steer' : 'queue',
            clientTimeZone: detectClientTimeZone(),
          );
        },
        workspaces: workspaces,
        agentPresets: agentPresets,
        jobs: jobs,
        subagents: subagents,
        settings: settings,
        scope: scope,
        commands: commands,
        directory: directory,
        attachments: attachments,
        fileReader: fileReader,
        // M4:composer 添加图片(拾取器生产实现;限额取选中会话投影)。
        imageIntake: const ImageIntake(),
        imageLimits: (sid) =>
            sid == null ? null : store.attachmentLimitsFor(sid),
        theme: theme,
        goals: goals,
        onCancelSession: (sessionId) {
          Future<void> cancel() => interactor.cancelSession(sessionId);
          cancel().catchError((Object e) {
            debugPrint('cancel failed: ' + e.toString());
            _notifyActionError(navKey, e, onRetry: cancel);
          });
        },
        onOpenPairing: openPairing,
        hostStatus: hostStatus.status,
        hosts: hosts.book,
        onSwitchHost: onSwitchHost,
        onRemoveHost: onRemoveHost,
        onReconnect: onReconnect,
        deviceName: deviceNames?.listenable,
        onSetDeviceName: deviceNames?.set,
      ),
    ),
  );
}

/// 连接门卫(M6):首登/令牌失效时把配对页挡在主界面之前;
/// authBlocked(网关 401)时主动拉起配对页,重配成功后 resume。
/// 多主机形态:簿里还有其他主机时,配对页尾部提供切换入口。
class _ConnectionGate extends StatefulWidget {
  const _ConnectionGate({
    super.key,
    required this.connection,
    required this.baseUri,
    required this.needsLogin,
    required this.onLoginDone,
    this.loginNotice,
    this.otherHosts = const [],
    this.onSwitchHost,
    this.deviceName,
    this.onSetDeviceName,
    required this.child,
  });

  final ConnectionController connection;
  final Uri baseUri;
  final bool needsLogin;

  /// 退回配对页的原因文案(令牌过期/被拒);null = 首次配对无提示。
  final String? loginNotice;
  final Future<void> Function(RemoteLoginSuccess) onLoginDone;
  final List<StoredCredentials> otherHosts;
  final Future<void> Function(String hostId)? onSwitchHost;
  final ValueListenable<String?>? deviceName;
  final Future<bool> Function(String)? onSetDeviceName;
  final Widget child;

  @override
  State<_ConnectionGate> createState() => _ConnectionGateState();
}

class _ConnectionGateState extends State<_ConnectionGate> {
  late bool _showLogin = widget.needsLogin;
  StreamSubscription<ConnectionSnapshot>? _sub;
  final _auth = RemoteAuthClient();

  @override
  void initState() {
    super.initState();
    _sub = widget.connection.snapshots.listen((snap) {
      // 桌面 loopback 401 通常是本机缺少 dsh-mobile 插件,不踢进远程扫码页;
      // 留在主界面由 ConnectionNoticeBar 展示精准诊断与一键复制安装命令。
      if (snap.phase == ConnectionPhase.down &&
          snap.failureReason == 'unauthorized' &&
          !isLoopbackBase(widget.baseUri) &&
          !_showLogin &&
          mounted) {
        setState(() => _showLogin = true);
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_showLogin) return widget.child;
    // 首次移动端启动时门卫位于 SinglemanApp 外层,因此这里必须提供
    // MaterialApp(Directionality/Theme/Navigator) 作为配对页根壳。
    // 配对是唯一鉴权渠道(密码登录死 UI 已拆除)。
    return LocaleShell(
      builder: (context, locale) => MaterialApp(
        title: 'DshAPP',
        theme: buildAppTheme(Brightness.light),
        darkTheme: buildAppTheme(Brightness.dark),
        themeMode: ThemeMode.system,
        home: PairingPage(
          pairing: _auth,
          initialUrl: widget.baseUri.toString(),
          popOnDone: false,
          notice: widget.loginNotice,
          otherHosts: widget.otherHosts,
          onSwitchHost: widget.onSwitchHost,
          deviceName: widget.deviceName,
          onSetDeviceName: widget.onSetDeviceName,
          onDone: (success) async {
            await widget.onLoginDone(success);
            if (mounted) setState(() => _showLogin = false);
          },
        ),
      ),
    );
  }
}

class SinglemanApp extends StatelessWidget {
  const SinglemanApp({
    super.key,
    required this.vm,
    required this.onNewSession,
    required this.sender,
    this.steerSender,
    this.actions,
    this.workspaces,
    this.agentPresets,
    this.jobs,
    this.subagents,
    this.settings,
    this.scope,
    this.commands,
    this.imageSender,
    this.imageIntake,
    this.imageLimits,
    this.directory,
    this.attachments,
    this.fileReader,
    this.draftStore,
    this.outbox,
    this.theme,
    this.cordis,
    this.team,
    this.onCancelSession,
    this.goals,
    this.onOpenPairing,
    this.hostStatus,
    this.hosts,
    this.onSwitchHost,
    this.onRemoveHost,
    this.onReconnect,
    this.deviceName,
    this.onSetDeviceName,
    this.navigatorKey,
    this.onSessionSearch,
  });

  final ChatViewModel vm;

  /// 本代 Navigator 键(boot() 创建注入;每代一份,防 GlobalKey 跨代
  /// 改宗把旧界面过继回来 —— 见文件顶部注释)。
  final GlobalKey<NavigatorState>? navigatorKey;

  /// 新建会话;workspaceId 非空 = 归入该工作区。
  final Future<void> Function(String? workspaceId) onNewSession;
  final Future<void> Function(String sessionId, String text) sender;
  final Future<void> Function(String sessionId, String text, bool steer)?
  steerSender;

  /// 带图发送(M4):composer 草稿图 → promptWithImages;null = 图路径
  /// 不可达(集成方给出明确错误)。
  final Future<void> Function(
    String sessionId,
    String text,
    List<PendingImage> images,
    bool steer,
  )?
  imageSender;
  final SessionActions? actions;
  final WorkspaceStore? workspaces;

  /// 工作模式域(composer 上方行;透传 ChatScreen)。
  final AgentPresetStore? agentPresets;
  final JobStore? jobs;
  final SubagentStore? subagents;
  final SettingsStore? settings;
  final PrivilegeScope? scope;
  final CommandStore? commands;
  final DirectoryBrowserStore? directory;
  final AttachmentFetcher? attachments;

  /// 文件查看器下行(0.2.1 workspaceFiles/read;透传 ChatScreen)。
  final WorkspaceFileReadView? fileReader;

  /// composer 添加图片(M4:拾取器 + 限额提供者,透传 ChatScreen)。
  final ImageIntakeView? imageIntake;
  final AttachmentLimits? Function(String? sessionId)? imageLimits;

  /// 会话草稿域(顶层全局单例注入;透传 ChatScreen → _MessagePane)。
  final DraftStore? draftStore;
  final PendingOutbox? outbox;
  final ThemeStore? theme;

  /// W4 动态 Cordis 插件域(透传 ChatScreen → 侧栏入口/审批卡)。
  final CordisStore? cordis;

  /// Agent Teams 域(透传 ChatScreen → 标题栏「团队」入口;缺省零渲染)。
  final TeamStore? team;
  final void Function(String sessionId)? onCancelSession;

  /// A8 goal 域(透传 ChatScreen → GoalPanel)。
  final GoalStore? goals;

  // M6/M6.1 远程连接入口(透传 ChatScreen → 设置中心「连接」分区)。
  final VoidCallback? onOpenPairing;

  /// M6.4 宿主状态(设置页「已连接 <机器名>」行)。
  final ValueListenable<HostStatus>? hostStatus;

  /// 本机设备名(设置页「连接」分区;透传 ChatScreen)。
  final ValueListenable<String?>? deviceName;
  final Future<bool> Function(String)? onSetDeviceName;

  /// 方案 A 多主机:主机簿(设置页「连接」分区列表)与切换/删除/重连。
  final ValueListenable<HostBook>? hosts;
  final Future<void> Function(String hostId)? onSwitchHost;
  final Future<void> Function(String hostId)? onRemoveHost;
  final VoidCallback? onReconnect;

  /// 远端会话内容搜索(侧栏搜索合并;boot 注入 store.sessionSearch 的
  /// 只读包装)。null = 仅本地标题匹配。
  final Future<SessionSearchValue> Function(String query)? onSessionSearch;

  @override
  Widget build(BuildContext context) {
    return _ThemeWrapper(
      theme: theme,
      builder: (context, mode) => LocaleShell(
        builder: (context, locale) => MaterialApp(
          title: 'DshAPP',
          theme: buildAppTheme(Brightness.light),
          darkTheme: buildAppTheme(Brightness.dark),
          themeMode: mode,
          // 文案本地化走自研 tr 注册表(LocaleShell 整树重挂),不设
          // locale/supportedLocales:那两个参数要求配齐
          // localizationsDelegates(flutter_localizations + intl),
          // 缺席时显式 zh 反而触发 unsupported-locale 崩溃。Material
          // 内置控件文案维持框架默认,要一并本地化时再统一挂。
          navigatorKey: navigatorKey,
          home: ChatSenderBinding(
            sender: sender,
            steerSender: steerSender,
            imageSender: imageSender,
            child: ChatScreen(
              vm: vm,
              onNewSession: onNewSession,
              actions: actions,
              workspaces: workspaces,
              agentPresets: agentPresets,
              jobs: jobs,
              subagents: subagents,
              settings: settings,
              scope: scope,
              commands: commands,
              directory: directory,
              attachments: attachments,
              fileReader: fileReader,
              imageIntake: imageIntake,
              imageLimits: imageLimits,
              draftStore: draftStore,
              outbox: outbox,
              theme: theme,
              cordis: cordis,
              team: team,
              onCancelSession: onCancelSession,
              goals: goals,
              onOpenPairing: onOpenPairing,
              hostStatus: hostStatus,
              deviceName: deviceName,
              onSetDeviceName: onSetDeviceName,
              hosts: hosts,
              onSwitchHost: onSwitchHost,
              onRemoveHost: onRemoveHost,
              onReconnect: onReconnect,
              onSessionSearch: onSessionSearch,
            ),
          ),
        ),
      ),
    );
  }
}

/// 主题流 → MaterialApp.themeMode(ThemeStore 缺席时跟随系统)。
class _ThemeWrapper extends StatefulWidget {
  const _ThemeWrapper({this.theme, required this.builder});
  final ThemeStore? theme;
  final Widget Function(BuildContext, ThemeMode) builder;

  @override
  State<_ThemeWrapper> createState() => _ThemeWrapperState();
}

class _ThemeWrapperState extends State<_ThemeWrapper> {
  StreamSubscription<ThemePreference>? _sub;
  ThemePreference _pref = ThemePreference.system;

  @override
  void initState() {
    super.initState();
    final t = widget.theme;
    if (t != null) {
      _pref = t.current;
      _sub = t.preferences.listen((p) {
        if (mounted) setState(() => _pref = p);
      });
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, themeModeOf(_pref));
}
