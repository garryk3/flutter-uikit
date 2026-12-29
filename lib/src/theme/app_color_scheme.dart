// ignore_for_file: type=lint
// Зона дизайн-токенов: роли M3-имён поверх shadcn-темы (см. doc/foundations.md).
import 'package:flutter/widgets.dart';
import 'package:glfuikit/src/theme/app_theme_palette.dart';
import 'package:glfuikit/src/theme/app_theme_palette_tokens.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

/// Semantic color roles of the package in Material 3 lineage.
///
/// Neutrals come from the shadcn scheme; accent roles (`primary`, `secondary`,
/// `tertiary`, `error` and their containers) come from the active
/// [AppThemePalette]. In `classic` these are the restrained green/teal/olive
/// roles; in `cheerful` they are the warm orange/teal/berry roles (and
/// `primary` follows the explicit `seedColor` when one is supplied).
///
/// Feature and widget code reads these roles through `AppTheme.of(context)` so
/// no call site depends on a concrete palette.
class AppColorScheme {
  const AppColorScheme({
    required this.brightness,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.tertiary,
    required this.onTertiary,
    required this.tertiaryContainer,
    required this.onTertiaryContainer,
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.surface,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.surfaceContainerLowest,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.outline,
    required this.outlineVariant,
    required this.inverseSurface,
    required this.onInverseSurface,
    required this.surfaceTint,
    required this.scrim,
    required this.shadow,
  });

  /// Builds app roles from a shadcn color scheme and the active palette.
  ///
  /// [palette] defaults to [AppThemePalette.classic]. For
  /// [AppThemePalette.cheerful] warm surfaces and accents are used, and
  /// `primary`/`onPrimary` follow [scheme] so an explicit `seedColor` stays in
  /// sync with shadcn widgets.
  factory AppColorScheme.fromShadcn(
    shadcn.ColorScheme scheme, {
    AppThemePalette palette = AppThemePalette.classic,
  }) {
    final bool light = scheme.brightness == Brightness.light;
    return switch (palette) {
      AppThemePalette.classic => _classic(scheme, light),
      AppThemePalette.cheerful => _cheerful(scheme),
    };
  }

  static AppColorScheme _classic(shadcn.ColorScheme scheme, bool light) {
    return AppColorScheme(
      brightness: scheme.brightness,
      primary: light ? const Color(0xFF3C6939) : const Color(0xFFA1D39A),
      onPrimary: light ? const Color(0xFFFFFFFF) : const Color(0xFF0A390F),
      primaryContainer: light
          ? const Color(0xFFBCF0B4)
          : const Color(0xFF245024),
      onPrimaryContainer: light
          ? const Color(0xFF245024)
          : const Color(0xFFBCF0B4),
      secondary: light ? const Color(0xFF52634F) : const Color(0xFFBACCB3),
      onSecondary: light ? const Color(0xFFFFFFFF) : const Color(0xFF253423),
      secondaryContainer: light
          ? const Color(0xFFD6E8CE)
          : const Color(0xFF3B4B38),
      onSecondaryContainer: light
          ? const Color(0xFF3B4B38)
          : const Color(0xFFD6E8CE),
      // Расход ≠ error: бирюзовая пара утверждена doc/foundations.md.
      tertiary: light ? const Color(0xFF38656A) : const Color(0xFFA0CFD4),
      onTertiary: light ? const Color(0xFFFFFFFF) : const Color(0xFF00363B),
      tertiaryContainer: light
          ? const Color(0xFFBCEBF0)
          : const Color(0xFF1F4D52),
      onTertiaryContainer: light
          ? const Color(0xFF1F4D52)
          : const Color(0xFFBCEBF0),
      // Семантическая ошибка: читаемый красный, не декоративный destructive.
      error: light ? const Color(0xFFBA1A1A) : const Color(0xFFFFB4AB),
      onError: light ? const Color(0xFFFFFFFF) : const Color(0xFF690005),
      errorContainer: light ? const Color(0xFFFFDAD6) : const Color(0xFF93000A),
      onErrorContainer: light
          ? const Color(0xFF93000A)
          : const Color(0xFFFFDAD6),
      surface: scheme.background,
      onSurface: scheme.foreground,
      // Светлое значение затемнено в AppShadcnTheme._base (22.32):
      // сырой Zinc-500 не проходил 4.5:1 на surfaceContainerHighest.
      onSurfaceVariant: scheme.mutedForeground,
      surfaceContainerLowest: scheme.background,
      surfaceContainerLow: scheme.card,
      surfaceContainer: scheme.card,
      surfaceContainerHigh: scheme.popover,
      surfaceContainerHighest: scheme.muted,
      outline: scheme.input,
      outlineVariant: scheme.border,
      inverseSurface: scheme.foreground,
      onInverseSurface: scheme.background,
      surfaceTint: scheme.primary,
      scrim: const Color(0xFF000000),
      shadow: const Color(0xFF000000),
    );
  }

  static AppColorScheme _cheerful(shadcn.ColorScheme scheme) {
    final bool light = scheme.brightness == Brightness.light;
    final tokens = light ? cheerfulLightTokens : cheerfulDarkTokens;
    return AppColorScheme(
      brightness: scheme.brightness,
      // Follow the built theme's primary/onPrimary so an explicit seedColor is
      // not contradicted by the palette defaults.
      primary: scheme.primary,
      onPrimary: scheme.primaryForeground,
      primaryContainer: tokens.primaryContainer,
      onPrimaryContainer: tokens.onPrimaryContainer,
      secondary: tokens.secondaryAccent,
      onSecondary: tokens.onSecondaryAccent,
      secondaryContainer: tokens.secondaryContainer,
      onSecondaryContainer: tokens.onSecondaryContainer,
      tertiary: tokens.tertiaryAccent,
      onTertiary: tokens.onTertiaryAccent,
      tertiaryContainer: tokens.tertiaryContainer,
      onTertiaryContainer: tokens.onTertiaryContainer,
      error: tokens.error,
      onError: tokens.onError,
      errorContainer: tokens.errorContainer,
      onErrorContainer: tokens.onErrorContainer,
      surface: tokens.background,
      onSurface: tokens.foreground,
      onSurfaceVariant: tokens.mutedForeground,
      surfaceContainerLowest: tokens.background,
      surfaceContainerLow: tokens.card,
      surfaceContainer: tokens.card,
      surfaceContainerHigh: tokens.popover,
      surfaceContainerHighest: tokens.muted,
      outline: tokens.input,
      outlineVariant: tokens.border,
      inverseSurface: tokens.inverseSurface,
      onInverseSurface: tokens.onInverseSurface,
      surfaceTint: scheme.primary,
      scrim: const Color(0xFF000000),
      shadow: const Color(0xFF000000),
    );
  }

  final Brightness brightness;
  final Color primary, onPrimary, primaryContainer, onPrimaryContainer;
  final Color secondary, onSecondary, secondaryContainer, onSecondaryContainer;
  final Color tertiary, onTertiary, tertiaryContainer, onTertiaryContainer;
  final Color error, onError, errorContainer, onErrorContainer;
  final Color surface, onSurface, onSurfaceVariant;
  final Color surfaceContainerLowest, surfaceContainerLow, surfaceContainer;
  final Color surfaceContainerHigh, surfaceContainerHighest;
  final Color outline, outlineVariant;
  final Color inverseSurface, onInverseSurface;
  final Color surfaceTint, scrim, shadow;
}
