// ignore_for_file: type=lint
// Тестовая фикстура: raw Material-виджеты разрешены (зона test/**, CI-гард проверяет только lib/).
import 'package:flutter/widgets.dart';
import 'package:glfuikit/glfuikit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shadcn;

void main() {
  testWidgets(
    'app-level smoke: экран, навигация, тост, confirm-диалог и тема',
    (tester) async {
      await tester.pumpWidget(const _SmokeApp());
      await tester.pumpAndSettle();

      expect(find.text('Компоненты'), findsWidgets);
      expect(find.text('Действия'), findsOneWidget);

      // Тост из кнопки экрана.
      await tester.tap(find.widgetWithText(AppButton, 'Сохранить'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Сохранено'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Confirm-диалог: отмена.
      await tester.tap(find.widgetWithText(AppButton, 'Удалить'));
      await tester.pumpAndSettle();
      expect(find.text('Удалить операцию?'), findsOneWidget);
      await tester.tap(find.widgetWithText(AppButton, 'Отмена'));
      await tester.pumpAndSettle();
      expect(find.text('Результат: Отменено'), findsOneWidget);

      // Confirm-диалог: подтверждение.
      await tester.tap(find.widgetWithText(AppButton, 'Удалить'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(AppButton, 'Удалить').last);
      await tester.pumpAndSettle();
      expect(find.text('Результат: Удалено'), findsOneWidget);

      // Навигация на вторую вкладку и переключение темы.
      await tester.tap(find.bySemanticsLabel('Настройки'));
      await tester.pumpAndSettle();
      expect(find.text('Оформление'), findsOneWidget);
      expect(find.text('Тёмная тема'), findsOneWidget);

      final context = tester.element(find.byType(AppScaffold));
      expect(AppTheme.of(context).colorScheme.brightness, Brightness.light);

      await tester.tap(find.text('Тёмная тема'));
      await tester.pumpAndSettle();
      expect(
        AppTheme.of(tester.element(find.byType(AppScaffold)))
            .colorScheme
            .brightness,
        Brightness.dark,
      );
    },
  );
}

class _SmokeApp extends StatefulWidget {
  const _SmokeApp();

  @override
  State<_SmokeApp> createState() => _SmokeAppState();
}

class _SmokeAppState extends State<_SmokeApp> {
  bool _dark = false;

  @override
  Widget build(BuildContext context) {
    return shadcn.ShadcnApp(
      title: 'glfuikit smoke',
      theme: AppShadcnTheme.light(seedColor: AppTheme.defaultSeedColor),
      darkTheme: AppShadcnTheme.dark(seedColor: AppTheme.defaultSeedColor),
      themeMode: _dark ? shadcn.ThemeMode.dark : shadcn.ThemeMode.light,
      localizationsDelegates: const [UIKitStrings.delegate],
      supportedLocales: const [Locale('ru')],
      home: _SmokeScreen(
        dark: _dark,
        onDarkChanged: (value) => setState(() => _dark = value),
      ),
    );
  }
}

class _SmokeScreen extends StatefulWidget {
  const _SmokeScreen({required this.dark, required this.onDarkChanged});

  final bool dark;
  final ValueChanged<bool> onDarkChanged;

  @override
  State<_SmokeScreen> createState() => _SmokeScreenState();
}

class _SmokeScreenState extends State<_SmokeScreen> {
  int _index = 0;
  String _result = '—';

  void _showSnack() => showAppSnackBar(context, message: 'Сохранено');

  Future<void> _confirmDelete() async {
    final ok = await showAppDialog<bool>(
      context: context,
      builder: (dialogContext) => AppConfirmDialog(
        title: 'Удалить операцию?',
        message: 'Действие нельзя отменить.',
        confirmLabel: 'Удалить',
        cancelLabel: 'Отмена',
        destructive: true,
        onConfirm: () => Navigator.of(dialogContext).pop(true),
        onCancel: () => Navigator.of(dialogContext).pop(false),
      ),
    );
    if (!mounted) return;
    setState(() => _result = ok == true ? 'Удалено' : 'Отменено');
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: _index == 0 ? 'Компоненты' : 'Настройки',
      body: AppListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: <Widget>[
          if (_index == 0) ...<Widget>[
            AppSection(
              header: 'Действия',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  AppButton(label: 'Сохранить', onPressed: _showSnack),
                  const SizedBox(height: AppSpacing.xs),
                  AppButton(
                    label: 'Удалить',
                    variant: AppButtonVariant.destructive,
                    onPressed: _confirmDelete,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  AppText('Результат: $_result'),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const AppSection(
              header: 'Сводка',
              child: AppMetric(
                label: 'Капитал',
                value: '1 250 000,00 ₽',
                caption: 'на сегодня',
              ),
            ),
          ] else ...<Widget>[
            AppSection(
              header: 'Оформление',
              child: Column(
                children: <Widget>[
                  AppSwitch(
                    label: 'Тёмная тема',
                    value: widget.dark,
                    onChanged: widget.onDarkChanged,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: AppNavigationBar(
        destinations: const <AppNavigationDestination>[
          AppNavigationDestination(
            label: 'Компоненты',
            icon: shadcn.LucideIcons.layoutDashboard,
            selectedIcon: shadcn.LucideIcons.star,
          ),
          AppNavigationDestination(
            label: 'Настройки',
            icon: shadcn.LucideIcons.settings,
            selectedIcon: shadcn.LucideIcons.circleCheck,
          ),
        ],
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
      ),
    );
  }
}
