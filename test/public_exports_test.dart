import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glfuikit/glfuikit.dart';

void main() {
  testWidgets('consumer imports only glfuikit for host and theme symbols', (
    tester,
  ) async {
    final ThemeData light = AppShadcnTheme.light();
    final ThemeData dark = AppShadcnTheme.dark();
    final ColorScheme scheme = light.colorScheme;
    final Typography typography = light.typography;
    final AppThemeTokens tokens = AppThemeTokens.fromShadcn(light);

    expect(scheme.brightness, Brightness.light);
    expect(typography, isNotNull);
    expect(tokens.colorScheme.primary, isNotNull);

    await tester.pumpWidget(
      ShadcnApp(
        theme: light,
        darkTheme: dark,
        themeMode: ThemeMode.light,
        home: const Center(child: AppIcon(LucideIcons.house)),
      ),
    );
    await tester.pump();

    expect(find.byIcon(LucideIcons.house), findsOneWidget);
  });
}
