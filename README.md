# singleman — Flutter 客户端连接 DSH

用 Flutter 开发一个连接 DeepSeek Harness (DSH) 的原生客户端(工作名 singleman)。
DSH 是插件化 agent harness,本机以 `dsh` CLI 运行,Web GUI 即其官方浏览器客户端。

## 项目状态(2026-06 起)

| 阶段 | 状态 |
|---|---|
| 可行性评估 | ✅ 完成 — **结论:可行** |
| **活体全链路验收** | ✅ **FEATURES-SMOKE-PASS**(2026-08-14)— 真实对话/fork/模型切换/导出 |
| 开发计划 | ✅ 完成 — 见 `docs/PLAN.md` |
| 协议知识冻结 | ✅ 完成 — 见 `docs/DSH-PROTOCOL.md` |
| M0 契约与测试床 | ✅ 完成(2026-08-14)— codegen 管线 + conformance 3 绿 + fixture 回放 2 绿 |
| M1 连接控制器 | ✅ 完成(2026-08-14)— ApiClient + 整代重建状态机 + 故障注入 11 绿,接口冻结 |
| M2 最小聊天环 | ✅ 完成(2026-08-14)— 活体真实对话 + 拔线重连验收(SMOKE-PASS),24 测试绿 |
| M3 交互帧 | ✅ 完成(2026-08-14)— 审批卡/问答表单/队列 Dock + respond 信封,32 测试绿 |
| M4+ 功能面 | ✅ 完成(2026-08-14)— 模型选择/搜索/fork/导出/markdown/goal/skill/图片附件(四限预拒)/LAN 特权围栏,47 测试绿 |

最新进度与下一步:里程碑状态见上表,决策记录见 `docs/PLAN.md`。维护者开发日志(`AGENTS.md`/`PROGRESS.md`)为本地文件,不入库。

## 新会话自举(必读)

本项目的核心纪律:**知识活在文件里,不活在对话里**。任何新会话按此顺序读:

1. `README.md`(本文件)— 项目是什么、在哪
2. `docs/DSH-PROTOCOL.md` — 只在做协议相关任务时读,已包含全部必要结论 + 源码验证路径,**不需要重新调查 DSH 源码**
3. `docs/PLAN.md` — 只在规划/拆任务时读

读完本文件即可开工大多数任务。禁止在未读 `docs/DSH-PROTOCOL.md` 的情况下改动 wire 层。

## 一句话架构

```
Flutter 客户端
 ├─ wire/        契约模型(codegen 自 DSH zod schema)+ ApiClient(POST /api/*)
 ├─ connection/  双下行 WebSocket + 整代重建状态机
 ├─ sessions/    会话/历史/队列/审批/问答 的领域状态
 └─ ui/          flutter_markdown 渲染 + 交互卡片
```

## 关键外部事实

- DSH 安装位置:`~/.local/lib/node_modules/@deepseek-ai/dsh/`(当前契约快照已适配 `0.1.6-alpha.2` / `0.3.0-rc.2`,详见 `docs/DSH-PROTOCOL.md`)
- 本机 GUI:`http://127.0.0.1:3080`(dsh web 默认端口)
- 部署形态分级:桌面同机 🟢 / 手机 LAN/Tailscale 直连桥 🟢(零中转)/ 公网 🟢(经自部署 CF Worker WS 中转网关 + 端到端加密)
- 服务端网关(现役):**[dsh-gateway-worker](https://github.com/iptton-ai/dsh-gateway-worker)(CF Worker)**,提供配对 + WS 中转透传(Deploy Button 一键自部署,或指向运营者网关);Mac 侧配对/直连用 [dsh-mobile](https://github.com/iptton-ai/dsh-mobile) 插件。旧 Rust 网关 [dsh-mobile-gateway](https://github.com/iptton-ai/dsh-mobile-gateway) 与 WebRTC P2P 数据面均已退役,`gateway/` submodule 仅存档。客户端默认地址是占位符,扫 dsh web 配对二维码自动带入并入簿。

## 平台支持

| 平台 | 状态 | 说明 |
|---|---|---|
| Android / iOS | ✅ | 扫码配对走 mobile_scanner |
| macOS | ✅ | 桌面 loopback 直连形态 |
| OHOS(HarmonyOS) | ✅(2026-08-16 起) | `ohos/` 工程(OHOS fork SDK 生成)+ 依赖覆盖见下;扫码入口自动降级剪贴板 |
| Linux / Windows | 模板生成,未实测 | |

### OHOS 构建要点

- SDK:OHOS fork(`3.35.8-ohos-1.0.1`,即本机默认 flutter;上游对齐 tag 3.35.7);工具链 DevEco(ohpm/hvigor/hdc)。
- 依赖:OHOS 平台实现缺失的四件套(mobile_scanner/url_launcher/image_picker/path_provider)统一由 `tool/ohos_deps.sh on|off` 按平台切换 —— 默认态走 pub.dev 纯净依赖(`pubspec.lock` 零 git 源,F-Droid 构建前提),OHOS 构建前 `on` 生成 gitignored `pubspec_overrides.yaml` 切到 gitcode 镜像(日常用 `tool/build_ohos.sh` 一键包装,自动往返)。其余依赖(WS/dart:io/HttpClient)ohos 原生可用。
- 首次构建:DevEco 打开 `ohos/` 配一次调试签名(File → Project Structure → Signing Configs 勾 *Automatically generate signature*),之后 `flutter build hap --debug` 即可(签名材料是账号维度,CLI 无法代办)。
- mobile_scanner 的 OHOS 实现走 CPF-Flutter fork(同上切换机制);F-Droid 构建则整体剥离 mobile_scanner(Android 端 MLKit 闭源二进制不过收录政策),扫码降级剪贴板/手输,见 `tool/fdroid_prepare.sh`。

## 开源使用者要装几件?(部署拓扑)

**远程链路默认 WS 中转 + 端到端加密(可选 LAN/Tailscale 直连桥)**:手机与电脑通过 CF Worker 中转透传 vstream 二进制帧(办公网/蜂窝均可用,扫码配对默认启用 PSK 端到端加密);同处局域网或 Tailscale 时可使用 dsh-mobile「直连桥」实现零中转直连。旧 WebRTC P2P 链路与 `flutter_webrtc` 依赖已退役移除。协议见 `docs/DSH-PROTOCOL.md` §10。

| 拓扑 | 使用者要装的东西 | 适用 | 状态 |
|---|---|---|---|
| 桌面同机 | 浏览器打开 `127.0.0.1:3080` 或 DshAPP 桌面版 | Mac 前用 | dsh 自带 |
| **局域网 / Tailscale 直连** | ① App ② Mac 侧 dsh-mobile 插件(启用直连桥) | 回家/办公同网 | 零中转、免网关 |
| **远程公网(默认)** | ① App ② Mac 侧 dsh-mobile 插件(随 `dsh web` 起)③ CF Worker 网关(Deploy Button 一键,或指向运营者网关) | 手机随时随地连 Mac | WS 中转 + E2E 加密 |

旧中转形态(LAN 明文网关 / ssh 反向隧道 / 自托管 rust 网关 docker)已退役,本仓库自该日起不再携带中转数据面。

> **注意:dsh 0.1.2-alpha 起,App 在桌面同机形态同样需要 dsh-mobile 插件** —— App 经插件的 `/pair/api/auth-url` 铸造会话 cookie,无插件的 stock dsh 上 App 全部请求 401(浏览器访问不受影响)。插件安装步骤见 [dsh-mobile README「安装」节](https://github.com/iptton-ai/dsh-mobile#安装)。

## 配套版本与安装指引(平台测试 / 新用户)

| 组件 | 匹配版本 | 安装 |
|---|---|---|
| DSH(必装) | **0.1.2-alpha.3**(App v1.0.0 实测;0.1.2-alpha 系同 wire 面) | `npm install -g @deepseek-ai/dsh` → `dsh web`(缺省 `127.0.0.1:3080`) |
| dsh-mobile 插件(alpha 起必装) | 跟随主仓最新 | `dsh plugin --profile web add github:iptton-ai/dsh-mobile` |
| 网关(仅远程需要) | CF Worker 形态 | 自部署 [dsh-gateway-worker](https://github.com/iptton-ai/dsh-gateway-worker)(Deploy Button 一键);局域网 / Tailscale 场景可改用 dsh-mobile 插件的「直连桥」,完全不经任何网关 |

注意事项:

- ⚠️ 0.1.0/0.1.1 等旧版 DSH 与 0.1.2-alpha 系 **wire 协议不兼容**,勿混用;客户端适配版本以本表与 release 说明为准。
- dsh-mobile 装完后,pnpm ≥ 10 用户必须在 profile 目录(`~/.dsh/profiles/web`)执行 `pnpm approve-builds node-datachannel` 并重跑插件安装,否则插件**静默失效**(详见其 README)。
- 平台审核者:F-Droid 构建剥离了扫码库(MLKit 政策),配对走剪贴板粘贴或手动输入;功能与其余渠道一致。

## 许可证与 F-Droid

- 许可证:**GPL-3.0**(根目录 `LICENSE`;`gateway/` 子模块同许可)。隐私政策:应用内首启隐私门同款文本,公开页 [apps.yltech.store/dshapp/privacy.html](https://apps.yltech.store/dshapp/privacy.html) —— 要点:本应用不收集、不中转任何数据,业务流量只在你的手机与你自己的电脑之间。
- [F-Droid](https://f-droid.org) 收录进行中:fdroiddata 收录申请草稿在 `docs/fdroid/io.github.iptton.dshapp.yml`,行动规划与执行记录见 `docs/FDROID-PUBLISH-PLAN.md`。
- F-Droid 构建与上游发布的唯一差异:剥离 mobile_scanner(Android 端拉 MLKit 闭源二进制,不过 F-Droid 收录政策),配对改用剪贴板粘贴/手动输入;由 `tool/fdroid_prepare.sh` 在 fdroid 构建的 prebuild 阶段执行,日常构建不受影响。

## 工作规则

- 维护者开发日志(`AGENTS.md` 结论 / `PROGRESS.md` 过程)为本地文件,不入库
- 决策(为什么这么做)写进 `docs/PLAN.md` 的决策记录节或独立 ADR
- PR/提交 ≤ 400 行,描述自带上下文摘要
- dsh 升级是独立提交,只允许动生成代码 + conformance 测试
