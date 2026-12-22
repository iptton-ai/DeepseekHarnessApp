#!/usr/bin/env bash
# OHOS HAP 构建一键包装：on → flutter build hap → off。
# 消灭双向「忘记」坑：忘 on → hap 里扫码静默死（pub.dev 原版无 OHOS 实现）；
# 忘 off → 下次 Android 构建栽在 fork 的 Kotlin 源。构建失败/中断也会还原。
#
# 参数原样透传给 flutter build hap（--debug/--release/-d 等，不解析）；
# 不带参数时用 flutter 自身默认（release）。
# 发布用的签名 .app（--flavor release）走 ./tool/release_ohos.sh。
# 用法: ./tool/build_ohos.sh [--release]
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=tool/ohos_lib.sh
source "$SCRIPT_DIR/ohos_lib.sh"

ohos_init
ohos_trap_restore
ohos_enable

flutter build hap "$@"
