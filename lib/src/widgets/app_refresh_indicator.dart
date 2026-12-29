// ignore_for_file: type=lint
// flutter_uikit: единственное место, где разрешены сырые виджеты дизайн-системы
// (см. doc/README.md).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:flutter_uikit/src/theme/app_shadcn_theme.dart';

/// Pull-to-refresh поверх ленивого списка. Не заменяет первичный
/// AppSkeleton (patterns.md §2).
///
/// Экраны: журналы и списки с обновляемыми данными — Операции, Активы,
/// Цели, Аналитика, Валюты (обновление курсов ЦБ).
class AppRefreshIndicator extends StatelessWidget {
  const AppRefreshIndicator({
    super.key,
    required this.child,
    required this.onRefresh,
  });

  final Widget child;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return AppShadcnLocalTheme(
      child: RefreshTrigger(onRefresh: onRefresh, child: child),
    );
  }
}
