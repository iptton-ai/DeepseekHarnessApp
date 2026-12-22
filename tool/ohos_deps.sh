#!/usr/bin/env bash
# OHOS 依赖切换：通过仓库根 pubspec_overrides.yaml（gitignored）的存在与否，
# 决定 OHOS fork 依赖五件套（mobile_scanner/url_launcher/image_picker/
# flutter_webrtc/path_provider）走 pub.dev 原版（默认，Android/iOS/桌面）还是
# gitcode OHOS fork（mobile_scanner 为 vendored path 副本）。
#
# 实现已收敛到 tool/ohos_lib.sh（on/off 幂等 + 快照防污染）。
# 用法：
#   ./tool/ohos_deps.sh on      # OHOS 构建前启用：cp 模板 → flutter pub get
#   ./tool/ohos_deps.sh off     # 构建后还原：删文件 → 按快照复原 lock
#   ./tool/ohos_deps.sh status  # 查看当前模式
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=tool/ohos_lib.sh
source "$SCRIPT_DIR/ohos_lib.sh"

case "${1:-status}" in
  on)
    ohos_require_flutter
    ohos_enable
    ;;
  off)
    ohos_require_flutter
    ohos_disable
    ;;
  status)
    cd "$OHOS_ROOT" || ohos_die "无法进入仓库根"
    ohos_mode_status
    ;;
  *)
    echo "用法: $0 on|off|status" >&2
    exit 2
    ;;
esac
