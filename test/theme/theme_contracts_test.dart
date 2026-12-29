// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/widgets.dart';
import 'package:glfuikit/glfuikit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

void main() {
  group('AppSemanticColors', () {
    final light = AppThemeTokens.fromShadcn(AppShadcnTheme.light()).colorScheme;
    final dark = AppThemeTokens.fromShadcn(AppShadcnTheme.dark()).colorScheme;

    test('fromScheme строит роли из схемы в обеих темах', () {
      final lightColors = AppSemanticColors.fromScheme(light);
      expect(lightColors.income, light.primary);
      expect(lightColors.expense, light.tertiary);
      expect(lightColors.transfer, light.secondary);
      expect(lightColors.success, light.primary);
      expect(lightColors.archived, light.onSurfaceVariant);
      expect(lightColors.onArchived, light.surfaceContainerHighest);

      final darkColors = AppSemanticColors.fromScheme(dark);
      expect(darkColors.income, dark.primary);
      expect(darkColors.expense, dark.tertiary);
      expect(darkColors.transfer, dark.secondary);
    });

    test('moneyColor покрывает все AppMoneyTone', () {
      final c = AppSemanticColors.fromScheme(light);
      expect(c.moneyColor(AppMoneyTone.income), c.income);
      expect(c.moneyColor(AppMoneyTone.expense), c.expense);
      expect(c.moneyColor(AppMoneyTone.transfer), c.transfer);
      expect(c.moneyColor(AppMoneyTone.neutral), const Color(0x00000000));
    });

    test('statusColor покрывает все AppStatusTone', () {
      final c = AppSemanticColors.fromScheme(light);
      expect(c.statusColor(AppStatusTone.success, light), c.success);
      expect(c.statusColor(AppStatusTone.warning, light), light.tertiary);
      expect(c.statusColor(AppStatusTone.error, light), light.error);
      expect(c.statusColor(AppStatusTone.archived, light), c.archived);
      expect(
        c.statusColor(AppStatusTone.neutral, light),
        light.onSurfaceVariant,
      );
    });

    test('copyWith меняет только переданные поля', () {
      final base = AppSemanticColors.fromScheme(light);
      const replaced = Color(0xFF010203);
      final copy = base.copyWith(
        income: replaced,
        onIncome: replaced,
        incomeContainer: replaced,
        onIncomeContainer: replaced,
        expense: replaced,
        onExpense: replaced,
        expenseContainer: replaced,
        onExpenseContainer: replaced,
        transfer: replaced,
        onTransfer: replaced,
        success: replaced,
        onSuccess: replaced,
        archived: replaced,
        onArchived: replaced,
      );
      expect(copy.income, replaced);
      expect(copy.onIncome, replaced);
      expect(copy.incomeContainer, replaced);
      expect(copy.onIncomeContainer, replaced);
      expect(copy.expense, replaced);
      expect(copy.onExpense, replaced);
      expect(copy.expenseContainer, replaced);
      expect(copy.onExpenseContainer, replaced);
      expect(copy.transfer, replaced);
      expect(copy.onTransfer, replaced);
      expect(copy.success, replaced);
      expect(copy.onSuccess, replaced);
      expect(copy.archived, replaced);
      expect(copy.onArchived, replaced);

      final unchanged = base.copyWith(income: replaced);
      expect(unchanged.income, replaced);
      expect(unchanged.onIncome, base.onIncome);
      expect(unchanged.expense, base.expense);
      expect(unchanged.onArchived, base.onArchived);
    });

    test('lerp интерполирует поля и возвращает this при other == null', () {
      final a = AppSemanticColors.fromScheme(light);
      final b = AppSemanticColors.fromScheme(dark);
      expect(a.lerp(null, 0.5), same(a));

      final mid = a.lerp(b, 0.5);
      expect(mid.income, Color.lerp(a.income, b.income, 0.5));
      expect(mid.onExpense, Color.lerp(a.onExpense, b.onExpense, 0.5));
      expect(mid.transfer, Color.lerp(a.transfer, b.transfer, 0.5));
      expect(mid.archived, Color.lerp(a.archived, b.archived, 0.5));
      expect(mid.onArchived, Color.lerp(a.onArchived, b.onArchived, 0.5));

      final start = a.lerp(b, 0);
      expect(start.income, a.income);
      expect(start.onIncomeContainer, a.onIncomeContainer);
    });

    testWidgets('resolveMoneyToneColor / resolveStatusToneColor читают тему', (
      tester,
    ) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        shadcn.ShadcnApp(
          theme: AppShadcnTheme.light(),
          darkTheme: AppShadcnTheme.dark(),
          home: Builder(
            builder: (context) {
              ctx = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      final scheme = AppTheme.of(ctx).colorScheme;
      final semantic = AppSemanticColors.of(ctx);
      expect(
        resolveMoneyToneColor(ctx, AppMoneyTone.neutral),
        scheme.onSurface,
      );
      expect(
        resolveMoneyToneColor(ctx, AppMoneyTone.expense),
        semantic.expense,
      );
      expect(resolveStatusToneColor(ctx, AppStatusTone.error), scheme.error);
      expect(
        resolveStatusToneColor(ctx, AppStatusTone.warning),
        scheme.tertiary,
      );
      expect(
        resolveStatusToneColor(ctx, AppStatusTone.neutral),
        semantic.archived,
      );
    });

    testWidgets('AppSemanticColorsScope: maybeOf и updateShouldNotify', (
      tester,
    ) async {
      final colors = AppSemanticColors.fromScheme(light);
      final other = AppSemanticColors.fromScheme(dark);
      AppSemanticColors? found;
      await tester.pumpWidget(
        AppSemanticColorsScope(
          colors: colors,
          child: Builder(
            builder: (context) {
              found = AppSemanticColorsScope.maybeOf(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(found, same(colors));
      final scope = AppSemanticColorsScope(
        colors: colors,
        child: const SizedBox.shrink(),
      );
      final sameScope = AppSemanticColorsScope(
        colors: colors,
        child: const SizedBox.shrink(),
      );
      final changed = AppSemanticColorsScope(
        colors: other,
        child: const SizedBox.shrink(),
      );
      expect(scope.updateShouldNotify(sameScope), isFalse);
      expect(scope.updateShouldNotify(changed), isTrue);
    });
  });

  group('AppShadcnThemeScope / AppShadcnLocalTheme', () {
    testWidgets(
      'AppShadcnThemeScope ставит тему и семантический scope (light/dark)',
      (tester) async {
        for (final brightness in Brightness.values) {
          final seed = brightness == Brightness.dark
              ? const Color(0xFF1565C0)
              : const Color(0xFF2E7D32);
          late AppColorScheme scheme;
          late Color seedPrimary;
          AppSemanticColors? scoped;
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(platformBrightness: brightness),
              child: AppShadcnThemeScope(
                seedColor: seed,
                child: Builder(
                  builder: (context) {
                    scheme = AppTheme.of(context).colorScheme;
                    seedPrimary = shadcn.Theme.of(context).colorScheme.primary;
                    scoped = AppSemanticColorsScope.maybeOf(context);
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ),
          );
          expect(scheme.brightness, brightness);
          expect(seedPrimary, seed);
          expect(scoped, isNotNull);
          expect(scoped!.income, scheme.primary);
        }
      },
    );

    testWidgets(
      'AppShadcnTheme.of выбирает темную тему по platformBrightness',
      (tester) async {
        late Brightness resolved;
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(platformBrightness: Brightness.dark),
            child: Builder(
              builder: (context) {
                resolved = AppShadcnTheme.of(context).colorScheme.brightness;
                return const SizedBox.shrink();
              },
            ),
          ),
        );
        expect(resolved, Brightness.dark);
      },
    );

    testWidgets('AppShadcnLocalTheme ставит тему/локализации вне ShadcnApp', (
      tester,
    ) async {
      late int localizationsPresent;
      late Color primary;
      await tester.pumpWidget(
        Localizations(
          locale: const Locale('en'),
          delegates: const <LocalizationsDelegate<dynamic>>[
            DefaultWidgetsLocalizations.delegate,
          ],
          child: MediaQuery(
            data: const MediaQueryData(platformBrightness: Brightness.light),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: AppShadcnLocalTheme(
                seedColor: const Color(0xFF0D47A1),
                child: Builder(
                  builder: (context) {
                    localizationsPresent =
                        shadcn.ShadcnLocalizations.maybeOf(context) == null
                        ? 0
                        : 1;
                    primary = shadcn.Theme.of(context).colorScheme.primary;
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ),
          ),
        ),
      );
      expect(primary, const Color(0xFF0D47A1));
      // ShadcnLocalizations (через ShLocals) установлена локально.
      expect(localizationsPresent, 1);
    });

    testWidgets('AppShadcnLocalTheme не переопределяет тему внутри ShadcnApp', (
      tester,
    ) async {
      late Color innerPrimary;
      await tester.pumpWidget(
        shadcn.ShadcnApp(
          theme: AppShadcnTheme.light(seedColor: const Color(0xFF2E7D32)),
          darkTheme: AppShadcnTheme.dark(seedColor: const Color(0xFF2E7D32)),
          home: AppShadcnLocalTheme(
            seedColor: const Color(0xFF0D47A1),
            child: Builder(
              builder: (context) {
                innerPrimary = shadcn.Theme.of(context).colorScheme.primary;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      expect(innerPrimary, const Color(0xFF2E7D32));
    });
  });

  group('ChartSeriesColors.categoryPalette', () {
    Widget harness(ValueChanged<BuildContext> onCtx) {
      return shadcn.ShadcnApp(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: shadcn.ThemeMode.system,
        home: Builder(
          builder: (context) {
            onCtx(context);
            return const SizedBox.shrink();
          },
        ),
      );
    }

    Future<BuildContext> pumpFor(
      WidgetTester tester,
      Brightness brightness,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      late BuildContext ctx;
      await tester.pumpWidget(harness((c) => ctx = c));
      await tester.pumpAndSettle();
      return ctx;
    }

    testWidgets('даёт 8 разных тонов в обеих темах, light и dark отличаются', (
      tester,
    ) async {
      final lightCtx = await pumpFor(tester, Brightness.light);
      final lightPalette = ChartSeriesColors.categoryPalette(lightCtx);
      expect(ChartSeriesColors.categoryPalette(lightCtx), lightPalette);

      final darkPalette = ChartSeriesColors.categoryPalette(
        await pumpFor(tester, Brightness.dark),
      );

      expect(lightPalette, hasLength(8));
      expect(darkPalette, hasLength(8));
      expect(lightPalette.toSet(), hasLength(8));
      expect(darkPalette.toSet(), hasLength(8));
      expect(lightPalette, isNot(equals(darkPalette)));
    });
  });

  group('AppShapes', () {
    test('card/input/sheetTop используют токены AppRadii', () {
      final card = AppShapes.card();
      expect(card.borderRadius, AppRadii.card);
      expect(card.side, BorderSide.none);

      const sideColor = Color(0xFF123456);
      final bordered = AppShapes.card(side: sideColor);
      expect(bordered.side, const BorderSide(color: sideColor, width: 1));

      expect(AppShapes.input.borderRadius, AppRadii.input);
      expect(AppShapes.sheetTop.borderRadius, AppRadii.sheetTop);
    });
  });

  group('UIKitStrings delegate', () {
    test('делегат поддерживает ru и отдаёт русские дефолты', () async {
      const delegate = UIKitStrings.delegate;
      expect(delegate.isSupported(const Locale('ru')), isTrue);
      expect(delegate.isSupported(const Locale('en')), isFalse);

      final strings = await delegate.load(const Locale('ru'));
      expect(strings, isA<RuUIKitStrings>());
      expect(strings.dismiss, 'Закрыть');
      expect(strings.periodMonth, 'Месяц');
      expect(strings.periodYear, 'Год');
      expect(strings.periodAll, 'Всё время');
      expect(strings.manualRate, 'Вручную');
      expect(delegate.shouldReload(delegate), isFalse);
    });

    testWidgets('UIKitStrings.of без делегата возвращает RuUIKitStrings', (
      tester,
    ) async {
      late UIKitStrings strings;
      await tester.pumpWidget(
        shadcn.ShadcnApp(
          theme: AppShadcnTheme.light(),
          home: Builder(
            builder: (context) {
              strings = UIKitStrings.of(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(strings, isA<RuUIKitStrings>());
      expect(strings.back, 'Назад');
      expect(strings.cancel, 'Отмена');
    });
  });
}
