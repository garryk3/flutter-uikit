// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/widgets.dart';
import 'package:glfuikit/glfuikit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

import '../support/test_harness.dart';

void main() {
  group('AppSection / AppSectionHeader', () {
    testWidgets('рендерит заголовок и контент с горизонтальным padding', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(const AppSection(header: 'Обзор', child: AppText('Контент'))),
      );

      expect(find.text('Обзор'), findsOneWidget);
      expect(find.text('Контент'), findsOneWidget);
      final header = tester.widget<AppSectionHeader>(
        find.byType(AppSectionHeader),
      );
      expect(header.padded, isTrue);
      expect(header.emphasized, isFalse);
      final context = tester.element(find.byType(AppSection));
      final headerText = tester.widget<Text>(find.text('Обзор'));
      expect(
        headerText.style?.fontSize,
        AppTheme.of(context).textTheme.titleMedium.fontSize,
      );
    });

    testWidgets(
      'padded=false убирает горизонтальный отступ, emphasized — titleLarge',
      (tester) async {
        await tester.pumpWidget(
          testApp(
            const AppSection(
              header: 'Крупный заголовок',
              padded: false,
              emphasized: true,
              child: AppText('Контент'),
            ),
          ),
        );

        final context = tester.element(find.byType(AppSection));
        final headerText = tester.widget<Text>(find.text('Крупный заголовок'));
        expect(
          headerText.style?.fontSize,
          AppTheme.of(context).textTheme.titleLarge.fontSize,
        );

        final section = tester.widget<AppSection>(find.byType(AppSection));
        expect(section.padded, isFalse);
        expect(section.emphasized, isTrue);

        // Заголовочный Padding с нулевыми левым/правым inset.
        final padding = tester.widget<Padding>(
          find
              .descendant(
                of: find.byType(AppSectionHeader),
                matching: find.byType(Padding),
              )
              .first,
        );
        final insets = padding.padding as EdgeInsets;
        expect(insets.left, 0);
        expect(insets.right, 0);
      },
    );

    testWidgets('AppSectionHeader standalone поддерживает emphasized', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(const AppSectionHeader(title: 'Секция', emphasized: true)),
      );
      final context = tester.element(find.byType(AppSectionHeader));
      final headerText = tester.widget<Text>(find.text('Секция'));
      expect(
        headerText.style?.fontSize,
        AppTheme.of(context).textTheme.titleLarge.fontSize,
      );
    });
  });

  group('AppDateHeader', () {
    testWidgets('показывает дату и опциональный итог дня', (tester) async {
      await tester.pumpWidget(testApp(const AppDateHeader('15 ноября 2026')));
      expect(find.text('15 ноября 2026'), findsOneWidget);
      expect(find.text('−1 250,00 ₽'), findsNothing);

      await tester.pumpWidget(
        testApp(
          const AppDateHeader('15 ноября 2026', totalText: '−1 250,00 ₽'),
        ),
      );
      expect(find.text('15 ноября 2026'), findsOneWidget);
      expect(find.text('−1 250,00 ₽'), findsOneWidget);
    });

    testWidgets('320dp/1.3: длинные дата и итог не дают overflow', (
      tester,
    ) async {
      setTestSurface(tester, const Size(320, 640));
      await tester.pumpWidget(
        testApp(
          const AppDateHeader(
            'Очень длинное название финансовой операции, которое должно '
            'полностью переноситься без обрезки',
            totalText: '−123 456 789 012,34 ₽',
          ),
          dark: true,
          textScale: 1.3,
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('AppExchangeRateText', () {
    testWidgets('значение, источник и дата в тексте и Semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        testApp(
          const AppExchangeRateText(
            formattedRate: '12,50 ₽',
            sourceLabel: 'ЦБ РФ',
            dateText: '15.11.2026',
          ),
        ),
      );

      expect(find.text('12,50 ₽ · ЦБ РФ · 15.11.2026'), findsOneWidget);
      expect(
        find.bySemanticsLabel('12,50 ₽, ЦБ РФ, 15.11.2026'),
        findsOneWidget,
      );
      expect(find.byIcon(shadcn.LucideIcons.pencil), findsNothing);
      handle.dispose();
    });

    testWidgets(
      'manual=true добавляет иконку и пометку «Вручную» в Semantics',
      (tester) async {
        await tester.pumpWidget(
          testApp(
            const AppExchangeRateText(
              formattedRate: '12,50 ₽',
              sourceLabel: 'ЦБ РФ',
              dateText: '15.11.2026',
              manual: true,
            ),
          ),
        );

        expect(find.byIcon(shadcn.LucideIcons.pencil), findsOneWidget);
        expect(find.textContaining('ЦБ РФ'), findsOneWidget);
        expect(
          find.bySemanticsLabel('12,50 ₽, ЦБ РФ, 15.11.2026, Вручную'),
          findsOneWidget,
        );

        await tester.pumpWidget(
          testApp(
            const AppExchangeRateText(
              formattedRate: '12,50 ₽',
              sourceLabel: 'ЦБ РФ',
              dateText: '15.11.2026',
              manual: true,
              manualLabel: 'Ручной курс',
            ),
          ),
        );
        expect(
          find.bySemanticsLabel('12,50 ₽, ЦБ РФ, 15.11.2026, Ручной курс'),
          findsOneWidget,
        );
      },
    );

    testWidgets('320dp/1.3: длинные строки без overflow', (tester) async {
      setTestSurface(tester, const Size(320, 640));
      await tester.pumpWidget(
        testApp(
          const AppExchangeRateText(
            formattedRate: 'Очень длинное значение курса',
            sourceLabel: 'Очень длинный источник курса',
            dateText: 'Очень длинная дата курса',
            manual: true,
          ),
          textScale: 1.3,
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('AppCategoryChip', () {
    testWidgets(
      'архивная категория показывает archivedLabel в Semantics и не кликается',
      (tester) async {
        final handle = tester.ensureSemantics();
        final selected = <bool>[];
        await tester.pumpWidget(
          testApp(
            AppCategoryChip(
              label: 'Продукты',
              icon: shadcn.LucideIcons.utensils,
              colorKey: '#2563EB',
              archived: true,
              archivedLabel: 'Архив',
              selected: true,
              onSelected: selected.add,
            ),
          ),
        );

        expect(find.byType(AppCategoryChip), findsOneWidget);
        expect(find.text('Продукты'), findsOneWidget);
        final semantics = tester.getSemantics(find.byType(AppCategoryChip));
        expect(semantics.label, contains('Продукты, Архив'));
        await tester.tap(find.text('Продукты'), warnIfMissed: false);
        await tester.pump();
        expect(selected, isEmpty);
        handle.dispose();
      },
    );

    testWidgets('archived без archivedLabel падает assert', (tester) async {
      expect(
        () => AppCategoryChip(label: 'Продукты', archived: true),
        throwsAssertionError,
      );
    });

    testWidgets('активная категория кликабельна и передаёт onSelected', (
      tester,
    ) async {
      final selected = <bool>[];
      await tester.pumpWidget(
        testApp(
          AppCategoryChip(
            label: 'Продукты',
            icon: shadcn.LucideIcons.utensils,
            colorKey: 'primary',
            onSelected: selected.add,
          ),
        ),
      );

      await tester.tap(find.text('Продукты'));
      await tester.pump();
      expect(selected, [true]);
    });
  });

  group('AppMetric', () {
    testWidgets('рендерит label, value, caption, icon и семантику суммы', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          const AppMetric(
            label: 'Доход',
            value: '120 000,00 ₽',
            caption: 'за ноябрь',
            icon: shadcn.LucideIcons.trendingUp,
            tone: AppMoneyTone.income,
          ),
        ),
      );

      expect(find.text('Доход'), findsOneWidget);
      expect(find.text('за ноябрь'), findsOneWidget);
      expect(find.byIcon(shadcn.LucideIcons.trendingUp), findsOneWidget);
      expect(find.bySemanticsLabel('Доход: 120 000,00 ₽'), findsOneWidget);
    });

    testWidgets('без icon и caption не рендерит лишних элементов', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(const AppMetric(label: 'Капитал', value: '1 250 000,00 ₽')),
      );

      expect(find.byType(Icon), findsNothing);
      expect(find.text('Капитал'), findsOneWidget);
      expect(find.bySemanticsLabel('Капитал: 1 250 000,00 ₽'), findsOneWidget);
    });
  });

  group('AppChartTooltip', () {
    testWidgets('показывает заголовок и строки, использует inverseSurface', (
      tester,
    ) async {
      final scheme = AppThemeTokens.fromShadcn(AppShadcnTheme.dark())
          .colorScheme;
      await tester.pumpWidget(
        testApp(
          const AppChartTooltip(
            title: '15 ноября',
            rows: ['Доход: 120 000,00 ₽', 'Расход: 80 500,00 ₽'],
          ),
          dark: true,
        ),
      );

      expect(find.text('15 ноября'), findsOneWidget);
      expect(find.text('Доход: 120 000,00 ₽'), findsOneWidget);
      expect(find.text('Расход: 80 500,00 ₽'), findsOneWidget);

      final container = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(AppChartTooltip),
              matching: find.byType(Container),
            )
            .first,
      );
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, scheme.inverseSurface);
      expect(decoration.borderRadius, BorderRadius.circular(AppRadii.md));

      final title = tester.widget<Text>(find.text('15 ноября'));
      expect(title.style?.color, scheme.onInverseSurface);
    });

    testWidgets('пустой список строк рендерит только заголовок', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(const AppChartTooltip(title: 'Точка', rows: <String>[])),
      );
      expect(find.text('Точка'), findsOneWidget);
    });
  });

  group('AppNavigationBackScope', () {
    testWidgets('maybeOf отдаёт onBack внутри scope и null снаружи', (
      tester,
    ) async {
      AppNavigationBackScope? outside;
      AppNavigationBackScope? inside;
      await tester.pumpWidget(
        testApp(
          Builder(
            builder: (context) {
              outside = AppNavigationBackScope.maybeOf(context);
              return AppNavigationBackScope(
                onBack: _noop,
                child: Builder(
                  builder: (context) {
                    inside = AppNavigationBackScope.maybeOf(context);
                    return const SizedBox.shrink();
                  },
                ),
              );
            },
          ),
        ),
      );

      expect(outside, isNull);
      expect(inside, isNotNull);
      expect(inside!.onBack, same(_noop));
    });

    test('updateShouldNotify сравнивает onBack', () {
      const child = SizedBox.shrink();
      final scope = AppNavigationBackScope(onBack: _noop, child: child);
      final same = AppNavigationBackScope(onBack: _noop, child: child);
      final changed = AppNavigationBackScope(onBack: _other, child: child);
      final empty = const AppNavigationBackScope(onBack: null, child: child);

      expect(scope.updateShouldNotify(same), isFalse);
      expect(scope.updateShouldNotify(changed), isTrue);
      expect(scope.updateShouldNotify(empty), isTrue);
      expect(empty.updateShouldNotify(empty), isFalse);
    });
  });
}

void _noop() {}
void _other() {}
