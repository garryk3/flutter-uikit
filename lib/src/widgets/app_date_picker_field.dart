// ignore_for_file: type=lint
// glfuikit: единственное место, где разрешены сырые виджеты дизайн-системы
// (см. doc/README.md).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:glfuikit/src/l10n/uikit_strings.dart';
import 'package:glfuikit/src/theme/app_shadcn_theme.dart';
import 'package:glfuikit/src/theme/app_spacing.dart';
import 'package:glfuikit/src/theme/app_theme.dart';
import 'package:glfuikit/src/widgets/app_button.dart';
import 'package:glfuikit/src/widgets/app_dialog.dart';
import 'package:glfuikit/src/widgets/app_select.dart';
import 'package:glfuikit/src/widgets/app_text.dart';

/// Поле выбора даты: read-only контрол с иконкой календаря, открывает
/// shadcn-календарь в диалоге.
///
/// Отображаемое значение всегда равно [valueText]: подпись и формат даты
/// приходят готовыми из feature-слоя. Выбор даты сообщается через [onChanged];
/// после возврата из календаря поле не хранит собственного значения, поэтому
/// не подменяет формат и не расходится с состоянием формы.
///
/// Диапазон [firstDate]..[lastDate] кладётся в `stateBuilder` календаря
/// (вне диапазона даты disabled).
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

  Future<void> _open(BuildContext context) async {
    final picked = await showAppDialog<DateTime>(
      context: context,
      maxWidth: 420,
      builder: (dialogContext) =>
          _AppDatePickerDialog(firstDate: firstDate, lastDate: lastDate),
    );
    if (picked == null) return;
    onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final textTheme = theme.textTheme;
    return AppShadcnLocalTheme(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppText(label, style: textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.labelGap),
          AppSelectField(
            valueText: valueText,
            onTap: enabled ? () => _open(context) : null,
            trailing: Icon(
              LucideIcons.calendarDays,
              size: 18,
              color: enabled
                  ? theme.colorScheme.onSurfaceVariant
                  : theme.colorScheme.onSurface.withValues(alpha: 0.38),
            ),
            errorText: errorText,
            helperText: helperText,
          ),
        ],
      ),
    );
  }
}

class _AppDatePickerDialog extends StatefulWidget {
  const _AppDatePickerDialog({required this.firstDate, required this.lastDate});

  final DateTime firstDate, lastDate;

  @override
  State<_AppDatePickerDialog> createState() => _AppDatePickerDialogState();
}

class _AppDatePickerDialogState extends State<_AppDatePickerDialog> {
  DateTime? _selected;

  @override
  Widget build(BuildContext context) {
    final strings = UIKitStrings.of(context);
    return AppDialog(
      content: Theme(
        data: _datePickerDialogTheme(context),
        child: DatePickerDialog(
          initialViewType: CalendarViewType.date,
          selectionMode: CalendarSelectionMode.single,
          initialValue: _selected == null
              ? null
              : CalendarValue.single(_selected!),
          stateBuilder: (DateTime date) =>
              (date.isBefore(widget.firstDate) || date.isAfter(widget.lastDate))
              ? DateState.disabled
              : DateState.enabled,
          onChanged: (CalendarValue? value) {
            if (value == null) return;
            final date = (value as SingleCalendarValue).date;
            setState(() {
              _selected = DateTime(date.year, date.month, date.day);
            });
          },
        ),
      ),
      actions: [
        AppButton(
          label: strings.cancel,
          variant: AppButtonVariant.text,
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppButton(
          label: strings.done,
          onPressed: _selected == null
              ? null
              : () => Navigator.of(context).pop(_selected),
        ),
      ],
    );
  }
}

// shadcn CalendarGrid: 7 columns of 32·scaling. The calendar lives inside
// AppDialog: page SafeArea padding + AppDialog padding take 4·AppSpacing.lg
// horizontally. On narrow Android portrait screens the default 1.25 scaling
// would make the seven-column row wider than the dialog content and push the
// last weekday column outside the grid's hit-test bounds, so reduce scaling
// to fit the available content width.
const double _calendarWidth = 7 * 32;

ThemeData _datePickerDialogTheme(BuildContext context) {
  final theme = Theme.of(context);
  final media = MediaQueryData.fromView(View.of(context));
  final availableWidth =
      media.size.width - media.padding.horizontal - 4 * AppSpacing.lg;
  if (availableWidth <= 0) return theme;
  final maxScaling = availableWidth / _calendarWidth;
  if (theme.scaling <= maxScaling) return theme;
  return theme.copyWith(scaling: () => maxScaling);
}
