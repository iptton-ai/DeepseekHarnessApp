# 把 DeepSeek Harness 装进口袋:DshAPP 快速上手

> **⚠️ 历史存档(2026-08-28 起)。** 本文的「隧道/中转」方案已退役,现役为 P2P 直连(网关只做配对 + 信令,业务流量手机 ↔ 电脑直连)。现役指引见 [dsh-gateway-worker](https://github.com/iptton-ai/dsh-gateway-worker) 与 [dsh-mobile](https://github.com/iptton-ai/dsh-mobile) 仓库 README;P2P 方案介绍见同目录 [article-dshapp-p2p-wechat.md](article-dshapp-p2p-wechat.md)。

> 精简版:三件开源组件 + 一次扫码,让你在手机上安全使用跑在自己电脑上的 DeepSeek Harness(dsh)。

## 这是什么

DSH 官方 Web GUI 只监听本机 `127.0.0.1`,且不带认证——出门在外没法用,又绝不能把端口直接暴露公网(它自带 bash 工具,连上=拿到你电脑的执行权)。DshAPP 三件套补上这块:

- **手机客户端** DshAPP(Flutter;Android / iOS / 鸿蒙,另有桌面版)
- **dsh 宿主插件** dsh-mobile(隧道 + 扫码配对 + 设备管理;宿主不限系统,Mac / Windows / Linux 均可)
- **自托管网关**(公网唯一暴露面;Rust 服务器 或 Cloudflare Worker 二选一)

<div align="center">

<svg viewBox="0 0 760 350" width="100%" style="max-width:680px;height:auto" xmlns="http://www.w3.org/2000/svg" font-family="PingFang SC, Microsoft YaHei, sans-serif">
  <rect x="1" y="1" width="758" height="348" rx="14" fill="#ffffff" stroke="#e5e7eb"/>
  <text x="380" y="40" text-anchor="middle" font-size="24" font-weight="bold" fill="#111827">一图看懂:DshAPP 三件套</text>

  <rect x="40" y="90" width="190" height="160" rx="12" fill="#eef2ff" stroke="#4d6bfe" stroke-width="2"/>
  <rect x="118" y="106" width="26" height="42" rx="5" fill="none" stroke="#4d6bfe" stroke-width="2.5"/>
  <text x="135" y="176" text-anchor="middle" font-size="20" font-weight="bold" fill="#1e3a8a">手机 App</text>
  <text x="135" y="200" text-anchor="middle" font-size="15" fill="#3730a3">DshAPP(Flutter)</text>
  <text x="135" y="222" text-anchor="middle" font-size="14" fill="#6b7280">Android / iOS / 鸿蒙</text>

  <rect x="285" y="90" width="190" height="160" rx="12" fill="#ecfdf5" stroke="#10b981" stroke-width="2"/>
  <text x="380" y="150" text-anchor="middle" font-size="20" font-weight="bold" fill="#065f46">自托管网关</text>
  <text x="380" y="176" text-anchor="middle" font-size="15" fill="#047857">Rust 服务器 或 CF Worker</text>
  <text x="380" y="200" text-anchor="middle" font-size="14" fill="#6b7280">扫码配对 · 设备令牌</text>
  <text x="380" y="222" text-anchor="middle" font-size="14" fill="#6b7280">HTTP / WS 中转</text>

  <rect x="530" y="90" width="190" height="160" rx="12" fill="#fff7ed" stroke="#f59e0b" stroke-width="2"/>
  <text x="625" y="150" text-anchor="middle" font-size="20" font-weight="bold" fill="#92400e">dsh 宿主</text>
  <text x="625" y="176" text-anchor="middle" font-size="15" fill="#b45309">Mac / Windows / Linux</text>
  <text x="625" y="200" text-anchor="middle" font-size="14" fill="#6b7280">dsh web(127.0.0.1:3080)</text>
  <text x="625" y="222" text-anchor="middle" font-size="14" fill="#6b7280">dsh-mobile 插件</text>

  <line x1="232" y1="155" x2="283" y2="155" stroke="#374151" stroke-width="3"/>
  <path d="M283 155 l-10 -6 v12 z" fill="#374151"/>
  <line x1="283" y1="195" x2="232" y2="195" stroke="#374151" stroke-width="3"/>
  <path d="M232 195 l10 -6 v12 z" fill="#374151"/>
  <text x="257" y="142" text-anchor="middle" font-size="14" fill="#374151">HTTPS · 令牌</text>

  <line x1="477" y1="155" x2="528" y2="155" stroke="#374151" stroke-width="3"/>
  <path d="M528 155 l-10 -6 v12 z" fill="#374151"/>
  <line x1="528" y1="195" x2="477" y2="195" stroke="#374151" stroke-width="3"/>
  <path d="M477 195 l10 -6 v12 z" fill="#374151"/>
  <text x="502" y="142" text-anchor="middle" font-size="14" fill="#374151">出站隧道</text>

  <text x="380" y="292" text-anchor="middle" font-size="15" fill="#111827" font-weight="bold">dsh 全程只监听 loopback,零改动、零新增攻击面;公网只暴露网关一个面</text>
  <text x="380" y="318" text-anchor="middle" font-size="14" fill="#6b7280">隧道(SSH / cloudflared)由宿主主动向外建,宿主在 NAT 后也能用;dsh ↔ LLM 供应商流量不经网关</text>
</svg>

</div>

## 怎么用:四步

> 💡 **本文刻意只给关键线索。** 最省事的用法:把本文连同下面的仓库链接整个发给你的 AI 编程助手(Claude Code / Codex / dsh 本身……都行),让它替你执行——每个仓库的 README 里都有完整细节,你的 agent 读得懂。

**第 0 步:盘点家当**

- 一台跑 dsh 的电脑(下称**宿主**,Mac / Windows / Linux 均可)
- 一部手机
- 网关二选一:一台有域名的服务器(方案 A),或一个 Cloudflare 账号(方案 B)

**第 1 步:宿主上装 dsh**

上游仓库(官方安装指引以此为准):

github.com/deepseek-ai/deepseek-harness

装好 Node.js 后最快路径是 `npx @deepseek-ai/dsh web`,浏览器打开 `http://127.0.0.1:3080` 确认可用。

**第 2 步:宿主上装 dsh-mobile 插件**

插件仓库:

github.com/iptton-ai/dsh-mobile

```bash
dsh plugin --profile web add github:iptton-ai/dsh-mobile
```

然后把插件仓库里 `cordis.patch.yml` 的 insert 段合并进你 profile 的 patch 文件,config 按第 3 步选的网关形态填,重启 `dsh web`——侧栏底部出现「移动接入」按钮即成功。

**第 3 步:装网关(二选一)**

**方案 A:Rust 服务器**(有自己的 VPS,想完全自持)

github.com/iptton-ai/dsh-mobile-gateway

`docker compose up` 一条命令起,前置 TLS 反代(nginx / Caddy 样例配置在仓库 `deploy/` 目录);隧道走 SSH,由插件在宿主侧自动拉起。

**方案 B:Cloudflare Worker**(不想维护任何机器)

github.com/iptton-ai/dsh-gateway-worker

Deploy Button 一键部署,管理密钥(ADMIN_KEY)在「移动接入」页填写;隧道走 cloudflared,同样由插件自动拉起,无需常驻服务。

**第 4 步:手机装 App,扫码配对**

客户端仓库(各平台构建与安装说明):

github.com/iptton-ai/DeepseekHarnessApp

宿主端 dsh web →「移动接入」→ 配对手机 → 出二维码;手机 App 扫码 → 核对主机码 → 点选确认,完成。之后打开 App 即静默直连;配对凭证(30 天设备令牌)可随时在宿主端一键吊销。

## 原理与安全

**原理一句话**:手机 → HTTPS → 你自持的网关(验证设备令牌)→ 出站隧道 → 宿主上的 dsh(全程只听 127.0.0.1,零改动)。

**安全措施(均已实现)**:

- 公网唯一暴露面是网关:全部中转流量(HTTP + WebSocket)强制设备令牌,令牌随时可吊销;密码登录默认禁用、App 无密码入口——在线爆破面为零;
- 配对双向亮码防抢注:邀请码 10 位、存活唯一、30 分钟不可复用;手机端必须人工核对宿主本地生成的主机码(假宿主的码对不上);配对完成宿主端显示设备名,异常即吊销;
- 应约(claim)只经服务器本机管理面——「能发起配对」等价于「有你服务器的权限」;Rust 形态另有管理面 bearer token、网关专用低权用户 + iptables 端口围栏、Unix socket 隧道落点;
- 网关转发前剥离 Authorization(令牌不进 dsh 进程);接口限速、请求体分层限制、默认 fail-closed 绑定;
- dsh 侧零改动:信任围栏原样生效,特权方法(settings / credentials 等)仍仅限"本机"形态。

## 总结:dsh 的安全性问题与建议

三点必须说在最后:

> **⚠️ 1. dsh 还在 preview 阶段。** 官方明示"会有破坏性变更",协议尚无版本协商。别把它当稳定基础设施,对"随时要跟着升级"有心理预期。

> **⚠️ 2. 不要轻易安装来历不明的 dsh 插件。** 插件权限极大:能起子进程、读写你的文件、在 GUI 里注册页面——装一个插件约等于给宿主机器装一个常驻软件。只装你看过源码的插件;我们全套 MIT 开源,就是为了让"看源码"这件事没有门槛。

> **⚠️ 3. 本项目已尽量做好安全防护,但"尽量"不是"保证"。** 建议使用前按自己的威胁模型做一次安全审查(审代码、审配置、审服务器)。另外网关是纯中转管道,能看见流经它的全部明文字节——只适合自部署或完全互信的小圈子,不要接来路不明的第三方网关;也永远不要把 dsh 端口本身直接暴露公网。

## 仓库链接汇总(复制给你的 AI agent)

- dsh 上游:github.com/deepseek-ai/deepseek-harness
- 手机客户端:github.com/iptton-ai/DeepseekHarnessApp
- 宿主插件:github.com/iptton-ai/dsh-mobile
- 网关(Rust 服务器形态):github.com/iptton-ai/dsh-mobile-gateway
- 网关(Cloudflare Worker 形态):github.com/iptton-ai/dsh-gateway-worker

三件套全部 MIT 协议。觉得有用,欢迎 star / 提 issue / 提 PR。
