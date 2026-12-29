// ignore_for_file: type=lint
// flutter_uikit: единственное место, где разрешены сырые виджеты дизайн-системы
// (см. doc/README.md).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:flutter_uikit/src/theme/app_shadcn_theme.dart';
import 'package:flutter_uikit/src/theme/app_spacing.dart';
import 'package:flutter_uikit/src/theme/app_theme.dart';

/// Карточка: radius 16, elevation 0, тонкая граница `outlineVariant`.
/// Иерархия — через surface-роли, не через тени (doc/primitives.md).
///
/// Hover/focus у tappable-карточки меняет заливку самой формы (shadcn
/// `Clickable` + decoration с радиусом), поэтому подсветка не выходит за
/// скругления (22.9).
///
/// Экраны: Dashboard (summary/quick actions), Активы, Цели, Аналитика,
/// Настройки (backup tiles), Ещё, детали операций/активов.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.sm),
    this.onTap,
    this.semanticLabel,
    this.outlined = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final scheme = AppTheme.of(context).colorScheme;
    final BoxDecoration decoration = BoxDecoration(
      color: scheme.surfaceContainerLow,
      borderRadius: AppRadii.card,
      border: outlined ? Border.all(color: scheme.outlineVariant) : null,
    );
    final Widget content = ClipRRect(
      borderRadius: AppRadii.card,
      child: Padding(padding: padding, child: child),
    );
    final Widget card = onTap == null
        ? DecoratedBox(decoration: decoration, child: content)
        : AppShadcnLocalTheme(
            child: Clickable(
              onPressed: onTap,
              decoration: WidgetStateProperty.resolveWith<Decoration?>((
                states,
              ) {
                final bool highlighted =
                    states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.focused);
                return decoration.copyWith(
                  color: highlighted
                      ? Color.alphaBlend(
                          scheme.onSurface.withValues(alpha: 0.04),
                          scheme.surfaceContainerLow,
                        )
                      : scheme.surfaceContainerLow,
                );
              }),
              child: content,
            ),
          );
    return semanticLabel == null
        ? card
        : Semantics(label: semanticLabel, child: card);
  }
}
