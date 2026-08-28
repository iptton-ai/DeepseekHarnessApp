#!/usr/bin/env bash
# OHOS 运行一键包装:on → flutter run → off(run 结束/Ctrl+C 都会还原依赖)。
# 参数原样透传给 flutter run(--debug/--release/-d <设备id> 等,不解析);
# 多设备时用 hdc list targets 查 id 后透传 -d。
# 用法: ./tool/run_ohos.sh [-d <设备id>]
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ -z "${DEVECO_SDK_HOME:-}" ]]; then
  export DEVECO_SDK_HOME=/Applications/DevEco-Studio.app/Contents/sdk
fi
if [[ ! -d "$DEVECO_SDK_HOME" ]]; then
  echo "[run_ohos] DEVECO_SDK_HOME 不存在: $DEVECO_SDK_HOME(DevEco 装在别处请显式传入)" >&2
  exit 1
fi

./tool/ohos_deps.sh on
trap './tool/ohos_deps.sh off' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

if ! grep -A8 '^  mobile_scanner:' pubspec.lock | grep -q 'source: git'; then
  echo "[run_ohos] pubspec.lock 里 mobile_scanner 未解析到 git 源,中止" >&2
  exit 1
fi

flutter run "$@"
