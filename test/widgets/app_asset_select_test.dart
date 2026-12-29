// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/widgets.dart';
import 'package:glfuikit/glfuikit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_harness.dart';

void main() {
  const assets = <AppAssetOption>[
    AppAssetOption(
      id: 1,
      name: 'Карта',
      kindLabel: 'Счёт',
      currencyCode: 'RUB',
    ),
    AppAssetOption(
      id: 2,
      name: 'Вклад',
      kindLabel: 'Вклад',
      currencyCode: 'USD',
      archived: true,
    ),
    AppAssetOption(
      id: 3,
      name: 'Акции',
      kindLabel: 'Брокер',
      currencyCode: 'RUB',
    ),
  ];

  group('AppAssetSelect', () {
    testWidgets('рендерит label/значение и subtitle в попапе', (tester) async {
      await tester.pumpWidget(
        testApp(
          const Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 360,
              child: AppAssetSelect(
                label: 'Актив',
                items: assets,
                valueId: 1,
                archivedLabel: 'Архив',
                onChanged: _noop,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Актив'), findsOneWidget);
      expect(find.text('Карта'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Карта'));
      await tester.pumpAndSettle();
      expect(find.text('Счёт · RUB'), findsOneWidget);
      expect(find.text('Вклад'), findsOneWidget);
      expect(find.text('Архив'), findsOneWidget);
      expect(find.text('Брокер · RUB'), findsOneWidget);
    });

    testWidgets(
      'архивный актив не выбирается, активный вызывает onChanged один раз',
      (tester) async {
        final calls = <int>[];
        await tester.pumpWidget(
          testApp(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 360,
                child: AppAssetSelect(
                  label: 'Актив',
                  items: assets,
                  valueId: 1,
                  archivedLabel: 'Архив',
                  onChanged: calls.add,
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        await tester.tap(find.text('Карта'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Вклад'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(calls, isEmpty);

        await tester.tap(find.text('Акции'));
        await tester.pumpAndSettle();
        expect(calls, [3]);
      },
    );

    testWidgets(
      'архивный актив как текущее historical value отображается в триггере',
      (tester) async {
        await tester.pumpWidget(
          testApp(
            const Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 360,
                child: AppAssetSelect(
                  label: 'Актив',
                  items: assets,
                  valueId: 2,
                  archivedLabel: 'Архив',
                  onChanged: _noop,
                ),
              ),
            ),
          ),
        );

        expect(find.text('Вклад'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('searchable=false и errorText рендерятся без ошибок', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          const Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 360,
              child: AppAssetSelect(
                label: 'Актив',
                items: assets,
                valueId: 1,
                searchable: false,
                errorText: 'Выберите актив',
                onChanged: _noop,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Выберите актив'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Карта'));
      await tester.pumpAndSettle();
      expect(find.text('Акции'), findsOneWidget);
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
              child: AppAssetSelect(
                label: longName,
                items: [
                  AppAssetOption(
                    id: 1,
                    name: longName,
                    kindLabel: longName,
                    currencyCode: 'RUB',
                    archived: true,
                  ),
                ],
                valueId: 1,
                archivedLabel: longName,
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

void _noop(int _) {}
