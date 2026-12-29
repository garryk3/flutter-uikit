// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/widgets.dart';
import 'package:glfuikit/glfuikit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

import '../support/test_harness.dart';

void main() {
  const categories = <AppCategoryOption>[
    AppCategoryOption(
      id: 1,
      name: 'Продукты',
      icon: shadcn.LucideIcons.utensils,
      colorKey: '#2563EB',
    ),
    AppCategoryOption(
      id: 2,
      name: 'Старая категория',
      archived: true,
      colorKey: 'primary',
    ),
    AppCategoryOption(id: 3, name: 'Зарплата', colorKey: 'tertiary'),
  ];

  group('AppCategorySelect', () {
    testWidgets('рендерит label, выбранное значение и helper/error текст', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          const Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 360,
              child: AppCategorySelect(
                label: 'Категория',
                items: categories,
                valueId: 1,
                kindLabel: 'Расход',
                archivedLabel: 'Архив',
                onChanged: _noop,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Категория'), findsOneWidget);
      expect(find.text('Продукты'), findsOneWidget);
      expect(find.text('Расход'), findsOneWidget);
      expect(find.byIcon(shadcn.LucideIcons.utensils), findsOneWidget);

      await tester.pumpWidget(
        testApp(
          const Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 360,
              child: AppCategorySelect(
                label: 'Категория',
                items: categories,
                valueId: 1,
                kindLabel: 'Расход',
                errorText: 'Выберите категорию',
                onChanged: _noop,
              ),
            ),
          ),
        ),
      );
      expect(find.text('Выберите категорию'), findsOneWidget);
      expect(find.text('Расход'), findsNothing);
    });

    testWidgets(
      'архивная категория не выбирается, активная — вызывает onChanged один раз',
      (tester) async {
        final calls = <int>[];
        await tester.pumpWidget(
          testApp(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 360,
                child: AppCategorySelect(
                  label: 'Категория',
                  items: categories,
                  valueId: 1,
                  kindLabel: 'Расход',
                  archivedLabel: 'Архив',
                  onChanged: calls.add,
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        await tester.tap(find.text('Продукты'));
        await tester.pumpAndSettle();
        expect(find.text('Старая категория'), findsOneWidget);
        expect(find.text('Архив'), findsOneWidget);
        expect(find.text('Зарплата'), findsOneWidget);

        await tester.tap(find.text('Старая категория'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(calls, isEmpty);

        await tester.tap(find.text('Зарплата'));
        await tester.pumpAndSettle();
        expect(calls, [3]);
      },
    );

    testWidgets('320dp/1.3 light/dark: длинные названия без overflow', (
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
              child: AppCategorySelect(
                label: longName,
                items: [
                  AppCategoryOption(id: 1, name: longName, archived: true),
                ],
                valueId: 1,
                kindLabel: 'Расход',
                archivedLabel: 'Архивная категория',
                errorText: longName,
                onChanged: _noopInt,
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
void _noopInt(int _) {}
