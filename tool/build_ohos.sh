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

./tool/ohos_deps.sh on
trap './tool/ohos_deps.sh off' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# 防静默坏包:mobile_scanner 必须已解析到 git 源(gitcode fork),
# 模板被改坏/解析异常时在这里炸出来,而不是装到手机上才发现扫码死了。
if ! grep -A8 '^  mobile_scanner:' pubspec.lock | grep -q 'source: git'; then
  echo "[build_ohos] pubspec.lock 里 mobile_scanner 未解析到 git 源,中止" >&2
  exit 1
fi

flutter build hap "$@"
