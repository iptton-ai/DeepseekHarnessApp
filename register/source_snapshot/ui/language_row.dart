// 语言选择行(设置中心「外观」分区):当前语言自称名 + 底部弹层 14 选一。
//
// 选项顺序 = AppLocale 注册表顺序(与 web 端一致);选中态打勾;
// 选择即生效(LocaleController.select 触发根壳整树重挂),无需确认。
import 'package:flutter/material.dart';

import 'package:singleman/l10n/app_locale.dart';
import 'package:singleman/l10n/tr.dart';

/// 「外观」分区里的语言行(紧邻 ThemeModeRow)。
class LanguageRow extends StatelessWidget {
  const LanguageRow({super.key});

  void _pick(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final locale in AppLocale.values)
              ListTile(
                // 自称名永不翻译;tag 辅助标注给多语言用户定位。
                title: Text(locale.selfName),
                subtitle: Text(locale.tag),
                // 触控区 ≥44dp(设置页触控约定)。
                minTileHeight: 48,
                trailing: uiLocale == locale
                    ? const Icon(Icons.check, size: 20)
                    : null,
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  LocaleController.instance.select(locale);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.translate_outlined, size: 20),
      title: Text(tr.settings.language, style: const TextStyle(fontSize: 14)),
      subtitle: Text(uiLocale.selfName),
      trailing: const Icon(Icons.chevron_right, size: 18),
      onTap: () => _pick(context),
    );
  }
}
