#!/usr/bin/env bash
# =============================================================================
# tool/release_ohos.sh — OHOS release .app 构建 / 校验 / 归档 / AGC 上传
#
# 背景：flutter build hap 默认产品 default 绑 debug 签名（实测包内 Profile
# app-identifier 指向另一个 AGC app）。发布必须走 --flavor release，让
# build-profile.json5 的 release 产品命中 release 签名（appId=本应用）。
#
# 用法：
#   ./tool/release_ohos.sh build   [--build-name X.Y.Z] [--build-number N] [--no-archive]
#   ./tool/release_ohos.sh verify  [--app PATH]
#   ./tool/release_ohos.sh status                       # AGC 线上状态（只读）
#   ./tool/release_ohos.sh upload  [--app PATH] [--features TEXT] [--features-file PATH] [--media] [--submit]
#   ./tool/release_ohos.sh publish [--features ...] [--submit] [--media]   # build → upload
#   ./tool/release_ohos.sh submit  [--wait N]           # 单独提审（默认等 90s）
#
# 版本号事实源：pubspec.yaml 的 version: X.Y.Z+N。flutter 会把它写进
# ohos/local.properties，hvigor 再从那里注入包内版本；AppScope/app.json5
# 源文件不会被回写（别再对着它核对版本）。
# =============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=tool/ohos_lib.sh
source "$SCRIPT_DIR/ohos_lib.sh"

PY_TOOL="$OHOS_ROOT/tool/agc_publish.py"

usage() {
  sed -n '2,25p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

need_py_tool() {
  [[ -f "$PY_TOOL" ]] || ohos_die "缺少 ${PY_TOOL}（AGC 发布工具）"
}

# ---------------------------------------------------------------------------
# build
# ---------------------------------------------------------------------------
release_build() {
  local build_name="" build_number="" archive=1
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --build-name) build_name="${2:?}"; shift 2 ;;
      --build-number) build_number="${2:?}"; shift 2 ;;
      --no-archive) archive=0; shift ;;
      *) ohos_die "build 未知参数: $1" ;;
    esac
  done

  ohos_init
  ohos_require_release_signing

  local vname vcode
  read -r vname vcode <<< "$(ohos_app_version)"
  [[ -n "$build_name" ]] && vname="$build_name"
  [[ -n "$build_number" ]] && vcode="$build_number"

  local log_dir="$OHOS_ROOT/build/ohos/logs"
  mkdir -p "$log_dir"
  local log_file="$log_dir/release-${vname}-${vcode}-$(date +%Y%m%d-%H%M%S).log"

  ohos_sync_app_json "$vname" "$vcode"
  ohos_log "构建 release .app：version=${vname}+${vcode}, flavor=release"
  ohos_log "完整日志: $log_file"

  ohos_trap_restore
  ohos_enable

  local -a args=(build app --release --flavor release)
  [[ -n "$build_name" ]] && args+=(--build-name "$build_name")
  [[ -n "$build_number" ]] && args+=(--build-number "$build_number")
  flutter "${args[@]}" 2>&1 | tee "$log_file"

  local app="$OHOS_ROOT/$OHOS_APP_PATH"
  [[ -f "$app" ]] || ohos_die "构建结束但产物不存在: ${app}（检查 hvigor 输出）"

  ohos_assert_local_properties_version "$vname" "$vcode"
  ohos_verify_app "$app" "$vname" "$vcode"

  if [[ "$archive" == "1" ]]; then
    ohos_archive_app "$app" "$vname" "$vcode" "$log_file"
  fi

  ohos_log "完成。上传：./tool/release_ohos.sh upload --app \"$app\""
}

# ---------------------------------------------------------------------------
# verify
# ---------------------------------------------------------------------------
release_verify() {
  local app=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --app) app="${2:?}"; shift 2 ;;
      *) ohos_die "verify 未知参数: $1" ;;
    esac
  done

  cd "$OHOS_ROOT" || ohos_die "无法进入仓库根"
  if [[ -z "$app" ]]; then
    app="$OHOS_ROOT/$OHOS_APP_PATH"
    if [[ ! -f "$app" ]]; then
      app="$(ohos_latest_artifact)" || ohos_die "没有可校验产物（先跑 build）"
    fi
  fi
  local vname vcode
  read -r vname vcode <<< "$(ohos_app_version)"
  ohos_require_deveco
  ohos_verify_app "$app" "$vname" "$vcode"
}

# ---------------------------------------------------------------------------
# upload / submit / status
# ---------------------------------------------------------------------------
release_upload() {
  local app="" features="" features_file="" media=0 submit=0 wait=90
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --app) app="${2:?}"; shift 2 ;;
      --features) features="${2:?}"; shift 2 ;;
      --features-file) features_file="${2:?}"; shift 2 ;;
      --media) media=1; shift ;;
      --submit) submit=1; shift ;;
      --wait) wait="${2:?}"; shift 2 ;;
      *) ohos_die "upload 未知参数: $1" ;;
    esac
  done

  need_py_tool
  cd "$OHOS_ROOT" || ohos_die "无法进入仓库根"

  if [[ -z "$app" ]]; then
    app="$OHOS_ROOT/$OHOS_APP_PATH"
    [[ -f "$app" ]] || app="$(ohos_latest_artifact)" || ohos_die "没有可上传产物（先跑 build）"
  fi
  [[ -f "$app" ]] || ohos_die "产物不存在: $app"

  ohos_log "上传: $app"
  python3 "$PY_TOOL" upload --app "$app"

  if [[ "$media" == "1" ]]; then
    ohos_log "上传商店素材（icon + 截图）"
    python3 "$PY_TOOL" media
  fi

  if [[ -n "$features_file" ]]; then
    ohos_log "写入新版本特性（${features_file}）"
    python3 "$PY_TOOL" lang-info --features-file "$features_file"
  elif [[ -n "$features" ]]; then
    ohos_log "写入新版本特性"
    python3 "$PY_TOOL" lang-info --features "$features"
  fi

  if [[ "$submit" == "1" ]]; then
    ohos_log "提交审核（等待服务端处理包）"
    python3 "$PY_TOOL" submit --wait "$wait"
  fi
}

release_status() {
  need_py_tool
  cd "$OHOS_ROOT" || ohos_die "无法进入仓库根"
  python3 "$PY_TOOL" status
}

release_submit() {
  local wait=90
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --wait) wait="${2:?}"; shift 2 ;;
      *) ohos_die "submit 未知参数: $1" ;;
    esac
  done
  need_py_tool
  cd "$OHOS_ROOT" || ohos_die "无法进入仓库根"
  python3 "$PY_TOOL" submit --wait "$wait"
}

# ---------------------------------------------------------------------------
# dispatch
# ---------------------------------------------------------------------------
cmd="${1:-build}"
[[ $# -gt 0 ]] && shift

case "$cmd" in
  build)   release_build "$@" ;;
  verify)  release_verify "$@" ;;
  status)  release_status "$@" ;;
  upload)  release_upload "$@" ;;
  submit)  release_submit "$@" ;;
  publish)
    release_build
    release_upload "$@"
    ;;
  -h|--help|help) usage ;;
  *) ohos_die "未知子命令: ${cmd}（build|verify|status|upload|submit|publish）" ;;
esac
