// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glfuikit/glfuikit.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

Widget testApp(Widget child, {bool dark = false}) {
  return shadcn.ShadcnApp(
    theme: AppShadcnTheme.light(),
    darkTheme: AppShadcnTheme.dark(),
    themeMode: dark ? shadcn.ThemeMode.dark : shadcn.ThemeMode.light,
    localizationsDelegates: const [UIKitStrings.delegate],
    supportedLocales: const [Locale('ru')],
    home: shadcn.Scaffold(
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 360, child: child),
      ),
    ),
  );
}

String formatDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}.'
    '${date.month.toString().padLeft(2, '0')}.${date.year}';

void main() {
  final today = DateTime(2026, 12, 30);
  final earliest = DateTime(2026, 1, 1);
  final initial = AppDateRange(
    start: DateTime(2026, 12, 1),
    end: DateTime(2026, 12, 30),
  );

  test('AppDateRange: date-only, contains, between normalizes order', () {
    final range = AppDateRange.between(
      DateTime(2026, 12, 30, 18, 45),
      DateTime(2026, 12, 1, 9),
    );
    expect(range.start, DateTime(2026, 12, 1));
    expect(range.end, DateTime(2026, 12, 30));
    expect(range.contains(DateTime(2026, 12, 1, 23, 59)), isTrue);
    expect(range.contains(DateTime(2026, 12, 31)), isFalse);
  });

  testWidgets('field shows range and opens dialog with presets', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        AppPeriodField(
          value: initial,
          today: today,
          earliest: earliest,
          formatDate: formatDate,
          onChanged: (_) {},
        ),
      ),
    );
    await tester.pump();
    expect(find.text('01.12.2026–30.12.2026'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('01.12.2026–30.12.2026'));
    await tester.pumpAndSettle();

    expect(find.text('Период'), findsOneWidget);
    expect(find.text('Месяц'), findsOneWidget);
    expect(find.text('Год'), findsOneWidget);
    expect(find.text('Всё время'), findsOneWidget);
    expect(find.text('С'), findsOneWidget);
    expect(find.text('По'), findsOneWidget);
    expect(find.text('Отмена'), findsOneWidget);
    expect(find.text('Готово'), findsOneWidget);
  });

  testWidgets('presets return correct range and preset', (tester) async {
    AppPeriodSelection? selected;
    await tester.pumpWidget(
      testApp(
        AppPeriodField(
          value: initial,
          today: today,
          earliest: earliest,
          formatDate: formatDate,
          onChanged: (_) {},
          onSelected: (value) => selected = value,
        ),
      ),
    );
    await tester.pump();

    Future<void> pick(String label) async {
      await tester.tap(find.byType(AppPeriodField));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await pick('Месяц');
    expect(selected?.preset, AppPeriodPreset.month);
    expect(selected?.range.start, DateTime(2026, 12, 1));
    expect(selected?.range.end, today);

    await pick('Год');
    expect(selected?.preset, AppPeriodPreset.year);
    expect(selected?.range.start, DateTime(2026, 1, 1));
    expect(selected?.range.end, today);

    await pick('Всё время');
    expect(selected?.preset, AppPeriodPreset.all);
    expect(selected?.range.start, earliest);
    expect(selected?.range.end, today);

    await tester.tap(find.byType(AppPeriodField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Готово'));
    await tester.pumpAndSettle();
    expect(selected?.preset, AppPeriodPreset.custom);
    expect(selected?.range, initial);
  });

  testWidgets('onChanged is used when onSelected is omitted', (tester) async {
    AppDateRange? changed;
    await tester.pumpWidget(
      testApp(
        AppPeriodField(
          value: initial,
          today: today,
          formatDate: formatDate,
          onChanged: (value) => changed = value,
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byType(AppPeriodField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Всё время'));
    await tester.pumpAndSettle();
    expect(changed?.start, today);
    expect(changed?.end, today);
  });

  testWidgets('disabled field does not open dialog', (tester) async {
    await tester.pumpWidget(
      testApp(
        AppPeriodField(
          value: initial,
          today: today,
          formatDate: formatDate,
          enabled: false,
          onChanged: (_) {},
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byType(AppPeriodField));
    await tester.pumpAndSettle();
    expect(find.text('Период'), findsNothing);
  });

  testWidgets('narrow 320dp and font scale 1.3: presets and dates stack', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
    await tester.pumpWidget(
      testApp(
        AppPeriodField(
          value: initial,
          today: today,
          earliest: earliest,
          formatDate: formatDate,
          onChanged: (_) {},
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byType(AppPeriodField));
    await tester.pumpAndSettle();

    expect(find.text('Всё время'), findsOneWidget);
    expect(tester.takeException(), isNull);
    final month = tester.getRect(
      find.ancestor(of: find.text('Месяц'), matching: find.byType(AppButton)),
    );
    final year = tester.getRect(
      find.ancestor(of: find.text('Год'), matching: find.byType(AppButton)),
    );
    expect(month.bottom, lessThanOrEqualTo(year.top));

    final pickers = find.byType(AppDatePickerField);
    expect(pickers, findsNWidgets(2));
    expect(
      tester.getRect(pickers.at(0)).bottom,
      lessThanOrEqualTo(tester.getRect(pickers.at(1)).top),
    );
  });

  testWidgets(
    'narrow 360dp and font scale 1.3: presets stack without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(411, 891);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });
      await tester.pumpWidget(
        testApp(
          AppPeriodField(
            value: initial,
            today: today,
            earliest: earliest,
            formatDate: formatDate,
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.byType(AppPeriodField));
      await tester.pumpAndSettle();

      expect(find.text('Месяц'), findsOneWidget);
      expect(find.text('Год'), findsOneWidget);
      expect(find.text('Всё время'), findsOneWidget);
      expect(tester.takeException(), isNull);
      final month = tester.getRect(
        find.ancestor(of: find.text('Месяц'), matching: find.byType(AppButton)),
      );
      final year = tester.getRect(
        find.ancestor(of: find.text('Год'), matching: find.byType(AppButton)),
      );
      expect(month.bottom, lessThanOrEqualTo(year.top));
    },
  );

  testWidgets('dark theme renders without exceptions', (tester) async {
    await tester.pumpWidget(
      testApp(
        AppPeriodField(
          value: initial,
          today: today,
          formatDate: formatDate,
          label: 'Период',
          onChanged: (_) {},
        ),
        dark: true,
      ),
    );
    await tester.pump();
    expect(find.text('Период'), findsOneWidget);
    await tester.tap(find.byType(AppPeriodField));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
