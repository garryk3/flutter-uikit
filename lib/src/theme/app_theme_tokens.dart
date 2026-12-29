// ignore_for_file: type=lint
// Зона дизайн-токенов: единая точка чтения темы (см. doc/README.md, K2).
import 'package:flutter/widgets.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;
import 'package:glfuikit/src/theme/app_color_scheme.dart';
import 'package:glfuikit/src/theme/app_shadcn_theme.dart';
import 'package:glfuikit/src/theme/app_text_theme.dart';
import 'package:glfuikit/src/theme/app_theme_palette.dart';

/// Тема приложения для uikit/feature-кода: цветовые роли и текстовые роли.
///
/// До 22.6 код читал material `ThemeData`; теперь роли те же, но источник —
/// shadcn-тема (`ShadcnApp`). Точка входа одна — `AppTheme.of(context)`,
/// поэтому замена схемы не требует правок на 100+ call-site'ах.
class AppThemeTokens {
  const AppThemeTokens({required this.colorScheme, required this.textTheme});

  /// Creates tokens from a shadcn [shadcn.ThemeData].
  ///
  /// [palette] defaults to [AppThemePalette.classic] and must match the
  /// palette used to build [data]; `AppTheme.of` resolves both from the
  /// nearest [AppThemePaletteScope] and shadcn theme.
  factory AppThemeTokens.fromShadcn(
    shadcn.ThemeData data, {
    AppThemePalette palette = AppThemePalette.classic,
  }) => AppThemeTokens(
    colorScheme: AppColorScheme.fromShadcn(data.colorScheme, palette: palette),
    textTheme: AppTextTheme.fromShadcn(data.typography),
  );

  final AppColorScheme colorScheme;
  final AppTextTheme textTheme;

  /// Резолвит shadcn-тему из дерева; вне `ShadcnApp`/скоупа (unit-тесты
  /// отдельных виджетов) — тема по яркости системы, без assert.
  static AppThemeTokens of(BuildContext context) {
    final shadcn.ThemeData? scoped = context
        .dependOnInheritedWidgetOfExactType<shadcn.Theme>()
        ?.data;
    final palette = AppThemePaletteScope.of(context);
    return AppThemeTokens.fromShadcn(
      scoped ?? AppShadcnTheme.of(context, palette: palette),
      palette: palette,
    );
  }
}
