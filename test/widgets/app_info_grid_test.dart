// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glfuikit/glfuikit.dart';

import '../support/test_harness.dart' as harness;

Widget _grid({
  required double width,
  required List<Widget> children,
  bool dark = false,
  double textScale = 1.0,
}) {
  return harness.testApp(
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: width,
        child: AppInfoGrid(children: children),
      ),
    ),
    dark: dark,
    textScale: textScale,
  );
}

Widget _cell(String key, {double height = 48, String? text}) {
  return SizedBox(
    key: Key(key),
    height: height,
    child: text == null ? null : AppText(text),
  );
}

void main() {
  testWidgets('пустой список — SizedBox.shrink без карточки', (tester) async {
    await tester.pumpWidget(_grid(width: 800, children: const <Widget>[]));

    expect(find.byType(AppCard), findsNothing);
    expect(find.byType(AppDivider), findsNothing);
    expect(tester.getSize(find.byType(AppInfoGrid)).height, 0);
  });

  testWidgets('одна ячейка — без разделителей, на всю ширину', (tester) async {
    await tester.pumpWidget(
      _grid(width: 800, children: <Widget>[_cell('a', text: 'Ячейка')]),
    );

    expect(find.byType(AppCard), findsOneWidget);
    expect(find.byType(AppDivider), findsNothing);
    expect(find.text('Ячейка'), findsOneWidget);
    final rect = tester.getRect(find.byKey(const Key('a')));
    expect(rect.width, 800);
    expect(rect.height, 48);
  });

  testWidgets('ширина < 600 — одна колонка с горизонтальными разделителями', (
    tester,
  ) async {
    await tester.pumpWidget(
      _grid(
        width: 599,
        children: <Widget>[
          _cell('a', text: 'Первая'),
          _cell('b', text: 'Вторая'),
          _cell('c', text: 'Третья'),
        ],
      ),
    );

    expect(find.byType(AppDivider), findsNWidgets(2));
    final a = tester.getRect(find.byKey(const Key('a')));
    final b = tester.getRect(find.byKey(const Key('b')));
    final c = tester.getRect(find.byKey(const Key('c')));
    expect(a.left, 0);
    expect(b.left, 0);
    expect(c.left, 0);
    expect(a.width, 599);
    expect(b.width, 599);
    expect(c.width, 599);
    expect(b.top, greaterThanOrEqualTo(a.bottom));
    expect(c.top, greaterThanOrEqualTo(b.bottom));
  });

  testWidgets(
    'ширина 600 — две равные по высоте колонки и вертикальный разделитель',
    (tester) async {
      await tester.pumpWidget(
        _grid(
          width: 600,
          children: <Widget>[
            _cell('a', height: 40, text: 'Низкая'),
            _cell('b', height: 100, text: 'Высокая'),
          ],
        ),
      );

      final a = tester.getRect(find.byKey(const Key('a')));
      final b = tester.getRect(find.byKey(const Key('b')));
      expect(a.top, b.top);
      expect(a.width, b.width);
      expect(a.height, 100);
      expect(b.height, 100);
      expect(b.left, closeTo(a.right + AppSpacing.dividerThickness, 0.01));
      expect(find.byType(AppDivider), findsNothing);

      final context = tester.element(find.byType(AppInfoGrid));
      final outline = AppTheme.of(context).colorScheme.outlineVariant;
      final vertical = find.byWidgetPredicate(
        (widget) => widget is ColoredBox && widget.color == outline,
      );
      expect(vertical, findsOneWidget);
      final divider = tester.getRect(vertical);
      expect(divider.width, AppSpacing.dividerThickness);
      expect(divider.height, 100);
      expect(divider.left, closeTo(a.right, 0.01));
    },
  );

  testWidgets('нечётная последняя ячейка занимает всю ширину строки', (
    tester,
  ) async {
    await tester.pumpWidget(
      _grid(
        width: 600,
        children: <Widget>[
          _cell('a', text: 'Первая'),
          _cell('b', text: 'Вторая'),
          _cell('c', text: 'Третья'),
        ],
      ),
    );

    expect(find.byType(AppDivider), findsOneWidget);
    final a = tester.getRect(find.byKey(const Key('a')));
    final b = tester.getRect(find.byKey(const Key('b')));
    final c = tester.getRect(find.byKey(const Key('c')));
    expect(a.top, b.top);
    expect(a.height, b.height);
    expect(b.left, greaterThan(a.right));
    expect(c.left, 0);
    expect(c.width, 600);
    expect(c.top, greaterThanOrEqualTo(a.bottom));

    final context = tester.element(find.byType(AppInfoGrid));
    final outline = AppTheme.of(context).colorScheme.outlineVariant;
    final vertical = find.byWidgetPredicate(
      (widget) => widget is ColoredBox && widget.color == outline,
    );
    expect(vertical, findsOneWidget);
    expect(tester.getRect(vertical).height, a.height);
  });

  testWidgets('раскладка зависит от ширины контейнера, а не окна', (
    tester,
  ) async {
    harness.setTestSurface(tester, const Size(1000, 800));
    final children = <Widget>[_cell('a'), _cell('b')];

    await tester.pumpWidget(_grid(width: 599, children: children));
    expect(
      tester.getRect(find.byKey(const Key('b'))).top,
      greaterThan(tester.getRect(find.byKey(const Key('a'))).top),
    );

    await tester.pumpWidget(_grid(width: 600, children: children));
    expect(
      tester.getRect(find.byKey(const Key('b'))).top,
      tester.getRect(find.byKey(const Key('a'))).top,
    );
  });

  testWidgets('карточка — AppCard с темой, границей и нулевым padding', (
    tester,
  ) async {
    await tester.pumpWidget(
      _grid(width: 700, children: <Widget>[_cell('a'), _cell('b')]),
    );

    final card = tester.widget<AppCard>(find.byType(AppCard));
    expect(card.padding, EdgeInsets.zero);
    expect(card.outlined, isTrue);
    final context = tester.element(find.byType(AppInfoGrid));
    final scheme = AppTheme.of(context).colorScheme;
    final decorated = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byType(AppCard),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    final decoration = decorated.decoration as BoxDecoration;
    expect(decoration.color, scheme.surfaceContainerLow);
    expect(decoration.borderRadius, AppRadii.card);
    expect(decoration.border, Border.all(color: scheme.outlineVariant));
  });

  testWidgets('320dp / 1.3 с длинным текстом — без overflow', (tester) async {
    harness.setTestSurface(tester, const Size(320, 640));
    const longText =
        'Очень длинная подпись информационной ячейки, которая должна '
        'перенестись на несколько строк без обрезки и overflow';
    await tester.pumpWidget(
      harness.testApp(
        SingleChildScrollView(
          child: SizedBox(
            width: 320,
            child: AppInfoGrid(
              children: const <Widget>[
                AppText(longText),
                AppText(longText),
                AppText(longText),
              ],
            ),
          ),
        ),
        textScale: 1.3,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    for (var i = 0; i < find.text(longText).evaluate().length; i++) {
      final rect = tester.getRect(find.text(longText).at(i));
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(320 + 0.01));
    }
  });

  testWidgets('светлая и тёмная темы рендерятся без ошибок', (tester) async {
    for (final dark in <bool>[false, true]) {
      await tester.pumpWidget(
        _grid(
          width: 700,
          dark: dark,
          children: <Widget>[
            _cell('a', text: 'Капитал'),
            _cell('b', text: 'Доход'),
            _cell('c', text: 'Расход'),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Капитал'), findsOneWidget);
      expect(find.text('Доход'), findsOneWidget);
      expect(find.text('Расход'), findsOneWidget);
    }
  });
}
