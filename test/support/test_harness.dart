// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glfuikit/glfuikit.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

/// Общая обёртка виджет-тестов: `ShadcnApp` с темами пакета и строковым
/// делегатом. `textScale` применяется через `MediaQuery.copyWith` (не
/// `MediaQueryData()` с нулевым размером), чтобы layout сохранял экран.
Widget testApp(Widget child, {bool dark = false, double textScale = 1.0}) {
  Widget content = child;
  if (textScale != 1.0) {
    content = Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child,
      ),
    );
  }
  return shadcn.ShadcnApp(
    theme: AppShadcnTheme.light(),
    darkTheme: AppShadcnTheme.dark(),
    themeMode: dark ? shadcn.ThemeMode.dark : shadcn.ThemeMode.light,
    localizationsDelegates: const [UIKitStrings.delegate],
    supportedLocales: const [Locale('ru')],
    home: shadcn.Scaffold(child: content),
  );
}

/// Устанавливает логический размер поверхности теста (`devicePixelRatio = 1`)
/// и сбрасывает его после теста.
void setTestSurface(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
