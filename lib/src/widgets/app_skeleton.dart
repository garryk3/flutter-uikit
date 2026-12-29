// ignore_for_file: type=lint
// flutter_uikit: единственное место, где разрешены сырые виджеты дизайн-системы
// (см. doc/README.md).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:flutter_uikit/src/theme/app_theme.dart';
import 'package:flutter_uikit/src/theme/app_spacing.dart';

/// Заглушка первичной загрузки: статичный блок в surface-роли, исключён из
/// Semantics (не читается TalkBack как текст). Без анимации — спокойный
/// loading-фидбек без декоративного мерцания (doc/patterns.md).
///
/// Экраны: первичный loading всех экранов со списками/summary — Dashboard,
/// Операции, Активы, Цели, Аналитика, Аудит.
class AppSkeleton extends StatelessWidget {
  const AppSkeleton({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = AppRadii.sm,
  });

  final double width, height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppTheme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}
