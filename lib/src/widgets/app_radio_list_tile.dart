// ignore_for_file: type=lint
// glfuikit: единственное место, где разрешены сырые виджеты дизайн-системы
// (см. doc/README.md).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:glfuikit/src/theme/app_shadcn_theme.dart';
import 'package:glfuikit/src/theme/app_spacing.dart';
import 'package:glfuikit/src/theme/app_theme.dart';
import 'package:glfuikit/src/widgets/app_text.dart';

/// Radio-опция списка: подпись кликабельна как одна target ≥48dp, выбор
/// читается Semantics (selected value группы не зависит от цвета).
/// Группа управляется предком через [groupValue] — тот же контракт, что был
/// у material-группы (shadcn `RadioGroup` завязан на `RadioCard`, нам не
/// подходит: у AppRadioListTile явный groupValue в API).
///
/// Экраны: BaseCurrencyScreen (выбор базовой валюты), формы с единственным
/// выбором из списка (вид операции, kind категории), фильтры.
class AppRadioListTile<T> extends StatelessWidget {
  const AppRadioListTile({
    super.key,
    required this.label,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.subtitle,
    this.enabled = true,
  });

  final String label;
  final T value;
  final T groupValue;
  final ValueChanged<T>? onChanged;
  final String? subtitle;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final textTheme = AppTheme.of(context).textTheme;
    final tile = AppShadcnLocalTheme(
      child: Clickable(
        onPressed: enabled ? () => onChanged?.call(value) : null,
        decoration: WidgetStatePropertyAll<Decoration>(
          BoxDecoration(borderRadius: AppRadii.input),
        ),
        padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(
          const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Radio(value: value == groupValue),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  AppText(label, style: textTheme.bodyLarge),
                  if (subtitle != null)
                    AppText(subtitle!, style: textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    final Widget content = enabled
        ? tile
        : IgnorePointer(child: Opacity(opacity: 0.6, child: tile));
    return MergeSemantics(
      child: Semantics(
        checked: value == groupValue,
        inMutuallyExclusiveGroup: true,
        enabled: enabled,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: content,
        ),
      ),
    );
  }
}
