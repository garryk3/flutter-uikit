// ignore_for_file: type=lint
// glfuikit: единственное место, где разрешены сырые виджеты дизайн-системы
// (см. doc/README.md).
import 'package:flutter/widgets.dart';
import 'package:glfuikit/src/theme/app_spacing.dart';
import 'package:glfuikit/src/theme/app_theme.dart';
import 'package:glfuikit/src/widgets/app_box.dart';

/// Индикатор ввода PIN: [length] точек, из которых [filled] заполнено.
///
/// Заполненные точки окрашены в `primary` (или `error` при [hasError]),
/// пустые — в `onSurfaceVariant` (контраст ≥3:1 на surface в обеих темах).
/// Состояние ошибки не передаётся только цветом:
/// потребитель показывает текст ошибки и передаёт готовую строку
/// [semanticsLabel]. Точки [length] должны быть больше нуля, [filled] — в
/// диапазоне `0..length`; виджет также ограничивает значение при сборке.
/// При нехватке ширины точки переносятся на следующую строку (`Wrap`).
///
/// Экраны: AppLock (ввод PIN, подтверждение, управление PIN).
class AppPinDots extends StatelessWidget {
  /// Создаёт индикатор из [length] точек с [filled] заполненными.
  const AppPinDots({
    super.key,
    required this.length,
    required this.filled,
    required this.semanticsLabel,
    this.hasError = false,
  }) : assert(length > 0, 'length must be positive'),
       assert(filled >= 0 && filled <= length, 'filled must be in 0..length');

  /// Общее количество точек.
  final int length;

  /// Количество заполненных точек (`0..length`).
  final int filled;

  /// Готовая доступная подпись состояния от потребителя (l10n).
  final String semanticsLabel;

  /// Показывает заполненные точки цветом ошибки; текст ошибки — у потребителя.
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final scheme = AppTheme.of(context).colorScheme;
    final filledColor = hasError ? scheme.error : scheme.primary;
    final filledCount = filled.clamp(0, length);
    return Semantics(
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            for (var i = 0; i < length; i++)
              AppBox(
                width: AppSpacing.pinDotSize,
                height: AppSpacing.pinDotSize,
                borderRadius: BorderRadius.circular(AppSpacing.pinDotSize / 2),
                color: i < filledCount ? filledColor : scheme.onSurfaceVariant,
              ),
          ],
        ),
      ),
    );
  }
}
