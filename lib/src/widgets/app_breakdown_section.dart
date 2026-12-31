// ignore_for_file: type=lint
// glfuikit: единственное место, где разрешены сырые виджеты дизайн-системы
// (см. doc/README.md).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:glfuikit/src/theme/app_semantic_colors.dart';
import 'package:glfuikit/src/theme/app_spacing.dart';
import 'package:glfuikit/src/theme/app_theme.dart';
import 'package:glfuikit/src/theme/app_text_theme.dart';
import 'package:glfuikit/src/widgets/app_chip.dart';
import 'package:glfuikit/src/widgets/app_entity_color.dart';
import 'package:glfuikit/src/widgets/app_icon.dart';
import 'package:glfuikit/src/widgets/app_money_text.dart';
import 'package:glfuikit/src/widgets/app_pie_chart.dart';
import 'package:glfuikit/src/widgets/app_section.dart';
import 'package:glfuikit/src/widgets/app_text.dart';

/// Строка разбивки сумм для [AppBreakdownSection]: готовая подпись, сумма,
/// доля для диаграммы и опциональные иконка/цвет/бейдж.
final class AppBreakdownItem {
  /// Создаёт presentation-строку разбивки; все строки уже отформатированы
  /// потребителем.
  const AppBreakdownItem({
    required this.id,
    required this.label,
    required this.amountText,
    required this.share,
    this.percentText,
    this.icon,
    this.color,
    this.tone = AppMoneyTone.neutral,
    this.badgeLabel,
    this.semanticLabel,
  });

  /// Идентификатор элемента (для сектора диаграммы и ключей).
  final Object id;

  /// Подпись строки (имя категории и т.п.).
  final String label;

  /// Готовая отформатированная сумма.
  final String amountText;

  /// Доля для геометрии диаграммы; отрицательные значения используют по
  /// модулю, нулевые/нечисловые скрываются в диаграмме.
  final double share;

  /// Готовый процент для строки и текстовой альтернативы диаграммы; `null` —
  /// процент не показывается.
  final String? percentText;

  /// Иконка внутри цветного круглого бейджа; `null` — бейдж без иконки.
  final IconData? icon;

  /// Явный цвет бейджа/сектора; `null` — детерминированная палитра категорий
  /// по индексу строки.
  final Color? color;

  /// Денежный тон суммы.
  final AppMoneyTone tone;

  /// Опциональная подпись бейджа рядом с названием (например, «Архив»).
  final String? badgeLabel;

  /// Семантический ярлык суммы; `null` — читается [amountText].
  final String? semanticLabel;
}

/// Группа разбивки (например, доходы или расходы) с собственным заголовком,
/// опциональной кольцевой диаграммой и строками.
final class AppBreakdownGroup {
  /// Создаёт группу разбивки; порядок [items] сохраняется.
  const AppBreakdownGroup({
    required this.id,
    required this.title,
    required this.items,
    this.centerLabel,
    this.showPie = true,
    this.emptyText,
  });

  /// Идентификатор группы.
  final Object id;

  /// Заголовок группы.
  final String title;

  /// Строки группы в порядке отображения.
  final List<AppBreakdownItem> items;

  /// Подпись в центре кольца; `null` — полная круговая диаграмма.
  final String? centerLabel;

  /// Показывать ли кольцевую диаграмму над строками (при непустых [items]).
  final bool showPie;

  /// Текст пустой группы; `null` — под заголовком ничего не рендерится.
  final String? emptyText;
}

/// Секция разбивки сумм по категориям: заголовок, группы с кольцевой
/// диаграммой долей и строками (цветной бейдж/иконка, подпись с процентом,
/// сумма и опциональный бейдж).
///
/// Только presentation: группировка, сортировка, форматирование сумм и
/// процентов остаются у потребителя. Цвет строки — явный [AppBreakdownItem.color]
/// или детерминированная палитра категорий по индексу; сектор диаграммы и
/// бейдж строки всегда одного цвета. Диаграмма использует `AppPieChart` с
/// текстовой альтернативой `appPieChartSummary` и уважает
/// `MediaQuery.disableAnimations`. Каждая строка объединена `MergeSemantics`,
/// поэтому подпись, процент, бейдж и сумма читаются одним узлом.
///
/// Экраны: Аналитика (итоги cashflow по категориям).
class AppBreakdownSection extends StatelessWidget {
  /// Создаёт секцию разбивки; пустой [emptyText] показывается при пустых
  /// [groups] вместо скрытия секции.
  const AppBreakdownSection({
    super.key,
    required this.title,
    required this.groups,
    this.emptyText,
  });

  /// Заголовок секции.
  final String title;

  /// Группы разбивки в порядке отображения.
  final List<AppBreakdownGroup> groups;

  /// Текст пустого состояния, когда [groups] пуст; `null` — секция не
  /// рендерится.
  final String? emptyText;

  Color _colorFor(BuildContext context, AppBreakdownItem item, int index) =>
      item.color ?? resolveCategoryPaletteColor(context, null, index);

  Widget _rows(BuildContext context, AppBreakdownGroup group) {
    final theme = AppTheme.of(context);
    final textTheme = theme.textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (var i = 0; i < group.items.length; i++)
          _BreakdownRow(
            item: group.items[i],
            color: _colorFor(context, group.items[i], i),
            textTheme: textTheme,
            onSurface: theme.colorScheme.onSurface,
          ),
      ],
    );
  }

  Widget _pie(
    BuildContext context,
    AppBreakdownGroup group,
    List<Color> colors,
  ) {
    final slices = <AppPieSlice>[
      for (var i = 0; i < group.items.length; i++)
        AppPieSlice(
          id: group.items[i].id,
          label: group.items[i].label,
          value: group.items[i].share.abs(),
          percentText: group.items[i].percentText ?? '',
          color: colors[i],
        ),
    ];
    return AppPieChart(
      slices: slices,
      centerText: group.centerLabel,
      accessibleSummary: appPieChartSummary('$title: ${group.title}', slices),
    );
  }

  Widget _group(BuildContext context, AppBreakdownGroup group) {
    final theme = AppTheme.of(context);
    final textTheme = theme.textTheme;
    final colors = <Color>[
      for (var i = 0; i < group.items.length; i++)
        _colorFor(context, group.items[i], i),
    ];
    final empty = group.emptyText;
    return Column(
      key: ValueKey<Object>(group.id),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppText(group.title, style: textTheme.titleSmall),
        const SizedBox(height: AppSpacing.xs),
        if (group.items.isEmpty)
          if (empty != null)
            AppText(
              empty,
              style: textTheme.bodyMedium.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else
            const SizedBox.shrink()
        else ...<Widget>[
          if (group.showPie) ...<Widget>[
            _pie(context, group, colors),
            const SizedBox(height: AppSpacing.sm),
          ],
          _rows(context, group),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (groups.isEmpty) {
      final text = emptyText;
      if (text == null) return const SizedBox.shrink();
      final theme = AppTheme.of(context);
      return AppSection(
        header: title,
        child: AppText(
          text,
          style: theme.textTheme.bodyMedium.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }
    return AppSection(
      header: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (var i = 0; i < groups.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: AppSpacing.lg),
            _group(context, groups[i]),
          ],
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.item,
    required this.color,
    required this.textTheme,
    required this.onSurface,
  });

  final AppBreakdownItem item;
  final Color color;
  final AppTextTheme textTheme;
  final Color onSurface;

  static const double _badgeSize = 28;
  static const double _minLabelWidth = 48;

  double _amountWidth(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(text: item.amountText, style: textTheme.bodyMedium),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  Widget _badge() => ExcludeSemantics(
    child: SizedBox(
      width: _badgeSize,
      height: _badgeSize,
      child: DecoratedBox(
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: item.icon == null
            ? const SizedBox.shrink()
            : Center(
                child: AppIcon(
                  item.icon!,
                  size: 16,
                  color: contrastOnEntityColor(color),
                ),
              ),
      ),
    ),
  );

  Widget _labelBlock() {
    final percent = item.percentText;
    final label = percent == null || percent.isEmpty
        ? item.label
        : '${item.label} ($percent)';
    final badgeLabel = item.badgeLabel;
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xxs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        AppText(label, style: textTheme.bodyMedium.copyWith(color: onSurface)),
        if (badgeLabel != null) AppChip(label: badgeLabel),
      ],
    );
  }

  Widget _amount() => AppMoneyText(
    item.amountText,
    style: textTheme.bodyMedium,
    textAlign: TextAlign.end,
    tone: item.tone,
    semanticsLabel: item.semanticLabel,
  );

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final inline =
                constraints.maxWidth >=
                _badgeSize +
                    AppSpacing.xs +
                    _minLabelWidth +
                    AppSpacing.sm +
                    _amountWidth(context);
            if (inline) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _badge(),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xxs),
                      child: _labelBlock(),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _amount(),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _badge(),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _labelBlock(),
                      const SizedBox(height: AppSpacing.xxs),
                      Align(alignment: Alignment.centerRight, child: _amount()),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
