#!/usr/bin/env bash
# OHOS 依赖切换:通过仓库根 pubspec_overrides.yaml(gitignored)的存在与否,
# 决定 OHOS fork 依赖五件套(mobile_scanner/url_launcher/image_picker/
# flutter_webrtc/path_provider)走 pub.dev 原版(默认,Android/iOS/桌面)还是
# gitcode OHOS fork。fork 项的 android Kotlin 源编译必炸(mobile_scanner 实锤),
# 故不能用 pubspec.yaml 常驻 override(F-Droid 上架另要求默认态 lock 零 git 源)。
# 用法:
#   ./tool/ohos_deps.sh on      # OHOS 构建前启用:cp 模板 → flutter pub get
#   ./tool/ohos_deps.sh off     # 构建后还原:删文件 → flutter pub get
#   ./tool/ohos_deps.sh status  # 查看当前模式
set -euo pipefail
cd "$(dirname "$0")/.."

OVERRIDES=pubspec_overrides.yaml
TEMPLATE=tool/pubspec_overrides.ohos.yaml

case "${1:-status}" in
  on)
    cp "$TEMPLATE" "$OVERRIDES"
    flutter pub get
    echo "[ohos_deps] OHOS 模式已启用(${OVERRIDES} 已生成,勿提交)。"
    echo "[ohos_deps] 构建完成后记得还原:./tool/ohos_deps.sh off"
    ;;
  off)
    rm -f "$OVERRIDES"
    flutter pub get
    echo "[ohos_deps] 已还原默认依赖(fork 项=pub.dev 原版)。"
    echo "[ohos_deps] 若 git status 显示 pubspec.lock 有残留改动,请复查后再提交。"
    ;;
  status)
    if [[ -f "$OVERRIDES" ]]; then
      echo "OHOS 模式:开启(fork 项=gitcode 源;Android/iOS 构建会炸)"
    else
      echo "OHOS 模式:关闭(fork 项=pub.dev 原版,适用 Android/iOS/桌面)"
    fi
    ;;
  *)
    echo "用法: $0 on|off|status" >&2
    exit 2
    ;;
esac
