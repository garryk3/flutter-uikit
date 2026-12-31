// ignore_for_file: type=lint
// glfuikit: единственное место, где разрешены сырые виджеты дизайн-системы
// (см. doc/README.md).
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:glfuikit/src/theme/app_spacing.dart';
import 'package:glfuikit/src/widgets/app_button.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' show LucideIcons;

/// Сворачиваемая панель фильтров: [leading] (табы/сегменты), кнопка
/// «Показать/Скрыть» со счётчиком активных фильтров и раскрываемая панель с
/// полями [child].
///
/// Свёрнутая панель показывает только кнопку (и [leading]); раскрытая
/// ограничивает высоту содержимого доступной высотой минус [minContentExtent]
/// и скроллит его внутренне, не всплывая `ScrollNotification` к
/// `AppScrollAwareArea`. Кнопка несёт `Semantics(expanded:)`; при
/// `activeCount > 0` и [countLabelBuilder] подпись берётся из него. Анимация
/// раскрытия отключается при `MediaQuery.disableAnimations`.
///
/// В паре с `AppScrollAwareSection` передавайте `forceVisible: expanded`,
/// чтобы раскрытая панель не пряталась при скролле списка.
///
/// Экраны: журналы операций и доходов-расходов, сравнение активов, настройки.
class AppCollapsibleFilterPanel extends StatelessWidget {
  const AppCollapsibleFilterPanel({
    super.key,
    required this.expanded,
    required this.onExpandedChanged,
    required this.showLabel,
    required this.hideLabel,
    this.activeCount = 0,
    this.countLabelBuilder,
    this.leading,
    this.minContentExtent = 120,
    this.panelPadding = const EdgeInsets.symmetric(horizontal: AppSpacing.md),
    required this.child,
  }) : assert(activeCount >= 0, 'activeCount must not be negative'),
       assert(minContentExtent >= 0, 'minContentExtent must not be negative');

  /// Раскрыта ли панель фильтров.
  final bool expanded;

  /// Вызывается с новым состоянием при нажатии на переключатель.
  final ValueChanged<bool> onExpandedChanged;

  /// Подпись свёрнутого переключателя без активных фильтров.
  final String showLabel;

  /// Подпись раскрытого переключателя.
  final String hideLabel;

  /// Количество активных фильтров; при `> 0` заменяет [showLabel] на
  /// результат [countLabelBuilder].
  final int activeCount;

  /// Формирует подпись свёрнутого переключателя при `activeCount > 0`.
  final String Function(int activeCount)? countLabelBuilder;

  /// Необязательный блок над переключателем (табы/сегменты/заголовок).
  final Widget? leading;

  /// Минимальная высота, которую панель оставляет содержимому под шапкой.
  final double minContentExtent;

  /// Внутренние отступы переключателя и прокручиваемой панели.
  final EdgeInsetsGeometry panelPadding;

  /// Поля фильтров внутри раскрываемой панели.
  final Widget child;

  String get _toggleLabel {
    if (expanded) return hideLabel;
    if (activeCount > 0 && countLabelBuilder != null) {
      return countLabelBuilder!(activeCount);
    }
    return showLabel;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final reducedMotion = MediaQuery.disableAnimationsOf(context);
        final duration = reducedMotion
            ? Duration.zero
            : const Duration(milliseconds: 180);
        final bounded = constraints.hasBoundedHeight;
        final Widget panel = bounded
            ? Flexible(
                fit: FlexFit.loose,
                child: LayoutBuilder(
                  builder: (context, panelConstraints) {
                    final available = panelConstraints.hasBoundedHeight
                        ? panelConstraints.maxHeight
                        : double.infinity;
                    return _animatedPanel(
                      context,
                      duration: duration,
                      maxHeight: available == double.infinity
                          ? double.infinity
                          : math.max(
                              AppSpacing.minTouchTarget,
                              available - minContentExtent,
                            ),
                    );
                  },
                ),
              )
            : _animatedPanel(
                context,
                duration: duration,
                maxHeight: double.infinity,
              );
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (leading != null) leading!,
            Padding(
              padding: panelPadding,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: MergeSemantics(
                  child: Semantics(
                    expanded: expanded,
                    child: AppButton(
                      label: _toggleLabel,
                      icon: expanded
                          ? LucideIcons.chevronUp
                          : LucideIcons.chevronDown,
                      variant: AppButtonVariant.text,
                      onPressed: () => onExpandedChanged(!expanded),
                    ),
                  ),
                ),
              ),
            ),
            panel,
          ],
        );
      },
    );
  }

  Widget _animatedPanel(
    BuildContext context, {
    required Duration duration,
    required double maxHeight,
  }) {
    // Offstage сохраняет поддерево (и состояние неконтролируемых полей) при
    // сворачивании и убирает его из семантики/хит-теста; ExcludeFocus снимает
    // фокус со скрытых полей, TickerMode останавливает их анимации; высота
    // панели в свёрнутом виде — 0 через Offstage. Минимум minTouchTarget не
    // даёт нулевой высоты на коротком экране.
    final panel = ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Offstage(
        offstage: !expanded,
        child: ExcludeFocus(
          excluding: !expanded,
          child: TickerMode(
            enabled: expanded,
            child: NotificationListener<ScrollNotification>(
              onNotification: (_) => true,
              child: SingleChildScrollView(padding: panelPadding, child: child),
            ),
          ),
        ),
      ),
    );
    if (duration == Duration.zero) return panel;
    return ClipRect(
      child: AnimatedSize(
        duration: duration,
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        clipBehavior: Clip.hardEdge,
        child: panel,
      ),
    );
  }
}
