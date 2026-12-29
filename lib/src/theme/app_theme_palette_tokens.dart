// ignore_for_file: type=lint
// Зона дизайн-токенов: цветовые токены встроенных палитр (см. doc/foundations.md).
import 'package:flutter/widgets.dart';

/// Цветовые токены одной яркости палитры `AppThemePalette`.
///
/// Внутренний тип: наружу публикуются только [AppThemePalette] и
/// [AppThemePaletteScope]; shadcn-схема и `AppColorScheme` собираются из
/// одного набора токенов, чтобы роли не расходились.
final class AppThemePaletteTokens {
  const AppThemePaletteTokens({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondaryAccent,
    required this.onSecondaryAccent,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.tertiaryAccent,
    required this.onTertiaryAccent,
    required this.tertiaryContainer,
    required this.onTertiaryContainer,
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.background,
    required this.foreground,
    required this.card,
    required this.cardForeground,
    required this.popover,
    required this.popoverForeground,
    required this.secondarySurface,
    required this.onSecondarySurface,
    required this.muted,
    required this.mutedForeground,
    required this.accentSurface,
    required this.onAccentSurface,
    required this.border,
    required this.input,
    required this.ring,
    required this.chart1,
    required this.chart2,
    required this.chart3,
    required this.chart4,
    required this.chart5,
    required this.inverseSurface,
    required this.onInverseSurface,
  });

  final Color primary, onPrimary, primaryContainer, onPrimaryContainer;
  final Color secondaryAccent,
      onSecondaryAccent,
      secondaryContainer,
      onSecondaryContainer;
  final Color tertiaryAccent,
      onTertiaryAccent,
      tertiaryContainer,
      onTertiaryContainer;
  final Color error, onError, errorContainer, onErrorContainer;
  final Color background, foreground;
  final Color card, cardForeground, popover, popoverForeground;
  final Color secondarySurface, onSecondarySurface;
  final Color muted, mutedForeground;
  final Color accentSurface, onAccentSurface;
  final Color border, input, ring;
  final Color chart1, chart2, chart3, chart4, chart5;
  final Color inverseSurface, onInverseSurface;
}

/// Светлая тёплая палитра `cheerful`.
const AppThemePaletteTokens cheerfulLightTokens = AppThemePaletteTokens(
  primary: Color(0xFFB45309),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFFFE0B2),
  onPrimaryContainer: Color(0xFF6B3A00),
  secondaryAccent: Color(0xFF0F766E),
  onSecondaryAccent: Color(0xFFFFFFFF),
  secondaryContainer: Color(0xFFCCFBF1),
  onSecondaryContainer: Color(0xFF134E4A),
  tertiaryAccent: Color(0xFFA21CAF),
  onTertiaryAccent: Color(0xFFFFFFFF),
  tertiaryContainer: Color(0xFFF5D0FE),
  onTertiaryContainer: Color(0xFF4A044E),
  error: Color(0xFFB91C1C),
  onError: Color(0xFFFFFFFF),
  errorContainer: Color(0xFFFEE2E2),
  onErrorContainer: Color(0xFF7F1D1D),
  background: Color(0xFFFFF7EC),
  foreground: Color(0xFF2E2118),
  card: Color(0xFFFFFDF8),
  cardForeground: Color(0xFF2E2118),
  popover: Color(0xFFFFFDF8),
  popoverForeground: Color(0xFF2E2118),
  secondarySurface: Color(0xFFF3E2CE),
  onSecondarySurface: Color(0xFF2E2118),
  muted: Color(0xFFF6E4D0),
  mutedForeground: Color(0xFF6B5545),
  accentSurface: Color(0xFFFFE0CC),
  onAccentSurface: Color(0xFF6B1E00),
  border: Color(0xFFE3C7AA),
  input: Color(0xFF9A7E66),
  ring: Color(0xFFB45309),
  chart1: Color(0xFFB45309),
  chart2: Color(0xFF0F766E),
  chart3: Color(0xFFA21CAF),
  chart4: Color(0xFF8A6A00),
  chart5: Color(0xFF3F5FBB),
  inverseSurface: Color(0xFF3B2A1F),
  onInverseSurface: Color(0xFFFFEDE0),
);

/// Тёмная тёплая палитра `cheerful`.
const AppThemePaletteTokens cheerfulDarkTokens = AppThemePaletteTokens(
  primary: Color(0xFFFFC857),
  onPrimary: Color(0xFF4A2800),
  primaryContainer: Color(0xFF7A4A00),
  onPrimaryContainer: Color(0xFFFFE0B2),
  secondaryAccent: Color(0xFF7FD8CD),
  onSecondaryAccent: Color(0xFF003732),
  secondaryContainer: Color(0xFF0D5A53),
  onSecondaryContainer: Color(0xFFA6F4EA),
  tertiaryAccent: Color(0xFFE879F9),
  onTertiaryAccent: Color(0xFF4A004E),
  tertiaryContainer: Color(0xFF6B1D8A),
  onTertiaryContainer: Color(0xFFF5D0FE),
  error: Color(0xFFFF6B6B),
  onError: Color(0xFF5F0000),
  errorContainer: Color(0xFF7A1F1F),
  onErrorContainer: Color(0xFFFFD9DD),
  background: Color(0xFF1B1410),
  foreground: Color(0xFFF7E9DB),
  card: Color(0xFF261C15),
  cardForeground: Color(0xFFF7E9DB),
  popover: Color(0xFF2C2119),
  popoverForeground: Color(0xFFF7E9DB),
  secondarySurface: Color(0xFF38291F),
  onSecondarySurface: Color(0xFFF7E9DB),
  muted: Color(0xFF35271E),
  mutedForeground: Color(0xFFD6BFA9),
  accentSurface: Color(0xFF4A372A),
  onAccentSurface: Color(0xFFFFDBC8),
  border: Color(0xFF5B4638),
  input: Color(0xFFA88D77),
  ring: Color(0xFFFFC857),
  chart1: Color(0xFFFFC857),
  chart2: Color(0xFF7FD8CD),
  chart3: Color(0xFFE879F9),
  chart4: Color(0xFFE9C46A),
  chart5: Color(0xFFA8C0FF),
  inverseSurface: Color(0xFFF7E9DB),
  onInverseSurface: Color(0xFF3B2A1F),
);
