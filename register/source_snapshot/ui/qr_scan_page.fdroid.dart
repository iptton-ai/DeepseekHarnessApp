// 扫码配对页 —— F-Droid 构建变体(tool/fdroid_prepare.sh 用本文件整文件替换
// qr_scan_page.dart,every_door 同款手法,零行级 sed)。
//
// 为什么存在:原版依赖 mobile_scanner,其 Android 端拉 MLKit 闭源二进制
// (com.google.mlkit),F-Droid 主仓库无过审先例(fdroiddata 检索 2026-09-01:
// 引用 mobile_scanner 的收录应用均在 prebuild 剥离之)。fdroid 构建不装
// MLKit,相机扫描降级为剪贴板粘贴;配对页的「手动配对」表单不受影响。
//
// 公共形状与原版一致:const QrScanPage() → Navigator.pop(邀请原文),
// 由 PairingPage.parsePairInvite 解析(合法邀请或裸码均可)。
// 原版:lib/ui/qr_scan_page.dart(仅此文件的 mobile_scanner import 是
// 全仓库唯一引用面)。
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:singleman/l10n/tr.dart';

class QrScanPage extends StatefulWidget {
  const QrScanPage({super.key});

  @override
  State<QrScanPage> createState() => _QrScanPageState();
}

class _QrScanPageState extends State<QrScanPage> {
  bool _done = false;

  /// 剪贴板兜底:落地页「复制」产物(完整邀请 URL 或裸码)。
  Future<void> _pasteAndReturn() async {
    final data = await Clipboard.getData('text/plain');
    final text = data?.text?.trim() ?? '';
    if (text.isEmpty || !mounted || _done) return;
    _done = true;
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(tr.pairing.qrScanTitle)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.qr_code_scanner, size: 40),
              const SizedBox(height: 12),
              Text(
                tr.pairing.pasteInviteHint,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                icon: const Icon(Icons.content_paste, size: 18),
                label: Text(tr.pairing.pasteFromClipboard),
                style: FilledButton.styleFrom(
                  foregroundColor: scheme.onPrimary,
                ),
                onPressed: _pasteAndReturn,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
