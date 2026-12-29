// ignore_for_file: type=lint
// flutter_uikit: единственное место, где разрешены сырые виджеты дизайн-системы
// (см. doc/README.md).
import 'package:shadcn_flutter/shadcn_flutter.dart';

/// Ленивая сетка с явным делегатом. Ячейки имеют bounded extent,
/// не зависящий от одной строки текста (doc/primitives.md).
///
/// Экраны: плотные сетки дочерних элементов на широких экранах —
/// Аналитика (категории), Категории, Активы (миниатюры при необходимости).
class AppGridView extends StatelessWidget {
  const AppGridView.builder({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.gridDelegate,
    this.padding,
    this.controller,
  });

  final int itemCount;
  final NullableIndexedWidgetBuilder itemBuilder;
  final SliverGridDelegate gridDelegate;
  final EdgeInsetsGeometry? padding;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      gridDelegate: gridDelegate,
      padding: padding,
      controller: controller,
    );
  }
}
