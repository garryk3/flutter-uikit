// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glfuikit/glfuikit.dart';

import '../support/test_harness.dart' as harness;

Widget _card({
  required List<Widget> children,
  double dividerIndent = AppSpacing.md,
  double width = 400,
  bool dark = false,
  double textScale = 1.0,
  bool scroll = false,
}) {
  final card = SizedBox(
    width: width,
    child: AppListCard(dividerIndent: dividerIndent, children: children),
  );
  return harness.testApp(
    Align(
      alignment: Alignment.topLeft,
      child: scroll ? SingleChildScrollView(child: card) : card,
    ),
    dark: dark,
    textScale: textScale,
  );
}

void main() {
  testWidgets('пустой список — SizedBox.shrink без карточки', (tester) async {
    await tester.pumpWidget(_card(children: const <Widget>[]));

    expect(find.byType(AppCard), findsNothing);
    expect(find.byType(AppDivider), findsNothing);
    expect(tester.getSize(find.byType(AppListCard)).height, 0);
  });

  testWidgets('один ребёнок — без разделителя, на всю ширину', (tester) async {
    await tester.pumpWidget(
      _card(
        children: <Widget>[
          AppListTile(
            key: const Key('row'),
            title: 'Профиль',
            trailing: const AppIcon(LucideIcons.chevronRight),
            onTap: () {},
          ),
        ],
      ),
    );

    expect(find.byType(AppCard), findsOneWidget);
    expect(find.byType(AppDivider), findsNothing);
    expect(tester.getRect(find.byKey(const Key('row'))).width, 400);
  });

  testWidgets('разделители только между строками с одинаковым indent', (
    tester,
  ) async {
    await tester.pumpWidget(
      _card(
        dividerIndent: AppSpacing.sm,
        children: const <Widget>[
          AppListTile(key: Key('a'), title: 'Первая'),
          AppListTile(key: Key('b'), title: 'Вторая'),
          AppListTile(key: Key('c'), title: 'Третья'),
        ],
      ),
    );

    final dividers = tester.widgetList<AppDivider>(find.byType(AppDivider));
    expect(dividers.length, 2);
    for (final divider in dividers) {
      expect(divider.indent, AppSpacing.sm);
      expect(divider.endIndent, AppSpacing.sm);
    }

    final a = tester.getRect(find.byKey(const Key('a')));
    final b = tester.getRect(find.byKey(const Key('b')));
    final c = tester.getRect(find.byKey(const Key('c')));
    final dividerRects = find
        .byType(AppDivider)
        .evaluate()
        .map((e) => tester.getRect(find.byWidget(e.widget)))
        .toList();
    expect(dividerRects[0].top, greaterThanOrEqualTo(a.bottom));
    expect(dividerRects[0].bottom, lessThanOrEqualTo(b.top));
    expect(dividerRects[1].top, greaterThanOrEqualTo(b.bottom));
    expect(dividerRects[1].bottom, lessThanOrEqualTo(c.top));
    expect(c.bottom, greaterThan(dividerRects[1].bottom));

    final card = tester.widget<AppCard>(find.byType(AppCard));
    expect(card.padding, EdgeInsets.zero);
    expect(card.outlined, isTrue);
  });

  testWidgets('тап по строке и popup-menu действие работают внутри карточки', (
    tester,
  ) async {
    var taps = 0;
    String? selected;
    await tester.pumpWidget(
      _card(
        children: <Widget>[
          AppListTile(
            key: const Key('tap'),
            title: 'Настройки',
            onTap: () => taps++,
          ),
          AppListTile(
            key: const Key('menu'),
            title: 'Категории',
            trailing: AppPopupMenu<String>(
              tooltip: 'Действия',
              items: const <AppPopupMenuItem<String>>[
                AppPopupMenuItem<String>(value: 'edit', label: 'Изменить'),
                AppPopupMenuItem<String>(value: 'archive', label: 'В архив'),
              ],
              onSelected: (value) => selected = value,
            ),
          ),
        ],
      ),
    );

    await tester.tap(find.byKey(const Key('tap')));
    await tester.pump();
    expect(taps, 1);

    await tester.tap(find.byTooltip('Действия'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('В архив'));
    await tester.pumpAndSettle();
    expect(selected, 'archive');
  });

  testWidgets('семантика строк сохраняется без подмены карточкой', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _card(
        children: const <Widget>[
          AppListTile(
            key: Key('profile'),
            title: 'Профиль',
            semanticLabel: 'Открыть профиль',
          ),
          AppListTile(
            key: Key('security'),
            title: 'Безопасность',
            semanticLabel: 'Открыть безопасность',
          ),
        ],
      ),
    );

    expect(find.bySemanticsLabel('Открыть профиль'), findsOneWidget);
    expect(find.bySemanticsLabel('Открыть безопасность'), findsOneWidget);
    expect(
      tester.getRect(find.byKey(const Key('profile'))).top,
      lessThan(tester.getRect(find.byKey(const Key('security'))).top),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Открыть профиль')).label,
      'Открыть профиль',
    );
    handle.dispose();
  });

  testWidgets('320dp / 1.3 с длинными строками — без overflow', (tester) async {
    harness.setTestSurface(tester, const Size(320, 640));
    const longTitle =
        'Очень длинное название раздела настроек, которое должно перенестись '
        'на несколько строк без обрезки';
    const longSubtitle =
        'Длинное пояснение к разделу настроек, которое тоже переносится и '
        'не выходит за границы карточки';
    await tester.pumpWidget(
      _card(
        width: 320,
        textScale: 1.3,
        scroll: true,
        children: const <Widget>[
          AppListTile(title: longTitle, subtitle: longSubtitle),
          AppListTile(title: longTitle, subtitle: longSubtitle),
          AppListTile(title: longTitle, subtitle: longSubtitle),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    for (final finder in <Finder>[
      find.text(longTitle),
      find.text(longSubtitle),
    ]) {
      for (var i = 0; i < finder.evaluate().length; i++) {
        final rect = tester.getRect(finder.at(i));
        expect(rect.left, greaterThanOrEqualTo(0));
        expect(rect.right, lessThanOrEqualTo(320 + 0.01));
      }
    }
  });

  testWidgets('светлая и тёмная темы рендерятся без ошибок', (tester) async {
    for (final dark in <bool>[false, true]) {
      await tester.pumpWidget(
        _card(
          dark: dark,
          children: const <Widget>[
            AppListTile(title: 'Профиль', subtitle: 'Имя и аватар'),
            AppListTile(title: 'Безопасность', subtitle: 'PIN и биометрия'),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Профиль'), findsOneWidget);
      expect(find.text('Безопасность'), findsOneWidget);
      expect(find.byType(AppDivider), findsOneWidget);
    }
  });
}
