// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glfuikit/glfuikit.dart';

import '../support/test_harness.dart' as harness;

Widget _pinApp(Widget child, {bool dark = false, double textScale = 1.0}) {
  return harness.testApp(
    Center(child: child),
    dark: dark,
    textScale: textScale,
  );
}

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

Finder _key(String label) => find.byWidgetPredicate(
  (widget) => widget is AppInkWell && widget.semanticLabel == label,
);

void main() {
  group('AppPinDots', () {
    testWidgets('рисует length точек и заполняет filled цветом primary', (
      tester,
    ) async {
      await tester.pumpWidget(
        _pinApp(
          const AppPinDots(
            length: 4,
            filled: 2,
            semanticsLabel: 'Введено 2 из 4',
          ),
        ),
      );

      final boxes = tester.widgetList<AppBox>(find.byType(AppBox)).toList();
      expect(boxes.length, 4);
      final theme = AppTheme.of(tester.element(find.byType(AppPinDots)));
      for (var i = 0; i < boxes.length; i++) {
        expect(
          boxes[i].color,
          i < 2
              ? theme.colorScheme.primary
              : theme.colorScheme.onSurfaceVariant,
        );
      }
      expect(find.bySemanticsLabel('Введено 2 из 4'), findsOneWidget);
    });

    testWidgets('hasError окрашивает заполненные точки в error', (
      tester,
    ) async {
      await tester.pumpWidget(
        _pinApp(
          const AppPinDots(
            length: 4,
            filled: 4,
            hasError: true,
            semanticsLabel: 'Неверный PIN',
          ),
        ),
      );

      final theme = AppTheme.of(tester.element(find.byType(AppPinDots)));
      final boxes = tester.widgetList<AppBox>(find.byType(AppBox)).toList();
      expect(
        boxes.every((box) => box.color == theme.colorScheme.error),
        isTrue,
      );
      expect(find.bySemanticsLabel('Неверный PIN'), findsOneWidget);
    });

    testWidgets('пустые точки контрастны ≥3:1 в светлой и тёмной темах', (
      tester,
    ) async {
      for (final dark in <bool>[false, true]) {
        await tester.pumpWidget(
          _pinApp(
            const AppPinDots(
              length: 4,
              filled: 0,
              semanticsLabel: 'Введено 0 из 4',
            ),
            dark: dark,
          ),
        );
        final context = tester.element(find.byType(AppPinDots));
        final scheme = AppTheme.of(context).colorScheme;
        final boxes = tester.widgetList<AppBox>(find.byType(AppBox));
        expect(
          boxes.every((box) => box.color == scheme.onSurfaceVariant),
          isTrue,
        );
        final ratio = _contrast(scheme.onSurfaceVariant, scheme.surface);
        expect(
          ratio,
          greaterThanOrEqualTo(3),
          reason: 'dark=$dark: ${ratio.toStringAsFixed(2)}:1',
        );
      }
    });

    testWidgets('assert на некорректные length/filled', (tester) async {
      expect(
        () => AppPinDots(length: 0, filled: 0, semanticsLabel: 'x'),
        throwsAssertionError,
      );
      expect(
        () => AppPinDots(length: 4, filled: 5, semanticsLabel: 'x'),
        throwsAssertionError,
      );
      expect(
        () => AppPinDots(length: 4, filled: -1, semanticsLabel: 'x'),
        throwsAssertionError,
      );
    });

    testWidgets('320dp / 1.3 и длинный ряд точек без overflow', (tester) async {
      harness.setTestSurface(tester, const Size(320, 640));
      await tester.pumpWidget(
        _pinApp(
          const AppPinDots(
            length: 12,
            filled: 5,
            semanticsLabel: 'Введено 5 из 12',
          ),
          textScale: 1.3,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('светлая и тёмная темы рендерятся без ошибок', (tester) async {
      for (final dark in <bool>[false, true]) {
        await tester.pumpWidget(
          _pinApp(
            const AppPinDots(
              length: 4,
              filled: 1,
              semanticsLabel: 'Введено 1 из 4',
            ),
            dark: dark,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(AppBox), findsNWidgets(4));
      }
    });
  });

  group('AppPinKeypad', () {
    testWidgets('все цифры 0–9 и backspace вызывают callbacks', (tester) async {
      final digits = <String>[];
      var backspaces = 0;
      await tester.pumpWidget(
        _pinApp(
          AppPinKeypad(
            onDigit: digits.add,
            onBackspace: () => backspaces++,
            backspaceLabel: 'Стереть',
          ),
        ),
      );

      for (final digit in <String>[
        '0',
        '1',
        '2',
        '3',
        '4',
        '5',
        '6',
        '7',
        '8',
        '9',
      ]) {
        await tester.tap(_key(digit));
        await tester.pump();
      }
      await tester.tap(_key('Стереть'));
      await tester.pump();

      expect(digits, <String>[
        '0',
        '1',
        '2',
        '3',
        '4',
        '5',
        '6',
        '7',
        '8',
        '9',
      ]);
      expect(backspaces, 1);
    });

    testWidgets('семантические кнопки без дублирования визуального текста', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _pinApp(
          AppPinKeypad(
            onDigit: (_) {},
            onBackspace: () {},
            backspaceLabel: 'Стереть',
          ),
        ),
      );

      for (final label in <String>[
        '0',
        '1',
        '2',
        '3',
        '4',
        '5',
        '6',
        '7',
        '8',
        '9',
        'Стереть',
      ]) {
        final finder = find.bySemanticsLabel(label);
        expect(finder, findsOneWidget, reason: label);
        final node = tester.getSemantics(finder);
        expect(node.label, label);
        expect(node.flagsCollection.isButton, isTrue);
        expect(node.flagsCollection.isEnabled, ui.Tristate.isTrue);
      }
      expect(find.byType(AppText), findsNWidgets(10));
      expect(find.bySemanticsLabel('delete'), findsNothing);
      handle.dispose();
    });

    testWidgets(
      'enabled: false блокирует callbacks и помечает кнопки disabled',
      (tester) async {
        final handle = tester.ensureSemantics();
        var called = 0;
        await tester.pumpWidget(
          _pinApp(
            AppPinKeypad(
              enabled: false,
              onDigit: (_) => called++,
              onBackspace: () => called++,
              backspaceLabel: 'Стереть',
            ),
          ),
        );

        await tester.tap(_key('5'));
        await tester.tap(_key('Стереть'));
        await tester.pump();

        expect(called, 0);
        final node = tester.getSemantics(find.bySemanticsLabel('5'));
        expect(node.flagsCollection.isButton, isTrue);
        expect(node.flagsCollection.isEnabled, ui.Tristate.isFalse);
        handle.dispose();
      },
    );

    testWidgets('клавиши ≥48dp, зазоры ≥8dp, 320dp / 1.3 без overflow', (
      tester,
    ) async {
      harness.setTestSurface(tester, const Size(320, 640));
      await tester.pumpWidget(
        _pinApp(
          AppPinKeypad(
            onDigit: (_) {},
            onBackspace: () {},
            backspaceLabel: 'Стереть',
          ),
          textScale: 1.3,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final rects = <String, Rect>{
        for (final label in <String>['1', '2', '3', '4', '0', 'Стереть'])
          label: tester.getRect(_key(label)),
      };
      for (final rect in rects.values) {
        expect(rect.width, greaterThanOrEqualTo(AppSpacing.minTouchTarget));
        expect(rect.height, greaterThanOrEqualTo(AppSpacing.minTouchTarget));
      }
      expect(
        rects['2']!.left - rects['1']!.right,
        greaterThanOrEqualTo(AppSpacing.xs - 0.01),
      );
      expect(
        rects['3']!.left - rects['2']!.right,
        greaterThanOrEqualTo(AppSpacing.xs - 0.01),
      );
      expect(
        rects['4']!.top - rects['1']!.bottom,
        greaterThanOrEqualTo(AppSpacing.xs - 0.01),
      );
    });

    testWidgets('светлая и тёмная темы рендерятся без ошибок', (tester) async {
      for (final dark in <bool>[false, true]) {
        await tester.pumpWidget(
          _pinApp(
            AppPinKeypad(
              onDigit: (_) {},
              onBackspace: () {},
              backspaceLabel: 'Стереть',
            ),
            dark: dark,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(_key('5'), findsOneWidget);
      }
    });
  });
}
