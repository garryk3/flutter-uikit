// ignore_for_file: type=lint
// flutter_uikit: единственное место, где разрешены сырые виджеты дизайн-системы
// (см. doc/README.md).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:flutter_uikit/src/theme/app_theme.dart';
import 'package:flutter_uikit/src/theme/app_spacing.dart';
import 'package:flutter_uikit/src/widgets/app_text.dart';

/// Заголовок группы операций по дате с опциональным итогом дня.
///
/// Экраны: журналы Операции (группировка по датам), AuditScreen
/// (хронология по датам ревизий).
class AppDateHeader extends StatelessWidget {
  const AppDateHeader(this.text, {super.key, this.totalText});

  final String text;
  final String? totalText;

  @override
  Widget build(BuildContext context) {
    final textTheme = AppTheme.of(context).textTheme;
    final scheme = AppTheme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: AppText(
              text,
              style: textTheme.titleSmall.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (totalText != null)
            AppText(
              totalText!,
              style: textTheme.bodySmall.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }
}
