// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glfuikit/glfuikit.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

import '../support/test_harness.dart' as harness;

final _blue = parseEntityHexColor('#3366CC')!;
final _orange = parseEntityHexColor('#CC6633')!;

Widget _app(Widget child, {bool dark = false, double textScale = 1.0}) =>
    harness.testApp(
      Align(
        alignment: Alignment.topLeft,
        child: SingleChildScrollView(child: SizedBox(width: 400, child: child)),
      ),
      dark: dark,
      textScale: textScale,
    );

const _expenseGroup = AppBreakdownGroup(
  id: 'expense',
  title: 'Расходы',
  centerLabel: 'Расходы',
  items: <AppBreakdownItem>[
    AppBreakdownItem(
      id: 1,
      label: 'Транспорт',
      amountText: '3 000,00 ₽',
      share: 0.75,
      percentText: '75%',
      icon: LucideIcons.car,
      tone: AppMoneyTone.expense,
    ),
    AppBreakdownItem(
      id: 2,
      label: 'Продукты',
      amountText: '1 000,00 ₽',
      share: 0.25,
      percentText: '25%',
      icon: LucideIcons.shoppingCart,
      tone: AppMoneyTone.expense,
    ),
  ],
);

void main() {
  testWidgets(
    'пустые groups: без emptyText — ничего, с emptyText — сообщение',
    (tester) async {
      await tester.pumpWidget(
        _app(
          const AppBreakdownSection(
            title: 'Разбивка',
            groups: <AppBreakdownGroup>[],
          ),
        ),
      );
      expect(find.text('Разбивка'), findsNothing);
      expect(tester.getSize(find.byType(AppBreakdownSection)).height, 0);

      await tester.pumpWidget(
        _app(
          const AppBreakdownSection(
            title: 'Разбивка',
            groups: <AppBreakdownGroup>[],
            emptyText: 'Пока нет данных для разбивки',
          ),
        ),
      );
      expect(find.text('Разбивка'), findsOneWidget);
      expect(find.text('Пока нет данных для разбивки'), findsOneWidget);
      expect(find.byType(AppPieChart), findsNothing);
    },
  );

  testWidgets('пустая группа: заголовок и emptyText, без диаграммы и строк', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const AppBreakdownSection(
          title: 'Разбивка',
          groups: <AppBreakdownGroup>[
            AppBreakdownGroup(
              id: 'income',
              title: 'Доходы',
              items: <AppBreakdownItem>[],
              emptyText: 'Доходов нет',
            ),
            AppBreakdownGroup(
              id: 'expense',
              title: 'Расходы',
              items: <AppBreakdownItem>[],
            ),
          ],
        ),
      ),
    );

    expect(find.text('Доходы'), findsOneWidget);
    expect(find.text('Доходов нет'), findsOneWidget);
    expect(find.text('Расходы'), findsOneWidget);
    expect(find.byType(AppPieChart), findsNothing);
    expect(find.byType(AppMoneyText), findsNothing);
  });

  testWidgets(
    'группа с диаграммой: сектора, цвета, центр и текстовая альтернатива',
    (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          const AppBreakdownSection(
            title: 'Разбивка',
            groups: <AppBreakdownGroup>[
              AppBreakdownGroup(
                id: 'expense',
                title: 'Расходы',
                centerLabel: 'Расходы',
                items: <AppBreakdownItem>[
                  AppBreakdownItem(
                    id: 1,
                    label: 'Транспорт',
                    amountText: '3 000,00 ₽',
                    share: 0.75,
                    percentText: '75%',
                    color: Color(0xFF3366CC),
                    icon: LucideIcons.car,
                    tone: AppMoneyTone.expense,
                  ),
                  AppBreakdownItem(
                    id: 2,
                    label: 'Продукты',
                    amountText: '1 000,00 ₽',
                    share: -0.25,
                    percentText: '25%',
                    color: Color(0xFFCC6633),
                    icon: LucideIcons.shoppingCart,
                    tone: AppMoneyTone.expense,
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppPieChart), findsOneWidget);
      final chart = tester.widget<PieChart>(find.byType(PieChart));
      expect(chart.data.sections.map((s) => s.value), <double>[0.75, 0.25]);
      expect(chart.data.sections.map((s) => s.color), <Color>[_blue, _orange]);
      expect(chart.data.centerSpaceRadius, greaterThan(0));
      expect(find.text('Расходы'), findsWidgets);
      expect(
        find.bySemanticsLabel('Разбивка: Расходы: Транспорт 75%, Продукты 25%'),
        findsOneWidget,
      );
      expect(find.text('Транспорт (75%)'), findsOneWidget);
      expect(find.text('Продукты (25%)'), findsOneWidget);
      expect(find.byIcon(LucideIcons.car), findsOneWidget);
      expect(find.byIcon(LucideIcons.shoppingCart), findsOneWidget);

      final decor = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(AppBreakdownSection),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => box.decoration)
          .whereType<BoxDecoration>()
          .where((d) => d.shape == BoxShape.circle)
          .map((d) => d.color)
          .toList();
      expect(decor, containsAll(<Color>[_blue, _orange]));
      handle.dispose();
    },
  );

  testWidgets('группа без диаграммы и несколько групп сохраняют порядок', (
    tester,
  ) async {
    const section = AppBreakdownSection(
      title: 'Разбивка',
      groups: <AppBreakdownGroup>[
        _expenseGroup,
        AppBreakdownGroup(
          id: 'income',
          title: 'Доходы',
          showPie: false,
          items: <AppBreakdownItem>[
            AppBreakdownItem(
              id: 3,
              label: 'Зарплата',
              amountText: '100 000,00 ₽',
              share: 1,
              percentText: '100%',
              tone: AppMoneyTone.income,
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(_app(section));
    await tester.pumpAndSettle();

    expect(find.byType(AppPieChart), findsOneWidget);
    expect(find.byType(AppMoneyText), findsNWidgets(3));
    expect(find.text('Расходы'), findsNWidgets(2));
    expect(find.text('Доходы'), findsOneWidget);
    expect(find.text('Зарплата (100%)'), findsOneWidget);
    final expenseTop = tester.getTopLeft(find.text('Расходы').first).dy;
    final incomeTop = tester.getTopLeft(find.text('Доходы')).dy;
    expect(expenseTop, lessThan(incomeTop));
    expect(find.bySemanticsLabel(RegExp('Разбивка: Расходы')), findsOneWidget);
  });

  testWidgets('строка: бейдж, процент, тон суммы и семантика одним узлом', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        const AppBreakdownSection(
          title: 'Разбивка',
          groups: <AppBreakdownGroup>[
            AppBreakdownGroup(
              id: 'expense',
              title: 'Расходы',
              showPie: false,
              items: <AppBreakdownItem>[
                AppBreakdownItem(
                  id: 1,
                  label: 'Транспорт',
                  amountText: '3 000,00 ₽',
                  share: 0.75,
                  percentText: '75%',
                  tone: AppMoneyTone.expense,
                  badgeLabel: 'Архив',
                  semanticLabel: 'Расход: 3 000,00 ₽',
                ),
              ],
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Транспорт (75%)'), findsOneWidget);
    expect(find.text('Архив'), findsOneWidget);
    expect(find.byType(AppChip), findsOneWidget);
    final money = tester.widget<AppMoneyText>(find.byType(AppMoneyText));
    expect(money.tone, AppMoneyTone.expense);
    expect(money.textAlign, TextAlign.end);
    expect(money.semanticsLabel, 'Расход: 3 000,00 ₽');

    final node = tester.getSemantics(
      find.bySemanticsLabel(RegExp('Транспорт')),
    );
    expect(node.label, contains('Транспорт (75%)'));
    expect(node.label, contains('Архив'));
    expect(node.label, contains('Расход: 3 000,00 ₽'));
    expect(
      node.getSemanticsData().hasAction(SemanticsAction.tap),
      isFalse,
      reason: 'декоративный бейдж не делает строку кнопкой',
    );
    handle.dispose();
  });

  testWidgets('длинные подписи и бейдж на 320dp / 1.3 — без overflow', (
    tester,
  ) async {
    harness.setTestSurface(tester, const Size(320, 640));
    await tester.pumpWidget(
      harness.testApp(
        SingleChildScrollView(
          child: AppBreakdownSection(
            title: 'Разбивка',
            groups: const <AppBreakdownGroup>[
              AppBreakdownGroup(
                id: 'expense',
                title: 'Очень длинное название группы расходов',
                centerLabel: 'Расходы',
                items: <AppBreakdownItem>[
                  AppBreakdownItem(
                    id: 1,
                    label:
                        'Очень длинная подпись категории расходов, '
                        'которая должна переноситься на несколько строк',
                    amountText: '1 000 000,00 ₽',
                    share: 1,
                    percentText: '100%',
                    icon: LucideIcons.car,
                    badgeLabel: 'Архив',
                  ),
                ],
              ),
            ],
          ),
        ),
        textScale: 1.3,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    for (final element in find.byType(AppText).evaluate()) {
      final rect = tester.getRect(find.byWidget(element.widget));
      expect(rect.left, greaterThanOrEqualTo(0), reason: '${element.widget}');
      expect(
        rect.right,
        lessThanOrEqualTo(320.01),
        reason: '${(element.widget as AppText).data} rect=$rect',
      );
    }
    final sectionRect = tester.getRect(find.byType(AppBreakdownSection));
    expect(sectionRect.left, greaterThanOrEqualTo(0));
    expect(sectionRect.right, lessThanOrEqualTo(320.01));
  });

  testWidgets('светлая и тёмная темы рендерятся без ошибок', (tester) async {
    for (final dark in <bool>[false, true]) {
      await tester.pumpWidget(
        _app(
          const AppBreakdownSection(
            title: 'Разбивка',
            groups: <AppBreakdownGroup>[_expenseGroup],
          ),
          dark: dark,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(AppPieChart), findsOneWidget);
      expect(find.text('Транспорт (75%)'), findsOneWidget);
    }
  });

  testWidgets('disableAnimations — диаграмма без анимации', (tester) async {
    await tester.pumpWidget(
      shadcn.ShadcnApp(
        theme: AppShadcnTheme.light(),
        darkTheme: AppShadcnTheme.dark(),
        themeMode: shadcn.ThemeMode.light,
        localizationsDelegates: const [UIKitStrings.delegate],
        supportedLocales: const [Locale('ru')],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: shadcn.Scaffold(
          child: SingleChildScrollView(
            child: AppBreakdownSection(
              title: 'Разбивка',
              groups: const <AppBreakdownGroup>[_expenseGroup],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final chart = tester.widget<PieChart>(find.byType(PieChart));
    expect(chart.duration, Duration.zero);
  });
}
