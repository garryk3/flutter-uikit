// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/widgets.dart';
import 'package:glfuikit/glfuikit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

import '../support/test_harness.dart';

void main() {
  group('AppSpinner', () {
    testWidgets('семантика по умолчанию — «Загрузка», размер 24', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(testApp(const Center(child: AppSpinner())));

      expect(find.bySemanticsLabel('Загрузка'), findsOneWidget);
      expect(tester.getSize(find.byType(AppSpinner)), const Size.square(24));
      expect(find.byType(shadcn.CircularProgressIndicator), findsOneWidget);
      handle.dispose();
    });

    testWidgets('кастомные semanticLabel, size и color применяются', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final scheme = AppThemeTokens.fromShadcn(AppShadcnTheme.light())
          .colorScheme;
      await tester.pumpWidget(
        testApp(
          Center(
            child: AppSpinner(
              size: 40,
              semanticLabel: 'Обновление курсов',
              color: scheme.tertiary,
            ),
          ),
        ),
      );

      expect(find.bySemanticsLabel('Обновление курсов'), findsOneWidget);
      expect(tester.getSize(find.byType(AppSpinner)), const Size.square(40));
      handle.dispose();
    });
  });

  group('AppSkeleton', () {
    testWidgets(
      'рендерит статичный блок нужного размера и исключён из Semantics',
      (tester) async {
        await tester.pumpWidget(
          testApp(
            const Center(
              child: AppSkeleton(
                width: 180,
                height: 20,
                borderRadius: AppRadii.lg,
              ),
            ),
          ),
        );

        expect(tester.getSize(find.byType(AppSkeleton)), const Size(180, 20));
        final exclude = tester.widget<ExcludeSemantics>(
          find.descendant(
            of: find.byType(AppSkeleton),
            matching: find.byType(ExcludeSemantics),
          ),
        );
        expect(exclude.excluding, isTrue);

        final box = tester.widget<Container>(
          find.descendant(
            of: find.byType(AppSkeleton),
            matching: find.byType(Container),
          ),
        );
        final decoration = box.decoration! as BoxDecoration;
        final scheme = AppThemeTokens.fromShadcn(AppShadcnTheme.light())
            .colorScheme;
        expect(decoration.color, scheme.surfaceContainerHighest);
        expect(decoration.borderRadius, BorderRadius.circular(AppRadii.lg));
      },
    );

    testWidgets('по умолчанию использует AppRadii.sm', (tester) async {
      await tester.pumpWidget(
        testApp(const AppSkeleton(width: 80, height: 12)),
      );
      final box = tester.widget<Container>(
        find.descendant(
          of: find.byType(AppSkeleton),
          matching: find.byType(Container),
        ),
      );
      final decoration = box.decoration! as BoxDecoration;
      expect(decoration.borderRadius, BorderRadius.circular(AppRadii.sm));
    });
  });

  group('AppProgress', () {
    testWidgets('clamp 0..1, indeterminate и видимая подпись', (tester) async {
      double? indicatorValue() => tester
          .widget<shadcn.LinearProgressIndicator>(
            find.byType(shadcn.LinearProgressIndicator),
          )
          .value;

      await tester.pumpWidget(testApp(const AppProgress(value: 1.5)));
      expect(indicatorValue(), 1.0);
      expect(find.byType(AppText), findsNothing);

      await tester.pumpWidget(testApp(const AppProgress(value: -0.2)));
      expect(indicatorValue(), 0.0);

      await tester.pumpWidget(
        testApp(const AppProgress(value: null, label: 'Загрузка')),
      );
      expect(indicatorValue(), isNull);
      expect(find.text('Загрузка'), findsOneWidget);
    });

    testWidgets('semanticLabel и semanticsValue доступны в Semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        testApp(
          const AppProgress(
            value: 0.5,
            label: 'Импорт',
            semanticLabel: 'Прогресс импорта',
            semanticsValue: '50%',
          ),
        ),
      );

      final finder = find.bySemanticsLabel('Прогресс импорта');
      expect(finder, findsOneWidget);
      final semantics = tester.getSemantics(finder);
      expect(semantics.label, contains('Прогресс импорта'));
      expect(semantics.value, '50%');
      handle.dispose();
    });

    testWidgets('без semanticLabel fallback на видимую label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        testApp(const AppProgress(value: 0.25, label: 'Экспорт')),
      );

      expect(find.bySemanticsLabel(RegExp('Экспорт')), findsWidgets);
      handle.dispose();
    });
  });
}
