// ignore_for_file: type=lint
// flutter_uikit: единственное место, где разрешены сырые виджеты дизайн-системы
// (см. doc/README.md).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:flutter_uikit/src/theme/app_theme.dart';
import 'package:flutter_uikit/src/theme/app_spacing.dart';
import 'package:flutter_uikit/src/widgets/app_button.dart';
import 'package:flutter_uikit/src/widgets/app_icon.dart';
import 'package:flutter_uikit/src/widgets/app_text.dart';

/// Пустое состояние: title объясняет отсутствие данных, message — как
/// записи появятся, один релевантный CTA. Занимает доступную высоту без
/// unbounded constraints и может скроллиться с основным контентом
/// (patterns.md §1).
///
/// Экраны: все списки и summary — Dashboard (пустая БД с честными нулями),
/// Операции, Активы, Цели, Аналитика, Аудит, результаты фильтров
/// (CTA «Сбросить фильтры»).
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = LucideIcons.inbox,
    this.actionLabel,
    this.onAction,
  });

  final String title, message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final textTheme = AppTheme.of(context).textTheme;
    final scheme = AppTheme.of(context).colorScheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpacing.formMaxWidth),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              AppIcon(
                icon,
                size: 48,
                color: scheme.onSurfaceVariant,
                semanticLabel: null,
              ),
              const SizedBox(height: AppSpacing.md),
              AppText(
                title,
                style: textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppText(
                message,
                style: textTheme.bodyMedium.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              if (actionLabel != null && onAction != null) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                AppButton(label: actionLabel!, onPressed: onAction),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
