// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/widgets.dart';
import 'package:glfuikit/glfuikit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_harness.dart';

void main() {
  const currencies = <AppCurrencyOption>[
    AppCurrencyOption(code: 'RUB', name: 'Российский рубль'),
    AppCurrencyOption(code: 'USD', name: 'Доллар США', enabled: false),
    AppCurrencyOption(code: 'EUR', name: 'Евро'),
  ];

  group('AppCurrencySelect', () {
    testWidgets('показывает triggerLabel «Название (КОД)» и errorText', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          const Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 360,
              child: AppCurrencySelect(
                label: 'Валюта',
                items: currencies,
                valueCode: 'RUB',
                onChanged: _noop,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Валюта'), findsOneWidget);
      expect(find.text('Российский рубль (RUB)'), findsOneWidget);
      expect(find.text('Доллар США (USD)'), findsNothing);

      await tester.pumpWidget(
        testApp(
          const Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 360,
              child: AppCurrencySelect(
                label: 'Валюта',
                items: currencies,
                valueCode: 'RUB',
                errorText: 'Некорректная валюта',
                onChanged: _noop,
              ),
            ),
          ),
        ),
      );
      expect(find.text('Некорректная валюта'), findsOneWidget);
    });

    testWidgets('disabled-опция не выбирается, активная вызывает onChanged', (
      tester,
    ) async {
      final calls = <String>[];
      await tester.pumpWidget(
        testApp(
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 360,
              child: AppCurrencySelect(
                label: 'Валюта',
                items: currencies,
                valueCode: 'RUB',
                onChanged: calls.add,
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('Российский рубль (RUB)'));
      await tester.pumpAndSettle();
      expect(find.text('Доллар США'), findsOneWidget);
      expect(find.text('Евро'), findsOneWidget);

      await tester.tap(find.text('Доллар США'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(calls, isEmpty);

      await tester.tap(find.text('Евро'));
      await tester.pumpAndSettle();
      expect(calls, ['EUR']);
    });

    testWidgets(
      'lock: disabledReason виден и читается Semantics, попап не открывается',
      (tester) async {
        final handle = tester.ensureSemantics();
        var calls = 0;
        await tester.pumpWidget(
          testApp(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 360,
                child: AppCurrencySelect(
                  label: 'Валюта',
                  items: currencies,
                  valueCode: 'RUB',
                  enabled: false,
                  disabledReason: 'Валюта заблокирована',
                  onChanged: (_) => calls++,
                ),
              ),
            ),
          ),
        );

        expect(find.text('Валюта заблокирована'), findsOneWidget);
        expect(find.bySemanticsLabel('Валюта заблокирована'), findsOneWidget);

        await tester.tap(
          find.text('Российский рубль (RUB)'),
          warnIfMissed: false,
        );
        await tester.pumpAndSettle();
        expect(find.text('Евро'), findsNothing);
        expect(calls, 0);
        handle.dispose();
      },
    );

    testWidgets('disabled без disabledReason не показывает lock-подпись', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          const Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 360,
              child: AppCurrencySelect(
                label: 'Валюта',
                items: currencies,
                valueCode: 'RUB',
                enabled: false,
                onChanged: _noop,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Валюта заблокирована'), findsNothing);
      expect(find.text('Российский рубль (RUB)'), findsOneWidget);
    });

    testWidgets('320dp/1.3 light/dark: длинные строки без overflow', (
      tester,
    ) async {
      setTestSurface(tester, const Size(320, 640));
      const longName =
          'Очень длинное название финансовой операции, которое должно '
          'полностью переноситься без обрезки';
      for (final dark in [false, true]) {
        await tester.pumpWidget(
          testApp(
            const SingleChildScrollView(
              child: AppCurrencySelect(
                label: longName,
                items: [AppCurrencyOption(code: 'RUB', name: longName)],
                valueCode: 'RUB',
                disabledReason: longName,
                enabled: false,
                errorText: longName,
                onChanged: _noop,
              ),
            ),
            dark: dark,
            textScale: 1.3,
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
      }
    });
  });
}

void _noop(String _) {}
