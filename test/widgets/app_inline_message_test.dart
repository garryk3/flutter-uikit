// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glfuikit/glfuikit.dart';

import '../support/test_harness.dart' as harness;

Widget _message(Widget child, {bool dark = false, double textScale = 1.0}) =>
    harness.testApp(
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 400, child: child),
      ),
      dark: dark,
      textScale: textScale,
    );

void main() {
  testWidgets('все тона рендерят сообщение цветом resolveStatusToneColor', (
    tester,
  ) async {
    for (final tone in AppStatusTone.values) {
      await tester.pumpWidget(
        _message(AppInlineMessage(message: 'Статус ${tone.name}', tone: tone)),
      );
      final context = tester.element(find.byType(AppInlineMessage));
      final expected = resolveStatusToneColor(context, tone);
      final text = tester.widget<AppText>(
        find.descendant(
          of: find.byType(AppInlineMessage),
          matching: find.byType(AppText),
        ),
      );
      expect(text.style?.color, expected, reason: 'tone ${tone.name}');
      expect(find.text('Статус ${tone.name}'), findsOneWidget);
    }
  });

  testWidgets(
    'error/warning имеют ведущую иконку по умолчанию, нейтральный — нет',
    (tester) async {
      await tester.pumpWidget(
        _message(
          const AppInlineMessage(message: 'Ошибка', tone: AppStatusTone.error),
        ),
      );
      expect(find.byIcon(LucideIcons.circleAlert), findsOneWidget);

      await tester.pumpWidget(
        _message(
          const AppInlineMessage(
            message: 'Предупреждение',
            tone: AppStatusTone.warning,
          ),
        ),
      );
      expect(find.byIcon(LucideIcons.triangleAlert), findsOneWidget);

      await tester.pumpWidget(
        _message(const AppInlineMessage(message: 'Нейтрально')),
      );
      expect(find.byType(AppIcon), findsNothing);
    },
  );

  testWidgets('icon override и отключение иконки у success', (tester) async {
    await tester.pumpWidget(
      _message(
        const AppInlineMessage(
          message: 'Готово',
          tone: AppStatusTone.success,
          icon: LucideIcons.circleCheck,
        ),
      ),
    );
    expect(find.byIcon(LucideIcons.circleCheck), findsOneWidget);

    await tester.pumpWidget(
      _message(
        const AppInlineMessage(message: 'Готово', tone: AppStatusTone.success),
      ),
    );
    expect(find.byType(AppIcon), findsNothing);

    await tester.pumpWidget(
      _message(
        const AppInlineMessage(
          message: 'Ошибка',
          tone: AppStatusTone.error,
          icon: LucideIcons.info,
        ),
      ),
    );
    expect(find.byIcon(LucideIcons.info), findsOneWidget);
    expect(find.byIcon(LucideIcons.circleAlert), findsNothing);
  });

  testWidgets('действие вызывает onAction один раз и имеет target ≥48dp', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _message(
        AppInlineMessage(
          message: 'Не удалось сохранить',
          tone: AppStatusTone.error,
          actionLabel: 'Повторить',
          onAction: () => taps++,
        ),
      ),
    );

    expect(find.text('Повторить'), findsOneWidget);
    await tester.tap(find.text('Повторить'));
    await tester.pump();
    expect(taps, 1);
    final button = tester.getSize(find.byType(AppButton));
    expect(button.height, greaterThanOrEqualTo(AppSpacing.minTouchTarget));
  });

  testWidgets('без действия кнопка не рисуется; несовпадение пары — assert', (
    tester,
  ) async {
    await tester.pumpWidget(
      _message(const AppInlineMessage(message: 'Без действия')),
    );
    expect(find.byType(AppButton), findsNothing);

    expect(
      () => AppInlineMessage(message: 'x', actionLabel: 'Повторить'),
      throwsAssertionError,
    );
    expect(
      () => AppInlineMessage(message: 'x', onAction: () {}),
      throwsAssertionError,
    );
  });

  testWidgets('семантика: сообщение, semanticLabel и liveRegion', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _message(
        const AppInlineMessage(
          message: 'Черновик сохранён',
          tone: AppStatusTone.success,
          liveRegion: true,
        ),
      ),
    );
    final node = tester.getSemantics(
      find.bySemanticsLabel('Черновик сохранён'),
    );
    expect(node.label, 'Черновик сохранён');
    expect(node.flagsCollection.isLiveRegion, isTrue);

    await tester.pumpWidget(
      _message(
        const AppInlineMessage(
          message: 'Черновик сохранён',
          semanticLabel: 'Статус сохранения: ок',
        ),
      ),
    );
    final custom = tester.getSemantics(
      find.bySemanticsLabel('Статус сохранения: ок'),
    );
    expect(custom.label, 'Статус сохранения: ок');
    expect(custom.label, isNot(contains('Черновик сохранён')));
    expect(custom.flagsCollection.isLiveRegion, isFalse);
    expect(find.bySemanticsLabel('Черновик сохранён'), findsNothing);
    handle.dispose();
  });

  testWidgets(
    'сообщение и действие — отдельные семантические узлы без дублей',
    (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _message(
          AppInlineMessage(
            message: 'Не удалось сохранить',
            tone: AppStatusTone.error,
            actionLabel: 'Повторить',
            onAction: () {},
          ),
        ),
      );

      final messageNode = tester.getSemantics(
        find.bySemanticsLabel('Не удалось сохранить'),
      );
      expect(messageNode.label, 'Не удалось сохранить');
      final actionNode = tester.getSemantics(
        find.bySemanticsLabel('Повторить'),
      );
      expect(actionNode.label, 'Повторить');
      expect(actionNode.flagsCollection.isButton, isTrue);
      expect(actionNode.flagsCollection.isEnabled.toBoolOrNull(), isTrue);
      expect(
        actionNode.getSemanticsData().hasAction(SemanticsAction.tap),
        isTrue,
      );
      expect(
        find.bySemanticsLabel(RegExp('Не удалось сохранить')),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Повторить'), findsOneWidget);
      handle.dispose();
    },
  );

  testWidgets('длинный текст с действием на 320dp / 1.3 — без overflow', (
    tester,
  ) async {
    harness.setTestSurface(tester, const Size(320, 640));
    await tester.pumpWidget(
      harness.testApp(
        SingleChildScrollView(
          child: AppInlineMessage(
            message:
                'Очень длинное сообщение об ошибке сохранения резервной копии, '
                'которое должно переноситься на несколько строк без overflow',
            tone: AppStatusTone.error,
            actionLabel: 'Повторить попытку',
            onAction: () {},
          ),
        ),
        textScale: 1.3,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final rect = tester.getRect(find.byType(AppInlineMessage));
    expect(rect.left, greaterThanOrEqualTo(0));
    expect(rect.right, lessThanOrEqualTo(320.01));
    expect(find.text('Повторить попытку'), findsOneWidget);
  });

  testWidgets('светлая и тёмная темы рендерятся без ошибок', (tester) async {
    for (final dark in <bool>[false, true]) {
      await tester.pumpWidget(
        _message(
          const AppInlineMessage(
            message: 'Предупреждение',
            tone: AppStatusTone.warning,
          ),
          dark: dark,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byIcon(LucideIcons.triangleAlert), findsOneWidget);
    }
  });
}
