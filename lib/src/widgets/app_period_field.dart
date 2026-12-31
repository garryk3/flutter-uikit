// ignore_for_file: type=lint
// glfuikit: единственное место, где разрешены сырые виджеты дизайн-системы
// (см. doc/README.md).
import 'package:flutter/widgets.dart';
import 'package:glfuikit/src/l10n/uikit_strings.dart';
import 'package:glfuikit/src/theme/app_spacing.dart';
import 'package:glfuikit/src/theme/app_theme.dart';
import 'package:glfuikit/src/widgets/app_button.dart';
import 'package:glfuikit/src/widgets/app_date_picker_field.dart';
import 'package:glfuikit/src/widgets/app_dialog.dart';
import 'package:glfuikit/src/widgets/app_filter_field.dart';
import 'package:glfuikit/src/widgets/app_text.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

/// Preset selected in [AppPeriodField] / [showAppPeriodDialog].
enum AppPeriodPreset { month, year, all, custom }

/// Inclusive date-only range [start]..[end].
final class AppDateRange {
  /// Создаёт включительный date-only диапазон [start]..[end]; границы
  /// нормализуются, `start > end` запрещён assert'ом.
  AppDateRange({required DateTime start, required DateTime end})
    : start = _dateOnly(start),
      end = _dateOnly(end) {
    assert(!this.start.isAfter(this.end), 'start must not be after end');
  }

  /// Date-only inclusive range normalized so that `start <= end`.
  factory AppDateRange.between(DateTime a, DateTime b) {
    final first = _dateOnly(a);
    final second = _dateOnly(b);
    return AppDateRange(
      start: first.isAfter(second) ? second : first,
      end: first.isAfter(second) ? first : second,
    );
  }

  /// Первый день диапазона (включительно, date-only).
  final DateTime start;

  /// Последний день диапазона (включительно, date-only).
  final DateTime end;

  /// Проверяет, входит ли календарный день [date] в диапазон.
  bool contains(DateTime date) {
    final day = _dateOnly(date);
    return !day.isBefore(start) && !day.isAfter(end);
  }

  /// Сравнивает диапазоны по границам [start] и [end].
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppDateRange && other.start == start && other.end == end;

  /// Хеш границ диапазона.
  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => '$start..$end';
}

/// Result of [AppPeriodField]: selected range and preset.
final class AppPeriodSelection {
  /// Создаёт результат выбора периода: диапазон и соответствующий пресет.
  const AppPeriodSelection({required this.range, required this.preset});

  /// Выбранный диапазон дат (date-only, включительно).
  final AppDateRange range;

  /// Пресет, которым получен [range], или [AppPeriodPreset.custom].
  final AppPeriodPreset preset;
}

/// Period picker field: shows the exact `start–end` range and opens a dialog
/// with presets Month / Year / All time and a custom date range.
///
/// The widget never formats dates itself: pass a feature `formatDate`
/// callback so visible labels stay owned by the app.
///
/// End of every preset is [today]; "All time" starts at [earliest] (or [today]
/// when omitted). Custom picks are bounded by `earliest ?? 1900-01-01` and
/// [today]; a custom range is normalized with [AppDateRange.between].
class AppPeriodField extends StatelessWidget {
  const AppPeriodField({
    super.key,
    required this.value,
    required this.today,
    this.earliest,
    required this.formatDate,
    this.onChanged,
    this.onSelected,
    this.label,
    this.enabled = true,
    this.fromLabel,
    this.toLabel,
  }) : assert(
         onChanged != null || onSelected != null,
         'Either onChanged or onSelected must be provided',
       );

  /// Currently displayed range.
  final AppDateRange value;

  /// "Today" — end of all presets and the upper bound for custom picks.
  final DateTime today;

  /// Start of the "All time" preset and lower bound for custom picks;
  /// `null` uses `1900-01-01` for custom picks and [today] for the preset.
  final DateTime? earliest;

  /// Ready label formatter provided by the feature; keeps business date
  /// formatting out of the design system.
  final String Function(DateTime date) formatDate;

  /// Called with the selected range when [onSelected] is null.
  final ValueChanged<AppDateRange>? onChanged;

  /// Full selection with preset; replaces [onChanged] when provided.
  final ValueChanged<AppPeriodSelection>? onSelected;

  /// Optional label above the field (same rhythm as selects).
  final String? label;

  /// Разрешает открывать диалог; при `false` триггер disabled и не получает
  /// Semantics tap-action.
  final bool enabled;

  /// Labels of the custom range fields; `null` uses
  /// [UIKitStrings.periodFrom]/[UIKitStrings.periodTo].
  final String? fromLabel, toLabel;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final text = _rangeText(value);
    final field = AppFilterField(
      enabled: enabled,
      placeholder: text,
      placeholderAsValue: true,
      semanticLabel: label == null ? text : '$label: $text',
      icon: shadcn.LucideIcons.calendarRange,
      onTap: enabled ? () => _open(context) : null,
    );
    return label == null
        ? field
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppText(label!, style: theme.textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.labelGap),
              field,
            ],
          );
  }

  String _rangeText(AppDateRange range) =>
      '${formatDate(range.start)}–${formatDate(range.end)}';

  Future<void> _open(BuildContext context) async {
    final box = context.findRenderObject();
    final anchorLeft = box is RenderBox && box.hasSize
        ? box.localToGlobal(Offset.zero).dx
        : null;
    final result = await showAppPeriodDialog(
      context,
      value: value,
      today: today,
      earliest: earliest,
      formatDate: formatDate,
      anchorLeft: anchorLeft,
      fromLabel: fromLabel,
      toLabel: toLabel,
    );
    if (result == null) return;
    final selected = onSelected;
    if (selected != null) {
      selected(result);
    } else {
      onChanged?.call(result.range);
    }
  }
}

/// Shows the period picker dialog and returns the selected range and preset,
/// or `null` on cancel.
Future<AppPeriodSelection?> showAppPeriodDialog(
  BuildContext context, {
  required AppDateRange value,
  required DateTime today,
  DateTime? earliest,
  required String Function(DateTime date) formatDate,
  double? anchorLeft,
  String? fromLabel,
  String? toLabel,
}) {
  final strings = UIKitStrings.of(context);
  return showAppDialog<AppPeriodSelection>(
    context: context,
    anchorLeft: anchorLeft,
    maxWidth: 420,
    builder: (context) => _PeriodDialog(
      value: value,
      today: _dateOnly(today),
      earliest: earliest == null ? null : _dateOnly(earliest),
      formatDate: formatDate,
      fromLabel: fromLabel ?? strings.periodFrom,
      toLabel: toLabel ?? strings.periodTo,
    ),
  );
}

class _PeriodDialog extends StatefulWidget {
  const _PeriodDialog({
    required this.value,
    required this.today,
    required this.earliest,
    required this.formatDate,
    required this.fromLabel,
    required this.toLabel,
  });

  final AppDateRange value;
  final DateTime today;
  final DateTime? earliest;
  final String Function(DateTime date) formatDate;
  final String fromLabel, toLabel;

  @override
  State<_PeriodDialog> createState() => _PeriodDialogState();
}

class _PeriodDialogState extends State<_PeriodDialog> {
  late AppDateRange _draft = widget.value;

  DateTime get _firstDate {
    final earliest = widget.earliest ?? DateTime(1900, 1, 1);
    return earliest.isAfter(widget.today) ? widget.today : earliest;
  }

  AppDateRange get _monthPreset => AppDateRange(
    start: DateTime(widget.today.year, widget.today.month, 1),
    end: widget.today,
  );

  AppDateRange get _yearPreset =>
      AppDateRange(start: DateTime(widget.today.year, 1, 1), end: widget.today);

  AppDateRange get _allPreset {
    final start = widget.earliest ?? widget.today;
    return AppDateRange(
      start: start.isAfter(widget.today) ? widget.today : start,
      end: widget.today,
    );
  }

  void _applyPreset(AppDateRange range, AppPeriodPreset preset) =>
      Navigator.of(context)
          .pop(AppPeriodSelection(range: range, preset: preset));

  @override
  Widget build(BuildContext context) {
    final strings = UIKitStrings.of(context);
    final theme = AppTheme.of(context);
    return AppDialog(
      title: AppText(
        strings.periodDialogTitle,
        style: theme.textTheme.titleLarge,
      ),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final buttons = <Widget>[
                AppButton(
                  label: strings.periodMonth,
                  variant: AppButtonVariant.tonal,
                  onPressed: () =>
                      _applyPreset(_monthPreset, AppPeriodPreset.month),
                ),
                AppButton(
                  label: strings.periodYear,
                  variant: AppButtonVariant.tonal,
                  onPressed: () =>
                      _applyPreset(_yearPreset, AppPeriodPreset.year),
                ),
                AppButton(
                  label: strings.periodAll,
                  variant: AppButtonVariant.tonal,
                  onPressed: () =>
                      _applyPreset(_allPreset, AppPeriodPreset.all),
                ),
              ];
              final scaled = MediaQuery.textScalerOf(context).scale(1) > 1.15;
              if (constraints.maxWidth < 300 || scaled) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    buttons[0],
                    const SizedBox(height: AppSpacing.xs),
                    buttons[1],
                    const SizedBox(height: AppSpacing.xs),
                    buttons[2],
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: buttons[0]),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: buttons[1]),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: buttons[2]),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          _AppDateRangeFields(
            fromLabel: widget.fromLabel,
            fromText: widget.formatDate(_draft.start),
            onFromChanged: (value) {
              setState(() {
                _draft = AppDateRange.between(value, _draft.end);
              });
            },
            toLabel: widget.toLabel,
            toText: widget.formatDate(_draft.end),
            onToChanged: (value) {
              setState(() {
                _draft = AppDateRange.between(_draft.start, value);
              });
            },
            firstDate: _firstDate,
            lastDate: widget.today,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppText(
            '${widget.formatDate(_draft.start)}–${widget.formatDate(_draft.end)}',
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
      actions: [
        AppButton(
          label: strings.cancel,
          variant: AppButtonVariant.text,
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppButton(
          label: strings.done,
          onPressed: () => Navigator.of(context).pop(
            AppPeriodSelection(range: _draft, preset: AppPeriodPreset.custom),
          ),
        ),
      ],
    );
  }
}

/// Two date fields («from» / «to») stacked on narrow width or large text.
class _AppDateRangeFields extends StatelessWidget {
  const _AppDateRangeFields({
    required this.fromLabel,
    required this.fromText,
    required this.onFromChanged,
    required this.toLabel,
    required this.toText,
    required this.onToChanged,
    required this.firstDate,
    required this.lastDate,
  });

  final String fromLabel, fromText, toLabel, toText;
  final ValueChanged<DateTime> onFromChanged, onToChanged;
  final DateTime firstDate, lastDate;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scaled = MediaQuery.textScalerOf(context).scale(1) > 1.15;
        final stack = constraints.maxWidth < 340 || scaled;
        final from = AppDatePickerField(
          label: fromLabel,
          valueText: fromText,
          firstDate: firstDate,
          lastDate: lastDate,
          onChanged: onFromChanged,
        );
        final to = AppDatePickerField(
          label: toLabel,
          valueText: toText,
          firstDate: firstDate,
          lastDate: lastDate,
          onChanged: onToChanged,
        );
        if (stack) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              from,
              const SizedBox(height: AppSpacing.sm),
              to,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: from),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: to),
          ],
        );
      },
    );
  }
}

DateTime _dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);
