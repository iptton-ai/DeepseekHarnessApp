#!/usr/bin/env bash
# OHOS 构建一键包装:on → flutter build hap → off。
# 消灭双向「忘记」坑:忘 on → hap 里扫码静默死(pub.dev 原版无 ohos 实现);
# 忘 off → 下次 Android 构建栽在 fork 的 Kotlin 源。构建失败(trap)也会还原。
# 参数原样透传给 flutter build hap(--debug/--release/--flavor 等,不解析);
# 不带参数时用 flutter 自身默认(release)。
# 用法: ./tool/build_ohos.sh [--release]
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ -z "${DEVECO_SDK_HOME:-}" ]]; then
  export DEVECO_SDK_HOME=/Applications/DevEco-Studio.app/Contents/sdk
fi
if [[ ! -d "$DEVECO_SDK_HOME" ]]; then
  echo "[build_ohos] DEVECO_SDK_HOME 不存在: $DEVECO_SDK_HOME(DevEco 装在别处请显式传入)" >&2
  exit 1
fi

# trap 必须先于 on 注册:若 on(内含 flutter pub get)失败,set -e 直接退出,
# 后注册的 trap 挂不上 → pubspec_overrides.yaml 残留(2026-09-01 实踩)。
trap './tool/ohos_deps.sh off' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

./tool/ohos_deps.sh on

# 防静默坏包:OHOS 依赖五件套必须已解析到 fork 源。模板被改坏/解析异常时在
# 这里炸出来,而不是装到手机上才发现对应功能静默死(fork 缺位构建不报错,
# 7a96a5c 只加了 flutter_webrtc override 未同步此断言 —— 2026-08-29 审计补;
# path_provider 2026-09-01 从 pubspec.yaml 常驻 override 移入同机制,第五件入列)。
for pkg in url_launcher image_picker flutter_webrtc path_provider; do
  if ! grep -A8 "^  ${pkg}:" pubspec.lock | grep -q 'source: git'; then
    echo "[build_ohos] pubspec.lock 里 ${pkg} 未解析到 git 源,中止" >&2
    exit 1
  fi
done
# mobile_scanner 例外(2026-09-09 起):解析到 vendored path 源
# (third_party/mobile_scanner_ohos = gitcode fork 7.1.4 + 本地补丁,见
# 其 PATCHES.md)。path 源目录缺位 = 同样是静默死,这里一并断言。
if ! grep -A8 "^  mobile_scanner:" pubspec.lock | grep -q 'source: path'; then
  echo "[build_ohos] pubspec.lock 里 mobile_scanner 未解析到 vendored path 源,中止" >&2
  exit 1
fi
if [[ ! -f third_party/mobile_scanner_ohos/ohos/src/main/ets/MobileScannerPlugin.ets ]]; then
  echo "[build_ohos] vendored mobile_scanner 缺少 ArkTS 实现,中止" >&2
  exit 1
fi

flutter build hap "$@"
