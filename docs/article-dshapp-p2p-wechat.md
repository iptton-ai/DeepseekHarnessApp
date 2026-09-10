# 把服务器开除:DshAPP 迈入 P2P 直连,公共网关开放接入

> 一句话:聊天字节不再经过任何服务器。网关只当「介绍人」——只管配对和牵线,手机与你的电脑点对点直连,它一个字节都看不到。
>
> 同步宣布:**我们的公共网关 `dsh.pan2017.cn` 现已开放接入**,不想自己部署任何东西的读者,留言开通就能用(下文路线 A)。

## 为什么把中转干掉

DshAPP 此前的远程方案是经典的「中转」架构:手机 → 网关 → 出站隧道(SSH / cloudflared)→ 你电脑上的 dsh。它工作得很好,但包袱也是明摆着的:

- **你得养一台服务器**:要么 VPS + docker,要么至少一个 cloudflared 隧道;
- **全量流量过服务器**:聊天、代码、图片,上行下行都从你的服务器走一遍,带宽和流量翻倍计费;
- **多一跳延迟**:每个字符的流式输出都多绕一站;
- **信任面更大**:哪怕是自部署,网关也是一台「能看到你全部聊天明文的机器」——它是个纯字节管道,可管道终究在你之外的手里。

P2P 版把这笔账直接清零。

## 新架构:网关只当介绍人

<div align="center">

<svg viewBox="0 0 760 420" width="100%" style="max-width:680px;height:auto" xmlns="http://www.w3.org/2000/svg" font-family="PingFang SC, Microsoft YaHei, sans-serif">
  <rect x="1" y="1" width="758" height="418" rx="14" fill="#ffffff" stroke="#e5e7eb"/>
  <text x="380" y="42" text-anchor="middle" font-size="24" font-weight="bold" fill="#111827">P2P 直连:网关只做配对 + 信令</text>

  <rect x="40" y="90" width="180" height="150" rx="12" fill="#eef2ff" stroke="#4d6bfe" stroke-width="2"/>
  <rect x="112" y="106" width="26" height="42" rx="5" fill="none" stroke="#4d6bfe" stroke-width="2.5"/>
  <text x="130" y="176" text-anchor="middle" font-size="20" font-weight="bold" fill="#1e3a8a">手机 App</text>
  <text x="130" y="200" text-anchor="middle" font-size="15" fill="#3730a3">DshAPP</text>
  <text x="130" y="222" text-anchor="middle" font-size="13" fill="#6b7280">本地回环代理</text>

  <rect x="300" y="82" width="160" height="104" rx="12" fill="#fffbeb" stroke="#f59e0b" stroke-width="2"/>
  <text x="380" y="116" text-anchor="middle" font-size="17" font-weight="bold" fill="#92400e">网关(CF Worker)</text>
  <text x="380" y="140" text-anchor="middle" font-size="13" fill="#b45309">扫码配对 · 设备令牌</text>
  <text x="380" y="160" text-anchor="middle" font-size="13" fill="#b45309">WebRTC 信令中转</text>
  <text x="380" y="178" text-anchor="middle" font-size="12" fill="#92400e">看不到业务字节</text>

  <rect x="540" y="90" width="180" height="150" rx="12" fill="#ecfdf5" stroke="#10b981" stroke-width="2"/>
  <text x="630" y="130" text-anchor="middle" font-size="20" font-weight="bold" fill="#065f46">你的电脑</text>
  <text x="630" y="154" text-anchor="middle" font-size="14" fill="#047857">dsh web(127.0.0.1)</text>
  <text x="630" y="176" text-anchor="middle" font-size="13" fill="#6b7280">dsh-mobile 插件</text>
  <text x="630" y="196" text-anchor="middle" font-size="13" fill="#6b7280">Mac / Windows / Linux</text>

  <line x1="222" y1="128" x2="298" y2="128" stroke="#374151" stroke-width="3"/>
  <path d="M298 128 l-10 -6 v12 z" fill="#374151"/>
  <line x1="298" y1="152" x2="222" y2="152" stroke="#374151" stroke-width="3"/>
  <path d="M222 152 l10 -6 v12 z" fill="#374151"/>
  <text x="260" y="118" text-anchor="middle" font-size="12" fill="#374151">wss 仅信令</text>

  <line x1="462" y1="128" x2="538" y2="128" stroke="#374151" stroke-width="3"/>
  <path d="M538 128 l-10 -6 v12 z" fill="#374151"/>
  <line x1="538" y1="152" x2="462" y2="152" stroke="#374151" stroke-width="3"/>
  <path d="M462 152 l10 -6 v12 z" fill="#374151"/>
  <text x="500" y="118" text-anchor="middle" font-size="12" fill="#374151">wss 仅信令</text>

  <line x1="130" y1="242" x2="130" y2="330" stroke="#0f766e" stroke-width="4"/>
  <line x1="130" y1="330" x2="630" y2="330" stroke="#0f766e" stroke-width="4"/>
  <line x1="630" y1="330" x2="630" y2="242" stroke="#0f766e" stroke-width="4"/>
  <path d="M630 242 l-8 12 h16 z" fill="#0f766e"/>
  <path d="M130 242 l-8 12 h16 z" fill="#0f766e"/>
  <text x="380" y="322" text-anchor="middle" font-size="16" font-weight="bold" fill="#0f766e">WebRTC DataChannel 点对点直连 · DTLS 端到端加密 · 业务流量不经过网关</text>
  <text x="380" y="368" text-anchor="middle" font-size="14" fill="#6b7280">虚拟流在 DataChannel 上多路复用 TCP 字节流,两端各落地一个 127.0.0.1 回环代理</text>
  <text x="380" y="392" text-anchor="middle" font-size="14" fill="#6b7280">—— dsh 与 App 的 HTTP/WebSocket 栈零改动,dsh 依旧只监听 loopback</text>
</svg>

</div>

变化与不变,一张表说清:

| | 中转时代(已退役) | P2P 直连(现役) |
|---|---|---|
| 网关职责 | 全量业务字节中转 | 只做配对 + WebRTC 信令 |
| 业务流量路径 | 手机 → 网关 → 隧道 → 电脑 | 手机 ↔ 电脑 DataChannel 直连 |
| 要维护的服务器 | VPS + docker,或 cloudflared | 零(Deploy Button 一键,或用公共网关) |
| dsh 侧改动 | 零 | 零 |
| 对称 NAT 且无 TURN | 仍可用(流量走服务器) | 远程连不上;可配 TURN 兜底 |

**没变的**同样重要:配对双向亮码防抢注、30 天设备令牌随时吊销、dsh 依旧只监听 `127.0.0.1` 零新增攻击面、管理面信任根 = 一把只有你有的密钥。

## 安全模型:介绍人能看见什么

诚实交代,分两面:

**网关能看见的**:配对行为(何时、哪台设备配对了哪个宿主)、信令元数据(SDP/ICE 握手,含网络地址形态)、设备令牌登记表。仅此而已。

**网关看不见的**:你聊的每一个字、每一张图、每一个文件。业务流量全部走 WebRTC DataChannel,DTLS 是 WebRTC 强制的端到端加密——网关只帮两端交换握手信息,握手完成后它就是个局外人。即便将来配了 TURN 中继兜底,中继的也是 DTLS 密文,依旧看不到明文。

另外,配对成交与令牌吊销会触发 **OS 级通知 + 面板横幅**——有人配对你的电脑,你当场就知道。

一个现实的边界要说在前面:少数极端网络(对称 NAT 且没有 TURN)下 DataChannel 建不起来,此时远程不可用(配对不受影响)。家庭宽带双栈下 IPv6 基本直连无碍,IPv4 打洞成功率也很高;真有兜底需求,给网关配一个 TURN 即可。

## 三条路,按你想要的自持程度选

### 路线 A:公共网关,零部署(本次开放)

**`dsh.pan2017.cn` 现已开放外部接入。** 这是我们自用的 P2P 网关(P2P 之后网关负载极低,顺便开放给读者),多租户隔离:每个用户一个独立租户、各自登记宿主路由键,互相看不见对方的存在。

开通流程:

1. 公众号后台留言「**P2P**」,附一个你想要的宿主名(缺省就是你的主机名,形如 `macbook.p2p`);
2. 我建租户后发你两样东西:**网关地址** + **你的租户管理密钥**(明文只出现一次),并登记你的宿主路由键;
3. 宿主插件 config 填三行(见下文安装篇),重启、扫码配对,完事。

定位说清楚:个人自用、尽力而为,不承诺 SLA;P2P 架构下我这边**技术上看不到你的聊天内容**,但信令与配对元数据经过它。最在意的读者请选路线 B——反正免费,五分钟的事。

### 路线 B:自部署 CF Worker(完全自持,免费档够用)

[dsh-gateway-worker](https://github.com/iptton-ai/dsh-gateway-worker) 一键 Deploy Button:Cloudflare 把仓库克隆进你的账号,填两个密钥(`JWT_SECRET`、`ADMIN_KEY`,各一条 `openssl rand -hex 32`),再绑一个自定义域名(workers.dev 在部分网络不可达,这步别省)。Durable Object SQLite 免费档 10 万请求/天,个人网关绰绰有余。

懒得动手?把仓库里的 [AGENT-DEPLOY.md](https://github.com/iptton-ai/dsh-gateway-worker/blob/main/AGENT-DEPLOY.md) 整个文件发给任何能执行命令的 AI 代理(Claude Code / ZCode / dsh 本身),它替你部署完,你只出一张 Cloudflare API Token。

### 路线 C:中转老用户升级

插件与 App 都已 P2P-only:旧部署里的 SSH 隧道 / cloudflared / Rust 网关可以整个拆掉(服务器带宽占用归零);旧令牌绑定的是旧路由键,**重新配对一次**即可,其余零迁移。

## 安装篇:从零到手机聊上天

第 0 步,盘点家当:一台跑 dsh 的电脑(Mac / Windows / Linux)+ 一部手机 + 路线 A 或 B 的网关。

**第 1 步:宿主装 dsh**(已装可跳过)

上游仓库 [github.com/deepseek-ai/deepseek-harness](https://github.com/deepseek-ai/deepseek-harness);装好 Node.js 后最快路径 `npx @deepseek-ai/dsh web`,浏览器打开 `http://127.0.0.1:3080` 确认可用。

**第 2 步:装 dsh-mobile 插件**(四小步,照抄即可)

```bash
# ① pnpm 在 PATH 上(dsh plugin 本质是对 profile 目录的 pnpm 转发)
# ② 装插件
dsh plugin --profile web add github:iptton-ai/dsh-mobile
# ③ 放行 node-datachannel 的原生模块安装脚本 —— pnpm 10+ 默认拦,
#    跳过 = 安装期零报错、启动后侧栏不出「移动接入」,必做:
cd ~/.dsh/profiles/web
pnpm approve-builds node-datachannel
dsh plugin --profile web install
# ④ 把插件仓库 cordis.patch.yml 的 insert 段(+ 前面的 directory-picker
#    禁用行)合并进 ~/.dsh/profiles/web/cordis.patch.yml,gateway 填你的
#    网关地址、adminKey 填你的租户密钥(路线 B 则是部署时的 ADMIN_KEY)
```

重启 `dsh web`,侧栏底部出现**「移动接入」**入口即成功;没出现就回头查 ③ 和 ④(细节都在 [dsh-mobile README](https://github.com/iptton-ai/dsh-mobile))。

**第 3 步:手机装 App,扫码配对**

客户端 [github.com/iptton-ai/DeepseekHarnessApp](https://github.com/iptton-ai/DeepseekHarnessApp)(Android / iOS / 鸿蒙,另有桌面版,F-Droid 收录进行中)。宿主端「移动接入」→ 配对 → 出二维码;App 扫码 → 核对主机码 → 确认。之后打开 App 即自动直连。

**第 4 步(桌面用户注记)**:dsh 0.1.2-alpha 起,dsh 宿主上跑的 DshAPP 桌面版也走这套鉴权——桌面用 App 同样需要装好插件,浏览器访问则不受影响。

> 💡 全文连同仓库链接可以直接丢给你的 AI 编程助手,让它替你执行——每个仓库的 README 都是按「人和 agent 都能照做」的标准写的。

## 仓库与许可

- 宿主插件 dsh-mobile(**MIT**):github.com/iptton-ai/dsh-mobile
- 网关 dsh-gateway-worker(**MIT**):github.com/iptton-ai/dsh-gateway-worker
- 客户端 DshAPP(**GPL-3.0**):github.com/iptton-ai/DeepseekHarnessApp

## 最后三点,照例说透

> **⚠️ 1. dsh 还在 preview 阶段。** 官方明示会有破坏性变更,要有「随时跟着升级」的心理预期。

> **⚠️ 2. 不要轻易安装来历不明的 dsh 插件。** 插件权限极大:能起子进程、读写文件、注册 GUI 页面——装一个约等于给电脑装常驻软件。只装你看过源码的插件;我们全部开源,就是为了让「看源码」没有门槛。

> **⚠️ 3. 「尽量做好防护」不是「保证」。** P2P 之后网关看不到业务字节了,但配对与信令仍在你选择的运营者手里——公共网关的信任对象是我,自部署的信任对象只有你自己。要完全自持,选路线 B,免费。
