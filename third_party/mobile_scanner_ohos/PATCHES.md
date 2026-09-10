# Vendored mobile_scanner(CPF-Flutter fork)本地补丁

来源:`https://gitcode.com/CPF-Flutter/fluttertpc_mobile_scanner.git`
分支 `br_v7.1.4_ohos` 头 `f5a4ff52f003e1645db1d4de743a2db0313665a8`(2026-09-09 拷贝,
仅保留 lib/ + ohos/ + pubspec/LICENSE/CHANGELOG/README.OpenHarmony*,排除构建产物
build/oh_modules 与指向原仓库机器的 oh-package-lock.json5)。

上游状态(2026-09-09 核实):pub.dev 上游 mobile_scanner 最新为 7.4.0(无 9.x);
CPF-Flutter fork 无 br_v9.1.1_ohos 分支。若未来上游/fork 发布带等效修复的新版,
可考虑回收本 vendor 回 git 依赖。

## Patch 1:相机启动失败不再吞错 + 冷启动自动重试

文件:`ohos/src/main/ets/MobileScannerPlugin.ets`

背景(2026-09-09 真机实锤,MatePad/HarmonyOS 6.1.0.135):App 首次安装后授权相机,
第一次调用 ScanKit `customScan.init/start` 时系统扫码资源未就绪(hilog 扫码域大量
`svc is not exist!!!`)。原实现三层吞错:

1. `startCamera()` 里 `customScan.init()` 裸调无检查;
2. `startScan()` try/catch 捕获 `customScan.start` 的同步异常后仅 `Log.e`;
3. method channel `start` 无条件 `result.success({textureId,...})`。

任一层命中即表现为:Dart 侧 controller isRunning=true(或 await 挂死——
`startCamera()` 同步抛错沿 async `start()` 逃逸成未处理 rejection,`result`
永不回复),errorBuilder 永不触发,扫码页纯黑、无错误 UI、无重试。
首次失败调用会触发系统侧扫码资源初始化,用户杀 App 重开后第二次扫码
即成功(现象 = "首启授权后黑屏,重开自愈")。

补丁内容:

- 新增 `startCameraWithRetry(result)`:最多 4 次尝试 `startCamera()`,
  间隔 250ms 递增(250/500/750),跨过冷启动窗口;每次失败先
  `customScan.stop()/release()` 清理半启动状态。重试期间上层已 stop
  (页面退出)→ `result.error('CAMERA_START_ABORTED', ...)` 如实上报;
  全部失败 → `result.error('CAMERA_START_FAILED', msg, null)` → Dart 侧
  折 `MobileScannerException(genericError)` → App 的 errorBuilder 显示
  "相机不可用" + 重试/从剪贴板粘贴出口。
- `startScan()` 去掉吞错的 try/catch,同步异常上抛给重试层统一处理。
- `retryCamera()`(scanCallback 异步 INTERNAL_ERROR 路径)的 `startCamera()`
  包 try/catch,防异步回调内抛错逃逸成未处理 rejection。

不改动 Dart 层(lib/ 与上游 7.1.4 逐字节一致)。
