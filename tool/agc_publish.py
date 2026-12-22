#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""AGC（华为 AppGallery Connect）鸿蒙 .app 发布工具 —— 纯 REST，替代已退役的 fastlane。

为什么存在
----------
本机 Ruby 4.0 升级后全局 gem 的原生扩展未重新编译（bigdecimal/json/racc
"Ignoring ... extensions are not built"），fastlane 启动即静默退出/输出被吞，
发布链不可用。本工具用 Python 3 标准库直接调 AGC Publishing REST API
（urllib / hashlib / zipfile），无第三方依赖、不走 ruby。

用法
----
  python3 tool/agc_publish.py status
  python3 tool/agc_publish.py upload [--app PATH] [--dry-run]
  python3 tool/agc_publish.py media [--lang zh-CN] [--phone-only] [--with-pc]
  python3 tool/agc_publish.py lang-info (--features TEXT | --features-file PATH)
                              [--langs zh-CN,en-US] [--app-name NAME]
  python3 tool/agc_publish.py submit [--wait 90]
  python3 tool/agc_publish.py release [--yes] [--submit] [--app PATH] [...]

典型发布顺序（有依赖，勿乱序）
------------------------------
  1. ./tool/release_ohos.sh                      # 构建签名 .app 并归档到 out/ohos/
  2. python3 tool/agc_publish.py upload          # 传包建草稿（releaseState 7/11）
  3. python3 tool/agc_publish.py media           # 图标 + 截图（必须在包之后，否则会静默落空）
  4. python3 tool/agc_publish.py lang-info --features-file <文案>
  5. python3 tool/agc_publish.py submit --wait 90  # 提审 → 复核 releaseState=12

凭证
----
  fastlane/huawei_api_client.json —— 软链到仓外统一凭证目录的 agc-apiclient-*.json
  （含 client_id / client_secret）。本工具只读取，绝不打印、绝不落盘；错误信息里也不含凭证内容。
    * token: POST {API}/api/oauth2/v1/token，JSON body 带 grant_type/client_id/client_secret
    * publish 系列 API 必须同时带 Header：Authorization: Bearer <token> 与 client_id: <ID>
      （client_id 放 query 会报 205524993 client token auth failed）

网络
----
  所有请求走 urllib.request.build_opener(ProxyHandler({})) 直连 —— 本机 shell 代理会掐华为 API。

退出码
------
  0 成功 / 1 失败（含 ret.code 非 0、HTTP 错误、预检不通过、上传后复核不通过）
"""

import argparse
import hashlib
import io
import json
import os
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
import zipfile

# ---------------------------------------------------------------------------
# 常量（集中在此，勿散落到函数里）
# ---------------------------------------------------------------------------
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

APP_ID = "6917613824196849998"              # AGC 鸿蒙应用 DSHApp（硬编码，勿用 ENV：同账号多 app 防串）
APP_NAME = "DSHApp"
BUNDLE_NAME = "io.github.iptton.dshapp"
RELEASE_TYPE = 1                            # 1 = 正式发布（AGC 鸿蒙口径）

API = "https://connect-api.cloud.huawei.com"

CREDENTIALS = os.path.join(ROOT, "fastlane", "huawei_api_client.json")
ARTIFACT_DIR = os.path.join(ROOT, "out", "ohos")            # release_ohos.sh 的归档目录
STORE_DIR = os.path.join(ROOT, "docs", "store")
ICON_PATH = os.path.join(STORE_DIR, "icon_216.png")
PHONE_SHOT_DIR = os.path.join(STORE_DIR, "marketing", "phone")
TABLET_SHOT_DIR = os.path.join(STORE_DIR, "marketing", "tablet")
DESKTOP_SHOT_DIR = os.path.join(STORE_DIR, "marketing", "desktop")   # 仅 --with-pc 时上传（deviceType 19）

DEVICE_PHONE = 4
DEVICE_TABLET = 5
DEVICE_PC = 19
DEVICE_NAMES = {4: "手机", 5: "平板", 19: "PC/2in1"}

# releaseState 枚举无官方文档且跨平台口径不一，以下为经验值（见 app-release skill 判例链）
RELEASE_STATE_TEXT = {
    0: "无草稿：应用在架，可传新包建草稿",
    1: "服务端编译包中：约 1~3 分钟后可提审",
    5: "在审",
    7: "草稿已传：可绑素材 / 改文案 / 提审",
    8: "审核未通过：已打回，可传新包",
    11: "撤审后草稿：可就地覆盖重传",
    12: "审核中",
}
DRAFT_STATES = (7, 11)          # 草稿态：可传包 / 绑素材 / 提审
BLOCKED_STATES = (5, 12)        # 在审 / 审核中：传包与素材都会被拒
SUBMIT_OK_STATES = (12, 5)      # 提审后复核：12=审核中（鸿蒙常态）；5=在审（兼容口径）

TOKEN_TIMEOUT = 30
API_TIMEOUT = 60
OBS_TIMEOUT = 600               # .app 包直传（40~100MB）
OBS_MEDIA_TIMEOUT = 300
VERIFY_TIMEOUT = 60             # 上传后复核 versionCode/releaseState 的等待上限
VERIFY_INTERVAL = 5
SUBMIT_BACKOFF = (90, 150)      # 撞 releaseState=1 的退避（各一次 → 共 3 次尝试）
SUBMIT_VERIFY_TIMEOUT = 90


# ---------------------------------------------------------------------------
# 错误类型
# ---------------------------------------------------------------------------
class AgcError(RuntimeError):
    """AGC 调用失败（ret.code 非 0 / 网络错误 / 预检不通过等）。"""


class AgcHttpError(AgcError):
    """HTTP 层失败（带状态码与截断响应体）。"""

    def __init__(self, status, what, body_text=""):
        self.status = status
        self.body = body_text or ""
        super().__init__(
            "{} 失败：HTTP {}；响应（截断）：{}".format(status, what, _truncate(self.body))
        )


# ---------------------------------------------------------------------------
# 基础工具
# ---------------------------------------------------------------------------
_OPENER = None
_CREDENTIALS_CACHE = None


def _opener():
    """直连 opener —— 绕开 shell 里配的 HTTP(S)_PROXY（会掐华为 API）。"""
    global _OPENER
    if _OPENER is None:
        _OPENER = urllib.request.build_opener(urllib.request.ProxyHandler({}))
    return _OPENER


def _truncate(text, limit=400):
    flat = " ".join((text or "").split())
    return flat if len(flat) <= limit else flat[:limit] + "…（截断）"


def _fmt_bytes(size):
    value = float(size)
    for unit in ("B", "KiB", "MiB", "GiB"):
        if value < 1024 or unit == "GiB":
            return "{:.1f} {}".format(value, unit) if unit != "B" else "{:.0f} B".format(value)
        value /= 1024.0
    return "{:.1f} GiB".format(value)


def _sha256(path):
    digest = hashlib.sha256()
    with open(path, "rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def _as_int(value):
    try:
        return int(value)
    except (TypeError, ValueError):
        return None


def _credentials():
    """读取凭证文件（只读；任何日志/异常都不包含 secret）。"""
    global _CREDENTIALS_CACHE
    if _CREDENTIALS_CACHE is None:
        if not os.path.isfile(CREDENTIALS):
            raise AgcError(
                "找不到 AGC 凭证文件：{}\n"
                "  应为指向仓外统一凭证目录的 agc-apiclient-*.json 的软链".format(CREDENTIALS)
            )
        try:
            with open(CREDENTIALS, "r", encoding="utf-8") as handle:
                data = json.load(handle)
        except (OSError, ValueError) as exc:
            raise AgcError("AGC 凭证文件无法解析（{}）".format(type(exc).__name__))
        missing = [key for key in ("client_id", "client_secret") if not str(data.get(key) or "").strip()]
        if missing:
            raise AgcError("AGC 凭证文件缺少字段：{}".format("/".join(missing)))
        _CREDENTIALS_CACHE = data
    return _CREDENTIALS_CACHE


# ---------------------------------------------------------------------------
# HTTP / API 层
# ---------------------------------------------------------------------------
def _api(method, path, token=None, body=None, what=None, timeout=API_TIMEOUT):
    """调 AGC API，返回解析后的 JSON（dict）。失败抛 AgcError/AgcHttpError。"""
    url = path if path.startswith("http") else API + path
    label = what or "{} {}".format(method, url.split("?")[0].replace(API, ""))

    headers = {"Accept": "application/json"}
    data = None
    if token is not None:
        # publish 系列 API：client_id 必须走 Header（放 query = 205524993）
        headers["Authorization"] = "Bearer " + token
        headers["client_id"] = _credentials()["client_id"]
    if body is not None:
        data = json.dumps(body, ensure_ascii=False).encode("utf-8")
        headers["Content-Type"] = "application/json;charset=utf-8"

    request = urllib.request.Request(url, data=data, headers=headers, method=method)
    try:
        with _opener().open(request, timeout=timeout) as response:
            raw = response.read()
            status = response.status
    except urllib.error.HTTPError as exc:
        detail = ""
        try:
            detail = exc.read(4096).decode("utf-8", "replace")
        except Exception:  # noqa: BLE001 - 读错误体失败不影响主错误信息
            detail = ""
        raise AgcHttpError(exc.code, label, detail) from None
    except urllib.error.URLError as exc:
        raise AgcError(
            "{} 失败：网络错误（已绕过代理直连）：{}".format(label, exc.reason)
        ) from None
    except TimeoutError:
        raise AgcError("{} 失败：请求超时（{}s）".format(label, timeout)) from None

    if not raw:
        return {}
    try:
        return json.loads(raw.decode("utf-8-sig"))
    except (UnicodeDecodeError, ValueError):
        raise AgcError(
            "{} 失败：HTTP {} 返回非 JSON：{}".format(
                status, label, _truncate(raw[:600].decode("utf-8", "replace"))
            )
        ) from None


def _must(payload, what):
    """校验 AGC 统一返回壳的 ret.code（0/缺省视为成功），非 0 抛清晰错误。"""
    ret = payload.get("ret") if isinstance(payload, dict) else None
    code = ret.get("code") if isinstance(ret, dict) else None
    if code not in (0, "0", None):
        message = ret.get("msg") if isinstance(ret, dict) else None
        raise AgcError("{} 失败：ret.code={} ret.msg={}".format(what, code, message))
    return payload


def _fetch_token():
    credentials = _credentials()
    payload = _api(
        "POST",
        "/api/oauth2/v1/token",
        body={
            "grant_type": "client_credentials",
            "client_id": credentials["client_id"],
            "client_secret": credentials["client_secret"],
        },
        what="获取 access_token",
        timeout=TOKEN_TIMEOUT,
    )
    token = payload.get("access_token") if isinstance(payload, dict) else None
    if not token:
        raise AgcError("获取 access_token 失败：响应缺少 access_token（检查凭证是否失效）")
    return token


def _app_info(token, what="查询应用信息"):
    payload = _api(
        "GET",
        "/api/publish/v2/app-info?appId={}".format(APP_ID),
        token=token,
        what=what,
    )
    return _must(payload, what)


def _app_info_fields(info):
    return info.get("appInfo") or {}


def _state_text(state):
    return RELEASE_STATE_TEXT.get(state, "未知（枚举为经验值）")


# ---------------------------------------------------------------------------
# 包解析与预检
# ---------------------------------------------------------------------------
def _resolve_app_path(app_arg):
    if app_arg:
        path = os.path.abspath(os.path.expanduser(app_arg))
        if not os.path.isfile(path):
            raise AgcError("--app 指定的文件不存在：{}".format(path))
        return path

    if not os.path.isdir(ARTIFACT_DIR):
        raise AgcError(
            "找不到 release 产物：目录不存在 {}\n"
            "  先构建并归档：./tool/release_ohos.sh\n"
            "  或用 --app PATH 显式指定 .app 文件".format(ARTIFACT_DIR)
        )

    names = os.listdir(ARTIFACT_DIR)
    candidates = [
        os.path.join(ARTIFACT_DIR, name)
        for name in names
        if name.endswith("-release.app") and os.path.isfile(os.path.join(ARTIFACT_DIR, name))
    ]
    if not candidates:
        # 命名漂移兜底：只认「release + signed」后缀，绝不回退到 unsigned / debug 产物
        candidates = [
            os.path.join(ARTIFACT_DIR, name)
            for name in names
            if name.endswith("-release-signed.app") and os.path.isfile(os.path.join(ARTIFACT_DIR, name))
        ]
        if candidates:
            print("  提示: 未找到 *-release.app，回退使用 *-release-signed.app")
    if not candidates:
        existing = sorted(names)[:10]
        detail = "（目录现有：{}）".format(", ".join(existing)) if existing else "（目录为空）"
        raise AgcError(
            "找不到 release 产物：{} 下没有 *-release.app{}\n"
            "  先运行 ./tool/release_ohos.sh 构建并归档，或用 --app PATH 指定".format(ARTIFACT_DIR, detail)
        )
    return max(candidates, key=os.path.getmtime)


def _read_pack_info(app_path):
    """从 .app（zip）里读 pack.info；返回 (dict, 来源成员名)。"""
    try:
        with zipfile.ZipFile(app_path) as archive:
            names = archive.namelist()
            for candidate in ("pack.info", "pack.info.json"):
                if candidate in names:
                    return json.loads(archive.read(candidate).decode("utf-8-sig")), candidate
            for name in names:
                if name.endswith("/pack.info"):
                    return json.loads(archive.read(name).decode("utf-8-sig")), name
            # 兜底：从第一个 .hap 的 module.json 读身份信息
            haps = [name for name in names if name.endswith(".hap")]
            if haps:
                with zipfile.ZipFile(io.BytesIO(archive.read(haps[0]))) as inner:
                    if "module.json" in inner.namelist():
                        module = json.loads(inner.read("module.json").decode("utf-8-sig"))
                        app = module.get("app") or module
                        fallback = {
                            "summary": {
                                "app": {
                                    "bundleName": app.get("bundleName"),
                                    "version": {
                                        "code": app.get("versionCode"),
                                        "name": app.get("versionName"),
                                    },
                                }
                            }
                        }
                        return fallback, "{}:module.json".format(haps[0])
    except zipfile.BadZipFile:
        raise AgcError("不是有效的 .app 归档（zipfile 读取失败，可能未构建完成）：{}".format(app_path)) from None
    except (OSError, ValueError) as exc:
        raise AgcError("读取包内 pack.info 失败（{}）".format(type(exc).__name__)) from None
    raise AgcError("包内找不到 pack.info，无法校验 bundleName/版本号：{}".format(app_path))


def _pack_identity(pack_info):
    summary = pack_info.get("summary") if isinstance(pack_info, dict) else None
    app = (summary or {}).get("app") or (pack_info.get("app") if isinstance(pack_info, dict) else None) or {}
    version = app.get("version") or {}

    bundle = app.get("bundleName") or (pack_info.get("bundleName") if isinstance(pack_info, dict) else None)
    code = version.get("code")
    name = version.get("name")
    if code is None:
        code = app.get("versionCode")
    if name is None:
        name = app.get("versionName")

    missing = [label for label, value in (("bundleName", bundle), ("versionCode", code)) if value in (None, "")]
    if missing:
        raise AgcError("包内 pack.info 缺少字段：{}，无法做发布前校验".format("/".join(missing)))
    code = _as_int(code)
    if code is None:
        raise AgcError("包内 pack.info 的 versionCode 不是整数：{!r}".format(code))
    return str(bundle), code, str(name or "")


class Package(object):
    """一张待发布包的全部预检结论。"""

    def __init__(self, path, source, bundle, version_code, version_name, size, sha256, online_version_code, online_state):
        self.path = path
        self.source = source
        self.bundle = bundle
        self.version_code = version_code
        self.version_name = version_name
        self.size = size
        self.sha256 = sha256
        self.online_version_code = online_version_code
        self.online_state = online_state


def _preflight(token, app_arg):
    """上传前预检：解析包 → 查线上 → 版本号与状态校验。返回 Package。"""
    path = _resolve_app_path(app_arg)

    print("[1/4] 解析包")
    pack_info, source = _read_pack_info(path)
    bundle, version_code, version_name = _pack_identity(pack_info)
    size = os.path.getsize(path)
    sha256 = _sha256(path)
    print("  路径:        {}".format(path))
    print("  大小:        {}（{} 字节）".format(_fmt_bytes(size), size))
    print("  sha256:      {}…".format(sha256[:16]))
    print("  pack.info:   {}".format(source))
    print("  bundleName:  {}{}".format(bundle, "" if bundle == BUNDLE_NAME else "  ✗ 与预期 {} 不一致".format(BUNDLE_NAME)))
    print("  versionCode: {}  versionName: {}".format(version_code, version_name or "（空）"))
    if bundle != BUNDLE_NAME:
        raise AgcError("包 bundleName={} 与预期 {} 不一致，拒绝上传".format(bundle, BUNDLE_NAME))

    print("[2/4] 查询线上状态")
    info = _app_info(token, "查询线上应用信息")
    fields = _app_info_fields(info)
    online_code = _as_int(fields.get("versionCode"))
    online_state = _as_int(fields.get("releaseState"))
    online_name = fields.get("versionNumber") or fields.get("versionName") or "—"
    print("  线上:        versionCode={}  versionName={}  releaseState={}（{}）".format(
        online_code, online_name, online_state, _state_text(online_state)))

    print("[3/4] 版本号校验")
    if online_code is not None and version_code <= online_code:
        raise AgcError(
            "版本号不递增：包 versionCode={}，线上 versionCode={}。\n"
            "  新包必须 > 线上（例：线上 {} → 包至少 {}）。先 bump pubspec.yaml 的 version 再重建。".format(
                version_code, online_code, online_code, (online_code or 0) + 1
            )
        )
    print("  {} > {} ✓".format(version_code, online_code if online_code is not None else "?"))
    if version_name and fields.get("versionNumber") and version_name == fields.get("versionNumber"):
        print("  ⚠️ versionName 与线上相同（{}），确认是有意为之".format(version_name))

    print("[4/4] 状态校验")
    if online_state in BLOCKED_STATES:
        raise AgcError(
            "线上 releaseState={}（{}），当前不能覆盖传包。\n"
            "  先撤审：PUT {}/api/publish/v3/version/on-shelf/cancel\n"
            "  （Header 需 client_id + appId + Authorization，body {{\"versionId\": ...}}）".format(
                online_state, _state_text(online_state), API
            )
        )
    print("  releaseState={}（{}）允许上传 ✓".format(online_state, _state_text(online_state)))

    return Package(path, source, bundle, version_code, version_name, size, sha256, online_code, online_state)


# ---------------------------------------------------------------------------
# OBS 直传
# ---------------------------------------------------------------------------
def _obs_upload_url(token, path, what):
    size = os.path.getsize(path)
    sha256 = _sha256(path)
    name = os.path.basename(path)
    query = urllib.parse.urlencode({
        "appId": APP_ID,
        "fileName": name,
        "contentLength": size,
        "sha256": sha256,
        "releaseType": RELEASE_TYPE,
    })
    payload = _must(
        _api(
            "GET",
            "/api/publish/v2/upload-url/for-obs?{}".format(query),
            token=token,
            what="{}：获取 OBS 上传地址".format(what),
        ),
        "{}：获取 OBS 上传地址".format(what),
    )
    info = payload.get("urlInfo") or {}
    for key in ("url", "objectId"):
        if not info.get(key):
            raise AgcError("{}：上传地址响应缺少 urlInfo.{}".format(what, key))
    return info, size, sha256, name


def _put_to_obs(url_info, path, what, timeout=OBS_TIMEOUT):
    size = os.path.getsize(path)
    headers = {"Content-Type": "application/octet-stream"}
    headers.update(url_info.get("headers") or {})
    headers["Content-Length"] = str(size)

    handle = open(path, "rb")
    try:
        request = urllib.request.Request(url_info["url"], data=handle, headers=headers, method="PUT")
        try:
            with _opener().open(request, timeout=timeout) as response:
                response.read()
                return response.status
        except urllib.error.HTTPError as exc:
            detail = ""
            try:
                detail = exc.read(2048).decode("utf-8", "replace")
            except Exception:  # noqa: BLE001
                detail = ""
            raise AgcHttpError(exc.code, "{}（OBS 直传）".format(what), detail) from None
        except urllib.error.URLError as exc:
            raise AgcError("{}：OBS 直传失败（{}）".format(what, exc.reason)) from None
    finally:
        handle.close()


def _upload_blob(token, path, what, label=None):
    """上传一个文件到 OBS，返回 objectId。"""
    info, size, _digest, name = _obs_upload_url(token, path, what)
    started = time.time()
    print("  上传 {}（{}）…".format(label or name, _fmt_bytes(size)))
    _put_to_obs(info, path, what, timeout=OBS_MEDIA_TIMEOUT)
    print("    ✓ {} → objectId={}（{:.1f}s）".format(name, info["objectId"], time.time() - started))
    return info["objectId"]


# ---------------------------------------------------------------------------
# upload 子命令
# ---------------------------------------------------------------------------
def _do_upload(token, package):
    print("[upload] 获取 OBS 上传地址（{}，{}）".format(
        os.path.basename(package.path), _fmt_bytes(package.size)))
    info = _must(
        _api(
            "GET",
            "/api/publish/v2/upload-url/for-obs?{}".format(urllib.parse.urlencode({
                "appId": APP_ID,
                "fileName": os.path.basename(package.path),
                "contentLength": package.size,
                "sha256": package.sha256,
                "releaseType": RELEASE_TYPE,
            })),
            token=token,
            what="获取包上传地址",
        ),
        "获取包上传地址",
    ).get("urlInfo") or {}
    for key in ("url", "objectId"):
        if not info.get(key):
            raise AgcError("获取包上传地址：响应缺少 urlInfo.{}".format(key))

    started = time.time()
    print("[upload] 直传 .app 到 OBS（{}）…".format(_fmt_bytes(package.size)))
    _put_to_obs(info, package.path, ".app 上传")
    print("  ✓ 文件上传完成（{:.1f}s）".format(time.time() - started))

    print("[upload] 绑定包信息（PUT /api/publish/v3/app-package-info）")
    _must(
        _api(
            "PUT",
            "/api/publish/v3/app-package-info?appId={}&releaseType={}".format(APP_ID, RELEASE_TYPE),
            token=token,
            body={"fileName": os.path.basename(package.path), "objectId": info["objectId"]},
            what="更新应用软件包信息",
        ),
        "更新应用软件包信息",
    )
    print("  ✓ objectId={} 已绑定".format(info["objectId"]))


def _verify_package(token, package, timeout=VERIFY_TIMEOUT):
    """上传后必须复核：versionCode 已变 + releaseState ∈ {7, 11}。"""
    print("[verify] 复核线上状态（{}s 内等待服务端处理）".format(timeout))
    deadline = time.time() + timeout
    last_line = None
    while True:
        fields = _app_info_fields(_app_info(token, "上传后复核应用信息"))
        version_code = _as_int(fields.get("versionCode"))
        state = _as_int(fields.get("releaseState"))
        line = "versionCode={} releaseState={}".format(version_code, state)
        if line != last_line:
            print("  当前: {}（{}）".format(line, _state_text(state)))
            last_line = line
        if version_code == package.version_code and state in DRAFT_STATES:
            print("  ✓ 复核通过：草稿 versionCode={}，releaseState={}（{}）".format(
                version_code, state, _state_text(state)))
            return fields
        if time.time() >= deadline:
            raise AgcError(
                "上传后复核失败：期望 versionCode={} 且 releaseState ∈ {}，实际 versionCode={} releaseState={}"
                "（{}s 内未达成）。疑似上传未生效（fastlane 曾静默失败），切勿继续提审。".format(
                    package.version_code, list(DRAFT_STATES), version_code, state, timeout
                )
            )
        time.sleep(VERIFY_INTERVAL)


def cmd_upload(args):
    token = _fetch_token()
    package = _preflight(token, args.app)
    if args.dry_run:
        print("\n[dry-run] 预检通过，未发起任何写请求。去掉 --dry-run 即执行上传。")
        return 0
    _do_upload(token, package)
    _verify_package(token, package)
    return 0


# ---------------------------------------------------------------------------
# status 子命令
# ---------------------------------------------------------------------------
def cmd_status(args):
    token = _fetch_token()
    info = _app_info(token)
    fields = _app_info_fields(info)

    version_code = _as_int(fields.get("versionCode"))
    version_name = fields.get("versionNumber") or fields.get("versionName") or "—"
    build_version = fields.get("buildVersion")
    state = _as_int(fields.get("releaseState"))
    version_id = info.get("versionId") or fields.get("versionId") or ""
    audit = info.get("auditInfo") or {}
    opinion = (audit.get("auditOpinion") or audit.get("auditResult") or "").strip()

    print("== AGC 线上状态 ==")
    print("应用:          {}（App ID {}）".format(APP_NAME, APP_ID))
    print("bundleName:    {}（本地常量）".format(BUNDLE_NAME))
    print("线上版本:      versionCode={}  versionName={}{}".format(
        version_code, version_name, "  buildVersion={}".format(build_version) if build_version else ""))
    print("releaseState:  {}{}".format(state, "（{}）".format(_state_text(state)) if state is not None else ""))
    print("versionId:     {}".format(version_id or "（空；当前无提审版本）"))
    print("审核意见:      {}".format(opinion or "（无；auditInfo 为空）"))
    if fields.get("updateTime"):
        print("更新时间:      {}".format(fields.get("updateTime")))
    if fields.get("privacyPolicy"):
        print("隐私政策:      {}".format(fields.get("privacyPolicy")))

    languages = info.get("languages") or []
    print("语言信息:      {} 个{}".format(
        len(languages),
        "（默认 {}）".format(fields.get("defaultLang")) if fields.get("defaultLang") else "",
    ))
    for item in languages:
        lang = item.get("lang") or "?"
        features = (item.get("newFeatures") or "").strip()
        materials = item.get("deviceMaterials") or []
        devices = [str(m.get("deviceType")) for m in materials]
        shots = " ".join(
            "{}:{}".format(m.get("deviceType"), len(m.get("screenShots") or []))
            for m in materials
        )
        print("  - {}".format(lang))
        print("      newFeatures:     {}".format(
            "（空）" if not features else features[:60] + ("…" if len(features) > 60 else "")))
        print("      deviceMaterials: deviceType=[{}]  截图={}".format(
            ", ".join(devices) or "无", shots or "无"))

    print()
    if state in BLOCKED_STATES:
        print("⚠️ 当前在审（releaseState={}）：覆盖传包/素材都会被拒，需先撤审"
              "（PUT /api/publish/v3/version/on-shelf/cancel）。".format(state))
    elif state in DRAFT_STATES:
        print("当前为草稿态（{}）：可 upload（重传包）/ media / lang-info / submit。".format(
            _state_text(state)))
    elif state == 0:
        print("当前无草稿（应用在架）：upload 新包后会新建草稿（releaseState=7）。")
    elif state == 1:
        print("服务端正在编译包（releaseState=1）：等 1~3 分钟再 submit。")
    return 0


# ---------------------------------------------------------------------------
# media 子命令
# ---------------------------------------------------------------------------
def _png_files(directory, label):
    if not os.path.isdir(directory):
        raise AgcError("{}目录不存在：{}".format(label, directory))
    files = sorted(
        os.path.join(directory, name)
        for name in os.listdir(directory)
        if name.lower().endswith(".png") and os.path.isfile(os.path.join(directory, name))
    )
    if not files:
        raise AgcError("{}目录下没有 PNG：{}".format(label, directory))
    return files


def _media_counts(info, lang):
    """返回 {deviceType: 截图张数}（针对某语言的现有素材）。"""
    for item in info.get("languages") or []:
        if (item.get("lang") or "") == lang:
            return {
                _as_int(material.get("deviceType")): len(material.get("screenShots") or [])
                for material in (item.get("deviceMaterials") or [])
            }
    return {}


def _describe_counts(counts):
    items = sorted((device_type, count) for device_type, count in counts.items() if device_type is not None)
    return "  ".join(
        "{}={} 张".format(DEVICE_NAMES.get(device_type, device_type), count)
        for device_type, count in items
    ) or "（空）"


def _verify_media(token, lang, expected):
    """expected: {deviceType: 期望张数}；不匹配只告警（服务端可能延迟）。"""
    info = _app_info(token, "复核素材绑定")
    counts = _media_counts(info, lang)
    if not counts:
        print("  ⚠️ 复核：app-info 里没有找到语言 {} 的素材条目（可能刚创建，稍后重跑 status）".format(lang))
        return
    print("  复核 {} 素材：{}".format(lang, _describe_counts(counts)))
    problems = [
        "{} {} 张 < 期望 {}".format(DEVICE_NAMES.get(device_type, device_type), counts.get(device_type, 0), want)
        for device_type, want in expected.items()
        if counts.get(device_type, 0) < want
    ]
    if problems:
        print("  ⚠️ 素材复核未完全匹配（可能是服务端延迟）：{}；稍后重跑 status 确认".format("；".join(problems)))
    else:
        print("  ✓ 素材复核通过")


def cmd_media(args):
    token = _fetch_token()
    lang = (args.lang or "zh-CN").strip()

    print("[media] 查询当前版本状态")
    info = _app_info(token, "查询当前版本状态")
    fields = _app_info_fields(info)
    state = _as_int(fields.get("releaseState"))
    print("  releaseState={}（{}）".format(state, _state_text(state)))
    if state not in DRAFT_STATES:
        raise AgcError(
            "当前 releaseState={}，素材只能在草稿态 {} 上传。\n"
            "  顺序铁律：先 upload 传包建草稿，再 media 绑素材"
            "（先素材后包在无草稿时会静默落空）。".format(state, list(DRAFT_STATES))
        )

    existing = _media_counts(info, lang)
    if existing:
        print("  现有素材: {}".format(_describe_counts(existing)))

    if not os.path.isfile(ICON_PATH):
        raise AgcError("找不到商店图标：{}（216×216 无圆角 PNG）".format(ICON_PATH))
    phone = _png_files(PHONE_SHOT_DIR, "手机截图")
    tablet = [] if args.phone_only else _png_files(TABLET_SHOT_DIR, "平板截图")
    desktop = _png_files(DESKTOP_SHOT_DIR, "PC/2in1 截图") if args.with_pc else []

    planned = {DEVICE_PHONE}
    if tablet:
        planned.add(DEVICE_TABLET)
    if desktop:
        planned.add(DEVICE_PC)
    untouched = sorted(device_type for device_type in existing if device_type not in planned)
    if untouched:
        print("  ⚠️ 本次不覆盖 deviceType={}：若 app-file-info 是整语言替换语义，这些设备素材可能被清空。".format(untouched))
        print("     该应用 AGC 支持设备含 19(PC/2in1) 时，提审前请在 Console 复核，或用 --with-pc 补传"
              "（素材：docs/store/marketing/desktop）。")

    print("[media] 素材：icon=1  手机={} 张  平板={} 张  PC/2in1={} 张".format(
        len(phone), len(tablet), len(desktop)))

    icon_id = _upload_blob(token, ICON_PATH, "上传商店图标", label="icon_216.png")
    phone_ids = [_upload_blob(token, path, "上传手机截图", label=os.path.basename(path)) for path in phone]
    tablet_ids = [_upload_blob(token, path, "上传平板截图", label=os.path.basename(path)) for path in tablet]
    desktop_ids = [_upload_blob(token, path, "上传 PC/2in1 截图", label=os.path.basename(path)) for path in desktop]

    body = {
        "appIconList": [{
            "lang": lang,
            "fileInfoList": [{
                "deviceType": DEVICE_PHONE,
                "objectIdList": [icon_id],
                "showType": 0,
            }],
        }],
        # 每个 lang+deviceType 一条 fileInfoList —— 与 fastlane 插件逐设备调用的形状一致
        "screenShotList": [{
            "lang": lang,
            "fileInfoList": [{"deviceType": DEVICE_PHONE, "objectIdList": phone_ids, "showType": 0}],
        }],
    }
    if tablet_ids:
        body["screenShotList"].append({
            "lang": lang,
            "fileInfoList": [{"deviceType": DEVICE_TABLET, "objectIdList": tablet_ids, "showType": 0}],
        })
    if desktop_ids:
        body["screenShotList"].append({
            "lang": lang,
            "fileInfoList": [{"deviceType": DEVICE_PC, "objectIdList": desktop_ids, "showType": 0}],
        })

    print("[media] 绑定素材（PUT /api/publish/v3/app-file-info）")
    try:
        _must(
            _api(
                "PUT",
                "/api/publish/v3/app-file-info?appId={}&releaseType={}".format(APP_ID, RELEASE_TYPE),
                token=token,
                body=body,
                what="更新应用素材信息",
            ),
            "更新应用素材信息",
        )
    except AgcError as exc:
        if "204144641" in str(exc):
            raise AgcError(
                "{}（deviceType 不支持：该应用在 AGC 未开通平板分发？用 --phone-only 只传手机素材）".format(exc)
            ) from None
        raise
    print("  ✓ 素材已绑定当前草稿（lang={}）".format(lang))
    expected = {DEVICE_PHONE: len(phone)}
    if tablet_ids:
        expected[DEVICE_TABLET] = len(tablet_ids)
    if desktop_ids:
        expected[DEVICE_PC] = len(desktop_ids)
    _verify_media(token, lang, expected)
    return 0


# ---------------------------------------------------------------------------
# lang-info 子命令
# ---------------------------------------------------------------------------
def _resolve_features(args):
    features = getattr(args, "features", None)
    path = getattr(args, "features_file", None)
    if path:
        if features:
            raise AgcError("--features 与 --features-file 不能同时使用")
        if not os.path.isfile(path):
            raise AgcError("--features-file 指向的文件不存在：{}".format(path))
        with open(path, "r", encoding="utf-8") as handle:
            features = handle.read()
    if features is not None:
        features = features.strip()
        if not features:
            raise AgcError("newFeatures 文案为空，拒绝发送空更新")
    return features, getattr(args, "app_name", None)


def _langs(arg):
    langs = [piece.strip() for piece in (arg or "zh-CN").split(",") if piece.strip()]
    if not langs:
        raise AgcError("--langs 解析后为空")
    return langs


def _put_language_info(token, body, lang):
    v3_path = "/api/publish/v3/app-language-info?appId={}&releaseType={}".format(APP_ID, RELEASE_TYPE)
    try:
        _must(
            _api("PUT", v3_path, token=token, body=body, what="更新语言信息 {}".format(lang)),
            "更新语言信息 {}".format(lang),
        )
    except AgcHttpError as exc:
        if exc.status != 404:
            raise
        print("  v3 端点返回 404，按文档降级到 v2（无 releaseType）：{}".format(lang))
        v2_path = "/api/publish/v2/app-language-info?appId={}".format(APP_ID)
        _must(
            _api("PUT", v2_path, token=token, body=body, what="更新语言信息 {}（v2 降级）".format(lang)),
            "更新语言信息 {}".format(lang),
        )
    print("  ✓ {} 已提交（字段：{}）".format(lang, ", ".join(sorted(body))))


def _verify_lang_info(token, langs, features):
    if features is None:
        return
    # app-info 的 languages 在顶层，不在 appInfo 里
    info = _app_info(token, "复核语言信息")
    entries = {item.get("lang"): item for item in (info.get("languages") or [])}
    for lang in langs:
        entry = entries.get(lang)
        if not entry:
            print("  ⚠️ 复核：app-info 中没有语言 {} 的条目".format(lang))
            continue
        current = (entry.get("newFeatures") or "").strip()
        if current == features:
            print("  ✓ 复核 {}：newFeatures 已更新".format(lang))
        else:
            print("  ⚠️ 复核 {}：newFeatures 与提交内容不一致（服务端可能延迟）：{}".format(
                lang, _truncate(current, 60)))


def _do_lang_info(token, features, app_name, langs):
    if not features and not app_name:
        raise AgcError("没有可提交字段：请提供 --features / --features-file，或 --app-name（拒绝发送空更新）")
    print("[lang-info] 语言：{}".format(", ".join(langs)))
    for lang in langs:
        body = {"lang": lang}
        if features:
            body["newFeatures"] = features
        if app_name:
            body["appName"] = app_name
        _put_language_info(token, body, lang)
    _verify_lang_info(token, langs, features)


def cmd_lang_info(args):
    token = _fetch_token()
    features, app_name = _resolve_features(args)
    _do_lang_info(token, features, app_name, _langs(args.langs))
    return 0


# ---------------------------------------------------------------------------
# submit 子命令
# ---------------------------------------------------------------------------
def _do_submit(token, wait):
    fields = _app_info_fields(_app_info(token, "提审前查询状态"))
    state = _as_int(fields.get("releaseState"))
    if state in SUBMIT_OK_STATES:
        print("[submit] 当前 releaseState={}（{}），已在审核流程，无需重复提审".format(
            state, _state_text(state)))
        return 0
    if state not in DRAFT_STATES and state != 1:
        print("[submit] ⚠️ 当前 releaseState={}（{}），通常提审前应为草稿态 {}".format(
            state, _state_text(state), list(DRAFT_STATES)))

    if wait and wait > 0:
        print("[submit] 等待 {}s 让服务端处理完包…".format(wait))
        time.sleep(wait)

    attempts = len(SUBMIT_BACKOFF) + 1
    for attempt in range(1, attempts + 1):
        try:
            _must(
                _api(
                    "POST",
                    "/api/publish/v3/app-submit?appId={}".format(APP_ID),
                    token=token,
                    body={"releaseType": RELEASE_TYPE},
                    what="提交审核",
                ),
                "提交审核",
            )
            print("[submit] ✓ 提审接口返回成功（第 {} 次尝试）".format(attempt))
            break
        except AgcError as exc:
            fields = _app_info_fields(_app_info(token, "提审失败后查询状态"))
            state = _as_int(fields.get("releaseState"))
            if attempt >= attempts:
                raise AgcError(
                    "提审失败（已尝试 {} 次）：{}；当前 releaseState={}（{}）".format(
                        attempt, exc, state, _state_text(state))
                ) from None
            if state != 1:
                raise AgcError(
                    "提审失败：{}；当前 releaseState={}（{}），不是「服务端编译中」，不再重试".format(
                        exc, state, _state_text(state))
                ) from None
            delay = SUBMIT_BACKOFF[attempt - 1]
            print("[submit] 撞 releaseState=1（服务端编译中），{}s 后重试（{}/{}）".format(
                delay, attempt + 1, attempts))
            time.sleep(delay)

    deadline = time.time() + SUBMIT_VERIFY_TIMEOUT
    last_state = None
    while True:
        fields = _app_info_fields(_app_info(token, "提审后复核状态"))
        state = _as_int(fields.get("releaseState"))
        if state != last_state:
            print("[submit] 复核 releaseState={}（{}）".format(state, _state_text(state)))
            last_state = state
        if state in SUBMIT_OK_STATES:
            if state == 12:
                print("  ✓ 提审成功：releaseState=12（审核中）")
            else:
                print("  ✓ 提审已生效：releaseState=5（在审；枚举跨平台口径不一，已视为进入审核流程）")
            return 0
        if time.time() >= deadline:
            raise AgcError(
                "提审接口成功但 releaseState 未流转到审核态（期望 12/5，实际 {}，{}s 内未达成）。"
                "请稍后用 status 复核，勿重复提审。".format(state, SUBMIT_VERIFY_TIMEOUT)
            )
        time.sleep(VERIFY_INTERVAL)


def cmd_submit(args):
    token = _fetch_token()
    return _do_submit(token, args.wait)


# ---------------------------------------------------------------------------
# release 子命令（编排）
# ---------------------------------------------------------------------------
def cmd_release(args):
    token = _fetch_token()
    package = _preflight(token, args.app)
    features, app_name = _resolve_features(args)
    langs = _langs(args.langs)

    if not args.yes:
        print("\n[plan] 未加 --yes：以下动作不会执行")
        print("  1) upload    {} → 草稿（versionCode={}）".format(
            os.path.basename(package.path), package.version_code))
        if features or app_name:
            fields = [name for name, value in (("newFeatures", features), ("appName", app_name)) if value]
            print("  2) lang-info 语言={}  字段={}".format(", ".join(langs), ", ".join(fields)))
        else:
            print("  2) lang-info 跳过（未提供 --features/--features-file/--app-name）")
        print("  3) submit    {}".format("是（--submit）" if args.submit else "跳过（未加 --submit）"))
        print("\n确认后重跑：python3 tool/agc_publish.py release --yes{}".format(
            " --submit" if args.submit else ""))
        return 0

    _do_upload(token, package)
    _verify_package(token, package)
    if features or app_name:
        _do_lang_info(token, features, app_name, langs)
    else:
        print("[lang-info] 跳过：未提供 --features/--features-file/--app-name")
    if args.submit:
        _do_submit(token, args.wait)
    else:
        print("[submit] 跳过：未加 --submit（确认无误后可跑 python3 tool/agc_publish.py submit）")
    return 0


# ---------------------------------------------------------------------------
# CLI
# ---------------------------------------------------------------------------
def build_parser():
    parser = argparse.ArgumentParser(
        prog="tool/agc_publish.py",
        description="AGC（华为 AppGallery Connect）鸿蒙 .app 发布工具 —— 纯 REST，替代已退役的 fastlane",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=(
            "示例：\n"
            "  python3 tool/agc_publish.py status\n"
            "  python3 tool/agc_publish.py upload --dry-run\n"
            "  python3 tool/agc_publish.py upload\n"
            "  python3 tool/agc_publish.py media --lang zh-CN\n"
            "  python3 tool/agc_publish.py lang-info --features-file docs/store/new-features-zh.txt\n"
            "  python3 tool/agc_publish.py submit --wait 90\n"
            "  python3 tool/agc_publish.py release --yes --submit\n"
        ),
    )
    subparsers = parser.add_subparsers(dest="command", metavar="{status,upload,media,lang-info,submit,release}")
    subparsers.required = True

    status = subparsers.add_parser("status", help="查询线上版本/审核状态/语言与素材概况（只读）")
    status.set_defaults(func=cmd_status)

    upload = subparsers.add_parser("upload", help="上传 .app 到 AGC 草稿（含预检与上传后复核）")
    upload.add_argument("--app", metavar="PATH", help=".app 路径（默认 out/ohos/ 下最新的 *-release.app，回退 *-release-signed.app）")
    upload.add_argument("--dry-run", action="store_true", help="只做预检并打印，不发起任何写请求")
    upload.set_defaults(func=cmd_upload)

    media = subparsers.add_parser("media", help="上传商店图标与手机/平板截图并绑定当前草稿")
    media.add_argument("--lang", default="zh-CN", help="语言（默认 zh-CN）")
    media.add_argument("--phone-only", action="store_true", help="只传手机(deviceType 4)素材，跳过平板(5)")
    media.add_argument("--with-pc", action="store_true", help="额外上传 docs/store/marketing/desktop 作为 PC/2in1(19) 截图")
    media.set_defaults(func=cmd_media)

    lang_info = subparsers.add_parser("lang-info", help="更新语言信息（只写传入字段）")
    features_group = lang_info.add_mutually_exclusive_group()
    features_group.add_argument("--features", metavar="TEXT", help="新版特性文案")
    features_group.add_argument("--features-file", metavar="PATH", help="从文件读取新版特性文案（UTF-8）")
    lang_info.add_argument("--langs", default="zh-CN", help="逗号分隔的语言列表（默认 zh-CN）")
    lang_info.add_argument("--app-name", metavar="NAME", help="可选：同时更新应用名")
    lang_info.set_defaults(func=cmd_lang_info)

    submit = subparsers.add_parser("submit", help="提交审核（撞服务端编译中会退避重试）")
    submit.add_argument("--wait", type=int, default=90, help="提审前等待秒数（默认 90，让服务端处理完包）")
    submit.set_defaults(func=cmd_submit)

    release = subparsers.add_parser("release", help="编排 upload → lang-info →（可选）submit")
    release.add_argument("--yes", action="store_true", help="确认真正执行上传（缺省只打印计划）")
    release.add_argument("--submit", action="store_true", help="上传并写完语言信息后提交审核")
    release.add_argument("--app", metavar="PATH", help=".app 路径（默认 out/ohos/ 下最新的 *-release.app，回退 *-release-signed.app）")
    release_features = release.add_mutually_exclusive_group()
    release_features.add_argument("--features", metavar="TEXT", help="新版特性文案")
    release_features.add_argument("--features-file", metavar="PATH", help="从文件读取新版特性文案（UTF-8）")
    release.add_argument("--langs", default="zh-CN", help="逗号分隔的语言列表（默认 zh-CN）")
    release.add_argument("--app-name", metavar="NAME", help="可选：同时更新应用名")
    release.add_argument("--wait", type=int, default=90, help="提审前等待秒数（默认 90）")
    release.set_defaults(func=cmd_release)

    return parser


def main(argv=None):
    parser = build_parser()
    args = parser.parse_args(argv)
    try:
        return args.func(args) or 0
    except AgcError as exc:
        print("[FAIL] {}".format(exc), file=sys.stderr)
        return 1
    except OSError as exc:
        print("[FAIL] 文件操作失败：{}".format(exc), file=sys.stderr)
        return 1
    except KeyboardInterrupt:
        print("[ABORT] 用户中断", file=sys.stderr)
        return 130


if __name__ == "__main__":
    sys.exit(main())
