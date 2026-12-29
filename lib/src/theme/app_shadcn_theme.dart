// ignore_for_file: type=lint
// Зона дизайн-токенов: shadcn-тема пакета.
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:glfuikit/src/theme/app_semantic_colors.dart';
import 'package:glfuikit/src/theme/app_text_theme.dart';
import 'package:glfuikit/src/theme/app_theme.dart';
import 'package:glfuikit/src/theme/app_theme_palette.dart';
import 'package:glfuikit/src/theme/app_theme_palette_tokens.dart';

/// shadcn theme builders for the package.
///
/// [light], [dark] and [of] build a shadcn [ThemeData] with compact
/// [AppTextTheme] typography. [AppThemePalette.classic] (default) uses the
/// Zinc presets with [AppTheme.defaultSeedColor] or an explicit [seedColor]
/// as primary. [AppThemePalette.cheerful] uses warm cream surfaces and
/// orange/teal/berry accents; an explicit [seedColor] overrides its primary
/// and the foreground is picked for WCAG contrast.
///
/// Pair the palette passed here with an [AppThemePaletteScope] above the
/// widget tree (or let [AppShadcnThemeScope] install both), otherwise
/// [AppTheme.of] resolves the `classic` accent roles.
abstract final class AppShadcnTheme {
  /// Creates the light theme.
  ///
  /// [seedColor] defaults to the active palette's primary; [palette]
  /// defaults to [AppThemePalette.classic].
  static ThemeData light({
    Color? seedColor,
    AppThemePalette palette = AppThemePalette.classic,
  }) => _base(ColorSchemes.lightZinc, seedColor, palette);

  /// Creates the dark theme.
  ///
  /// [seedColor] defaults to the active palette's primary; [palette]
  /// defaults to [AppThemePalette.classic].
  static ThemeData dark({
    Color? seedColor,
    AppThemePalette palette = AppThemePalette.classic,
  }) => _base(ColorSchemes.darkZinc, seedColor, palette);

  /// Resolves the light or dark theme from [MediaQuery.platformBrightnessOf].
  ///
  /// [seedColor] and [palette] have the same meaning as in [light]/[dark].
  static ThemeData of(
    BuildContext context, {
    Color? seedColor,
    AppThemePalette palette = AppThemePalette.classic,
  }) => MediaQuery.platformBrightnessOf(context) == Brightness.dark
      ? dark(seedColor: seedColor, palette: palette)
      : light(seedColor: seedColor, palette: palette);

  static ThemeData _base(
    ColorScheme scheme,
    Color? seedColor,
    AppThemePalette palette,
  ) {
    return switch (palette) {
      AppThemePalette.classic => _classicTheme(scheme, seedColor),
      AppThemePalette.cheerful => _cheerfulTheme(scheme.brightness, seedColor),
    };
  }

  static ThemeData _classicTheme(ColorScheme scheme, Color? seedColor) {
    final effectiveSeed = seedColor ?? AppTheme.defaultSeedColor;
    return ThemeData(
      colorScheme: scheme.copyWith(
        primary: () => effectiveSeed,
        primaryForeground: () => _foregroundFor(effectiveSeed),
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

  static ThemeData _cheerfulTheme(Brightness brightness, Color? seedColor) {
    final playful = _cheerfulScheme(brightness);
    final primary = seedColor ?? playful.primary;
    return ThemeData(
      colorScheme: playful.copyWith(
        primary: () => primary,
        primaryForeground: () => seedColor == null
            ? playful.primaryForeground
            : _foregroundFor(primary),
      ),
      typography: AppTextTheme.compactTypography(const Typography.geist()),
    );
  }

  /// Picks black or white content for [background] using the WCAG equal
  /// contrast luminance threshold (0.179).
  static Color _foregroundFor(Color background) =>
      background.computeLuminance() > 0.179
      ? const Color(0xFF000000)
      : const Color(0xFFFFFFFF);

  /// Warm `cheerful` shadcn scheme built from [cheerfulLightTokens] /
  /// [cheerfulDarkTokens]; all text/background pairs pass WCAG AA.
  static ColorScheme _cheerfulScheme(Brightness brightness) {
    final bool light = brightness == Brightness.light;
    final tokens = light ? cheerfulLightTokens : cheerfulDarkTokens;
    return ColorScheme(
      brightness: brightness,
      background: tokens.background,
      foreground: tokens.foreground,
      card: tokens.card,
      cardForeground: tokens.cardForeground,
      popover: tokens.popover,
      popoverForeground: tokens.popoverForeground,
      primary: tokens.primary,
      primaryForeground: tokens.onPrimary,
      secondary: tokens.secondarySurface,
      secondaryForeground: tokens.onSecondarySurface,
      muted: tokens.muted,
      mutedForeground: tokens.mutedForeground,
      accent: tokens.accentSurface,
      accentForeground: tokens.onAccentSurface,
      destructive: tokens.error,
      destructiveForeground: tokens.onError,
      border: tokens.border,
      input: tokens.input,
      ring: tokens.ring,
      chart1: tokens.chart1,
      chart2: tokens.chart2,
      chart3: tokens.chart3,
      chart4: tokens.chart4,
      chart5: tokens.chart5,
    );
  }
}

/// Installs the shadcn theme, [AppThemePaletteScope] and semantic color scope
/// without touching a Material theme.
class AppShadcnThemeScope extends StatelessWidget {
  const AppShadcnThemeScope({
    super.key,
    this.seedColor,
    this.palette,
    required this.child,
  });

  /// Optional brand seed; when null, the active palette's primary is used.
  final Color? seedColor;

  /// Optional palette override; when null, inherited from an enclosing
  /// [AppThemePaletteScope] or [AppThemePalette.classic].
  final AppThemePalette? palette;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = MediaQuery.platformBrightnessOf(context);
    final effectivePalette =
        palette ??
        AppThemePaletteScope.maybeOf(context) ??
        AppThemePalette.classic;
    return AppThemePaletteScope(
      palette: effectivePalette,
      child: Theme(
        data: brightness == Brightness.dark
            ? AppShadcnTheme.dark(
                seedColor: seedColor,
                palette: effectivePalette,
              )
            : AppShadcnTheme.light(
                seedColor: seedColor,
                palette: effectivePalette,
              ),
        child: Builder(
          builder: (context) => AppSemanticColorsScope(
            colors: AppSemanticColors.of(context),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Local wrapper for shadcn components outside a full `ShadcnApp`.
///
/// Installs the shadcn theme, [AppThemePaletteScope] and shadcn
/// localizations only when they are missing above; inside an existing host
/// theme it only fills a missing [Localizations] delegate.
class AppShadcnLocalTheme extends StatelessWidget {
  const AppShadcnLocalTheme({
    super.key,
    this.seedColor,
    this.palette,
    required this.child,
  });

  /// Optional brand seed; when null, the palette's own primary is used.
  final Color? seedColor;

  /// Optional palette used when this widget installs the theme. Ignored when
  /// a shadcn [Theme] already exists above the widget.
  final AppThemePalette? palette;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    Widget result = child;
    final bool hasTheme =
        context.dependOnInheritedWidgetOfExactType<Theme>() != null;
    if (!hasTheme) {
      final inheritedPalette = AppThemePaletteScope.maybeOf(context);
      final effectivePalette =
          palette ?? inheritedPalette ?? AppThemePalette.classic;
      result = Theme(
        data: AppShadcnTheme.of(
          context,
          seedColor: seedColor,
          palette: effectivePalette,
        ),
        child: AppThemePaletteScope(palette: effectivePalette, child: result),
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
