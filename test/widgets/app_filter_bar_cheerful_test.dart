// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/widgets.dart';
import 'package:glfuikit/glfuikit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

void main() {
  testWidgets('AppFilterBar сохраняет cheerful-тему и seed в локальном Theme', (
    tester,
  ) async {
    const seed = Color(0xFF2563EB);
    late Color shadcnBackground;
    late Color shadcnPrimary;
    late Color appPrimary;
    late Color appSurface;

    await tester.pumpWidget(
      AppThemePaletteScope(
        palette: AppThemePalette.cheerful,
        child: shadcn.ShadcnApp(
          theme: AppShadcnTheme.light(
            seedColor: seed,
            palette: AppThemePalette.cheerful,
          ),
          darkTheme: AppShadcnTheme.dark(
            seedColor: seed,
            palette: AppThemePalette.cheerful,
          ),
          home: shadcn.Scaffold(
            child: AppFilterBar(
              children: <Widget>[
                Builder(
                  builder: (context) {
                    final shadcnScheme = shadcn.Theme.of(context).colorScheme;
                    final appScheme = AppTheme.of(context).colorScheme;
                    shadcnBackground = shadcnScheme.background;
                    shadcnPrimary = shadcnScheme.primary;
                    appPrimary = appScheme.primary;
                    appSurface = appScheme.surface;
                    return const SizedBox(width: 12, height: 12);
                  },
                ),
                AppFilterChip(label: 'Все', selected: true, onSelected: (_) {}),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(shadcnBackground, const Color(0xFFFFF7EC));
    expect(shadcnPrimary, seed);
    expect(appPrimary, seed);
    expect(appSurface, const Color(0xFFFFF7EC));
  });
}
