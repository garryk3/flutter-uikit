// ignore_for_file: type=lint
// glfuikit: единственное место, где разрешены сырые виджеты дизайн-системы
// (см. doc/README.md).
import 'package:flutter/widgets.dart';
import 'package:glfuikit/src/theme/app_spacing.dart';
import 'package:glfuikit/src/widgets/app_skeleton.dart';

/// Стандартный список заглушек первичной загрузки: [itemCount] блоков
/// [AppSkeleton] одинаковой высоты [itemHeight] с зазором [spacing] и внешним
/// отступом [padding].
///
/// Заглушки статичны (без анимаций), растянуты на доступную ширину и исключены
/// из Semantics через [AppSkeleton], поэтому TalkBack не читает их как текст.
/// При `itemCount: 0` виджет рендерит `SizedBox.shrink()` (без отступа).
/// Для нестандартных блоков (summary, графики) используйте [AppSkeleton]
/// напрямую.
///
/// Экраны: первичный loading списков операций, активов, целей, категорий,
/// валют, уведомлений, курсов и ревизий.
class AppSkeletonList extends StatelessWidget {
  /// Создаёт список заглушек; [itemCount] должен быть не меньше нуля.
  const AppSkeletonList({
    super.key,
    this.itemCount = 4,
    this.itemHeight = 56,
    this.spacing = AppSpacing.sm,
    this.padding = const EdgeInsets.all(AppSpacing.md),
  }) : assert(itemCount >= 0);

  /// Количество заглушек в списке; `0` рендерит `SizedBox.shrink()`.
  final int itemCount;

  /// Высота одной заглушки в логических пикселях (по умолчанию 56).
  final double itemHeight;

  /// Вертикальный зазор между соседними заглушками (по умолчанию
  /// [AppSpacing.sm]).
  final double spacing;

  /// Внешний отступ списка (по умолчанию `EdgeInsets.all(AppSpacing.md)`).
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    if (itemCount == 0) return const SizedBox.shrink();
    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (var i = 0; i < itemCount; i++) ...<Widget>[
            if (i > 0) SizedBox(height: spacing),
            AppSkeleton(width: double.infinity, height: itemHeight),
          ],
        ],
      ),
    );
  }
}
