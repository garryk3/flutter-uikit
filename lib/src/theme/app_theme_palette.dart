// ignore_for_file: type=lint
// Зона дизайн-токенов: выбор цветовой палитры приложения.
import 'package:flutter/widgets.dart';

/// Built-in color palette of the package theme.
///
/// [classic] is the restrained default palette (Zinc neutrals with green
/// accents and the configurable seed). [cheerful] is a warm, friendly palette
/// with cream surfaces and orange/teal/berry accents. Both palettes and both
/// brightnesses pass WCAG AA contrast checks (see
/// `test/theme/color_contrast_test.dart`).
enum AppThemePalette {
  /// Default restrained palette: Zinc neutrals with green accents.
  classic,

  /// Warm palette: cream surfaces with orange, teal and berry accents.
  cheerful,
}

/// Provides the selected [AppThemePalette] to descendants.
///
/// Place it above `ShadcnApp` (or together with the theme through
/// `AppShadcnThemeScope`): `AppThemeTokens.of` and `AppColorScheme.fromShadcn`
/// read the palette from this scope. Outside a scope,
/// [AppThemePalette.classic] is used, so existing consumers keep their colors.
class AppThemePaletteScope extends InheritedWidget {
  /// Creates a palette scope.
  const AppThemePaletteScope({
    super.key,
    required this.palette,
    required super.child,
  });

  /// The palette exposed to descendants.
  final AppThemePalette palette;

  /// The palette from the nearest scope, or [AppThemePalette.classic] when
  /// there is no scope above.
  static AppThemePalette of(BuildContext context) =>
      maybeOf(context) ?? AppThemePalette.classic;

  /// The palette from the nearest scope, or null when there is no scope above.
  static AppThemePalette? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<AppThemePaletteScope>()
      ?.palette;

  @override
  bool updateShouldNotify(AppThemePaletteScope oldWidget) =>
      palette != oldWidget.palette;
}
