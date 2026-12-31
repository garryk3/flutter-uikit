// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glfuikit/glfuikit.dart';

import '../support/test_harness.dart' as harness;

Widget _list(
  Widget child, {
  bool dark = false,
  double textScale = 1.0,
  bool scroll = false,
}) {
  final content = SizedBox(
    width: 400,
    child: scroll ? SingleChildScrollView(child: child) : child,
  );
  return harness.testApp(
    Align(alignment: Alignment.topLeft, child: content),
    dark: dark,
    textScale: textScale,
  );
}

const _items = <AppRevisionItem>[
  AppRevisionItem(
    title: 'Ревизия 2 · Изменение',
    subtitle: '31.12.2026 · 10:15',
    lines: <String>['Сумма: 100,00 ₽ → 120,00 ₽', 'Комментарий: обед → ужин'],
  ),
  AppRevisionItem(
    title: 'Ревизия 1 · Создание',
    subtitle: '30.12.2026 · 09:00',
  ),
];

void main() {
  testWidgets('пустой список без emptyText — SizedBox.shrink', (tester) async {
    await tester.pumpWidget(
      _list(const AppRevisionList(items: <AppRevisionItem>[])),
    );

    expect(find.byType(AppDivider), findsNothing);
    expect(find.byType(AppText), findsNothing);
    expect(tester.getSize(find.byType(AppRevisionList)).height, 0);
  });

  testWidgets('пустой список с emptyText показывает текст', (tester) async {
    await tester.pumpWidget(
      _list(
        const AppRevisionList(
          items: <AppRevisionItem>[],
          emptyText: 'Ревизий пока нет',
        ),
      ),
    );

    expect(find.text('Ревизий пока нет'), findsOneWidget);
    expect(find.byType(AppDivider), findsNothing);
  });

  testWidgets('один элемент — без разделителя, заголовок/подзаголовок/строки', (
    tester,
  ) async {
    await tester.pumpWidget(
      _list(
        const AppRevisionList(
          items: <AppRevisionItem>[
            AppRevisionItem(
              title: 'Ревизия 1 · Создание',
              subtitle: '30.12.2026 · 09:00',
              lines: <String>['Сумма: 0,00 ₽ → 100,00 ₽'],
            ),
          ],
        ),
      ),
    );

    expect(find.byType(AppDivider), findsNothing);
    expect(find.text('Ревизия 1 · Создание'), findsOneWidget);
    expect(find.text('30.12.2026 · 09:00'), findsOneWidget);
    expect(find.text('Сумма: 0,00 ₽ → 100,00 ₽'), findsOneWidget);
  });

  testWidgets(
    'несколько элементов — разделители только между ними по порядку',
    (tester) async {
      await tester.pumpWidget(_list(const AppRevisionList(items: _items)));

      expect(find.byType(AppDivider), findsNWidgets(1));
      final title2 = tester.getRect(find.text('Ревизия 2 · Изменение'));
      final divider = tester.getRect(find.byType(AppDivider));
      final title1 = tester.getRect(find.text('Ревизия 1 · Создание'));
      expect(title2.top, lessThan(divider.top));
      expect(divider.bottom, lessThanOrEqualTo(title1.top));
      expect(title2.left, closeTo(title1.left, 0.01));

      final three = <AppRevisionItem>[
        ..._items,
        const AppRevisionItem(title: 'Ревизия 3 · Восстановление'),
      ];
      await tester.pumpWidget(_list(AppRevisionList(items: three)));
      expect(find.byType(AppDivider), findsNWidgets(2));
    },
  );

  testWidgets('семантика читает заголовок, подзаголовок и строки без дублей', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_list(const AppRevisionList(items: _items)));

    final node = tester.getSemantics(
      find.bySemanticsLabel(RegExp('Ревизия 2')),
    );
    final label = node.label;
    expect(label, contains('Ревизия 2 · Изменение'));
    expect(label, contains('31.12.2026 · 10:15'));
    expect(label, contains('Сумма: 100,00 ₽ → 120,00 ₽'));
    expect('Ревизия 2'.allMatches(label).length, 1);
    expect('31.12.2026 · 10:15'.allMatches(label).length, 1);
    expect(find.bySemanticsLabel(RegExp('Ревизия 2')), findsOneWidget);
    handle.dispose();
  });

  testWidgets('320dp / 1.3 с длинными строками — без overflow', (tester) async {
    harness.setTestSurface(tester, const Size(320, 640));
    const longLine =
        'Очень длинная строка diff с описанием поля и двумя значениями, '
        'которая должна переноситься на несколько строк без обрезки и overflow';
    await tester.pumpWidget(
      harness.testApp(
        SingleChildScrollView(
          child: AppRevisionList(
            items: const <AppRevisionItem>[
              AppRevisionItem(
                title: 'Очень длинный заголовок ревизии с действием и номером',
                subtitle:
                    'Очень длинный подзаголовок с датой и временем изменения',
                lines: <String>[longLine, longLine],
              ),
              AppRevisionItem(
                title: 'Ревизия 1 · Создание',
                subtitle: '30.12.2026 · 09:00',
                lines: <String>[longLine],
              ),
            ],
          ),
        ),
        textScale: 1.3,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    for (var i = 0; i < find.text(longLine).evaluate().length; i++) {
      final rect = tester.getRect(find.text(longLine).at(i));
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(320.01));
    }
  });

  testWidgets('светлая и тёмная темы рендерятся без ошибок', (tester) async {
    for (final dark in <bool>[false, true]) {
      await tester.pumpWidget(
        _list(const AppRevisionList(items: _items), dark: dark),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Ревизия 2 · Изменение'), findsOneWidget);
      expect(find.text('Ревизия 1 · Создание'), findsOneWidget);
      expect(find.byType(AppDivider), findsOneWidget);
    }
  });
}
