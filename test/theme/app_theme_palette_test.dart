// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/widgets.dart';
import 'package:glfuikit/glfuikit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

void main() {
  group('AppThemePaletteScope', () {
    testWidgets('вне scope — classic, внутри — выбранная палитра и maybeOf', (
      tester,
    ) async {
      AppThemePalette? outsideMaybe;
      late AppThemePalette outsideOf;
      AppThemePalette? insideMaybe;
      late AppThemePalette insideOf;
      await tester.pumpWidget(
        shadcn.ShadcnApp(
          theme: AppShadcnTheme.light(),
          darkTheme: AppShadcnTheme.dark(),
          home: Builder(
            builder: (context) {
              outsideMaybe = AppThemePaletteScope.maybeOf(context);
              outsideOf = AppThemePaletteScope.of(context);
              return AppThemePaletteScope(
                palette: AppThemePalette.cheerful,
                child: Builder(
                  builder: (context) {
                    insideMaybe = AppThemePaletteScope.maybeOf(context);
                    insideOf = AppThemePaletteScope.of(context);
                    return const SizedBox.shrink();
                  },
                ),
              );
            },
          ),
        ),
      );

      expect(outsideMaybe, isNull);
      expect(outsideOf, AppThemePalette.classic);
      expect(insideMaybe, AppThemePalette.cheerful);
      expect(insideOf, AppThemePalette.cheerful);
    });

    test('updateShouldNotify сравнивает палитру', () {
      const child = SizedBox.shrink();
      const classic = AppThemePaletteScope(
        palette: AppThemePalette.classic,
        child: child,
      );
      const sameClassic = AppThemePaletteScope(
        palette: AppThemePalette.classic,
        child: child,
      );
      const cheerful = AppThemePaletteScope(
        palette: AppThemePalette.cheerful,
        child: child,
      );

      expect(classic.updateShouldNotify(sameClassic), isFalse);
      expect(classic.updateShouldNotify(cheerful), isTrue);
      expect(cheerful.updateShouldNotify(cheerful), isFalse);
    });
  });

  group('AppShadcnTheme palettes', () {
    test('classic: поведение по умолчанию не изменилось', () {
      final light = AppShadcnTheme.light();
      final dark = AppShadcnTheme.dark();
      expect(light.colorScheme.primary, AppTheme.defaultSeedColor);
      expect(dark.colorScheme.primary, AppTheme.defaultSeedColor);
      expect(light.colorScheme.background, const Color(0xFFFFFFFF));

      final customSeed = AppShadcnTheme.light(
        seedColor: const Color(0xFF2563EB),
      );
      expect(customSeed.colorScheme.primary, const Color(0xFF2563EB));
    });

    test(
      'cheerful: кремовые поверхности и коралловый/бирюзовый/ягодный акценты',
      () {
        final light = AppShadcnTheme.light(palette: AppThemePalette.cheerful);
        expect(light.colorScheme.brightness, Brightness.light);
        expect(light.colorScheme.primary, const Color(0xFFB45309));
        expect(light.colorScheme.primaryForeground, const Color(0xFFFFFFFF));
        expect(light.colorScheme.background, const Color(0xFFFFF7EC));
        expect(light.colorScheme.card, const Color(0xFFFFFDF8));
        expect(light.colorScheme.muted, const Color(0xFFF6E4D0));

        final dark = AppShadcnTheme.dark(palette: AppThemePalette.cheerful);
        expect(dark.colorScheme.brightness, Brightness.dark);
        expect(dark.colorScheme.primary, const Color(0xFFFFC857));
        expect(dark.colorScheme.primaryForeground, const Color(0xFF4A2800));
        expect(dark.colorScheme.background, const Color(0xFF1B1410));
        expect(dark.colorScheme.card, const Color(0xFF261C15));
      },
    );

    test('cheerful: явный seedColor переопределяет primary в обоих слоях', () {
      const custom = Color(0xFF2563EB);
      final theme = AppShadcnTheme.light(
        seedColor: custom,
        palette: AppThemePalette.cheerful,
      );
      expect(theme.colorScheme.primary, custom);
      expect(theme.colorScheme.primaryForeground, const Color(0xFFFFFFFF));

      final tokens = AppThemeTokens.fromShadcn(
        theme,
        palette: AppThemePalette.cheerful,
      );
      expect(tokens.colorScheme.primary, custom);
      expect(tokens.colorScheme.onPrimary, const Color(0xFFFFFFFF));

      // Светлый seed получает тёмный контент по WCAG-порогу luminance.
      const lightSeed = Color(0xFFFDE047);
      for (final paletteTheme in [
        AppShadcnTheme.light(
          seedColor: lightSeed,
          palette: AppThemePalette.cheerful,
        ),
        AppShadcnTheme.dark(
          seedColor: lightSeed,
          palette: AppThemePalette.cheerful,
        ),
      ]) {
        expect(paletteTheme.colorScheme.primary, lightSeed);
        expect(
          paletteTheme.colorScheme.primaryForeground,
          const Color(0xFF000000),
        );
        final seedTokens = AppThemeTokens.fromShadcn(
          paletteTheme,
          palette: AppThemePalette.cheerful,
        );
        expect(seedTokens.colorScheme.primary, lightSeed);
        expect(seedTokens.colorScheme.onPrimary, const Color(0xFF000000));
      }
    });

    test('cheerful: income/expense/error различаются по цветовому тону', () {
      for (final theme in [
        AppShadcnTheme.light(palette: AppThemePalette.cheerful),
        AppShadcnTheme.dark(palette: AppThemePalette.cheerful),
      ]) {
        final scheme = AppThemeTokens.fromShadcn(
          theme,
          palette: AppThemePalette.cheerful,
        ).colorScheme;
        final semantic = AppSemanticColors.fromScheme(scheme);
        final incomeHue = HSLColor.fromColor(semantic.income).hue;
        final expenseHue = HSLColor.fromColor(semantic.expense).hue;
        final errorHue = HSLColor.fromColor(scheme.error).hue;

        expect(_hueDistance(incomeHue, errorHue), greaterThanOrEqualTo(25));
        expect(_hueDistance(expenseHue, errorHue), greaterThanOrEqualTo(25));
        expect(_hueDistance(incomeHue, expenseHue), greaterThanOrEqualTo(25));
      }
    });

    test('AppColorScheme.fromShadcn: cheerful роли для обеих яркостей', () {
      final lightTokens = AppThemeTokens.fromShadcn(
        AppShadcnTheme.light(palette: AppThemePalette.cheerful),
        palette: AppThemePalette.cheerful,
      );
      expect(lightTokens.colorScheme.brightness, Brightness.light);
      expect(lightTokens.colorScheme.primary, const Color(0xFFB45309));
      expect(lightTokens.colorScheme.secondary, const Color(0xFF0F766E));
      expect(lightTokens.colorScheme.tertiary, const Color(0xFFA21CAF));
      expect(lightTokens.colorScheme.surface, const Color(0xFFFFF7EC));

      final darkTokens = AppThemeTokens.fromShadcn(
        AppShadcnTheme.dark(palette: AppThemePalette.cheerful),
        palette: AppThemePalette.cheerful,
      );
      expect(darkTokens.colorScheme.brightness, Brightness.dark);
      expect(darkTokens.colorScheme.primary, const Color(0xFFFFC857));
      expect(darkTokens.colorScheme.secondary, const Color(0xFF7FD8CD));
      expect(darkTokens.colorScheme.tertiary, const Color(0xFFE879F9));
      expect(darkTokens.colorScheme.surface, const Color(0xFF1B1410));
    });
  });

  group('Интеграция палитры со scope/темами', () {
    testWidgets(
      'AppShadcnThemeScope(palette: cheerful) без seed ставит cheerful primary',
      (tester) async {
        for (final brightness in Brightness.values) {
          late shadcn.ThemeData shadcnTheme;
          late AppThemeTokens tokens;
          late AppThemePalette palette;
          late AppSemanticColors semantic;
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(platformBrightness: brightness),
              child: AppShadcnThemeScope(
                palette: AppThemePalette.cheerful,
                child: Builder(
                  builder: (context) {
                    shadcnTheme = shadcn.Theme.of(context);
                    tokens = AppTheme.of(context);
                    palette = AppThemePaletteScope.of(context);
                    semantic = AppSemanticColors.of(context);
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ),
          );

          final expectedPrimary = brightness == Brightness.dark
              ? const Color(0xFFFFC857)
              : const Color(0xFFB45309);
          expect(palette, AppThemePalette.cheerful);
          expect(tokens.colorScheme.brightness, brightness);
          expect(tokens.colorScheme.primary, expectedPrimary);
          expect(shadcnTheme.colorScheme.primary, expectedPrimary);
          expect(semantic.income, tokens.colorScheme.primary);
        }
      },
    );

    testWidgets(
      'AppShadcnLocalTheme(palette: cheerful) вне темы ставит cheerful тему и scope',
      (tester) async {
        late shadcn.ThemeData shadcnTheme;
        late AppColorScheme scheme;
        await tester.pumpWidget(
          Localizations(
            locale: const Locale('ru'),
            delegates: const <LocalizationsDelegate<dynamic>>[
              DefaultWidgetsLocalizations.delegate,
            ],
            child: MediaQuery(
              data: const MediaQueryData(platformBrightness: Brightness.light),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: AppShadcnLocalTheme(
                  palette: AppThemePalette.cheerful,
                  child: Builder(
                    builder: (context) {
                      shadcnTheme = shadcn.Theme.of(context);
                      scheme = AppTheme.of(context).colorScheme;
                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ),
            ),
          ),
        );

        expect(shadcnTheme.colorScheme.primary, const Color(0xFFB45309));
        expect(scheme.primary, const Color(0xFFB45309));
        expect(scheme.surface, const Color(0xFFFFF7EC));
      },
    );

    testWidgets(
      'AppShadcnLocalTheme наследует cheerful из AppThemePaletteScope без seed',
      (tester) async {
        late Color primary;
        await tester.pumpWidget(
          Localizations(
            locale: const Locale('ru'),
            delegates: const <LocalizationsDelegate<dynamic>>[
              DefaultWidgetsLocalizations.delegate,
            ],
            child: MediaQuery(
              data: const MediaQueryData(platformBrightness: Brightness.light),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: AppThemePaletteScope(
                  palette: AppThemePalette.cheerful,
                  child: AppShadcnLocalTheme(
                    child: Builder(
                      builder: (context) {
                        primary = shadcn.Theme.of(context).colorScheme.primary;
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        expect(primary, const Color(0xFFB45309));
      },
    );

    testWidgets('AppThemeTokens.of берёт палитру из scope', (tester) async {
      late AppColorScheme scheme;
      await tester.pumpWidget(
        AppThemePaletteScope(
          palette: AppThemePalette.cheerful,
          child: shadcn.ShadcnApp(
            theme: AppShadcnTheme.light(palette: AppThemePalette.cheerful),
            darkTheme: AppShadcnTheme.dark(palette: AppThemePalette.cheerful),
            home: Builder(
              builder: (context) {
                scheme = AppTheme.of(context).colorScheme;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      expect(scheme.primary, const Color(0xFFB45309));
      expect(scheme.secondary, const Color(0xFF0F766E));
    });

    testWidgets('AppShadcnTheme.of(palette: cheerful) выбирает по яркости', (
      tester,
    ) async {
      for (final brightness in Brightness.values) {
        late Color primary;
        late Color background;
        late Brightness actualBrightness;
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(platformBrightness: brightness),
            child: Builder(
              builder: (context) {
                final theme = AppShadcnTheme.of(
                  context,
                  palette: AppThemePalette.cheerful,
                );
                primary = theme.colorScheme.primary;
                background = theme.colorScheme.background;
                actualBrightness = theme.colorScheme.brightness;
                return const SizedBox.shrink();
              },
            ),
          ),
        );
        expect(actualBrightness, brightness);
        expect(
          primary,
          brightness == Brightness.dark
              ? const Color(0xFFFFC857)
              : const Color(0xFFB45309),
        );
        expect(
          background,
          brightness == Brightness.dark
              ? const Color(0xFF1B1410)
              : const Color(0xFFFFF7EC),
        );
      }
    });

    testWidgets(
      'AppShadcnThemeScope наследует палитру из внешнего AppThemePaletteScope',
      (tester) async {
        late shadcn.ThemeData shadcnTheme;
        late AppColorScheme scheme;
        late AppThemePalette palette;
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(platformBrightness: Brightness.light),
            child: AppThemePaletteScope(
              palette: AppThemePalette.cheerful,
              child: AppShadcnThemeScope(
                child: Builder(
                  builder: (context) {
                    shadcnTheme = shadcn.Theme.of(context);
                    scheme = AppTheme.of(context).colorScheme;
                    palette = AppThemePaletteScope.of(context);
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ),
          ),
        );
        expect(palette, AppThemePalette.cheerful);
        expect(shadcnTheme.colorScheme.background, const Color(0xFFFFF7EC));
        expect(shadcnTheme.colorScheme.primary, const Color(0xFFB45309));
        expect(scheme.primary, const Color(0xFFB45309));
      },
    );

    testWidgets(
      'AppShadcnThemeScope(seedColor + cheerful) синхронизирует primary',
      (tester) async {
        const seed = Color(0xFF2563EB);
        late Color shadcnPrimary;
        late Color appPrimary;
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(platformBrightness: Brightness.light),
            child: AppShadcnThemeScope(
              seedColor: seed,
              palette: AppThemePalette.cheerful,
              child: Builder(
                builder: (context) {
                  shadcnPrimary = shadcn.Theme.of(context).colorScheme.primary;
                  appPrimary = AppTheme.of(context).colorScheme.primary;
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        );
        expect(shadcnPrimary, seed);
        expect(appPrimary, seed);
      },
    );

    testWidgets(
      'AppShadcnLocalTheme(palette:) не переопределяет существующую тему',
      (tester) async {
        late Color themePrimary;
        late Color background;
        late AppThemePalette palette;
        late Color appPrimary;
        await tester.pumpWidget(
          shadcn.ShadcnApp(
            theme: AppShadcnTheme.light(),
            darkTheme: AppShadcnTheme.dark(),
            home: AppShadcnLocalTheme(
              palette: AppThemePalette.cheerful,
              child: Builder(
                builder: (context) {
                  themePrimary = shadcn.Theme.of(context).colorScheme.primary;
                  background = shadcn.Theme.of(context).colorScheme.background;
                  palette = AppThemePaletteScope.of(context);
                  appPrimary = AppTheme.of(context).colorScheme.primary;
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        );
        expect(themePrimary, AppTheme.defaultSeedColor);
        expect(background, const Color(0xFFFFFFFF));
        expect(palette, AppThemePalette.classic);
        expect(appPrimary, const Color(0xFF3C6939));
      },
    );
  });
}

double _hueDistance(double a, double b) {
  final diff = (a - b).abs() % 360;
  return diff > 180 ? 360 - diff : diff;
}
