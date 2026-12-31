// ignore_for_file: type=lint
// glfuikit: единственное место, где разрешены сырые виджеты дизайн-системы
// (см. doc/README.md).
import 'package:flutter/widgets.dart';
import 'package:glfuikit/src/theme/app_spacing.dart';
import 'package:glfuikit/src/theme/app_theme_tokens.dart';
import 'package:glfuikit/src/widgets/app_card.dart';
import 'package:glfuikit/src/widgets/app_divider.dart';
import 'package:glfuikit/src/widgets/app_equal_height_row.dart';

/// Информационная карточка-сетка: ячейки в одной [AppCard] с разделителями.
///
/// На ширине `< AppSpacing.twoColumnBreakpoint` ячейки идут одной колонкой
/// с горизонтальными разделителями. На ширине `>= AppSpacing.twoColumnBreakpoint`
/// — по две равные по высоте ячейки в строке с вертикальным разделителем;
/// нечётная последняя ячейка занимает всю ширину строки. Пустой список
/// рендерит [SizedBox.shrink] без карточки. Ширина измеряется через
/// [LayoutBuilder] по фактическим ограничениям контейнера, а не по ширине
/// экрана. Семантика ячеек сохраняется в порядке списка.
///
/// Экраны: Главная (группа «Информация»).
class AppInfoGrid extends StatelessWidget {
  /// Создаёт сетку из готовых ячеек; пустой [children] ничего не рендерит.
  const AppInfoGrid({super.key, required this.children});

  /// Ячейки в порядке чтения сверху вниз, слева направо.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return AppCard(
      padding: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final twoColumns =
              constraints.hasBoundedWidth &&
              constraints.maxWidth >= AppSpacing.twoColumnBreakpoint;
          if (!twoColumns) return _singleColumn();
          return _twoColumns(context);
        },
      ),
    );
  }

  Widget _singleColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (var i = 0; i < children.length; i++) ...<Widget>[
          if (i > 0) const AppDivider(),
          children[i],
        ],
      ],
    );
  }

  Widget _twoColumns(BuildContext context) {
    final scheme = AppThemeTokens.of(context).colorScheme;
    const thickness = AppSpacing.dividerThickness;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (var i = 0; i < children.length; i += 2) ...<Widget>[
          if (i > 0) const AppDivider(),
          AppEqualHeightRow(
            gap: thickness,
            divider: SizedBox(
              width: thickness,
              child: ColoredBox(color: scheme.outlineVariant),
            ),
            first: children[i],
            second: i + 1 < children.length ? children[i + 1] : null,
          ),
        ],
      ],
    );
  }
}
