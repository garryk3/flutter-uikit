// ignore_for_file: type=lint
// glfuikit: единственное место, где разрешены сырые виджеты дизайн-системы
// (см. doc/README.md).
import 'dart:math' as math;

import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:glfuikit/src/theme/app_shadcn_theme.dart';
import 'package:glfuikit/src/theme/app_spacing.dart';
import 'package:glfuikit/src/theme/app_theme.dart';
import 'package:glfuikit/src/widgets/app_text.dart';

/// Поле выбора даты: read-only инпут с иконкой календаря, открывает shadcn
/// date picker (RU-локаль из MaterialApp). Возвращает DateTime без
/// бизнес-конвертации — ViewModel преобразует LocalDate (inputs.md §2).
///
/// Отображаемое значение — [valueText] (подпись приходит готовой из feature,
/// K1: сигнатура без DateTime value — поле показывает placeholder, пока
/// значение не выбрано). Диапазон [firstDate]..[lastDate] кладётся в
/// `stateBuilder` календаря (вне диапазона даты disabled).
///
/// Экраны: TransactionForm, TransferForm, CashflowForm (дата операции),
/// ValuationForm (дата оценки), GoalForm (targetDate), фильтры периода
/// Аналитики.
class AppDatePickerField extends StatelessWidget {
  const AppDatePickerField({
    super.key,
    required this.label,
    required this.valueText,
    required this.firstDate,
    required this.lastDate,
    required this.onChanged,
    this.errorText,
    this.helperText,
    this.enabled = true,
  });

  final String label, valueText;
  final DateTime firstDate, lastDate;
  final ValueChanged<DateTime> onChanged;
  final String? errorText, helperText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final textTheme = theme.textTheme;
    final below = errorText ?? helperText;
    return AppShadcnLocalTheme(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppText(label, style: textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.labelGap),
          // Компактный триггер 32dp (24.2): дефолтная обвязка OutlineButton
          // в shadcn-пикере даёт ~42dp; вертикальный padding xxs — вровень
          // с остальными контролами полей, а внешняя высота фиксирует
          // controlHeight при любом line-height.
          SizedBox(
            height: AppSpacing.controlHeight,
            child: ComponentTheme<OutlineButtonTheme>(
              data: OutlineButtonTheme(
                padding: (context, states, resolved) => EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xxs,
                ),
              ),
              child: Builder(
                builder: (context) => Theme(
                  data: _datePickerDialogTheme(context),
                  child: DatePicker(
                    value: null,
                    enabled: enabled,
                    placeholder: AppText(
                      valueText,
                      style: textTheme.bodyLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    stateBuilder: (DateTime date) =>
                        (date.isBefore(firstDate) || date.isAfter(lastDate))
                        ? DateState.disabled
                        : DateState.enabled,
                    onChanged: (DateTime? picked) {
                      if (picked != null) onChanged(picked);
                    },
                  ),
                ),
              ),
            ),
          ),
          if (below != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xxs),
            AppText(
              below,
              style: errorText == null
                  ? textTheme.bodySmall
                  : textTheme.bodySmall.copyWith(
                      color: theme.colorScheme.error,
                    ),
            ),
          ],
        ],
      ),
    );
  }
}

// shadcn CalendarGrid: 7 columns of 32·scaling; DialogRoute outer + AlertDialog
// inner padding = 5·baseContainerPadding·scaling, plus a 1dp border on each
// side of the modal container. On mobile (scaling 1.25) the default
// (226 + 5·16)·1.25 = 382.5dp footprint overflows 360/320dp portrait screens,
// shifting the calendar right and pushing the last weekday column outside the
// grid's hit-test bounds. Shrink dialog padding first, then scaling only when
// the padding floor is not enough.
const double _calendarBaseWidth = 7 * 32 + 2;
const double _dialogChromePaddingFactor = 5;

ThemeData _datePickerDialogTheme(BuildContext context) {
  final theme = Theme.of(context);
  final media = MediaQueryData.fromView(View.of(context));
  final availableWidth = media.size.width - media.padding.horizontal;
  if (availableWidth <= 0) return theme;

  final density = theme.density;
  final minPadding = math.min(density.baseContainerPadding, AppSpacing.xs);
  final maxPaddingAtCurrentScaling =
      (availableWidth / theme.scaling - _calendarBaseWidth) /
      _dialogChromePaddingFactor;
  if (maxPaddingAtCurrentScaling >= minPadding) {
    return theme.copyWith(
      density: () => density.copyWith(
        baseContainerPadding: () =>
            math.min(density.baseContainerPadding, maxPaddingAtCurrentScaling),
      ),
    );
  }
  final scaling = math.min(
    theme.scaling,
    availableWidth /
        (_calendarBaseWidth + _dialogChromePaddingFactor * minPadding),
  );
  return theme.copyWith(
    scaling: () => scaling,
    density: () => density.copyWith(baseContainerPadding: () => minPadding),
  );
}
