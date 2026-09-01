# FDROID-PUBLISH-PLAN — singleman 上架 F-Droid 行动规划

> 生成：2026-08-31（基于 chessflutter 项目的 F-Droid 三路调研，官方政策/构建文档已核实原文，调研报告在
> `MobilsApps/chessflutter/docs/market-research-fdroid-2026-08.md`）。
> 本文档是**可执行规划**：新会话按 阶段 0→5 顺序推进，每阶段有验收清单。执行中发现的偏差直接更新本文档。

## 0. 背景与可行性结论

**目标**：把 singleman（Flutter 客户端连接 DSH，包名 `io.github.iptton.dshapp`）发布到 F-Droid 主仓库。

**为什么本应用比 chessflutter 适合得多**：

| 维度 | 现状 | F-Droid 要求 | 结论 |
|---|---|---|---|
| 源码公开 | ✅ 已是 public（github.com/iptton-ai/DeepseekHarnessApp） | 必须 public | **已满足** |
| 广告/统计 SDK | ✅ pubspec 零广告、零统计 | 专有广告/统计严禁 | **已满足** |
| 许可证 | ❌ 无 LICENSE 文件 | 必须单一 FOSS 许可 | 阶段 1 |
| 网络服务 | 连用户自己的 DSH 实例（gateway 源码就在本仓库，可自托管） | NonFreeNet/TetheredNet 针对专有服务 | **安全**（自托管是产品本意） |
| git 依赖 | ⚠️ pubspec.yaml 永久 override：path_provider→gitcode.com OHOS fork（pubspec.lock 中 `path_provider`+`path_provider_ohos` 两个 git 源包） | gitcode 在境外构建服务器无先例、可达性未核实 | 阶段 1 移位 |
| 专有依赖风险 | ⚠️ `mobile_scanner`（Android 端拉 MLKit 闭源库）、`flutter_webrtc`（Maven 预编译 libwebrtc） | 二进制依赖须源码编译或 Debian 来源 | 阶段 0/1 处理 |
| git tag | ❌ 一个 tag 都没有 | `UpdateCheckMode: Tags` 靠 tag 检测新版本 | 阶段 1 |
| 构建环境 | Gradle 8.12 / AGP 8.9.1 / Kotlin 2.1.0，无 productFlavors，无 CI | 服务器现支持（2025-11 后 AGP 兼容问题已解决） | 直接可用 |
| 仓库卫生 | ✅ gateway/target、*.backup、flutter_0*.log 均未入库 | 无二进制/垃圾入库 | **已满足** |

**预期时间线**：本地准备 1-2 天 → fdroiddata MR 审核约 1 周 → 首次收录上线共 **2-3 周**；之后每次更新打 tag 后 **3-6 天**进仓库。

**签名须知**：F-Droid 默认用它自己的 key 签名 → 与其他渠道（将来若上 Play 等）签名不同、互装冲突。首版接受此模式；若日后同包名上架其他渠道，再决策改 `.fdroid` 后缀包名或走可复现构建（Flutter 不可靠，不推荐）。

---

## 阶段 0：三个决策项（动手前先定）

### D1. 开源许可证（阻塞一切）
F-Droid 要求 License 字段填单一 SPDX 标识。本仓库无 GPL 传染代码（无 Stockfish 类原生库），可自由选择：
- **推荐 GPL-3.0**：与自由软件社区气质一致，防闭源 fork；gateway（Rust 服务端）同仓同许可，生态一致。
- 备选 MIT/Apache-2.0：最大传播自由，但允许闭源衍生。

**验收**：根目录有 `LICENSE`（全仓库生效，含 gateway/）；metadata `License:` 字段与之一致。

### D2. 扫码库去 MLKit 化策略
`mobile_scanner` 7.x 在 Android 端用 **MLKit Barcode（Google 闭源二进制，com.google.mlkit）**，按收录政策大概率过不了主仓库审核（androidx 那类开源 Maven 依赖没问题，MLKit 是闭源模型二进制）。三选一：
1. **推荐：全平台换 FOSS 扫码库**（如 flutter_zxing / zxing-cpp 系）。消灭 MLKit、消灭 `tool/ohos_deps.sh` 里 mobile_scanner 的 OHOS fork 切换复杂度，一条代码路径。执行时逐个核实候选库 pub.dev 许可页（zxing 系各包许可不同，写入前必须核对原文）。
2. 保守：保留 mobile_scanner，先跑 fdroiddata 先例检索（见阶段 1 命令），有 MLKit 过审先例再维持。
3. 兜底：fdroid 构建下隐藏扫码入口，配对手工输入连接串兜底（检查 `lib/ui/qr_scan_page.dart` 是否已有手输路径；没有就加，单独看也是好功能）。

**验收**：fdroid 构建的依赖树里 `grep -ri mlkit android/` 无结果（或阶段 0 选了策略 2 且有先例支撑）。

### D3. flutter_webrtc 预编译二进制的风险接受
`lib/connection/p2p/` 4 个文件用 flutter_webrtc，其 Android 实现是 Maven 仓库里的**预编译 libwebrtc**（源码公开 BSD，但不是"从源码编译"）。这是政策灰区：严格读会卡"binary dependencies must originate from source compilation"，实践上有源码公开的 native 库过审的先例但个案而定。
- 执行时先检索先例：clone `gitlab.com/fdroid/fdroiddata` 后 `git grep -l "flutter_webrtc" metadata/`，有过审应用就直接引用先例提交。
- 无先例时的预案：fdroid flavor 用编译开关关闭 P2P 直连（保留 gateway 转发路径），在 MR 里说明；或与审核者沟通接受（附 libwebrtc 源码可得性论证）。

**验收**：MR 提交前对 D3 结论有明确书面记录（本文档追加"执行记录"小节）。

---

## 阶段 1：仓库准备（全部完成后打 tag）

1. **加 LICENSE**（D1 结论），确认 `gateway/`、`server/` 子目录适用同一许可。
2. **钉定 Flutter 版本**：本仓库无 CI、无 .fvmrc。创建 `.flutter-version` 文件写入当前开发用的精确版本号（`flutter --version` 取，如 `3.35.x`）。metadata prebuild 将读它 checkout srclib。
3. **path_provider override 移位（关键）**：
   - 现状：`pubspec.yaml` 里 `dependency_overrides.path_provider` **永久**指向 gitcode fork，导致默认状态下 pubspec.lock 有 2 个 git 源包。OHOS 侧已有 `tool/ohos_deps.sh on/off` 生成 gitignored `pubspec_overrides.yaml` 的机制（目前管 mobile_scanner）。
   - 改法：把 path_provider 的 override **从 pubspec.yaml 移入 ohos_deps.sh 的 on 分支**（与 mobile_scanner 同机制）。默认态 = pub.dev 纯净，OHOS 构建前 `./tool/ohos_deps.sh on`。
   - **验收**：off 状态下 `grep -c "source: git" pubspec.lock` == 0 且 `flutter pub get && flutter build apk --release` 通过；on 状态下 OHOS 构建仍通过（`flutter build hap`）。
4. **D2 执行**：按决策替换或保留扫码库；跑先例检索：
   ```bash
   git clone --depth 1 https://gitlab.com/fdroid/fdroiddata.git /tmp/fdroiddata
   grep -rl "mobile_scanner\|mlkit" /tmp/fdroiddata/metadata/ | head
   grep -rl "flutter_webrtc" /tmp/fdroiddata/metadata/ | head
   ```
5. **已公开仓库的 secrets 扫描**（仓库已 public，与 F-Droid 无关也该做）：重点 `server/systemd/`、`server/nginx/`、`gateway/deploy/`、`server/LOCAL.md`（名字就叫 LOCAL，确认未入库）中的 token/内网 IP/域名凭证。工具可选 gitleaks，或人工 grep `password|token|secret|apikey`。
6. **打 tag**：清理完上述后确认 pubspec `version: 1.0.0+1`（或 bump），提交并 `git tag v1.0.0 && git push origin v1.0.0`。**此后每次发版必打 tag**——这是 F-Droid 自动更新的生命线。

**阶段验收**：从干净 clone 执行 `flutter pub get && flutter build apk --release` 一次通过；产物在 `build/app/outputs/flutter-apk/app-release.apk`；tag 已推远端。

---

## 阶段 2：fastlane triple-t 商店元数据

F-Droid 原生读取仓库内 `fastlane/metadata/android/` 结构（现有 `fastlane/Fastfile` 是工具配置，不冲突）。新建：

```
fastlane/metadata/android/
└── en-US/
    ├── title.txt                 # 产品名（≤30 字符，如 "singleman"）
    ├── short_description.txt     # ≤80 字符
    ├── full_description.txt      # 完整描述（是什么/连什么/怎么自托管）
    ├── changelogs/
    │   └── 1.txt                 # versionCode=1 的更新日志，≤500 字符
    └── images/
        ├── icon.png              # 512×512（从 assets/singleman_icon_master.png 出）
        └── phoneScreenshots/     # 2-8 张手机截图（模拟器 PNG）
```

说明：描述里写清「连接到你自己部署的 DSH 实例、数据不经第三方」——这是 F-Droid 受众最吃的点。之后加 `zh-CN/` 等语言目录即可多语言。

**验收**：目录结构齐全，字符数合规，截图为竖屏手机分辨率 PNG。

---

## 阶段 3：本地验证

1. **轻量校验**（无需 buildserver）：`pip install fdroidserver` 后对草稿 metadata 跑 `fdroid lint` / `fdroid readmeta`（在本地建一个最小 fdroiddata 结构或用 `--help` 按当前版本操作）。
2. **完整复现（可选但推荐）**：docker 镜像 `registry.gitlab.com/fdroid/fdroidserver:buildserver`（首次拉 SDK/NDK/flutter.git 数十 GB、以小时计），容器内跑 `fdroid build io.github.iptton.dshapp -v`，确认 flutter srclib checkout + pub get + gradle 全链路在服务器同款环境通过。**重点验证点：`.flutter-version` checkout、`--enforce-lockfile` 解析、无 git 依赖残留。**
3. 最低底线：本地干净 clone `flutter build apk --release` 必须过（阶段 1 已验），可先提 MR 再等服务器首建（失败了按日志修）。

---

## 阶段 4：fdroiddata 提交 MR

fork `gitlab.com/fdroid/fdroiddata`，新建 `metadata/io.github.iptton.dshapp.yml`（模板基于官方 `templates/build-flutter.yml`，已按本仓库填好）：

```yaml
Categories:
  - Internet
License: GPL-3.0   # ← 与 D1 结论一致
AuthorName: iptton
SourceCode: https://github.com/iptton-ai/DeepseekHarnessApp
IssueTracker: https://github.com/iptton-ai/DeepseekHarnessApp/issues
AutoName: singleman

RepoType: git
Repo: https://github.com/iptton-ai/DeepseekHarnessApp.git

Builds:
  - versionName: 1.0.0
    versionCode: 1
    commit: v1.0.0
    output: build/app/outputs/flutter-apk/app-release.apk
    srclibs:
      - flutter@stable
    prebuild:
      - flutterVersion=$(cat .flutter-version)
      - '[[ $$flutterVersion ]]'
      - git -C $$flutter$$ checkout -f $$flutterVersion
      - export PUB_CACHE=$$PWD$$/.pub-cache
      - $$flutter$$/bin/flutter config --no-analytics
      - $$flutter$$/bin/flutter pub get --enforce-lockfile
    build:
      - export PUB_CACHE=$$PWD$$/.pub-cache
      - $$flutter$$/bin/flutter build apk --release
    scandelete:
      - .pub-cache

AutoUpdateMode: Version
UpdateCheckMode: Tags
UpdateCheckData: pubspec.yaml|version:\s.+\+(\d+)|.|version:\s(.+)\+
CurrentVersion: 1.0.0
CurrentVersionCode: 1
```

流程：提交 → MR → 审核者在服务器试构建（可能要求补丁，积极回应）→ 过审进构建队列 → 上架 + 进 TWIF 周报「Newly Added Apps」。
参考实现（照抄对象）：`metadata/de.wger.flutter.yml`（Flutter srclib 模式）、`metadata/org.petero.droidfish.yml`。

**验收**：MR 合并、f-droid.org 出现应用页、F-Droid 客户端可安装。

---

## 阶段 5：发布后运营

- **每次更新**：pubspec bump version → commit → **打 tag `v{x.y.z}` 并推送** → 等 3-6 天自动出现在 F-Droid（`AutoUpdateMode: Version` 自动生成新 Build 条目）。无热修能力，紧急修复发 tag 后仍需等队列。
- **IzzyOnDroid（可选补充）**：要求源码 FOSS（已满足），接受开发者签名 APK、更新 ~24h。F-Droid 主仓库过审后顺手提交，作为快速更新通道。
- **隐私政策**：非收录强制项，但应用面向欧盟分发（GDPR 独立适用），建议在 README/应用关于页放一页说明（数据只到用户自己的 DSH 实例——故事很干净）。

---

## 风险表

| 风险 | 概率 | 缓解 |
|---|---|---|
| MLKit 被 MR 审核拒绝 | 高（若不换库） | 阶段 0 D2 换 FOSS 扫码库或拿出过审先例 |
| libwebrtc 预编译二进制被质疑 | 中 | 先例检索；预案 = fdroid 关 P2P 直连或附源码可得性论证 |
| gitcode.com 境外可达性 | 低（本仓库仅 path_provider，移位后归零） | 阶段 1.3 移位后验收 `source: git` == 0 |
| 构建 2 小时超时 | 低（纯 Flutter 无 native 编译，体量远小于 wger） | 超时再在 Build 段加 `timeout:` |
| Flutter 版本漂移导致构建失败 | 中 | `.flutter-version` 钉死 + pubspec.lock 提交 + `--enforce-lockfile` |
| 审核排期波动（社区志愿） | 不可控 | 时间线按 2-3 周预期，不排依赖 |

## 执行记录

> （执行会话在此追加：日期 / 完成阶段 / 决策结论 / 偏差）

### 2026-09-01 执行会话 —— 仓库侧阶段 0/1/2 全部完成,阶段 3/4 本地可做部分完成

**决策结论(阶段 0)**:

- **D1 = GPL-3.0(按推荐)**。根目录 `LICENSE` 落地;`gateway/` 子模块同许可 LICENSE + 两处 Cargo.toml `license` 字段 MIT→GPL-3.0(此前有字段无文本),子模块内提交 b72084d 已推远端。
- **D2 = 策略 3(fdroid 构建剥离扫码库 + 手输/剪贴板兜底)**,且由先例检索升级为「有先例支撑的做法」:fdroiddata(2026-09-01,9145 个 metadata)检索 `mobile_scanner|mlkit`,**主仓不存在 MLKit 直通过的先例** —— 仅有的两个 mobile_scanner 命中(info.zverev.ilya.every_door、com.nfcarchiver.banana_split)都在 prebuild 里 sed 摘除该依赖,every_door 并整文件替换扫码页。规划推荐的全平台换 FOSS 扫码库被否:任何 zxing 系候选都无 OHOS 实现,换库 = AGC 在售平台扫码功能回归;剥离路线其他渠道零回归。落地物:`tool/fdroid_prepare.sh`(摘 pubspec 行 + 整文件替换 `lib/ui/qr_scan_page.fdroid.dart` 变体页,变体页全部复用既有 l10n 词条零新增;prepare 内裸 pub get,故 fdroid 构建不用 --enforce-lockfile,护栏 = srclib 精确版本 + 脚本入库可审计,与 every_door 同强度)、配对页「手动配对」表单(本就存在,`orManualPairing`)即兜底路径。
- **D3 = 保留 flutter_webrtc,附先例**:fdroiddata 检索命中 `chat.fluffy.fluffychat`(FluffyChat,F-Droid 主仓在收的旗舰 Matrix 客户端),其 metadata 直接依赖 flutter_webrtc(prebuilt libwebrtc 接受,仅 prebuild sed 改 gradle 里 libwebrtc 版本号)。MR 里直接引用该先例即可,无需关闭 P2P。结论已固化在 `docs/fdroid/io.github.iptton.dshapp.yml` 头注。

**阶段 1 完成**:

- `.flutter-version` = **3.35.7**(偏差:原计划写本机版本 3.35.8,但上游 flutter/flutter tag 只到 3.35.7 —— 本机 OHOS fork 的 "3.35.8-ohos-1.0.1" 是 CPF 自家编号不是上游 tag;srclib checkout 需要真实上游 tag)。
- path_provider override 移位完成:pubspec.yaml 不再含 `dependency_overrides`;五件套(fork 依赖 +path_provider 第五项)全走 `tool/ohos_deps.sh on|off`;`build_ohos.sh` 防坏包断言扩到五件套;默认态 `pubspec.lock` **`grep -c "source: git"` == 0** 已验证,`flutter build apk --release` 通过(114.7MB,libwebrtc 四 ABI 所致)。
- **on/off 循环暴露并修复两个机制缺口(2026-09-01 实踩)**:①`build_ohos.sh` 的 off trap 注册在 `on` 之后,`on` 失败时 trap 未挂上 → overrides 残留(trap 前移修复);②on 态 pub get 把 lock 五件套条目改写成 git 源后,off 重解析无从恢复 hosted 版本 → 全量重解漂移(flutter_webrtc 1.6.0→1.6.0+hotfix.1、js 0.7.2→0.6.7),现 on 前快照 lock(`.pubspec.lock.pre-ohos`,gitignored)、off 按快照 `--enforce-lockfile` 复原,实测 off 后 `git diff pubspec.lock` 为空。
- **OHOS on 态完整 hap 构建 ✅ 已复验通过**(当日完成):装回对象后 `./tool/build_ohos.sh --debug` 全链路绿(on → 五件套断言 → `flutter build hap --debug` → `✓ Built build/ohos/hap/entry-default-signed.hap` → off 自动还原)。阶段 1.3 双向验收(off 态零 git 源 + release APK / on 态 hap)至此全部闭环。复盘:初验失败于 flutter_webrtc OHOS fork 的 `libohos_webrtc.so` LFS smudge。**根因不是上游丢对象**(初诊有误):gitcode 的 LFS batch API 对该 OID 正常签发下载 URL,真因是 **pub 的 git 依赖走本地 bare 镜像(`~/.pub-cache/git/cache/*`)做 origin,`git clone --mirror` 从不传 LFS 对象**,而 git-lfs 对 file:// remote 只查镜像对象库 → 恒报 `remote missing object`。修复(本机 pub cache 手术):从 gitcode CDN 按签名 URL 下载对象 → sha256 与指针逐字核对(=OID)→ 装入镜像 `<mirror>/lfs/objects/<oid前2位>/<2-4位>/<oid>` 与 worktree `.git/lfs/objects` → `git lfs pull` 实体化。此坑对一切走 gitcode LFS 的 git 依赖成立(mobile_scanner 等其余 fork 的镜像恰好存有对象,故未炸)。
- secrets 扫描:**无泄漏**。fastlane/(含 huawei_api_client.json)、server/、docs/store/ 一直整目录 gitignore,从未入库,无需轮换;跟踪文件人工 grep password/secret/token 命中 4 处全是测试假数据;商店截图逐张目检,**docs/store/screenshots/multihost.png 含真实网关域名,已从 F-Droid 截图集排除**(其余 6 张干净,见阶段 2)。
- tag:见下「待验证后打 tag」。

**阶段 2 完成**:`fastlane/metadata/android/en-US/` 齐备 —— title(DshAPP)/short_description(79 字符)/full_description/changelogs/1.txt/icon.png(512×512 自 singleman_icon_master)/phoneScreenshots ×6(1320×2856 真机截图:聊天/配对/侧栏/插件/命令/设置)。`.gitignore` 从 `/fastlane/` 改为 `/fastlane/*` + `!/fastlane/metadata/`(工具链仍不入库, triple-t 元数据入库 —— F-Droid 直接读仓库)。

**阶段 3(本地可做部分)**:干净 clone 验证 = git worktree 从发布 commit(de39625)双态执行 —— ①纯净态:`pub get` 零 git 源 + `flutter build apk --release` 过(114.7MB);②fdroid 态:`tool/fdroid_prepare.sh` 后 lock/pubspec 无 mobile_scanner、扫码页无扫码引用,`build apk --release` 过且 **98.0MB(−16.7MB = MLKit 原生库确实消失)**,android 构建面 grep mlkit 零命中。`fdroid lint`(venv fdroidserver 2.4.5):License 修为 GPL-3.0-only 后仅剩「Categories 'Internet' not valid」—— 对 fluffychat/wger 等已收录应用同报,系本地版 categories 校验共性,非草稿问题。完整 buildserver docker 复现(数十 GB)留作用户可选动作。

**阶段 5(本机可做部分)**:隐私政策说明已放 README(公开政策页链接 + 「不收集不中转」一句话);每次更新打 tag 与 IzzyOnDroid 流程已写入本节待办。

**阶段 4(本地可做部分)**:fdroiddata 申请草稿已入库 `docs/fdroid/io.github.iptton.dshapp.yml`,与规划模板的差异:①`flutter@stable`→`flutter@3.35.7`(先例 wger/fluffychat 均用精确版本);②prebuild 追加 `tool/fdroid_prepare.sh`;③prepare 内含 pub get,去掉独立的 `--enforce-lockfile` 步骤。**MR 提交本身需要用户 GitLab 账号,fork + MR 步骤未执行**。

**待用户动作**:二选一 ——
- **A. 一键脚本(推荐)**:在 gitlab.com 建一个具备 `api` 权限的 Personal Access Token(权限给 `api` 即可,无需更高),然后 `GITLAB_TOKEN=glpat-xxx ./tool/fdroid_submit_mr.sh`。脚本幂等:fork fdroiddata → 等导入(大仓库可达数十分钟,超时重跑续传)→ 建分支 → 提交 metadata 文件 → 对上游开跨仓 MR(token 只走环境变量不落盘)。之后在 GitLab 上盯 MR 回复即可。
- **B. 网页手动**:登录 GitLab → fork fdroid/fdroiddata(等导入完成)→ 在 fork 里把本仓库 `docs/fdroid/io.github.iptton.dshapp.yml` 的内容提交为 `metadata/io.github.iptton.dshapp.yml`(新分支)→ 对上游 master 开 MR。
- 另:(可选)docker buildserver 完整复现;F-Droid 过审上架后按阶段 5 走 IzzyOnDroid 补充通道。
