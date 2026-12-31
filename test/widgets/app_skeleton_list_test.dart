// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glfuikit/glfuikit.dart';

import '../support/test_harness.dart' as harness;

Widget _list(Widget child, {bool dark = false, double textScale = 1.0}) =>
    harness.testApp(
      Align(alignment: Alignment.topLeft, child: child),
      dark: dark,
      textScale: textScale,
    );

void main() {
  testWidgets('дефолты: 4 заглушки высотой 56, зазор sm, отступ md', (
    tester,
  ) async {
    await tester.pumpWidget(
      _list(const SizedBox(width: 400, child: AppSkeletonList())),
    );

    final skeletons = find.byType(AppSkeleton);
    expect(skeletons, findsNWidgets(4));
    expect(tester.getSize(skeletons.first), const Size(368, 56));

    final rects = <Rect>[
      for (var i = 0; i < 4; i++) tester.getRect(skeletons.at(i)),
    ];
    expect(rects.first.left, AppSpacing.md);
    expect(rects.first.top, AppSpacing.md);
    for (var i = 1; i < rects.length; i++) {
      expect(rects[i].left, rects[0].left);
      expect(rects[i].width, rects[0].width);
      expect(rects[i].top - rects[i - 1].bottom, AppSpacing.sm);
    }
    final listRect = tester.getRect(find.byType(AppSkeletonList));
    expect(listRect.width, 400);
    expect(listRect.height, AppSpacing.md * 2 + 4 * 56 + 3 * AppSpacing.sm);
  });

  testWidgets('кастомные itemCount, itemHeight, spacing и padding', (
    tester,
  ) async {
    await tester.pumpWidget(
      _list(
        const SizedBox(
          width: 300,
          child: AppSkeletonList(
            itemCount: 2,
            itemHeight: 40,
            spacing: 12,
            padding: EdgeInsets.fromLTRB(20, 10, 8, 6),
          ),
        ),
      ),
    );

    final skeletons = find.byType(AppSkeleton);
    expect(skeletons, findsNWidgets(2));
    final first = tester.getRect(skeletons.at(0));
    final second = tester.getRect(skeletons.at(1));
    expect(first.left, 20);
    expect(first.top, 10);
    expect(first.size, const Size(272, 40));
    expect(second.top - first.bottom, 12);
    expect(second.size, const Size(272, 40));
    expect(
      tester.getSize(find.byType(AppSkeletonList)),
      const Size(300, 10 + 40 + 12 + 40 + 6),
    );
  });

  testWidgets('itemCount: 0 — SizedBox.shrink без отступа и заглушек', (
    tester,
  ) async {
    await tester.pumpWidget(
      _list(const SizedBox(width: 400, child: AppSkeletonList(itemCount: 0))),
    );

    expect(find.byType(AppSkeleton), findsNothing);
    expect(tester.getSize(find.byType(AppSkeletonList)).height, 0);
    expect(
      find.descendant(
        of: find.byType(AppSkeletonList),
        matching: find.byType(Padding),
      ),
      findsNothing,
    );
  });

  testWidgets('itemCount < 0 падает assert', (tester) async {
    expect(() => AppSkeletonList(itemCount: -1), throwsAssertionError);
  });

  testWidgets('заглушки исключены из Semantics', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _list(const SizedBox(width: 400, child: AppSkeletonList(itemCount: 3))),
    );

    expect(
      find.descendant(
        of: find.byType(AppSkeletonList),
        matching: find.byType(ExcludeSemantics),
      ),
      findsNWidgets(3),
    );
    expect(find.bySemanticsLabel(RegExp('.+')), findsNothing);
    final node = tester.getSemantics(find.byType(AppSkeletonList));
    expect(node.label, isEmpty);
    expect(node.childrenCount, 0);
    handle.dispose();
  });

  testWidgets('320dp / 1.3 — без overflow', (tester) async {
    harness.setTestSurface(tester, const Size(320, 640));
    await tester.pumpWidget(
      harness.testApp(const AppSkeletonList(), textScale: 1.3),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final skeletons = find.byType(AppSkeleton);
    expect(skeletons, findsNWidgets(4));
    for (var i = 0; i < 4; i++) {
      final rect = tester.getRect(skeletons.at(i));
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(320.01));
    }
    final rect = tester.getRect(find.byType(AppSkeletonList));
    expect(rect.bottom, lessThanOrEqualTo(640.01));
  });

  testWidgets('светлая и тёмная темы рендерятся без ошибок', (tester) async {
    for (final dark in <bool>[false, true]) {
      await tester.pumpWidget(
        _list(const SizedBox(width: 400, child: AppSkeletonList()), dark: dark),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(AppSkeleton), findsNWidgets(4));
      final box = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(AppSkeleton).first,
              matching: find.byType(Container),
            )
            .first,
      );
      final decoration = box.decoration! as BoxDecoration;
      final scheme = AppThemeTokens.fromShadcn(
        dark ? AppShadcnTheme.dark() : AppShadcnTheme.light(),
      ).colorScheme;
      expect(decoration.color, scheme.surfaceContainerHighest);
    }
  });
}
