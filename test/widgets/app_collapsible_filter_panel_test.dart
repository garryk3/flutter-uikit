// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glfuikit/glfuikit.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

import '../support/test_harness.dart' as harness;

Widget testApp(
  Widget child, {
  bool dark = false,
  bool reduceMotion = false,
  double textScale = 1.0,
}) {
  return shadcn.ShadcnApp(
    theme: AppShadcnTheme.light(),
    darkTheme: AppShadcnTheme.dark(),
    themeMode: dark ? shadcn.ThemeMode.dark : shadcn.ThemeMode.light,
    localizationsDelegates: const [UIKitStrings.delegate],
    supportedLocales: const [Locale('ru')],
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: reduceMotion,
          textScaler: TextScaler.linear(textScale),
        ),
        child: shadcn.Scaffold(child: child),
      ),
    ),
  );
}

Widget buildPanel({
  required bool expanded,
  required ValueChanged<bool> onExpandedChanged,
  String showLabel = 'Показать все фильтры',
  String hideLabel = 'Скрыть фильтры',
  int activeCount = 0,
  String Function(int)? countLabelBuilder,
  Widget? leading,
  double minContentExtent = 120,
  EdgeInsetsGeometry panelPadding = const EdgeInsets.symmetric(
    horizontal: AppSpacing.md,
  ),
  Widget? child,
}) {
  return AppCollapsibleFilterPanel(
    expanded: expanded,
    onExpandedChanged: onExpandedChanged,
    showLabel: showLabel,
    hideLabel: hideLabel,
    activeCount: activeCount,
    countLabelBuilder: countLabelBuilder,
    leading: leading,
    minContentExtent: minContentExtent,
    panelPadding: panelPadding,
    child: child ?? const AppText('Поле фильтра'),
  );
}

void main() {
  testWidgets(
    'свёрнут/раскрыт: подписи, семантика expanded, callback один раз',
    (tester) async {
      final handle = tester.ensureSemantics();
      var expanded = false;
      final changes = <bool>[];
      late StateSetter setState;

      await tester.pumpWidget(
        testApp(
          StatefulBuilder(
            builder: (context, setter) {
              setState = setter;
              return buildPanel(
                expanded: expanded,
                onExpandedChanged: (value) {
                  changes.add(value);
                  setState(() => expanded = value);
                },
                child: const SizedBox(
                  height: 160,
                  child: AppText('Поле фильтра'),
                ),
              );
            },
          ),
        ),
      );

      expect(find.text('Показать все фильтры'), findsOneWidget);
      expect(find.text('Поле фильтра'), findsNothing);
      var node = tester.getSemantics(
        find.bySemanticsLabel(RegExp('Показать все фильтры')),
      );
      expect(node.flagsCollection.isExpanded, ui.Tristate.isFalse);

      await tester.tap(find.text('Показать все фильтры'));
      await tester.pumpAndSettle();
      expect(changes, <bool>[true]);
      expect(find.text('Скрыть фильтры'), findsOneWidget);
      expect(find.text('Поле фильтра'), findsOneWidget);
      node = tester.getSemantics(
        find.bySemanticsLabel(RegExp('Скрыть фильтры')),
      );
      expect(node.flagsCollection.isExpanded, ui.Tristate.isTrue);

      await tester.tap(find.text('Скрыть фильтры'));
      await tester.pumpAndSettle();
      expect(changes, <bool>[true, false]);
      expect(find.text('Показать все фильтры'), findsOneWidget);
      expect(find.text('Поле фильтра'), findsNothing);
      handle.dispose();
    },
  );

  testWidgets('activeCount и countLabelBuilder формируют подпись счётчика', (
    tester,
  ) async {
    var expanded = false;
    late StateSetter setState;
    await tester.pumpWidget(
      testApp(
        StatefulBuilder(
          builder: (context, setter) {
            setState = setter;
            return buildPanel(
              expanded: expanded,
              activeCount: 3,
              countLabelBuilder: (count) => 'Показать фильтры ($count)',
              onExpandedChanged: (value) => setState(() => expanded = value),
            );
          },
        ),
      ),
    );

    expect(find.text('Показать фильтры (3)'), findsOneWidget);
    expect(find.text('Показать все фильтры'), findsNothing);

    await tester.tap(find.text('Показать фильтры (3)'));
    await tester.pumpAndSettle();
    expect(find.text('Скрыть фильтры'), findsOneWidget);
    expect(find.text('Показать фильтры (3)'), findsNothing);

    await tester.tap(find.text('Скрыть фильтры'));
    await tester.pumpAndSettle();
    expect(find.text('Показать фильтры (3)'), findsOneWidget);
  });

  testWidgets('без builder и при activeCount == 0 используется showLabel', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        buildPanel(expanded: false, activeCount: 2, onExpandedChanged: (_) {}),
      ),
    );
    expect(find.text('Показать все фильтры'), findsOneWidget);

    await tester.pumpWidget(
      testApp(
        buildPanel(
          expanded: false,
          activeCount: 0,
          countLabelBuilder: (count) => 'Фильтры ($count)',
          onExpandedChanged: (_) {},
        ),
      ),
    );
    expect(find.text('Показать все фильтры'), findsOneWidget);
  });

  testWidgets('leading рендерится над переключателем', (tester) async {
    await tester.pumpWidget(
      testApp(
        buildPanel(
          expanded: false,
          leading: const Padding(
            padding: EdgeInsets.all(AppSpacing.sm),
            child: AppText('Табы'),
          ),
          onExpandedChanged: (_) {},
        ),
      ),
    );

    expect(find.text('Табы'), findsOneWidget);
    final leadingTop = tester.getTopLeft(find.text('Табы')).dy;
    final toggleTop = tester.getTopLeft(find.text('Показать все фильтры')).dy;
    expect(leadingTop, lessThan(toggleTop));
  });

  testWidgets(
    '320dp / 1.3: ограничение высоты, внутренний скролл и отсутствие overflow',
    (tester) async {
      harness.setTestSurface(tester, const Size(320, 640));
      final scroll = ValueNotifier<bool>(false);
      addTearDown(scroll.dispose);
      const longText =
          'Очень длинное название финансовой операции, которое должно '
          'полностью переноситься без обрезки';

      await tester.pumpWidget(
        testApp(
          textScale: 1.3,
          AppScrollAwareSection(
            header: ValueListenableBuilder<bool>(
              valueListenable: scroll,
              builder: (context, expanded, _) => buildPanel(
                expanded: expanded,
                onExpandedChanged: (value) => scroll.value = value,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (var i = 0; i < 18; i++) ...<Widget>[
                      const AppText(longText),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                ),
              ),
            ),
            child: AppListView(
              children: <Widget>[
                for (var i = 0; i < 40; i++)
                  SizedBox(height: 56, child: AppText('Строка $i')),
              ],
            ),
          ),
        ),
      );

      scroll.value = true;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final panel = find.byType(AppCollapsibleFilterPanel);
      final panelRect = tester.getRect(panel);
      expect(panelRect.bottom, lessThanOrEqualTo(640 - 120 + 0.5));

      final scrollView = find.descendant(
        of: panel,
        matching: find.byType(SingleChildScrollView),
      );
      expect(scrollView, findsOneWidget);
      final scrollable = tester.state<ScrollableState>(
        find.descendant(of: panel, matching: find.byType(Scrollable)),
      );
      expect(scrollable.position.maxScrollExtent, greaterThan(0));
      final before = scrollable.position.pixels;

      await tester.drag(scrollView, const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(scrollable.position.pixels, greaterThan(before));

      // Внутренний скролл панели не всплывает к AppScrollAwareArea.
      expect(find.byType(AppScrollAwareHeader).hitTestable(), findsOneWidget);
    },
  );

  testWidgets('внутренний скролл панели не прячет шапку', (tester) async {
    final longChild = Column(
      children: <Widget>[
        for (var i = 0; i < 20; i++)
          SizedBox(height: 40, child: AppText('Поле $i')),
      ],
    );
    await tester.pumpWidget(
      testApp(
        AppScrollAwareSection(
          header: buildPanel(
            expanded: true,
            minContentExtent: 48,
            onExpandedChanged: (_) {},
            child: longChild,
          ),
          child: AppListView(
            children: <Widget>[
              for (var i = 0; i < 40; i++)
                SizedBox(height: 56, child: AppText('Строка $i')),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final panelScroll = find.descendant(
      of: find.byType(AppCollapsibleFilterPanel),
      matching: find.byType(SingleChildScrollView),
    );
    final scrollable = tester.state<ScrollableState>(
      find.descendant(
        of: find.byType(AppCollapsibleFilterPanel),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.drag(panelScroll, const Offset(0, -250));
    await tester.pumpAndSettle();
    expect(scrollable.position.pixels, greaterThan(0));
    expect(find.byType(AppScrollAwareHeader).hitTestable(), findsOneWidget);
  });

  testWidgets('disableAnimations: раскрытие без анимации', (tester) async {
    var expanded = false;
    late StateSetter setState;
    await tester.pumpWidget(
      testApp(
        reduceMotion: true,
        StatefulBuilder(
          builder: (context, setter) {
            setState = setter;
            return buildPanel(
              expanded: expanded,
              onExpandedChanged: (value) => setState(() => expanded = value),
              child: const SizedBox(height: 140, child: AppText('Поле')),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Показать все фильтры'));
    await tester.pump();
    expect(find.byType(AnimatedSize), findsNothing);
    final sizeRightAfterPump = tester.getSize(
      find.byType(SingleChildScrollView),
    );
    expect(sizeRightAfterPump.height, 140);
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(SingleChildScrollView)).height,
      sizeRightAfterPump.height,
    );
  });

  testWidgets('обычная анимация раскрывает панель постепенно', (tester) async {
    var expanded = false;
    late StateSetter setState;
    await tester.pumpWidget(
      testApp(
        StatefulBuilder(
          builder: (context, setter) {
            setState = setter;
            return buildPanel(
              expanded: expanded,
              onExpandedChanged: (value) => setState(() => expanded = value),
              child: const SizedBox(height: 140, child: AppText('Поле')),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Показать все фильтры'));
    await tester.pump();
    final initialSize = tester.getSize(find.byType(AnimatedSize));
    await tester.pump(const Duration(milliseconds: 80));
    final midSize = tester.getSize(find.byType(AnimatedSize));
    await tester.pumpAndSettle();
    final finalSize = tester.getSize(find.byType(AnimatedSize));
    expect(initialSize.height, lessThan(finalSize.height));
    expect(midSize.height, greaterThan(initialSize.height));
    expect(midSize.height, lessThan(finalSize.height));
  });

  testWidgets('свёрнутая панель сохраняет состояние неконтролируемого поля', (
    tester,
  ) async {
    var expanded = false;
    late StateSetter setState;
    await tester.pumpWidget(
      testApp(
        StatefulBuilder(
          builder: (context, setter) {
            setState = setter;
            return buildPanel(
              expanded: expanded,
              onExpandedChanged: (value) => setState(() => expanded = value),
              child: const AppTextField(label: 'Поиск'),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Показать все фильтры'));
    await tester.pumpAndSettle();
    final editable = find.descendant(
      of: find.byType(AppTextField),
      matching: find.byType(EditableText),
    );
    await tester.enterText(editable, 'продукты');
    await tester.pump();
    expect(find.text('продукты'), findsOneWidget);

    await tester.tap(find.text('Скрыть фильтры'));
    await tester.pumpAndSettle();
    expect(find.byType(AppTextField), findsNothing);

    await tester.tap(find.text('Показать все фильтры'));
    await tester.pumpAndSettle();
    expect(find.byType(AppTextField), findsOneWidget);
    expect(find.text('продукты'), findsOneWidget);
  });

  testWidgets('сворачивание снимает фокус со скрытого поля', (tester) async {
    var expanded = true;
    late StateSetter setState;
    await tester.pumpWidget(
      testApp(
        StatefulBuilder(
          builder: (context, setter) {
            setState = setter;
            return buildPanel(
              expanded: expanded,
              onExpandedChanged: (value) => setState(() => expanded = value),
              child: const AppTextField(label: 'Поиск'),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final editable = find.descendant(
      of: find.byType(AppTextField),
      matching: find.byType(EditableText),
    );
    await tester.tap(editable);
    await tester.pump();
    final focusNode = tester.binding.focusManager.primaryFocus;
    expect(focusNode, isNotNull);
    expect(focusNode!.hasFocus, isTrue);

    await tester.tap(find.text('Скрыть фильтры'));
    await tester.pumpAndSettle();
    expect(focusNode.hasFocus, isFalse);
  });

  testWidgets(
    'короткий экран: раскрытая панель не сжимается до нулевой высоты',
    (tester) async {
      harness.setTestSurface(tester, const Size(320, 150));
      await tester.pumpWidget(
        testApp(
          SizedBox(
            height: 150,
            child: buildPanel(
              expanded: true,
              minContentExtent: 120,
              onExpandedChanged: (_) {},
              child: const SizedBox(
                height: 200,
                child: AppText('Поле фильтра'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final scroll = find.descendant(
        of: find.byType(AppCollapsibleFilterPanel),
        matching: find.byType(SingleChildScrollView),
      );
      expect(scroll, findsOneWidget);
      expect(tester.getSize(scroll).height, greaterThan(0));
    },
  );

  testWidgets('светлая и тёмная темы рендерятся без ошибок', (tester) async {
    for (final dark in <bool>[false, true]) {
      await tester.pumpWidget(
        testApp(
          dark: dark,
          buildPanel(
            expanded: true,
            onExpandedChanged: (_) {},
            child: const AppText('Поле фильтра'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Скрыть фильтры'), findsOneWidget);
      expect(find.byType(AppButton), findsOneWidget);
    }
  });
}
