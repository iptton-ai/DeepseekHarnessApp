# OHOS Release 构建与发布（鸿蒙 .app / AGC）

> 2026-10-24 重构。当前基线：**1.0.1+2 已上传 AGC，releaseState=7（草稿已传），未提审**。
> 凭证、密钥与真实主机地址只在仓外维护；本文只写流程与占位符。

## TL;DR

```bash
# 1) 改版本（唯一事实源）
#    pubspec.yaml: version: 1.0.1+2

# 2) 构建：签名预检 → OHOS 依赖 on → flutter build app --flavor release
#           → 包内校验 → 归档 out/ohos/ → 自动还原依赖
./tool/release_ohos.sh build

# 3) 上传 AGC（默认取 out/ohos 最新产物；自动预检版本号/状态，上传后复核）
./tool/release_ohos.sh upload --features-file docs/store/new-features-zh.txt

# 4) 查线上状态（只读）
./tool/release_ohos.sh status

# 5) 提审（对外发布动作，需人工确认）
./tool/release_ohos.sh submit --wait 90
```

## 1. 为什么重构（旧链路的四个坑）

1. **旧脚本只产 HAP，玩不转发布。** `flutter build hap` 不带 `--flavor` 时走 `default` 产品，绑定的是 **debug 签名**。实测 2026-10-22 构建的 hap：内层 Profile `type=debug`、`app-identifier=6918739724039698397`（另一个 AGC 应用），既不能发布，真机登录类功能也会异常。发布必须 `flutter build app --release --flavor release`，命中 `build-profile.json5` 的 `release` 产品。
2. **fastlane 已退役。** Ruby 4.0 升级后全局 gem 原生扩展未重编（bigdecimal/json/racc），fastlane 启动即静默退出/输出被吞；历史上还出现过「报成功但实际没传」的静默失败。主路径改为纯 Python REST：`tool/agc_publish.py`。
3. **依赖开关三份拷贝、且快照会被污染。** 手动 `ohos_deps.sh on` 后再跑旧构建脚本，会把 fork 态 lock 当成「默认态」存快照，`off` 后 lock 仍带 git 源。现在统一收敛到 `tool/ohos_lib.sh`：已有快照绝不重拍，首次开启前断言当前 lock 是默认态。
4. **版本号事实源被误传。** `flutter build` **不会**回写 `ohos/AppScope/app.json5`。真实链路是 `pubspec.yaml → ohos/local.properties → hvigor 插件注入 → pack.info/module.json`。对着 `app.json5` 核对版本会得到模板默认值（1000000 / 1.0.0）。

## 2. 文件职责

| 文件 | 职责 |
|---|---|
| `tool/ohos_lib.sh` | 共享库：环境探测、依赖 on/off（快照防污染）、签名预检、包内校验、归档 |
| `tool/release_ohos.sh` | **发布管线**：`build` / `verify` / `status` / `upload` / `submit` / `publish` |
| `tool/agc_publish.py` | AGC（AppGallery Connect）纯 REST 发布工具：`status/upload/media/lang-info/submit/release` |
| `tool/ohos_deps.sh` | 依赖切换 CLI（保留给手动排查；构建脚本走 lib 同款逻辑） |
| `tool/build_ohos.sh` | 开发用 HAP 构建（自动 on/off，参数透传） |
| `tool/run_ohos.sh` | 开发用 `flutter run`（自动 on/off） |
| `ohos/build-profile.json5` | 签名配置（**gitignored**，含本机密钥路径与密文，fresh clone 需 DevEco 重新生成） |
| `out/ohos/` | 发布产物（**gitignored**）：签名 `.app`、`latest.json`、sha256 |
| `docs/store/` | 商店物料（**gitignored**）：icon、截图、营销图、listing |
| `fastlane/Fastfile` | 历史遗留（**gitignored**）；已填真实 App ID 并标注退役，仅供 Ruby 修好后回退参考 |

### 环境前置

- Flutter OHOS fork（`flutter` 在 PATH；脚本找不到时会自动 `source ~/.flutter_env`）
- DevEco Studio（`DEVECO_SDK_HOME` 未设时回落到 `/Applications/DevEco-Studio.app/Contents/sdk`）
- Python 3 + `json5` 模块（解析 `build-profile.json5`；缺失时 `python3 -m pip install json5`）
- AGC 凭证软链 `fastlane/huawei_api_client.json` 与 `ohos/build-profile.json5` 签名配置（两者都 gitignored）

## 3. 版本号事实源（发布前必读）

```
pubspec.yaml  version: X.Y.Z+N
      │  flutter build（写 local.properties）
      ▼
ohos/local.properties  flutter.versionName=X.Y.Z / flutter.versionCode=N
      │  hvigor 插件 flutter-hvigor-plugin（运行时注入）
      ▼
ohos/AppScope/app.json5（内存副本）→ pack.info / module.json（包内真值）
```

- **唯一要改的是 `pubspec.yaml` 的 `version:`**。
- `ohos/AppScope/app.json5` 只是镜像：`release_ohos.sh build` 会把它同步成 pubspec 版本，便于人工核对/DevEco GUI 查看，但不要拿它当源。
- 包内版本三方一致才能发：`pubspec` = `local.properties` = `pack.info` = `module.json`。
- AGC 侧新包 **versionCode 必须 > 线上 versionCode**；同版本重传会被 `agc_publish.py upload` 预检拦下（有意为之）。

## 4. 签名与身份

`ohos/build-profile.json5` 里 `products[name=release].signingConfig` 指向 release 签名材料（`.p12`/`.cer`/`.p7b`，路径在仓外）。`release_ohos.sh build` 在构建前强制校验：

- `.p7b` Profile：`type=release`、`app-identifier=6917613824196849998`（本应用 AGC App ID）、`bundle-name=io.github.iptton.dshapp`、未过期（剩余 <30 天会告警）；
- `.cer` 证书链未过期；
- 三个材料文件都存在。

构建后还会用 `hap-sign-tool verify-app` 直接验 `.app`，并从包内取回 Profile 复核上述身份；任何一项不符直接失败，不会产出「看起来成功」的坏包。

> 本地 `hdc install` 调试请用 debug 签名（`tool/run_ohos.sh` / `tool/build_ohos.sh` 默认产品），不要用 release 包测登录类功能。

## 5. 构建流水线：`release_ohos.sh build` 做了什么

1. 初始化环境：必要时 `source ~/.flutter_env`；`DEVECO_SDK_HOME` 为空时回落到 DevEco 默认路径。
2. **签名预检**（见 §4）。
3. 同步 `ohos/AppScope/app.json5` 版本镜像。
4. 开启 OHOS 依赖模式（快照安全 + 断言四件套 git 源、mobile_scanner vendored path 源）。
5. `flutter build app --release --flavor release`（完整日志写 `build/ohos/logs/release-<ver>-<code>-<ts>.log`，不用管道吞退出码）。
6. 断言 `ohos/local.properties` 版本 = pubspec。
7. **产物校验**：
   - `.app` 是 zip、含 `pack.info`、恰含 1 个 `.hap`；
   - `pack.info` / 内层 `module.json` 的 `bundleName`/`versionCode`/`versionName` 与期望一致；
   - `module.json` `buildMode=release`、`debug=false`；
   - 关键资产存在（OHOS 前缀是 `resources/rawfile/flutter_assets/`）：`libapp.so`、`libflutter.so`、`AssetManifest.bin`、MaterialIcons、`singleman_icon_master.png`；
   - 不含 `kernel_blob.bin`（存在即 debug/JIT 包）；
   - 签名 Profile 身份复核（§4）。
8. **归档**：`out/ohos/DshAPP-<version>-<code>-release.app` + `out/ohos/latest.json`（sha256、体积、git commit、dirty 标记、构建日志路径）。
9. 退出时自动还原默认依赖（成功/失败/Ctrl+C 都会执行）。

单独校验任意产物：

```bash
./tool/release_ohos.sh verify
./tool/release_ohos.sh verify --app out/ohos/DshAPP-1.0.1-2-release.app
```

## 6. AGC 发布：`tool/agc_publish.py`

### 6.1 凭证与网络

- 凭证：`fastlane/huawei_api_client.json`（软链到仓外 AGC API client JSON，含 `client_id`/`client_secret`；**绝不入库/打印**）。
- 所有请求绕过 shell 代理直连（`ProxyHandler({})`）；publish API 必须带 `Authorization: Bearer` + `client_id` Header（放 query 会报 `205524993`）。
- App ID 硬编码在 `tool/agc_publish.py` 与 `tool/ohos_lib.sh`，防多 app 串用。

### 6.2 常用命令

```bash
# 线上状态（只读）：版本 / releaseState / 审核意见 / 语言与素材概况
python3 tool/agc_publish.py status

# 预检（零写请求）
python3 tool/agc_publish.py upload --dry-run

# 上传（默认 out/ohos 最新 *-release.app；传后轮询复核 versionCode 与 releaseState）
python3 tool/agc_publish.py upload
python3 tool/agc_publish.py upload --app out/ohos/DshAPP-1.0.1-2-release.app

# 商店素材（必须在传包之后；只传当前语言 zh-CN）
python3 tool/agc_publish.py media              # icon + 手机(4) + 平板(5)
python3 tool/agc_publish.py media --with-pc    # 追加 2in1/PC(19)
python3 tool/agc_publish.py media --phone-only

# 新版本特性（只写 newFeatures，不动 appName/appDesc）
python3 tool/agc_publish.py lang-info --features "..."
python3 tool/agc_publish.py lang-info --features-file docs/store/new-features-zh.txt

# 提审（默认等 90s；撞 releaseState=1 自动退避重试）
python3 tool/agc_publish.py submit --wait 90

# 编排：upload → lang-info →（可选）submit；无 --yes 只打印计划
python3 tool/agc_publish.py release --yes [--submit]
```

### 6.3 AGC 状态速查（枚举非官方文档，按判例记录）

| releaseState | 含义 | 可做什么 |
|---|---|---|
| 0 | 在架、无草稿 | 传新包建草稿 |
| 1 | 服务端编译包中 | 等约 3 分钟；提审会撞上，脚本自动退避 |
| 5 | 在审（安卓硬锁；鸿蒙以实际为准） | 鸿蒙可撤审后重传 |
| 7 | 草稿已传 | 绑素材 / 改文案 / 提审 |
| 8 | 审核未通过（打回） | 按审核意见整改后传新包 |
| 11 | 撤审后草稿（就地重传态） | 覆盖重传（versionCode 仍须递增） |
| 12 | 审核中 | 等待；勿重复提审 |

> 判断以「接口成功 + 状态流转」为准，不要硬套枚举跨平台差异。

### 6.4 上传后必须复核（防静默失败）

`upload` 上传成功后会轮询 `app-info`，要求 `versionCode` 变为包内版本且 `releaseState ∈ {7,11}`，否则非 0 退出。历史上 fastlane 曾出现「几秒内报完成但实际没传」；只信返回码不够。

### 6.5 素材顺序铁律

**先传包（创建/刷新草稿）→ 再绑素材。** app 在架且无草稿时先传素材会静默落空。新草稿对旧文案/素材的继承行为不稳定（有时清空、有时完整继承），所以提审前用 `status` 复核 `deviceMaterials`：

- 本项目 2026-10-24 实测：从 state=11 覆盖重传后，zh-CN 的 icon 与 19/4/5 各 6 张截图**完整继承**；
- 若缺失：`media --with-pc` 重新绑定；仍报 `204144692 device material not support all devices` 时去 Console 检查「可本地化基础信息」每语言图标与发布国家。

### 6.6 提审

- 提审是**对外发布动作**，默认不自动执行；确认包内容/文案后再 `submit`。
- 提审前建议：`status` 复核版本、newFeatures、素材；确认上一版审核意见已处理（本项目当前无审核意见）。
- 成功判据：`releaseState=12`（审核中）；`5`（在审）按已进入审核兼容处理，脚本会打印说明。

## 7. 常见错误与处置

| 现象 | 根因 / 处置 |
|---|---|
| 构建出的包内 Profile `type=debug` / appId 不是本应用 | 没加 `--flavor release`。发布一律走 `release_ohos.sh`，不要裸跑 `flutter build hap` |
| 构建报 `The certificate has expired! NotAfter: <精确到秒>` | 多半是 **Provisioning Profile(.p7b)** 过期，不是证书。去 AGC 重新生成 `.p7b`，改 `build-profile.json5` 路径；本文签名预检会提前拦 |
| `Profile app-identifier ... 与 AGC 应用不一致` | 签名配错（release 产品指向了别的 app 的 profile），换成本应用的发布 Profile |
| `版本号不递增` | 先 bump `pubspec.yaml` 的 `+N`；AGC 只认 versionCode |
| `releaseState=5/12，不能覆盖传包` | 在审/审核中。鸿蒙可先撤审（`PUT /api/publish/v3/version/on-shelf/cancel`，Header 带 `client_id`+`appId`），再重传 |
| 上传几秒「完成」但 status 没变 | 静默失败。以脚本的上传后复核为准；不要继续提审 |
| 提审报 `BriefInfo is necessary` / `Description is necessary` | 新草稿文案被清空。先存档线上 `languages[]`，用 lang-info/Console 回填后再提审 |
| `204144692 device material not support all devices` | 每语言图标/发布国家/设备素材不全；Console 逐语言传图标，或 `media --with-pc` 补 19 |
| 截图被拒 `resolution is invalid` | 手机竖屏最低 **1080×1920**（当前营销图已满足）；不得拉伸变形，等比 cover |
| `DEVECO_SDK_HOME 不存在` | 装 DevEco 或显式 `export DEVECO_SDK_HOME=...` |
| 依赖模式残留 / lock 被污染 | `./tool/ohos_deps.sh status` 看状态；残留时按报错提示 `rm pubspec_overrides.yaml && git checkout pubspec.lock && flutter pub get` |
| fastlane 无输出/假成功 | 已退役。用 `tool/agc_publish.py` |

## 8. 安全与仓库卫生

- `.gitignore` 已排除：`ohos/build-profile.json5`（签名配置）、`/out/`（发布产物）、`/fastlane/*`（含凭证软链与历史 Fastfile）、`/docs/store/`（商店物料）、`pubspec_overrides.yaml`、`.pubspec.lock.pre-ohos`。
- 文档/代码不写真实密钥、个人路径、内网域名；`test/security/no_secrets_test.dart` 是硬围栏。
- 凭证只在仓外统一目录维护，项目内用软链引用；怀疑泄露立即吊销重建。

## 9. 当前基线（2026-10-24）

- 版本：`1.0.1+2`；产物 `out/ohos/DshAPP-1.0.1-2-release.app`（sha256 `8014f43574e49273…`）。
- AGC：App ID `6917613824196849998`，`versionCode=2 / 1.0.1`，`releaseState=7`（草稿已传），审核意见为空，zh-CN 素材完整继承。
- 未做：提审（`submit`）；截图/营销图仍是 2026-08 套（如需要，重新采集后 `media --with-pc` 更新）；release 包真机安装验证（调试请用 debug HAP）。
