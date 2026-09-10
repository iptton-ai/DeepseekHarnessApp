# 把 DeepSeek Harness 装进口袋:DshAPP 开源三件套全介绍

> **⚠️ 历史存档(2026-08-28 起)。** 本文写于中转架构时代(SSH 隧道 / cloudflared / Rust 网关),**该方案已整体退役**。现役方案为 P2P 直连:网关(Cloudflare Worker)只做配对 + WebRTC 信令,业务流量手机 ↔ 电脑 DataChannel 直连,零中转、零隧道、零服务器。现役指引以 [dsh-gateway-worker](https://github.com/iptton-ai/dsh-gateway-worker) 与 [dsh-mobile](https://github.com/iptton-ai/dsh-mobile) 仓库 README 为准;P2P 方案介绍见同目录 [article-dshapp-p2p-wechat.md](article-dshapp-p2p-wechat.md)。

> 一个 Flutter 原生客户端 + 一个 dsh 插件 + 一个自托管网关,让你安全地在手机上使用跑在自己电脑上的 DeepSeek Harness。

## 为什么做这个项目

DeepSeek Harness(下称 DSH)是 DeepSeek 开源的插件化 AI Agent 运行时:一条 `dsh` 命令在你的 Mac / PC 上跑起来,自带的浏览器 GUI 就是它的官方客户端。它可以读写文件、执行命令、跑长任务——是一个真正的"住在电脑里的工程师"。

但它有个天然的边界:**DSH 的 Web GUI 默认只监听 `127.0.0.1`**,官方也明确说自己不带 TLS 和认证,要交给前置反代处理。换句话说,它只打算被"同一台机器上的浏览器"使用。

于是问题来了:人不在电脑前呢?出门在外想看一眼家里 dsh 宿主上跑的长任务、回复一个审批卡、往队列里插一句话——官方客户端覆盖不到。而 DSH 自带 bash 工具,任何能连上它的人都等于拿到了你电脑的执行权,**绝对不能图省事把端口直接暴露到公网**。

DshAPP 项目就是为了填这个空:**在不开洞、不给 dsh 增加任何攻击面的前提下,把 DSH 安全地装进口袋。**

## 三件套总览

项目由三个独立开源仓库组成,各管一段:

| 组件 | 仓库 | 角色 |
|---|---|---|
| DshAPP | `iptton-ai/DeepseekHarnessApp` | 手机/桌面原生客户端(Flutter) |
| dsh-mobile | `iptton-ai/dsh-mobile` | dsh 宿主侧插件:隧道 + 配对 + 设备管理 |
| 网关 | `iptton-ai/dsh-mobile-gateway` | 自托管鉴权网关(Rust),或 CF Worker 形态 |

<div align="center">

<svg viewBox="0 0 760 400" width="100%" style="max-width:680px;height:auto" xmlns="http://www.w3.org/2000/svg" font-family="PingFang SC, Microsoft YaHei, sans-serif">
  <rect x="1" y="1" width="758" height="398" rx="14" fill="#ffffff" stroke="#e5e7eb"/>
  <text x="380" y="42" text-anchor="middle" font-size="26" font-weight="bold" fill="#111827">DshAPP 移动接入总架构</text>

  <!-- 手机 -->
  <rect x="40" y="95" width="190" height="170" rx="12" fill="#eef2ff" stroke="#4d6bfe" stroke-width="2"/>
  <rect x="118" y="112" width="26" height="42" rx="5" fill="none" stroke="#4d6bfe" stroke-width="2.5"/>
  <text x="135" y="182" text-anchor="middle" font-size="21" font-weight="bold" fill="#1e3a8a">手机 App</text>
  <text x="135" y="208" text-anchor="middle" font-size="16" fill="#3730a3">DshAPP(Flutter)</text>
  <text x="135" y="230" text-anchor="middle" font-size="15" fill="#6b7280">Android / iOS / OHOS</text>
  <text x="135" y="252" text-anchor="middle" font-size="15" fill="#6b7280">+ macOS 桌面</text>

  <!-- 网关 -->
  <rect x="285" y="95" width="190" height="170" rx="12" fill="#ecfdf5" stroke="#10b981" stroke-width="2"/>
  <rect x="358" y="110" width="44" height="12" rx="3" fill="none" stroke="#10b981" stroke-width="2.5"/>
  <rect x="358" y="128" width="44" height="12" rx="3" fill="none" stroke="#10b981" stroke-width="2.5"/>
  <text x="380" y="182" text-anchor="middle" font-size="21" font-weight="bold" fill="#065f46">鉴权网关</text>
  <text x="380" y="208" text-anchor="middle" font-size="16" fill="#047857">自托管 Rust 或 CF Worker</text>
  <text x="380" y="230" text-anchor="middle" font-size="15" fill="#6b7280">扫码配对 · 设备令牌</text>
  <text x="380" y="252" text-anchor="middle" font-size="15" fill="#6b7280">HTTP / WS 中转</text>

  <!-- dsh 宿主 -->
  <rect x="530" y="95" width="190" height="170" rx="12" fill="#fff7ed" stroke="#f59e0b" stroke-width="2"/>
  <rect x="585" y="118" width="80" height="50" rx="5" fill="none" stroke="#f59e0b" stroke-width="2.5"/>
  <rect x="573" y="172" width="104" height="7" rx="3" fill="none" stroke="#f59e0b" stroke-width="2.5"/>
  <text x="625" y="205" text-anchor="middle" font-size="21" font-weight="bold" fill="#92400e">你的电脑</text>
  <text x="625" y="230" text-anchor="middle" font-size="15" fill="#6b7280">dsh web(仅 127.0.0.1:3080)</text>
  <text x="625" y="252" text-anchor="middle" font-size="15" fill="#6b7280">dsh-mobile 插件</text>

  <!-- 箭头 1 -->
  <line x1="232" y1="160" x2="283" y2="160" stroke="#374151" stroke-width="3"/>
  <path d="M283 160 l-10 -6 v12 z" fill="#374151"/>
  <line x1="283" y1="200" x2="232" y2="200" stroke="#374151" stroke-width="3"/>
  <path d="M232 200 l10 -6 v12 z" fill="#374151"/>
  <text x="257" y="145" text-anchor="middle" font-size="15" fill="#374151">HTTPS</text>
  <text x="257" y="222" text-anchor="middle" font-size="14" fill="#6b7280">设备令牌</text>

  <!-- 箭头 2 -->
  <line x1="477" y1="160" x2="528" y2="160" stroke="#374151" stroke-width="3"/>
  <path d="M528 160 l-10 -6 v12 z" fill="#374151"/>
  <line x1="528" y1="200" x2="477" y2="200" stroke="#374151" stroke-width="3"/>
  <path d="M477 200 l10 -6 v12 z" fill="#374151"/>
  <text x="502" y="145" text-anchor="middle" font-size="15" fill="#374151">出站隧道</text>

  <text x="380" y="315" text-anchor="middle" font-size="17" fill="#111827" font-weight="bold">dsh 全程只监听 loopback,零改动、零新增攻击面</text>
  <text x="380" y="343" text-anchor="middle" font-size="15" fill="#6b7280">公网只暴露网关一个面;电脑在 NAT 后也能用,隧道(SSH / cloudflared)由电脑主动向外建</text>
  <text x="380" y="367" text-anchor="middle" font-size="15" fill="#6b7280">LLM 供应商的流量(dsh ↔ 模型 API)不经网关,不产生中转开销</text>
</svg>

</div>

## App 篇:DshAPP 能做什么

DshAPP 是 Flutter 原生客户端,不是套壳网页。协议契约直接从 DSH 官方的 zod schema 用 codegen 生成(禁止手写 wire 层),目前 **476 项测试全绿**。支持 Android、iOS、macOS,以及鸿蒙 OHOS(扫码入口自动降级为剪贴板粘贴)。

### 连接多个 dsh 宿主

这是最近落地的重点功能:一台手机可以同时保存**多台电脑**(家里的 dsh 宿主、公司的 dsh 宿主、测试服务器)的配对凭证,在设置页随时切换。当前为"多凭证可切换"模式(同一时刻连接一台,切换即整链路重建);某台宿主令牌失效时,配对页会直接给出"切换到其他已配对主机"的入口,不会被一台失联的机器卡死。

<div align="center">

<svg viewBox="0 0 760 300" width="100%" style="max-width:680px;height:auto" xmlns="http://www.w3.org/2000/svg" font-family="PingFang SC, Microsoft YaHei, sans-serif">
  <rect x="1" y="1" width="758" height="298" rx="14" fill="#ffffff" stroke="#e5e7eb"/>
  <text x="380" y="40" text-anchor="middle" font-size="24" font-weight="bold" fill="#111827">一个 App,多台宿主</text>

  <rect x="60" y="90" width="150" height="150" rx="12" fill="#eef2ff" stroke="#4d6bfe" stroke-width="2"/>
  <rect x="118" y="108" width="26" height="42" rx="5" fill="none" stroke="#4d6bfe" stroke-width="2.5"/>
  <text x="135" y="180" text-anchor="middle" font-size="19" font-weight="bold" fill="#1e3a8a">DshAPP</text>
  <text x="135" y="205" text-anchor="middle" font-size="14" fill="#6b7280">凭证簿 · 一键切换</text>

  <line x1="212" y1="120" x2="352" y2="120" stroke="#4d6bfe" stroke-width="3"/>
  <path d="M352 120 l-10 -6 v12 z" fill="#4d6bfe"/>
  <line x1="212" y1="165" x2="352" y2="165" stroke="#9ca3af" stroke-width="3" stroke-dasharray="7 5"/>
  <path d="M352 165 l-10 -6 v12 z" fill="#9ca3af"/>
  <line x1="212" y1="210" x2="352" y2="210" stroke="#9ca3af" stroke-width="3" stroke-dasharray="7 5"/>
  <path d="M352 210 l-10 -6 v12 z" fill="#9ca3af"/>

  <rect x="356" y="88" width="350" height="62" rx="10" fill="#f0fdf4" stroke="#10b981" stroke-width="2"/>
  <circle cx="384" cy="119" r="8" fill="#10b981"/>
  <text x="404" y="114" font-size="18" font-weight="bold" fill="#065f46">家里的 dsh 宿主</text>
  <text x="404" y="136" font-size="14" fill="#047857">当前活动 · 在线</text>

  <rect x="356" y="134" width="350" height="62" rx="10" fill="#f8fafc" stroke="#cbd5e1"/>
  <circle cx="384" cy="165" r="8" fill="#94a3b8"/>
  <text x="404" y="160" font-size="18" font-weight="bold" fill="#334155">公司的 dsh 宿主</text>
  <text x="404" y="182" font-size="14" fill="#64748b">点击即切换(整链路重建)</text>

  <rect x="356" y="180" width="350" height="62" rx="10" fill="#f8fafc" stroke="#cbd5e1"/>
  <circle cx="384" cy="211" r="8" fill="#94a3b8"/>
  <text x="404" y="206" font-size="18" font-weight="bold" fill="#334155">测试服务器</text>
  <text x="404" y="228" font-size="14" fill="#64748b">可重连 / 可删除凭证</text>

  <text x="380" y="272" text-anchor="middle" font-size="15" fill="#6b7280">令牌各自绑定各自的网关,一台失效不影响其他</text>
</svg>

</div>

### 会话体验:对齐官方 Web GUI

- **完整消息流**:Markdown 渲染、思考过程折叠(流式期间尾随滚动)、工具调用卡(含中断/失败终态)、轮次结束提示;
- **交互卡**:审批卡、结构化问答表单、待处理队列 Dock(支持队列项插话与删除);
- **任务清单**:Todo 面板折叠展示"N 已完成 · N 进行中 · N 待处理";
- **输入区**:命令菜单、权限切换(只读 / 工作区可写 / 完全访问,危险档有确认)、模型选择器(分组折叠、推理力度)、图片附件(限额本地预拒);
- **会话管理**:工作区分组 / 单列表两种形态、最近更新排序、长按拖拽手动排序、搜索、会话 fork、导出 ZIP;
- **更多面板**:子代理目录、后台任务、轨迹视图、目标(goal)、技能菜单、消息反馈;
- **细节**:深浅色主题、首用引导、自定义本机设备名(dsh 宿主侧能看到)、断线自动重连。

## 插件篇:dsh-mobile

dsh 宿主这半边是一个标准的 dsh 插件 `dsh-mobile`,一条命令安装:

```bash
dsh plugin --profile web add github:iptton-ai/dsh-mobile
```

它把电脑侧的全部杂活收进了 dsh web GUI:

- **反向隧道**:`dsh web` 启动即自动拉起 `ssh -R`(断线退避重启、电脑退出即断、隧道残留 socket 自动清理);CF 形态下则拉起 cloudflared,同样随 dsh 生命周期;
- **「移动接入」入口**:侧栏底部原生按钮(与设置按钮同区),点开就是配对与设备管理弹窗;
- **在线指示器**:有手机在线(持有事件 WebSocket)时按钮点亮并显示台数;
- **配对页**:两种发起方式——扫码(推荐)和手机亮码手输应约,下面详述;
- **设备管理**:已配对设备清单、在线状态、**一键吊销**任意设备的 30 天令牌;
- **机器名**:给这台电脑起个名字,手机端"已连接 xxx"显示的就是它。

信任模型很朴素:**插件用你的 ssh key 调网关管理面,管理面只监听服务器 127.0.0.1**。所以"能发起配对"等价于"有你服务器的 ssh 权限"——信任根只有一个,就是你的钥匙。

## 中转篇:两种流量方案

手机在 NAT 后的公网上,电脑也在 NAT 后的家里,中间必须有个"会合点"。我们做了两种形态,按你有没有服务器来选:

<div align="center">

<svg viewBox="0 0 760 620" width="100%" style="max-width:680px;height:auto" xmlns="http://www.w3.org/2000/svg" font-family="PingFang SC, Microsoft YaHei, sans-serif">
  <!-- 方案一 -->
  <rect x="20" y="20" width="720" height="280" rx="14" fill="#f0fdfa" stroke="#99f6e4"/>
  <text x="48" y="62" font-size="22" font-weight="bold" fill="#0f766e">方案一:自托管网关(有自己的服务器)</text>

  <rect x="48" y="110" width="140" height="90" rx="10" fill="#ffffff" stroke="#4d6bfe" stroke-width="2"/>
  <rect x="105" y="124" width="22" height="36" rx="4" fill="none" stroke="#4d6bfe" stroke-width="2.5"/>
  <text x="118" y="182" text-anchor="middle" font-size="16" font-weight="bold" fill="#1e3a8a">手机 App</text>

  <rect x="260" y="92" width="250" height="126" rx="10" fill="#ffffff" stroke="#10b981" stroke-width="2"/>
  <text x="385" y="122" text-anchor="middle" font-size="17" font-weight="bold" fill="#065f46">你的服务器</text>
  <text x="385" y="148" text-anchor="middle" font-size="14" fill="#047857">nginx / Caddy(TLS)</text>
  <text x="385" y="170" text-anchor="middle" font-size="14" fill="#047857">dsh-mobile-gateway :8102</text>
  <text x="385" y="192" text-anchor="middle" font-size="14" fill="#6b7280">管理面 :8103 仅 127.0.0.1</text>

  <rect x="580" y="110" width="140" height="90" rx="10" fill="#ffffff" stroke="#f59e0b" stroke-width="2"/>
  <rect x="630" y="122" width="52" height="34" rx="4" fill="none" stroke="#f59e0b" stroke-width="2.5"/>
  <text x="650" y="182" text-anchor="middle" font-size="16" font-weight="bold" fill="#92400e">dsh 宿主</text>

  <line x1="190" y1="140" x2="258" y2="140" stroke="#374151" stroke-width="3"/>
  <path d="M258 140 l-10 -6 v12 z" fill="#374151"/>
  <text x="224" y="128" text-anchor="middle" font-size="14" fill="#374151">HTTPS</text>

  <line x1="578" y1="170" x2="512" y2="170" stroke="#0f766e" stroke-width="3" stroke-dasharray="8 5"/>
  <path d="M512 170 l10 -6 v12 z" fill="#0f766e"/>
  <text x="545" y="158" text-anchor="middle" font-size="14" fill="#0f766e">ssh -R</text>

  <text x="380" y="252" text-anchor="middle" font-size="15" fill="#475569">Rust 网关二进制约 5MB、稳态内存约 46MB,2 核 2G 小鸡即可;</text>
  <text x="380" y="276" text-anchor="middle" font-size="15" fill="#475569">隧道出口只落在服务器 loopback,同机其他进程也被 iptables 围栏挡住</text>

  <!-- 方案二 -->
  <rect x="20" y="320" width="720" height="280" rx="14" fill="#fffbeb" stroke="#fde68a"/>
  <text x="48" y="362" font-size="22" font-weight="bold" fill="#b45309">方案二:Cloudflare Worker(免服务器)</text>

  <rect x="48" y="410" width="140" height="90" rx="10" fill="#ffffff" stroke="#4d6bfe" stroke-width="2"/>
  <rect x="105" y="424" width="22" height="36" rx="4" fill="none" stroke="#4d6bfe" stroke-width="2.5"/>
  <text x="118" y="482" text-anchor="middle" font-size="16" font-weight="bold" fill="#1e3a8a">手机 App</text>

  <rect x="260" y="392" width="250" height="126" rx="10" fill="#ffffff" stroke="#f59e0b" stroke-width="2"/>
  <text x="385" y="422" text-anchor="middle" font-size="17" font-weight="bold" fill="#92400e">Cloudflare Worker</text>
  <text x="385" y="448" text-anchor="middle" font-size="14" fill="#b45309">dsh-gateway-worker</text>
  <text x="385" y="470" text-anchor="middle" font-size="14" fill="#b45309">ADMIN_KEY 管理面</text>
  <text x="385" y="492" text-anchor="middle" font-size="14" fill="#6b7280">一键 Deploy Button 部署</text>

  <rect x="580" y="410" width="140" height="90" rx="10" fill="#ffffff" stroke="#0f766e" stroke-width="2"/>
  <rect x="630" y="422" width="52" height="34" rx="4" fill="none" stroke="#0f766e" stroke-width="2.5"/>
  <text x="650" y="482" text-anchor="middle" font-size="16" font-weight="bold" fill="#0f766e">dsh 宿主</text>

  <line x1="190" y1="440" x2="258" y2="440" stroke="#374151" stroke-width="3"/>
  <path d="M258 440 l-10 -6 v12 z" fill="#374151"/>
  <text x="224" y="428" text-anchor="middle" font-size="14" fill="#374151">HTTPS</text>

  <line x1="578" y1="470" x2="512" y2="470" stroke="#b45309" stroke-width="3" stroke-dasharray="8 5"/>
  <path d="M512 470 l10 -6 v12 z" fill="#b45309"/>
  <text x="545" y="458" text-anchor="middle" font-size="13" fill="#b45309">cloudflared</text>

  <text x="380" y="552" text-anchor="middle" font-size="15" fill="#475569">cloudflared 隧道同样由 dsh-mobile 插件随 dsh web 拉起,无需常驻服务;</text>
  <text x="380" y="576" text-anchor="middle" font-size="15" fill="#475569">ADMIN_KEY 不进配置文件,在「移动接入」页填写,GET 只回掩码</text>
</svg>

</div>

两种形态怎么选:

| | 方案一:自托管 Rust 网关 | 方案二:CF Worker |
|---|---|---|
| 前置条件 | 一台 VPS + 域名 | Cloudflare 账号 |
| 部署 | `docker compose up` | Deploy Button 一键 |
| 流量路径 | 手机 → 你的服务器 → SSH 隧道 → dsh 宿主 | 手机 → CF 边缘 → cloudflared → dsh 宿主 |
| 适合 | 有服务器、想完全自持 | 不想维护任何机器 |
| 信任根 | 你的 ssh key | 你的 CF 账号 + ADMIN_KEY |

**进阶:LAN 直连形态(能力已验证,但纯手动、无图形入口)。** 在家同一 WiFi 时技术上还有第三条路——网关二进制直接跑在 dsh 宿主本机,手机局域网直连,零服务器零隧道(HTTP 明文,仅限可信家庭网络)。网关层面我们实测过:配对、中转、WebSocket 全通。但要说清楚:**这只是网关支持的一种部署形态,还没有做进任何 UI**——「移动接入」页只有上面两种形态,这条路需要你在 dsh 宿主上手动带环境变量启动网关、手动完成应约步骤,手机端在配对页手输 `http://<dsh 宿主的局域网 IP>:8102`。普通读者请把它当作"不存在";喜欢折腾的朋友可以折腾,也欢迎给它投票,票高了我们把它做成插件的第三形态。

另外要说明:**网关是纯字节管道,聊天 JSON 和图片会流经它**;但 dsh 与 LLM 供应商之间的流量不经网关。自部署时管道里只有你自己的数据;也因此,请不要使用你不信任的第三方网关。

## 上手篇:从零到手机聊上天

以方案一为例,三步:

**① 服务器(一次性)**

```bash
git clone https://github.com/iptton-ai/dsh-mobile-gateway
cd dsh-mobile-gateway
cp .env.example .env    # 填 DSH_GATEWAY_JWT_SECRET(openssl rand -hex 32)
docker compose up -d
```

前面放你的 TLS 反代(nginx / Caddy 均可,样例配置在仓库 `deploy/` 目录,注意开 WS upgrade 和流式透传)。

**② dsh 宿主(一次性)**

```bash
dsh plugin --profile web add github:iptton-ai/dsh-mobile
```

把插件仓库里的 `cordis.patch.yml` insert 段合并进 `~/.dsh/profiles/web/cordis.patch.yml`,改好 `target`(你的服务器)/ `remotePort` / `adminPort` / `publicUrl` 四个值,确保 `ssh <target>` 免密可登,重启 `dsh web`。侧栏底部会出现「移动接入」按钮。

**③ 手机(每台一次)**

安装 DshAPP,首启进配对页:输入网关地址(或直接扫 dsh web 配对二维码自动带入),然后走双向亮码流程——

<div align="center">

<svg viewBox="0 0 760 560" width="100%" style="max-width:680px;height:auto" xmlns="http://www.w3.org/2000/svg" font-family="PingFang SC, Microsoft YaHei, sans-serif">
  <rect x="1" y="1" width="758" height="558" rx="14" fill="#ffffff" stroke="#e5e7eb"/>
  <text x="380" y="40" text-anchor="middle" font-size="24" font-weight="bold" fill="#111827">扫码配对:双向亮码,防抢注</text>

  <!-- 泳道头 -->
  <rect x="60" y="66" width="160" height="40" rx="8" fill="#eef2ff" stroke="#4d6bfe"/>
  <text x="140" y="92" text-anchor="middle" font-size="17" font-weight="bold" fill="#1e3a8a">手机 App</text>
  <rect x="300" y="66" width="160" height="40" rx="8" fill="#ecfdf5" stroke="#10b981"/>
  <text x="380" y="92" text-anchor="middle" font-size="17" font-weight="bold" fill="#065f46">网关</text>
  <rect x="540" y="66" width="160" height="40" rx="8" fill="#fff7ed" stroke="#f59e0b"/>
  <text x="620" y="92" text-anchor="middle" font-size="17" font-weight="bold" fill="#92400e">dsh 宿主 · 插件</text>

  <line x1="140" y1="106" x2="140" y2="470" stroke="#cbd5e1" stroke-width="2" stroke-dasharray="6 5"/>
  <line x1="380" y1="106" x2="380" y2="470" stroke="#cbd5e1" stroke-width="2" stroke-dasharray="6 5"/>
  <line x1="620" y1="106" x2="620" y2="470" stroke="#cbd5e1" stroke-width="2" stroke-dasharray="6 5"/>

  <!-- 1 dsh 宿主出码 -->
  <line x1="616" y1="140" x2="146" y2="140" stroke="#374151" stroke-width="2.5"/>
  <path d="M146 140 l10 -6 v12 z" fill="#374151"/>
  <text x="380" y="130" text-anchor="middle" font-size="16" fill="#111827">① 出二维码:邀请码 D′ + 主机码 H(仅本机生成)</text>

  <!-- 2 start -->
  <line x1="144" y1="195" x2="376" y2="195" stroke="#374151" stroke-width="2.5"/>
  <path d="M376 195 l-10 -6 v12 z" fill="#374151"/>
  <text x="260" y="185" text-anchor="middle" font-size="16" fill="#111827">② 扫码,上报配对码 + 秘密 S</text>
  <text x="260" y="215" text-anchor="middle" font-size="14" fill="#6b7280">(S 只存在手机内存,永不显示)</text>

  <!-- 3 claim -->
  <line x1="616" y1="250" x2="384" y2="250" stroke="#374151" stroke-width="2.5"/>
  <path d="M384 250 l10 -6 v12 z" fill="#374151"/>
  <text x="500" y="240" text-anchor="middle" font-size="16" fill="#111827">③ claim 应约(经 ssh / Worker 管理面)</text>
  <text x="500" y="270" text-anchor="middle" font-size="14" fill="#6b7280">(单次消费;能 claim = 有服务器权限)</text>

  <!-- 4 offers -->
  <line x1="376" y1="320" x2="144" y2="320" stroke="#374151" stroke-width="2.5"/>
  <path d="M144 320 l10 -6 v12 z" fill="#374151"/>
  <text x="260" y="310" text-anchor="middle" font-size="16" fill="#111827">④ 返回应约列表</text>
  <text x="260" y="340" text-anchor="middle" font-size="14" fill="#6b7280">(主机码匹配项高亮绿卡,不匹配须长按)</text>

  <!-- 5 confirm -->
  <line x1="144" y1="395" x2="376" y2="395" stroke="#374151" stroke-width="2.5"/>
  <path d="M376 395 l-10 -6 v12 z" fill="#374151"/>
  <text x="260" y="385" text-anchor="middle" font-size="16" fill="#111827">⑤ 人工核对主机码 H,点选确认</text>

  <!-- 6 token -->
  <line x1="376" y1="450" x2="144" y2="450" stroke="#10b981" stroke-width="3"/>
  <path d="M144 450 l10 -6 v12 z" fill="#10b981"/>
  <text x="260" y="440" text-anchor="middle" font-size="16" font-weight="bold" fill="#065f46">⑥ 发放 30 天设备令牌,进入主界面</text>

  <text x="380" y="508" text-anchor="middle" font-size="15" fill="#6b7280">dsh 宿主侧同步显示新设备名,不是你的手机?一键吊销</text>
  <text x="380" y="532" text-anchor="middle" font-size="15" fill="#6b7280">没有摄像头(如鸿蒙)时:手机先生成配对码,在 dsh 宿主「移动接入」页手输应约,同样核对主机码</text>
</svg>

</div>

配对完成后凭证持久化,之后打开 App 即静默直连,不再询问。

## 安全篇:我们做了哪些防护

移动接入的本质是"把一个能执行命令的服务安全地暴露出去",所以安全是这个项目的第一设计目标。分层说:

**网关层(公网唯一暴露面)**

- 全部中转请求(HTTP + WebSocket)强制 `Authorization: Bearer` 设备令牌;令牌为 HS256 JWT,SQLite 登记 jti,**任意时刻可吊销**(App 内或 dsh 宿主侧一键);
- 密码登录**默认禁用**(不配置即只有配对一条路),App 侧密码登录入口已整体移除——在线爆破面归零;
- 配对三重防抢注:①配对码 10 位(约 50bit)存活唯一、30 分钟不可复用,抢注会被真手机顶掉;②claim 不自动成交,手机端必须**人工比对 dsh 宿主本地生成的主机码**——假 dsh 的码对不上;③配对完成 dsh 宿主侧回显设备名,异常即撤销;
- 登录 / 配对接口均有每 IP 限速;公开面请求体上限收紧到 64KiB(中转面保留 160MiB 供图片);
- 删除了 CORS 任意来源放行;默认绑定 127.0.0.1(fail-closed),必须显式配置才对外。

**服务器层(纵深防御)**

- 管理面只绑服务器 127.0.0.1,另加 64 位 bearer token(常数时间比较)双保险;
- 网关跑在专用低权 uid 下,iptables OUTPUT 规则限定"管理面仅 root 可连、隧道端口段仅网关用户可连"——即使同机被入侵的其他进程也打不进来;
- 隧道落点使用 Unix domain socket(/run/dsh-gateway),比 TCP 端口又少一层网络面;
- 网关转发前**剥离 Authorization 头**——设备令牌永远不会泄进 dsh 进程。

**dsh 层(零改动)**

- dsh 仍然只监听 loopback;网关转发时把 Host 改写为 `127.0.0.1:3080`,通过 dsh 自带的信任围栏,特权方法(settings / credentials 等)依旧只对"桌面同机"形态放行;
- dsh 的 Host 头校验(DNS-rebinding 防线)原样生效。

**客户端层**

- 凭证只存在 App 沙箱内;密码永不落盘(如今也没有密码可存);
- 特权界面按连接形态(PrivilegeScope)门控,远程会话看不到不该看的配置面。

## 必须说的几句话(安全提示)

> **⚠️ 第一,DSH 目前还在 preview 阶段**(0.1.0-rc.x)。协议尚无版本协商字段,升级可能有破坏性变更——我们的客户端用 codegen 把契约钉死在特定版本上,就是为了把爆炸半径锁在生成代码里。请对"随时可能需要跟着升级"有心理预期。

> **⚠️ 第二,不要轻易安装来历不明的 dsh 插件。** dsh 的插件权限极大:能 spawn 子进程、读写你的文件、在 GUI 里注册页面和入口——装一个插件,约等于给宿主机器装一个常驻软件。包括 dsh-mobile 在内,装之前请先看一遍源码。我们三个仓库全部 MIT 开源,就是为了让这件事可行。

> **⚠️ 第三,本项目已尽量做好安全防护,但"尽量"不是"保证"。** 建议你在实际使用前,根据自己的威胁模型做一次安全审查:审代码、审配置、审服务器。特别提醒:网关是纯中转管道,能看见流经它的全部明文字节——所以只适合自部署或完全互信的小圈子,不要接来路不明的第三方网关。也永远不要把 dsh 端口本身直接暴露到公网。

## 链接汇总

- 客户端 DshAPP:`github.com/iptton-ai/DeepseekHarnessApp`
- dsh 宿主插件 dsh-mobile:`github.com/iptton-ai/dsh-mobile`
- Rust 网关 dsh-mobile-gateway:`github.com/iptton-ai/dsh-mobile-gateway`
- CF Worker 网关 dsh-gateway-worker:`github.com/iptton-ai/dsh-gateway-worker`
- 上游 DeepSeek Harness:`github.com/deepseek-ai/deepseek-harness`

App、插件、Rust 网关三个核心仓库均为 MIT 协议。如果你也在用 DSH,欢迎试用、提 issue、提 PR——在手机上批准一次审批卡之后,你就回不去了。
