// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона example/test).
import 'package:flutter/widgets.dart';
import 'package:glfuikit/glfuikit.dart';
import 'package:glfuikit_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('example gallery: запуск, вкладки, тост и переключение темы', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const GalleryApp());
    await tester.pumpAndSettle();

    expect(find.text('Компоненты'), findsWidgets);
    expect(find.text('Кнопки'), findsOneWidget);

    await tester.tap(find.text('Сохранить'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Сохранено'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Списки'));
    await tester.pumpAndSettle();
    expect(find.text('Строки'), findsOneWidget);
    expect(find.text('Банковский счёт'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Настройки'));
    await tester.pumpAndSettle();
    expect(find.text('Оформление'), findsOneWidget);
    expect(find.text('Тёмная тема'), findsOneWidget);
    expect(find.text('Весёлая палитра'), findsOneWidget);

    final context = tester.element(find.byType(AppScaffold));
    expect(AppTheme.of(context).colorScheme.brightness, Brightness.light);

    await tester.tap(find.text('Весёлая палитра'));
    await tester.pumpAndSettle();
    var scheme = AppTheme.of(tester.element(find.byType(AppScaffold)))
        .colorScheme;
    expect(scheme.primary, const Color(0xFFB45309));
    expect(scheme.surface, const Color(0xFFFFF7EC));

    await tester.tap(find.text('Тёмная тема'));
    await tester.pumpAndSettle();
    scheme = AppTheme.of(tester.element(find.byType(AppScaffold))).colorScheme;
    expect(scheme.brightness, Brightness.dark);
    expect(scheme.primary, const Color(0xFFFFC857));
    expect(scheme.surface, const Color(0xFF1B1410));
  });
}
