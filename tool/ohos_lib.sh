#!/usr/bin/env bash
# =============================================================================
# tool/ohos_lib.sh — OHOS 构建/发布共享库（被 tool/*.sh source，不直接执行）
#
# 收敛三类重复逻辑（此前 build_ohos.sh / run_ohos.sh / ohos_deps.sh 三份拷贝）：
#   1) 环境探测：flutter（~/.flutter_env）与 DEVECO_SDK_HOME
#   2) OHOS 依赖开关：pubspec_overrides.yaml + lock 快照的 on/off 与退出还原
#   3) 发布前/后的硬校验：签名材料、Profile 身份、包内版本/资产/signature
#
# 调用方约定：自行 set -euo pipefail；本文件只定义常量与函数。
# =============================================================================

OHOS_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OHOS_OVERRIDES="$OHOS_ROOT/pubspec_overrides.yaml"
OHOS_OVERRIDES_TEMPLATE="$OHOS_ROOT/tool/pubspec_overrides.ohos.yaml"
OHOS_LOCK="$OHOS_ROOT/pubspec.lock"
OHOS_LOCK_SNAPSHOT="$OHOS_ROOT/.pubspec.lock.pre-ohos"
OHOS_BUILD_PROFILE="$OHOS_ROOT/ohos/build-profile.json5"
OHOS_LOCAL_PROPERTIES="$OHOS_ROOT/ohos/local.properties"

# 常量：AGC 应用身份（硬编码防多 app 串用；与 app-release skill 的「App ID 不进 ENV」一致）
OHOS_AGC_APP_ID="6917613824196849998"
OHOS_APP_BUNDLE="io.github.iptton.dshapp"
OHOS_RELEASE_PRODUCT="release"
OHOS_APP_PATH="build/ohos/app/ohos-release-signed.app"
OHOS_OUT_DIR="$OHOS_ROOT/out/ohos"

# OHOS 下四件套走 gitcode fork；mobile_scanner 走 vendored path（见 AGENTS.md）
OHOS_FORK_GIT_PKGS="url_launcher image_picker flutter_webrtc path_provider"
OHOS_VENDORED_ETS="$OHOS_ROOT/third_party/mobile_scanner_ohos/ohos/src/main/ets/MobileScannerPlugin.ets"

ohos_log() { printf '[ohos] %s\n' "$*" >&2; }
ohos_warn() { printf '[ohos] WARN: %s\n' "$*" >&2; }
ohos_die() { printf '[ohos] ERROR: %s\n' "$*" >&2; exit 1; }

# --- 环境 -------------------------------------------------------------------

ohos_require_flutter() {
  if ! command -v flutter >/dev/null 2>&1; then
    if [[ -f "$HOME/.flutter_env" ]]; then
      # shellcheck disable=SC1090
      source "$HOME/.flutter_env"
    fi
  fi
  command -v flutter >/dev/null 2>&1 \
    || ohos_die "找不到 flutter：请先 source ~/.flutter_env，或把 flutter 加入 PATH"
}

ohos_require_deveco() {
  if [[ -z "${DEVECO_SDK_HOME:-}" ]]; then
    local candidate="/Applications/DevEco-Studio.app/Contents/sdk"
    [[ -d "$candidate" ]] || ohos_die "DEVECO_SDK_HOME 未设置，且默认路径不存在: ${candidate}（DevEco 装在别处请显式传入）"
    export DEVECO_SDK_HOME="$candidate"
  fi
  [[ -d "${DEVECO_SDK_HOME}" ]] || ohos_die "DEVECO_SDK_HOME 不存在: $DEVECO_SDK_HOME"
}

ohos_init() {
  cd "$OHOS_ROOT" || ohos_die "无法进入仓库根: $OHOS_ROOT"
  ohos_require_flutter
  ohos_require_deveco
}

ohos_signing_tool_jar() {
  [[ -n "${DEVECO_SDK_HOME:-}" && -d "${DEVECO_SDK_HOME}" ]] || return 1
  local jar
  jar="$(find "${DEVECO_SDK_HOME}" -name 'hap-sign-tool.jar' -print -quit 2>/dev/null || true)"
  [[ -n "$jar" && -f "$jar" ]] || return 1
  printf '%s\n' "$jar"
}

# --- 版本 -------------------------------------------------------------------

# 从 pubspec.yaml 读 version: X.Y.Z+N → 输出 "X.Y.Z N"（校验格式）
ohos_app_version() {
  local raw
  raw="$(awk '/^version:[[:space:]]*/{print $2; exit}' "$OHOS_ROOT/pubspec.yaml")"
  [[ "$raw" =~ ^[0-9]+\.[0-9]+\.[0-9]+\+[0-9]+$ ]] \
    || ohos_die "pubspec.yaml 的 version 必须是 X.Y.Z+N 形态（当前: '$raw'）"
  printf '%s %s\n' "${raw%+*}" "${raw#*+}"
}

# 构建后 flutter 会把版本写进 ohos/local.properties，hvigor 再从那里注入包内版本
# （app.json5 源文件不会被回写 —— 见 docs/OHOS-RELEASE.md「版本号事实源」）。
ohos_assert_local_properties_version() {
  local want_name="$1" want_code="$2"
  [[ -f "$OHOS_LOCAL_PROPERTIES" ]] || ohos_die "缺少 $OHOS_LOCAL_PROPERTIES"
  local got_name got_code
  got_name="$(awk -F= '/^flutter\.versionName=/{print $2; exit}' "$OHOS_LOCAL_PROPERTIES" | tr -d '\r')"
  got_code="$(awk -F= '/^flutter\.versionCode=/{print $2; exit}' "$OHOS_LOCAL_PROPERTIES" | tr -d '\r')"
  [[ "$got_name" == "$want_name" && "$got_code" == "$want_code" ]] \
    || ohos_die "ohos/local.properties 版本与 pubspec 不一致：期望 ${want_name}+${want_code}，实际 ${got_name:-?}+${got_code:-?}"
}

# AppScope/app.json5 是「镜像」而非版本源（真正的包内版本由 hvigor 插件从
# ohos/local.properties 注入）。这里在发布构建前把镜像同步成 pubspec 版本，
# 避免 DevEco GUI 构建/人工核对时看到模板默认值（1000000 / 1.0.0）。
ohos_sync_app_json() {
  local app_json="$OHOS_ROOT/ohos/AppScope/app.json5"
  [[ -f "$app_json" ]] || return 0
  python3 - "$app_json" "$1" "$2" <<'PY'
import re, sys
path, name, code = sys.argv[1], sys.argv[2], sys.argv[3]
with open(path, encoding="utf-8") as handle:
    before = handle.read()
after = re.sub(r'("versionCode"\s*:\s*)\d+', lambda m: m.group(1) + code, before, count=1)
after = re.sub(r'("versionName"\s*:\s*)"[^"]*"', lambda m: m.group(1) + '"' + name + '"', after, count=1)
if after != before:
    with open(path, "w", encoding="utf-8") as handle:
        handle.write(after)
    print("[ohos] 已同步 AppScope/app.json5 版本为 {} + {}".format(name, code))
PY
}

# --- OHOS 依赖开关 -----------------------------------------------------------

# 读取 pubspec.lock 中某包的 source（hosted/git/path）
ohos_lock_source() {
  local pkg="$1"
  awk -v pkg="$pkg" '
    $0 ~ "^  " pkg ":" { found = 1; next }
    found && /^  [^ ]/ { exit }
    found && /^    source:/ { print $2; exit }
  ' "$OHOS_LOCK"
}

ohos_is_default_lock() {
  local pkg src
  for pkg in $OHOS_FORK_GIT_PKGS mobile_scanner; do
    src="$(ohos_lock_source "$pkg")"
    [[ "$src" == "hosted" ]] || return 1
  done
  return 0
}

ohos_assert_default_lock() {
  local pkg src
  for pkg in $OHOS_FORK_GIT_PKGS mobile_scanner; do
    src="$(ohos_lock_source "$pkg")"
    [[ -n "$src" ]] || ohos_die "pubspec.lock 缺少 $pkg 条目"
    [[ "$src" == "hosted" ]] || ohos_die "默认态 $pkg 应解析到 hosted，实际 '$src'（先 ./tool/ohos_deps.sh off，或 git checkout pubspec.lock && flutter pub get）"
  done
}

ohos_assert_fork_lock() {
  local pkg src
  for pkg in $OHOS_FORK_GIT_PKGS; do
    src="$(ohos_lock_source "$pkg")"
    [[ "$src" == "git" ]] || ohos_die "OHOS 模式 $pkg 未解析到 git 源（实际 '${src:-missing}'），构建会得到无 OHOS 实现的坏包"
  done
  src="$(ohos_lock_source mobile_scanner)"
  [[ "$src" == "path" ]] || ohos_die "OHOS 模式 mobile_scanner 未解析到 vendored path 源（实际 '${src:-missing}'）"
  [[ -f "$OHOS_VENDORED_ETS" ]] \
    || ohos_die "vendored mobile_scanner 缺少 ArkTS 实现: $OHOS_VENDORED_ETS"
}

ohos_mode_status() {
  local mode snapshot pkg
  if [[ -f "$OHOS_OVERRIDES" ]]; then
    mode="开启（fork 项=gitcode 源；Android/iOS 构建会炸）"
  else
    mode="关闭（fork 项=pub.dev 原版，适用 Android/iOS/桌面）"
  fi
  if [[ -f "$OHOS_LOCK_SNAPSHOT" ]]; then snapshot="有（off 时用于逐字节复原）"; else snapshot="无"; fi
  printf 'OHOS 模式: %s\n' "$mode"
  printf '默认态 lock 快照: %s\n' "$snapshot"
  for pkg in $OHOS_FORK_GIT_PKGS mobile_scanner; do
    printf '  %-16s %s\n' "$pkg" "$(ohos_lock_source "$pkg" 2>/dev/null || echo missing)"
  done
}

# 开启 OHOS 依赖模式（幂等）：
# - 已有快照时绝不重拍：否则会把 fork 态 lock 存成「默认态」，off 还原后仍带 git 源
# - 首次开启前断言当前 lock 确实是默认态，避免污染快照
ohos_enable() {
  ohos_require_flutter
  cd "$OHOS_ROOT" || ohos_die "无法进入仓库根"
  [[ -f "$OHOS_OVERRIDES_TEMPLATE" ]] || ohos_die "缺少 OHOS 依赖模板: $OHOS_OVERRIDES_TEMPLATE"

  if [[ -f "$OHOS_OVERRIDES" ]]; then
    [[ -f "$OHOS_LOCK_SNAPSHOT" ]] || ohos_die "检测到 pubspec_overrides.yaml 残留，但缺少默认态 lock 快照（上次 on 被强杀）。先恢复默认态：rm -f pubspec_overrides.yaml && git checkout pubspec.lock && flutter pub get"
    ohos_log "OHOS 模式已在开启状态：复用既有 lock 快照（不会用 fork 锁覆盖）"
  else
    ohos_assert_default_lock
    cp -p "$OHOS_LOCK" "$OHOS_LOCK_SNAPSHOT"
    ohos_log "已保存默认态 lock 快照: .pubspec.lock.pre-ohos"
  fi

  cp "$OHOS_OVERRIDES_TEMPLATE" "$OHOS_OVERRIDES"
  flutter pub get
  ohos_assert_fork_lock
  ohos_log "OHOS 模式已启用（pubspec_overrides.yaml 已生成，勿提交）；退出时自动还原"
}

ohos_disable() {
  ohos_require_flutter
  cd "$OHOS_ROOT" || ohos_die "无法进入仓库根"

  if [[ ! -f "$OHOS_OVERRIDES" && ! -f "$OHOS_LOCK_SNAPSHOT" ]] && ohos_is_default_lock; then
    ohos_log "已是默认依赖态，无需还原"
    return 0
  fi

  rm -f "$OHOS_OVERRIDES"
  if [[ -f "$OHOS_LOCK_SNAPSHOT" ]]; then
    mv "$OHOS_LOCK_SNAPSHOT" "$OHOS_LOCK"
    flutter pub get --enforce-lockfile
  else
    ohos_warn "缺少默认态 lock 快照，直接 flutter pub get 重解析（lock 可能漂移）"
    flutter pub get
  fi
  ohos_assert_default_lock
  ohos_log "已还原默认依赖（fork 项=pub.dev 原版，lock 按快照复原）"
}

# 注册退出还原钩子：成功/失败/Ctrl+C 都会 off（先于 enable 调用）
ohos_trap_restore() {
  trap 'rc=$?; ohos_disable >/dev/null 2>&1 || ohos_warn "自动还原 OHOS 依赖失败，请手动执行 ./tool/ohos_deps.sh off"; exit $rc' EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM
}

# --- 发布签名校验 ------------------------------------------------------------

# 校验 build-profile.json5 的 release 产品签名材料：文件存在、Profile 身份=本 app、
# type=release、未过期；证书未过期。全部通过才允许出 release 包。
ohos_require_release_signing() {
  [[ -f "$OHOS_BUILD_PROFILE" ]] || ohos_die "缺少 ohos/build-profile.json5（gitignored，需 DevEco 生成或手动配置 release 签名）"
  OHOS_ROOT="$OHOS_ROOT" python3 - "$OHOS_BUILD_PROFILE" "$OHOS_AGC_APP_ID" "$OHOS_APP_BUNDLE" <<'PY' || exit 1
import json, os, re, subprocess, sys, time

try:
    import json5
except ImportError:
    print("[ohos] ERROR: 缺少 Python 模块 json5（用于解析 ohos/build-profile.json5）；安装：python3 -m pip install json5", file=sys.stderr)
    sys.exit(1)

profile_file, want_appid, want_bundle = sys.argv[1], sys.argv[2], sys.argv[3]

def die(msg):
    print(f"[ohos] ERROR: {msg}", file=sys.stderr)
    sys.exit(1)

try:
    cfg = json5.load(open(profile_file, encoding="utf-8"))
except Exception as exc:
    die(f"解析 {profile_file} 失败: {exc}")

app = cfg.get("app") or {}
signs = {x.get("name"): x for x in (app.get("signingConfigs") or [])}
prods = {x.get("name"): x for x in (app.get("products") or [])}
prod = prods.get("release")
if not prod:
    die("build-profile.json5 缺少 products[name=release]（flutter build app --flavor release 需要它）")
sc_name = prod.get("signingConfig")
sc = signs.get(sc_name)
if not sc:
    die(f"products[release].signingConfig='{sc_name}' 在 signingConfigs 中不存在")
mat = sc.get("material") or {}
paths = {}
for key, label in (("profile", "Provisioning Profile(.p7b)"), ("certpath", "证书链(.cer)"), ("storeFile", "密钥库(.p12)")):
    raw = mat.get(key)
    if not raw:
        die(f"signingConfigs[{sc_name}].material 缺少 {key}（{label}）")
    path = os.path.expanduser(raw)
    if not os.path.isfile(path):
        die(f"{label} 不存在: {path}")
    paths[key] = path

try:
    asn = subprocess.run(["openssl", "asn1parse", "-inform", "DER", "-in", paths["profile"]],
                         capture_output=True, text=True, check=True).stdout
except Exception as exc:
    die(f"读取 Profile 失败（需要 openssl）: {exc}")

def grab(pat):
    m = re.search(pat, asn)
    return m.group(1) if m else None

ptype = grab(r'"type":"([^"]+)"')
appid = grab(r'"app-identifier":"([^"]+)"')
bundle = grab(r'"bundle-name":"([^"]+)"')
na_raw = grab(r'"not-after":(\d+)')
if ptype != "release":
    die(f"当前 Profile type='{ptype}'，不是 release（产物会不可发布）")
if appid != want_appid:
    die(f"Profile app-identifier='{appid}' 与 AGC 应用 {want_appid} 不一致（签名配错，上传会被拒）")
if bundle != want_bundle:
    die(f"Profile bundle-name='{bundle}' 与 {want_bundle} 不一致")
if not na_raw:
    die("Profile 缺少 validity.not-after")
na = int(na_raw)
days = (na - int(time.time())) // 86400
if days <= 0:
    die(f"Provisioning Profile 已过期（not-after={time.strftime('%Y-%m-%d', time.localtime(na))}）→ 去 AGC 重新生成 .p7b")
if days < 30:
    print(f"[ohos] WARN: Provisioning Profile 只剩 {days} 天（{time.strftime('%Y-%m-%d', time.localtime(na))}），尽快续期", file=sys.stderr)

enddate = None
for flag in (["-inform", "DER"], []):
    cert = subprocess.run(["openssl", "x509", *flag, "-in", paths["certpath"], "-noout", "-enddate"],
                          capture_output=True, text=True)
    if cert.returncode == 0:
        enddate = cert.stdout.strip()
        if subprocess.run(["openssl", "x509", *flag, "-in", paths["certpath"], "-noout", "-checkend", "0"],
                          capture_output=True).returncode != 0:
            die(f"证书已过期（{enddate}）")
        break
if enddate is None:
    die(f"无法读取证书链: {paths['certpath']}")

expire = time.strftime("%Y-%m-%d", time.localtime(na))
print(f"[ohos] 签名配置: product=release signingConfig={sc_name}", file=sys.stderr)
print(f"[ohos]   Profile: {paths['profile']}（type=release, appId={appid}, 有效至 {expire}，剩 {days} 天）", file=sys.stderr)
print(f"[ohos]   证书链: {paths['certpath']}（{enddate}）", file=sys.stderr)
print(f"[ohos]   密钥库: {paths['storeFile']}", file=sys.stderr)
PY
}

# --- 产物校验 ----------------------------------------------------------------

# 1) 包内元数据/资产（纯 Python，无需 SDK）
ohos_verify_app_contents() {
  local app="$1" want_name="$2" want_code="$3"
  [[ -f "$app" ]] || ohos_die "产物不存在: $app"
  OHOS_APP_BUNDLE="$OHOS_APP_BUNDLE" python3 - "$app" "$want_name" "$want_code" <<'PY'
import hashlib, io, json, os, sys, zipfile

app, want_name, want_code = sys.argv[1], sys.argv[2], sys.argv[3]
want_bundle = os.environ["OHOS_APP_BUNDLE"]

def die(msg):
    print(f"[ohos] ERROR: {msg}", file=sys.stderr)
    sys.exit(1)

size = os.path.getsize(app)
if size < 5 * 1024 * 1024:
    die(f".app 体积异常（{size} bytes），疑似空包/截断")
sha = hashlib.sha256(open(app, "rb").read()).hexdigest()

try:
    z = zipfile.ZipFile(app)
except zipfile.BadZipFile as exc:
    die(f"不是合法 zip(.app): {exc}")
names = z.namelist()
if "pack.info" not in names:
    die(".app 缺少 pack.info")
if "pac.json" not in names:
    print("[ohos] WARN: .app 缺少 pac.json（部分 DevEco 版本无此文件）", file=sys.stderr)
pack = json.loads(z.read("pack.info"))
papp = (pack.get("summary") or {}).get("app") or {}
pver = papp.get("version") or {}
pbundle = papp.get("bundleName")
pcode, pname = pver.get("code"), pver.get("name")

haps = [n for n in names if n.endswith(".hap")]
if len(haps) != 1:
    die(f".app 应恰含 1 个 .hap，实际 {haps}")
hap_name = haps[0]
hap_bytes = z.read(hap_name)
try:
    h = zipfile.ZipFile(io.BytesIO(hap_bytes))
except zipfile.BadZipFile as exc:
    die(f"内层 hap 损坏: {exc}")
hnames = h.namelist()
if "module.json" not in hnames:
    die(f"内层 {hap_name} 缺少 module.json")
module = json.loads(h.read("module.json"))
mapp = module.get("app") or {}

problems = []
if pbundle != want_bundle:
    problems.append(f"pack.info bundleName={pbundle} != {want_bundle}")
if mapp.get("bundleName") != want_bundle:
    problems.append(f"module.json bundleName={mapp.get('bundleName')} != {want_bundle}")
if pcode != int(want_code):
    problems.append(f"pack.info versionCode={pcode} != {want_code}")
if pname != want_name:
    problems.append(f"pack.info versionName={pname} != {want_name}")
if mapp.get("versionCode") != int(want_code):
    problems.append(f"module.json versionCode={mapp.get('versionCode')} != {want_code}")
if mapp.get("versionName") != want_name:
    problems.append(f"module.json versionName={mapp.get('versionName')} != {want_name}")
if mapp.get("buildMode") != "release":
    problems.append(f"module.json buildMode={mapp.get('buildMode')} != release")
if mapp.get("debug") is not False:
    problems.append(f"module.json debug={mapp.get('debug')} != false")
if problems:
    die("包内元数据校验失败:\n  - " + "\n  - ".join(problems))

required = [
    "libs/arm64-v8a/libapp.so",
    "libs/arm64-v8a/libflutter.so",
    "resources/rawfile/flutter_assets/AssetManifest.bin",
    "resources/rawfile/flutter_assets/fonts/MaterialIcons-Regular.otf",
    "resources/rawfile/flutter_assets/assets/singleman_icon_master.png",
]
missing = [p for p in required if p not in hnames]
if missing:
    die("内层 hap 缺少必需资产（OHOS 前缀是 resources/rawfile/flutter_assets/）:\n  - " + "\n  - ".join(missing))
if "resources/rawfile/flutter_assets/kernel_blob.bin" in hnames:
    die("内层 hap 含 kernel_blob.bin —— 这是 debug/JIT 包，不是 release AOT 包")

flutter_assets = [n for n in hnames if n.startswith("resources/rawfile/flutter_assets/")]
print(f"[ohos] 产物: {app}")
print(f"[ohos]   sha256={sha}")
print(f"[ohos]   体积={size/1048576:.1f} MiB（解压后 hap={len(hap_bytes)/1048576:.1f} MiB）")
print(f"[ohos]   版本={pname}+{pcode}  bundle={pbundle}  buildMode={mapp.get('buildMode')}")
print(f"[ohos]   内层={hap_name}  flutter_assets={len(flutter_assets)} 项  minAPI={mapp.get('minAPIVersion')}")
PY
}

# 2) 签名（hap-sign-tool verify-app；.app 直接验，取回 Profile 复核身份）
ohos_verify_app_signature() {
  local app="$1"
  local jar
  if ! jar="$(ohos_signing_tool_jar)"; then
    ohos_warn "找不到 hap-sign-tool.jar（DEVECO_SDK_HOME 未初始化?），跳过签名校验"
    return 0
  fi
  if ! command -v java >/dev/null 2>&1; then
    ohos_warn "找不到 java，跳过签名校验"
    return 0
  fi
  local tmp rc=0 text ptype appid bundle
  tmp="$(mktemp -d)"
  if ! java -jar "$jar" verify-app -inFile "$app" -outCertChain "$tmp/chain.cer" -outProfile "$tmp/profile.p7b" >"$tmp/verify.log" 2>&1; then
    ohos_warn "签名校验失败:"
    tail -8 "$tmp/verify.log" >&2
    rc=1
  else
    text="$(openssl asn1parse -inform DER -in "$tmp/profile.p7b" 2>/dev/null || true)"
    ptype="$(printf '%s' "$text" | grep -m1 -o '"type":"[^"]*"' | cut -d'"' -f4)"
    appid="$(printf '%s' "$text" | grep -m1 -o '"app-identifier":"[^"]*"' | cut -d'"' -f4)"
    bundle="$(printf '%s' "$text" | grep -m1 -o '"bundle-name":"[^"]*"' | cut -d'"' -f4)"
    if [[ "$ptype" != "release" ]]; then
      ohos_warn "包签名 Profile type='$ptype'，不是 release"; rc=1
    fi
    if [[ "$appid" != "$OHOS_AGC_APP_ID" ]]; then
      ohos_warn "包签名 Profile app-identifier='$appid' != AGC 应用 $OHOS_AGC_APP_ID"; rc=1
    fi
    if [[ "$bundle" != "$OHOS_APP_BUNDLE" ]]; then
      ohos_warn "包签名 Profile bundle-name='$bundle' != $OHOS_APP_BUNDLE"; rc=1
    fi
    [[ $rc -eq 0 ]] && ohos_log "签名校验通过（type=release, appId=${appid}, bundle=${bundle}）"
  fi
  rm -rf "$tmp"
  return $rc
}

ohos_verify_app() {
  local app="$1" want_name="$2" want_code="$3"
  ohos_verify_app_contents "$app" "$want_name" "$want_code"
  ohos_verify_app_signature "$app"
}

# --- 产物归档 ----------------------------------------------------------------

ohos_archive_app() {
  local app="$1" version_name="$2" version_code="$3" log_file="${4:-}"
  mkdir -p "$OHOS_OUT_DIR"
  local name="DshAPP-$version_name-$version_code-release.app"
  local dest="$OHOS_OUT_DIR/$name"
  cp -p "$app" "$dest"
  local sha size commit dirty
  sha="$(shasum -a 256 "$dest" | awk '{print $1}')"
  size="$(stat -f%z "$dest")"
  commit="$(git -C "$OHOS_ROOT" rev-parse --short HEAD 2>/dev/null || echo unknown)"
  if [[ -n "$(git -C "$OHOS_ROOT" status --porcelain 2>/dev/null | head -1)" ]]; then dirty=true; else dirty=false; fi
  OHOS_APP_BUNDLE="$OHOS_APP_BUNDLE" python3 - "$OHOS_OUT_DIR/latest.json" "$name" "$version_name" "$version_code" "$sha" "$size" "$commit" "$dirty" "$log_file" <<'PY'
import json, os, sys, time
out, name, vname, vcode, sha, size, commit, dirty, log = sys.argv[1:10]
data = {
    "app": name,
    "appId": "6917613824196849998",
    "bundleName": os.environ["OHOS_APP_BUNDLE"],
    "versionName": vname,
    "versionCode": int(vcode),
    "size": int(size),
    "sha256": sha,
    "builtAt": time.strftime("%Y-%m-%dT%H:%M:%S%z"),
    "gitCommit": commit,
    "gitDirty": dirty == "true",
    "buildLog": log or None,
}
json.dump(data, open(out, "w", encoding="utf-8"), ensure_ascii=False, indent=2)
print(f"[ohos] 已归档: {os.path.join(os.path.dirname(out), name)}")
print(f"[ohos]   sha256={sha}")
print(f"[ohos]   manifest={out}")
PY
}

# 解析最新归档（优先 latest.json，回落目录内最新 *-release.app）
ohos_latest_artifact() {
  if [[ -f "$OHOS_OUT_DIR/latest.json" ]]; then
    python3 - "$OHOS_OUT_DIR" <<'PY'
import json, os, sys
d = sys.argv[1]
m = json.load(open(os.path.join(d, "latest.json"), encoding="utf-8"))
print(os.path.join(d, m["app"]))
PY
    return 0
  fi
  local newest
  newest="$(ls -t "$OHOS_OUT_DIR"/*-release.app 2>/dev/null | head -1 || true)"
  [[ -n "$newest" ]] || return 1
  printf '%s\n' "$newest"
}
