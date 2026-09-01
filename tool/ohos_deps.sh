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
# on 前的默认态 lock 快照(gitignored):on 态 pub get 会把五件套条目改写成
# git 源,off 若直接重解析,hosted 条目已不在 lock 里 → 全量重解,会漂到
# pub.dev 新版本(2026-09-01 实锤:flutter_webrtc 1.6.0 → 1.6.0+hotfix.1、
# js 0.7.2 → 0.6.7)。off 恢复快照 = 默认态 lock 逐字节稳定(提交零噪音)。
LOCK_SNAPSHOT=.pubspec.lock.pre-ohos

case "${1:-status}" in
  on)
    cp "$TEMPLATE" "$OVERRIDES"
    cp pubspec.lock "$LOCK_SNAPSHOT"
    flutter pub get
    echo "[ohos_deps] OHOS 模式已启用(${OVERRIDES} 已生成,勿提交)。"
    echo "[ohos_deps] 构建完成后记得还原:./tool/ohos_deps.sh off"
    ;;
  off)
    rm -f "$OVERRIDES"
    if [[ -f "$LOCK_SNAPSHOT" ]]; then
      mv "$LOCK_SNAPSHOT" pubspec.lock
      flutter pub get --enforce-lockfile
    else
      flutter pub get
    fi
    echo "[ohos_deps] 已还原默认依赖(fork 项=pub.dev 原版,lock 按快照复原)。"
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
