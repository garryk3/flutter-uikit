// ignore_for_file: type=lint
// glfuikit: единственное место, где разрешены сырые виджеты дизайн-системы
// (см. doc/README.md).
import 'package:flutter/widgets.dart';
import 'package:glfuikit/src/theme/app_spacing.dart';
import 'package:glfuikit/src/widgets/app_card.dart';
import 'package:glfuikit/src/widgets/app_divider.dart';

/// Группа строк списка в одной [AppCard] с разделителями между строками.
///
/// Карточка использует `padding: EdgeInsets.zero`, а строки растягиваются по
/// ширине (`CrossAxisAlignment.stretch`), поэтому вложенные `AppListTile`
/// выровнены по одной оси. [AppDivider] ставится только между соседними
/// детьми с одинаковым [dividerIndent] слева и справа; после последней строки
/// разделителя нет. Пустой список рендерит [SizedBox.shrink] без карточки,
/// один ребёнок — без разделителя. Семантика строк сохраняется в порядке
/// `children`; карточка не добавляет собственных подписей.
///
/// Экраны: Настройки, Ещё, Категории, Подкатегории.
class AppListCard extends StatelessWidget {
  /// Создаёт карточку из готовых строк; пустой [children] ничего не рендерит.
  const AppListCard({
    super.key,
    required this.children,
    this.dividerIndent = AppSpacing.md,
  });

  /// Строки списка в порядке сверху вниз.
  final List<Widget> children;

  /// Отступ разделителя слева и справа внутри карточки; по умолчанию 16dp.
  final double dividerIndent;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (var i = 0; i < children.length; i++) ...<Widget>[
            if (i > 0)
              AppDivider(indent: dividerIndent, endIndent: dividerIndent),
            children[i],
          ],
        ],
      ),
    );
  }
}
