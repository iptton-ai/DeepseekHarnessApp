#!/usr/bin/env bash
# OHOS 运行一键包装：on → flutter run → off（run 结束/Ctrl+C 都会还原依赖）。
# 参数原样透传给 flutter run（--debug/--release/-d <设备id> 等，不解析）；
# 多设备时用 hdc list targets 查 id 后透传 -d。
# 用法: ./tool/run_ohos.sh [-d <设备id>]
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=tool/ohos_lib.sh
source "$SCRIPT_DIR/ohos_lib.sh"

ohos_init
ohos_trap_restore
ohos_enable

flutter run "$@"
