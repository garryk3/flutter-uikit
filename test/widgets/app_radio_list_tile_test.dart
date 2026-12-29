// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:glfuikit/glfuikit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

import '../support/test_harness.dart';

void main() {
  group('AppRadioListTile', () {
    testWidgets('рендерит label и subtitle, отмечает выбранный Radio', (
      tester,
    ) async {
      await tester.pumpWidget(
        testApp(
          Column(
            children: [
              AppRadioListTile<int>(
                label: 'Наличные',
                subtitle: 'Кошелёк',
                value: 1,
                groupValue: 1,
                onChanged: (_) {},
              ),
              AppRadioListTile<int>(
                label: 'Карта',
                value: 2,
                groupValue: 1,
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      );

      expect(find.text('Наличные'), findsOneWidget);
      expect(find.text('Кошелёк'), findsOneWidget);
      expect(find.text('Карта'), findsOneWidget);

      final radios = tester
          .widgetList<shadcn.Radio>(find.byType(shadcn.Radio))
          .toList();
      expect(radios, hasLength(2));
      expect(radios[0].value, isTrue);
      expect(radios[1].value, isFalse);
    });

    testWidgets('тап по label вызывает onChanged один раз с value', (
      tester,
    ) async {
      final calls = <int>[];
      await tester.pumpWidget(
        testApp(
          AppRadioListTile<int>(
            label: 'Карта',
            value: 2,
            groupValue: 1,
            onChanged: calls.add,
          ),
        ),
      );

      await tester.tap(find.text('Карта'));
      await tester.pump();

      expect(calls, [2]);
    });

    testWidgets('клавиатура: focus + Enter/Space вызывают onChanged', (
      tester,
    ) async {
      final calls = <int>[];
      await tester.pumpWidget(
        testApp(
          AppRadioListTile<int>(
            label: 'Карта',
            value: 2,
            groupValue: 1,
            onChanged: calls.add,
          ),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(calls, [2]);

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(calls, [2, 2]);
    });

    testWidgets('tap target не меньше 48dp', (tester) async {
      await tester.pumpWidget(
        testApp(
          AppRadioListTile<int>(
            label: 'Карта',
            value: 2,
            groupValue: 1,
            onChanged: (_) {},
          ),
        ),
      );

      final rect = tester.getRect(find.byType(AppRadioListTile<int>));
      expect(rect.height, greaterThanOrEqualTo(AppSpacing.minTouchTarget));
    });

    testWidgets('disabled не вызывает callback и читается Semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var calls = 0;
      await tester.pumpWidget(
        testApp(
          AppRadioListTile<int>(
            label: 'Карта',
            value: 2,
            groupValue: 1,
            enabled: false,
            onChanged: (_) => calls++,
          ),
        ),
      );

      await tester.tap(find.text('Карта'), warnIfMissed: false);
      await tester.pump();
      expect(calls, 0);

      final semantics = tester.getSemantics(find.byType(AppRadioListTile<int>));
      expect(semantics.flagsCollection.isEnabled.toBoolOrNull(), isFalse);
      handle.dispose();
    });

    testWidgets('Semantics: mutually exclusive checked state по groupValue', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        testApp(
          Column(
            children: [
              AppRadioListTile<int>(
                label: 'Наличные',
                value: 1,
                groupValue: 1,
                onChanged: (_) {},
              ),
              AppRadioListTile<int>(
                label: 'Карта',
                value: 2,
                groupValue: 1,
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      );

      final selected = tester.getSemantics(
        find.bySemanticsLabel(RegExp('Наличные')),
      );
      final unselected = tester.getSemantics(
        find.bySemanticsLabel(RegExp('Карта')),
      );

      expect(selected.flagsCollection.isChecked.name, 'isTrue');
      expect(selected.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
      expect(unselected.flagsCollection.isChecked.name, 'isFalse');
      expect(unselected.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
      handle.dispose();
    });

    testWidgets('длинный текст на 320dp/1.3 не даёт overflow', (tester) async {
      setTestSurface(tester, const Size(320, 800));
      await tester.pumpWidget(
        testApp(
          const AppRadioListTile<int>(
            label:
                'Очень длинное название финансовой операции, которое должно '
                'полностью переноситься без обрезки',
            subtitle:
                'Очень длинное описание опции, которое тоже должно перенестись',
            value: 1,
            groupValue: 1,
            onChanged: _noop,
          ),
          dark: true,
          textScale: 1.3,
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });
}

void _noop(int _) {}
