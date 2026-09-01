#!/usr/bin/env bash
# F-Droid 构建预备:剥离 mobile_scanner(其 Android 端拉 MLKit 闭源二进制,
# F-Droid 主仓库无过审先例 —— fdroiddata 检索 2026-09-01,收录应用均此法剥离,
# 如 info.zverev.ilya.every_door)。仅 fdroid buildserver 的 prebuild 调用,
# 日常开发/其他渠道构建绝不运行(运行后工作区处于 fdroid 降级态,须 git 复原)。
#
# 做三件事:
#   ① pubspec.yaml 摘除 mobile_scanner 依赖行;
#   ② 扫码页整文件替换为 fdroid 变体(相机扫描降级剪贴板粘贴;
#      配对页「手动配对」表单不受影响);
#   ③ flutter pub get 重解析(lock 与摘行后的 pubspec 已失配,
#      故此处不用 --enforce-lockfile;flutter SDK 版本由 .flutter-version
#      在 srclib checkout 环节钉死,锁文件护栏由「发版 tag + 本脚本入库
#      可审计」替代)。
# 完成后由 metadata yml 的 scandelete 清走 .pub-cache。
set -euo pipefail
cd "$(dirname "$0")/.."

sed -i.bak '/^  mobile_scanner:/d' pubspec.yaml
rm -f pubspec.yaml.bak
mv lib/ui/qr_scan_page.fdroid.dart lib/ui/qr_scan_page.dart

flutter pub get

if grep -q '^  mobile_scanner:' pubspec.lock; then
  echo "[fdroid_prepare] mobile_scanner 仍残留在 pubspec.lock,中止" >&2
  exit 1
fi
echo "[fdroid_prepare] mobile_scanner 已剥离(fdroid 构建态)。"
