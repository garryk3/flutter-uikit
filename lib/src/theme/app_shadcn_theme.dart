// ignore_for_file: type=lint
// Зона дизайн-токенов: shadcn-тема пакета.
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:flutter_uikit/src/theme/app_semantic_colors.dart';
import 'package:flutter_uikit/src/theme/app_text_theme.dart';
import 'package:flutter_uikit/src/theme/app_theme.dart';

/// shadcn-тема пакета: пресет Zinc + бренд-токен на primary.
///
/// Радиусы и размеры — дефолты shadcn; под токены настраиваются цвета
/// (`primary` = переданный [seedColor], `primaryForeground` — белый для
/// контраста) и компактная типографическая шкала [AppTextTheme], чтобы
/// сырые контролы shadcn были меньше вместе с ролями.
abstract final class AppShadcnTheme {
  static ThemeData light({Color seedColor = AppTheme.defaultSeedColor}) =>
      _base(ColorSchemes.lightZinc, seedColor);

  static ThemeData dark({Color seedColor = AppTheme.defaultSeedColor}) =>
      _base(ColorSchemes.darkZinc, seedColor);

  /// Резолвит shadcn-тему по яркости системы (как в [AppShadcnThemeScope]).
  static ThemeData of(
    BuildContext context, {
    Color seedColor = AppTheme.defaultSeedColor,
  }) => MediaQuery.platformBrightnessOf(context) == Brightness.dark
      ? dark(seedColor: seedColor)
      : light(seedColor: seedColor);

  static ThemeData _base(ColorScheme scheme, Color seedColor) => ThemeData(
    colorScheme: scheme.copyWith(
      primary: () => seedColor,
      primaryForeground: () => const Color(0xFFFFFFFF),
      // Светлый mutedForeground пакета (Zinc-500 #71717A) на треке
      // сегментов (muted #F4F4F5) даёт 4.40:1 — ниже нормы WCAG AA
      // 4.5:1. Zinc-600 на той же паре — 7.0:1, иерархия вторичного текста
      // сохраняется; тёмная тема проходит (5.8:1) и не меняется.
      // `AppColorScheme` читает это значение как onSurfaceVariant.
      mutedForeground: scheme.brightness == Brightness.light
          ? () => const Color(0xFF52525B)
          : null,
    ),
    typography: AppTextTheme.compactTypography(const Typography.geist()),
  );
}

/// Ставит shadcn-тему и семантические токены в дерево, не трогая
/// material-тему `MaterialApp`.
class AppShadcnThemeScope extends StatelessWidget {
  const AppShadcnThemeScope({
    super.key,
    this.seedColor = AppTheme.defaultSeedColor,
    required this.child,
  });

  final Color seedColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = MediaQuery.platformBrightnessOf(context);
    return Theme(
      data: brightness == Brightness.dark
          ? AppShadcnTheme.dark(seedColor: seedColor)
          : AppShadcnTheme.light(seedColor: seedColor),
      child: AppSemanticColorsScope(
        colors: AppSemanticColors.of(context),
        child: child,
      ),
    );
  }
}

/// Точечная обёртка для shadcn-компонентов вне `ShadcnApp` (тесты,
/// отдельные host-приложения).
///
/// Ставит тему и shadcn-локализации, если выше по дереву их нет.
class AppShadcnLocalTheme extends StatelessWidget {
  const AppShadcnLocalTheme({
    super.key,
    this.seedColor = AppTheme.defaultSeedColor,
    required this.child,
  });

  final Color seedColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    Widget result = child;
    final bool hasTheme =
        context.dependOnInheritedWidgetOfExactType<Theme>() != null;
    if (!hasTheme) {
      result = Theme(
        data: AppShadcnTheme.of(context, seedColor: seedColor),
        child: result,
      );
    }
    if (ShadcnLocalizations.maybeOf(context) == null) {
      result = Localizations.override(
        context: context,
        delegates: const <LocalizationsDelegate<dynamic>>[
          ShadcnLocalizations.delegate,
        ],
        child: result,
      );
    }
    return result;
  }
}
