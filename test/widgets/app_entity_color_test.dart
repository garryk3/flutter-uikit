// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/widgets.dart';
import 'package:glfuikit/glfuikit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

void main() {
  group('contrastOnEntityColor', () {
    test('белый фон → чёрный контент, чёрный фон → белый контент', () {
      expect(
        contrastOnEntityColor(const Color(0xFFFFFFFF)),
        const Color(0xFF000000),
      );
      expect(
        contrastOnEntityColor(const Color(0xFF000000)),
        const Color(0xFFFFFFFF),
      );
    });
  });

  group('resolveCategoryColor', () {
    testWidgets('алиас resolveEntityColor для hex, legacy и fallback', (
      tester,
    ) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        shadcn.ShadcnApp(
          theme: AppShadcnTheme.light(),
          darkTheme: AppShadcnTheme.dark(),
          home: Builder(
            builder: (context) {
              ctx = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      for (final key in ['#2563EB', 'primary', 'tertiary', null, 'unknown']) {
        expect(
          resolveCategoryColor(ctx, key),
          resolveEntityColor(ctx, key),
          reason: '$key',
        );
      }
    });
  });

  group('resolveCategoryPaletteColor', () {
    testWidgets('hex и legacy colorKey резолвятся в цвет сущности', (
      tester,
    ) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        shadcn.ShadcnApp(
          theme: AppShadcnTheme.light(),
          darkTheme: AppShadcnTheme.dark(),
          home: Builder(
            builder: (context) {
              ctx = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(
        resolveCategoryPaletteColor(ctx, '#2563EB', 0),
        const Color(0xFF2563EB),
      );
      expect(
        resolveCategoryPaletteColor(ctx, 'primary', 0),
        resolveEntityColor(ctx, 'primary'),
      );
    });

    testWidgets('без colorKey берёт палитру по индексу с циклическим сдвигом', (
      tester,
    ) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        shadcn.ShadcnApp(
          theme: AppShadcnTheme.light(),
          darkTheme: AppShadcnTheme.dark(),
          home: Builder(
            builder: (context) {
              ctx = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      final palette = ChartSeriesColors.categoryPalette(ctx);
      expect(resolveCategoryPaletteColor(ctx, null, 0), palette[0]);
      expect(resolveCategoryPaletteColor(ctx, '', 8), palette[0]);
      expect(resolveCategoryPaletteColor(ctx, '   ', 9), palette[1]);
      expect(resolveCategoryPaletteColor(ctx, null, 3), palette[3]);
    });
  });
}
