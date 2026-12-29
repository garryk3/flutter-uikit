// ignore_for_file: type=lint
// flutter_uikit: единственное место, где разрешены сырые виджеты дизайн-системы
// (см. doc/README.md).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:flutter_uikit/src/theme/app_theme.dart';
import 'package:flutter_uikit/src/theme/app_spacing.dart';
import 'package:flutter_uikit/src/widgets/app_text.dart';

/// Секция с заголовком — стандартный ритм экрана: заголовок (titleMedium) +
/// контент. Отступ заголовка секции сверху 12dp, снизу 4dp (24.2, doc/primitives.md).
///
/// Экраны: все экраны с группировкой контента — Dashboard, Настройки,
/// детали активов/операций, Аналитика, Ещё.
class AppSection extends StatelessWidget {
  const AppSection({
    super.key,
    required this.header,
    required this.child,
    this.padded = true,
    this.emphasized = false,
  });

  final String header;
  final Widget child;

  /// false — секция внутри контейнера, который уже даёт горизонтальный
  /// отступ (например, AppAdaptiveGrid на Главной), без двойного inset.
  final bool padded;

  /// true — крупный заголовок секции (titleLarge, 24.15): подписи блоков
  /// Главной («Обзор», «Информация» и т.д.) крупнее обычных секций.
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppSectionHeader(title: header, padded: padded, emphasized: emphasized),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: padded ? AppSpacing.md : 0),
          child: child,
        ),
      ],
    );
  }
}

/// Заголовок секции (titleMedium из темы — не «голый» Text).
///
/// Экраны: все перечисленные для [AppSection]; также отдельные заголовки
/// внутри форм (AppFormSection).
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.padded = true,
    this.emphasized = false,
  });

  final String title;

  /// false — заголовок внутри контейнера с готовым горизонтальным отступом.
  final bool padded;

  /// true — роль titleLarge (Главная, 24.15).
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final textTheme = AppTheme.of(context).textTheme;
    final TextStyle? style = emphasized
        ? textTheme.titleLarge
        : textTheme.titleMedium;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        padded ? AppSpacing.md : 0,
        AppSpacing.sm,
        padded ? AppSpacing.md : 0,
        AppSpacing.xxs,
      ),
      child: AppText(title, style: style),
    );
  }
}
