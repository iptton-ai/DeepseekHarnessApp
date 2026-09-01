# F-Droid MR !47495 迭代日志与问题全录(2026-09-01,暂停中)

> MR:https://gitlab.com/fdroid/fdroiddata/-/merge_requests/47495(New app: DshAPP)
> 分支:`iptton/fdroiddata` @ `add-io.github.iptton.dshapp`;审核锚点 commit:`edc1352f70be22af70289d309929e716ceb4f0ab`(= tag v1.0.0)
> **暂停原因**:dsh 又发新版(未验证对 0.1.2-alpha.3 适配面的影响)+ MR 等 CI 迭代。恢复时从「待办」节继续。

## 状态快照(暂停时)

| 项 | 状态 |
|---|---|
| fdroid lint | ✅ passed |
| schema validation | ✅ passed |
| checkupdates / check source code / git redirect / tools check scripts | ✅ passed |
| fdroid rewritemeta | ❌ failed —— 差 4 个 hunk(见待办 1) |
| fdroid build | ❌ failed —— 原因待查(见待办 2) |
| check apk | ⏸ skipped(依赖 build 产物) |

最新流水线:2808908734(HEAD 9e388d8e)。

## 已解决问题全录(按发现顺序)

1. **Monaco 编辑器 auto-indent 毁 YAML**(CI 实锤:line 26 语法错误 + 61 行尾无换行)。
   网页编辑器里用 `Input.insertText` 整体插入内容,Monaco 把它当逐行键入做 auto-indent,缩进逐级放大到 98 列。
   **修复**:弃编辑器,改用页面内 `fetch('/api/v4/projects/iptton%2Ffdroiddata/repository/files/...', {method:'PUT', headers:{'X-CSRF-Token': <meta csrf-token>}})`(会话 cookie + CSRF 在页面上下文可用)——确定性、零格式损伤。此后所有元数据变更都走这条通道。

2. **rewritemeta 规范式(CI 强制 canonical == 文件)**:
   - 去掉一切注释、空行规范化、字段按 fdroid 规范排序;
   - 长 URL(Binaries/binary)折行:`key: `(⚠️ 冒号后带一个尾随空格)+ 换行 2/6 空格续行;
   - 单条 `build:` 命令写成**标量折行式**(`build: 命令首段\n      余段`),不是列表;
   - **本地与 CI 的 fdroidserver 版本规范式不同**(本地 PyPI 2.4.5 不折行,CI 用 git master 折行)——必须本地装 master:`python3 -m venv /tmp/fdroid-master-venv && pip install "fdroidserver @ git+https://gitlab.com/fdroid/fdroidserver.git@master"`,用它跑 rewritemeta(跑两次 cmp 稳定后再 PUT)。
   - ⚠️ 注意方向:CI rewritemeta diff 的 `-` 是已提交内容、`+` 是 CI 期望;曾把方向读反白折腾一轮。

3. **schema validation: AllowedAPKSigningKeys is a required property** —— 手写 Binaries 版元数据时漏了该字段。已补(`2b5e973a...f33351`,即 `~/keys/googleplay/key_store.jks` 的 SHA256)。

4. **fdroid build 失败:`git checkout -f 410flutterVersion`**。
   根因:fdroidserver 只替换 `$$name$$` **srclib 路径模式**;单独 `$$` 直通到 bash 被展开成 PID(`$$flutterVersion` → `410flutterVersion`)。
   **修复**:shell 变量一律单 `$` + 双引号(`"$flutterVersion"`);`[[ $$flutterVersion ]]` 断言行删除(`cat .flutter-version` 本身失败即退)。

5. **同族:`$$PATH$$` / `$$PWD$$`** —— 双 `$$` 都被 bash 展开成 PID(`411PATH411` → `env: 'bash': No such file or directory`),`411PWD411` 会污染 PUB_CACHE 路径。
   **修复**:一律 `$(pwd)` / `$PATH`。

6. **fdroid build 失败:`Error: . is not a valid project (AndroidManifest.xml not found)`** —— 手写 Binaries 版丢了 `output:` 字段,fdroidserver 认不出构建系统,回退上古 `android update lib-project`。
   **修复**:每个 Build 块补 `output:`(与 `binary:` 并存合法)。

7. **fdroid build 失败:扫描器 9 errors(unknown maven repo @ .pub-cache/**/example/android)** —— pub 包自带 example 工程的 gradle 里 Google maven 注入被扫描器误报。
   **修复**:每个 Build 块加 `scanignore: - .pub-cache`(与 scandelete 并存)。

8. **上游 Flutter 无 TargetPlatform.ohos**(fdroid build kernel_snapshot:`Error: Member not found: 'ohos'` @ composer_pro.dart:370)。
   **修复**(已入 main @ 2303535,含于 v1.0.0):`_isDesktop` switch 改 `default:` 收尾,ohos 落 default → false 语义不变,双 SDK 通吃。教训:**lib/ 里禁止引用 fork-only API**(同类还有 `Platform.isOhos`,main.dart 已有注释纪律)。

9. **环境(非 MR 问题):gitcode LFS「假性丢失」** —— pub 的 git 依赖走本地 bare 镜像做 origin,`clone --mirror` 不传 LFS,file:// remote 的 smudge 恒报 `remote missing object`;gitcode 服务器其实有货。修复四步:curl LFS batch API(Content-Type 必须 `application/vnd.git-lfs+json`)拿签名 URL → 下载验 sha256=OID → 装进 `<mirror>/lfs/objects/xx/yy/<oid>` 与 worktree `.git/lfs/objects` → `git lfs pull`。详见 AGENTS.md 常踩坑。

10. **环境:上游 Flutter 无 3.35.8 tag** —— 本机 OHOS fork 的「3.35.8-ohos-1.0.1」是 CPF 自家编号;`.flutter-version`/srclib 只能写上游实存 tag(3.35.7,已验证 checkout 后 dart/gradle 全链路可构建)。

11. **审核流程要点(已落实)**:
    - commit 用完整 hash(不用 tag/branch);
    - MR 标题 "New app: DshAPP";描述必须用 **App inclusion 模板**(`.gitlab/merge_request_templates/App inclusion.md`,注意文件名小写 i)逐项打勾;
    - Binaries 路线三件套:app 级 `Binaries:` 模板(`%v`=versionName、`%c`=versionCode)+ `AllowedAPKSigningKeys:` + `VercodeOperation:`(10*%c+1/2/3);
    - Gradle ABI versionCode 片段已入 `android/app/build.gradle.kts`(release 签名由 `~/.gradle/init.d/auto-signing.gradle` 全局注入 globalRelease,不要在项目里再配一份打架);
    - Release 资产命名:`io.github.iptton.dshapp_<versionCode>.apk`(v7a=11/arm64=12/x86_64=13),已上传 [GitHub Release v1.0.0](https://github.com/iptton-ai/DeepseekHarnessApp/releases/tag/v1.0.0)。

## 待办(恢复时按序)

1. **应用 rewritemeta 最后 4 个 hunk**(CI diff 已存分析):三个 Build 块的 `build:` 从列表式改为标量折行式,如
   ```yaml
       build: $$flutter$$/bin/flutter build apk --release --target-platform android-armeabi-v7a
         --split-per-abi
   ```
   (注意 `--split-per-abi` 续行 6 空格);同时 `AllowedAPKSigningKeys:` 保持**单行不折**(当前 HEAD 已是单行,勿动)。改完必须用 **fdroidserver master venv** 本地 rewritemeta 两次 cmp 稳定 + lint 干净,再 PUT。
2. **查 fdroid build 失败原因**:pipeline 2808908734 的 fdroid build job trace `==== detail begin ====` 段(本轮拉取时该段尚未定位,需整段读)。注意 binary: 存在时 CI 的 fdroid build 仍会真跑 prebuild/build 验证,所以配方必须真实可构建。
3. CI 全绿后回复审核者评论(说明 Binaries+AllowedAPKSigningKeys 按 feedback 落实、签名钥备份提醒已知)。
4. 观察项:`.flutter-version`(3.35.7)与 `tool/fdroid_prepare.sh`(裸 pub get,非 enforce-lockfile)是否被审核者再challenge——every_door 先例与 CI 实际通过可作为依据。
5. 可选:docker buildserver 完整复现(规划标注可选)。

## 关键路径与工具速查

- 代办脚本(备用):`~/.dsh/gitlab_submit.py`(launch/login/whoami/fork/branch/file/mr 子命令;env `PLAY_CDP_PORT=19302`)
- 驱动库:skill `google-play-first-submit/scripts/pc.py` 的 Console 类(CDP 文本快照驱动);`play_login.py` 已改为 runpy 包装器,**不可 import**(会吃 argv)
- 自动化 Chrome:persistent profile `~/.dsh/browser-gitlab-profile`,CDP 端口 19302,GitLab 登录态已就位(cookie 从日常 Chrome 复制成功;GitLab 无 Google DBSC 绑定问题)
- 本地校验:`/tmp/fdroid-master-venv`(fdroidserver master,CI 同源)+ `/tmp/fd-repo`(metadata 单文件工作目录)
- MR 相关:上游项目 id 36528;fork `iptton/fdroiddata`;分支 `add-io.github.iptton.dshapp`
- 签名:keystore `~/.dsh/keystores/dshapp-release.jks`(**已弃用**,实际用全局 googleplay 钥)——保留但注意别混;实际指纹 `2b5e973a...f33351` 见上方 AllowedAPKSigningKeys

## 历史提交链(供回溯)

main:a581573(脚本)→ 2303535(TargetPlatform 兼容)→ edc1352(ABI versionCode)→ c7741a4(版本指引)→(本文件)
gateway 子模块:b72084d;tag v1.0.0 → edc1352(注意:c7741a4 之后未再移 tag,文档差异不影响构建)
