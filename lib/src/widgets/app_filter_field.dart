// ignore_for_file: type=lint
// glfuikit: единственное место, где разрешены сырые виджеты дизайн-системы
// (см. doc/README.md).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:glfuikit/src/theme/app_shadcn_theme.dart';
import 'package:glfuikit/src/theme/app_spacing.dart';
import 'package:glfuikit/src/theme/app_theme.dart';
import 'package:glfuikit/src/widgets/app_ink_well.dart';
import 'package:glfuikit/src/widgets/app_text.dart';
import 'package:glfuikit/src/widgets/app_tooltip.dart';

/// Полноширинное поле фильтров: вид и высота поля-селекта, внутри — чипы
/// выбранных фильтров (22.77).
///
/// Пусто — [placeholder] приглушённым текстом с иконкой; выбрано что-то —
/// чипы в `Wrap`, блок растёт по высоте. Вся область, кроме крестиков чипов
/// и крестика общего сброса, открывает попап фильтров через [onTap].
///
/// Экраны: Операции → Доходы и расходы (общий фильтр).
class AppFilterField extends StatelessWidget {
  const AppFilterField({
    super.key,
    required this.placeholder,
    required this.semanticLabel,
    this.chips = const <Widget>[],
    this.onTap,
    this.onReset,
    this.resetTooltip = 'Сбросить фильтры',
    this.icon = LucideIcons.filter,
    this.enabled = true,
    this.placeholderAsValue = false,
  });

  /// Подпись пустого поля («Все фильтры»).
  final String placeholder;

  /// Семантика триггера (кнопка открытия фильтров).
  final String semanticLabel;

  /// Чипы выбранных фильтров; пустой список — плейсхолдер.
  final List<Widget> chips;

  final VoidCallback? onTap;

  /// Общий сброс всех фильтров: крестик в правом краю поля рядом с чипами
  /// (28.2). `null` — крестик не показывается.
  final VoidCallback? onReset;

  /// Тултип/семантика крестика общего сброса.
  final String resetTooltip;

  final IconData icon;

  /// Разрешает открытие поля; при `false` поле показывает disabled-состояние,
  /// не получает tap-action и сообщает Semantics `enabled: false`.
  final bool enabled;

  /// Показывать [placeholder] как выбранное значение (`bodyLarge/onSurface`)
  /// вместо приглушённого placeholder пустого фильтра. Используется
  /// `AppPeriodField`.
  final bool placeholderAsValue;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final scheme = theme.colorScheme;
    final empty = chips.isEmpty;
    final effectiveOnTap = enabled ? onTap : null;
    final effectiveOnReset = enabled ? onReset : null;
    final placeholderColor = enabled
        ? (placeholderAsValue ? scheme.onSurface : scheme.onSurfaceVariant)
        : scheme.onSurface.withValues(alpha: 0.38);
    final iconColor = enabled
        ? scheme.onSurfaceVariant
        : scheme.onSurface.withValues(alpha: 0.38);
    final decoration = WidgetStateProperty.resolveWith<Decoration>((states) {
      final disabled = !enabled || states.contains(WidgetState.disabled);
      return BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(
          alpha: disabled ? 0.2 : 0.4,
        ),
        border: Border.all(
          color: disabled ? scheme.outlineVariant : scheme.outline,
        ),
        borderRadius: AppRadii.input,
      );
    });
    return AppShadcnLocalTheme(
      child: Semantics(
        container: true,
        button: true,
        enabled: enabled,
        label: semanticLabel,
        onTap: effectiveOnTap,
        // Пустое поле: подпись кнопки — «Фильтры», плейсхолдер не дублируем
        // в семантике. С чипами — читаются и значения (22.77).
        excludeSemantics: empty && onReset == null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.controlHeight,
          ),
          child: Clickable(
            enabled: enabled,
            onPressed: effectiveOnTap,
            decoration: decoration,
            // Горизонтальный padding без вертикального: компактные чипсы
            // 28dp центрируются в поле высотой 36dp, а крестик сброса
            // получает высоту 36dp и ширину 48dp без роста поля (29.9).
            padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
              EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: empty
                      ? Row(
                          children: <Widget>[
                            Icon(icon, size: 18, color: iconColor),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: AppText(
                                placeholder,
                                style: theme.textTheme.bodyLarge.copyWith(
                                  color: placeholderColor,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        )
                      : Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: chips,
                        ),
                ),
                if (onReset != null) ...<Widget>[
                  const SizedBox(width: AppSpacing.xs),
                  AppTooltip(
                    message: resetTooltip,
                    child: Semantics(
                      container: true,
                      button: true,
                      enabled: enabled,
                      label: resetTooltip,
                      onTap: effectiveOnReset,
                      excludeSemantics: true,
                      child: AppInkWell(
                        onTap: effectiveOnReset,
                        borderRadius: BorderRadius.circular(AppRadii.sm),
                        child: SizedBox(
                          width: AppSpacing.minTouchTarget,
                          height: AppSpacing.controlHeight,
                          child: Center(
                            child: Icon(
                              LucideIcons.x,
                              size: 18,
                              color: enabled
                                  ? scheme.onSurfaceVariant
                                  : iconColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
