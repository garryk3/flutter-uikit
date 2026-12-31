import 'package:flutter/widgets.dart';
import 'package:glfuikit/glfuikit.dart';

void main() => runApp(const GalleryApp());

const Color _seedColor = Color(0xFF2563EB);

class GalleryApp extends StatefulWidget {
  const GalleryApp({super.key});

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  bool _dark = false;
  AppThemePalette _palette = AppThemePalette.classic;

  @override
  Widget build(BuildContext context) {
    final Color? seedColor = _palette == AppThemePalette.classic
        ? _seedColor
        : null;
    return AppThemePaletteScope(
      palette: _palette,
      child: ShadcnApp(
        title: 'glfuikit gallery',
        theme: AppShadcnTheme.light(seedColor: seedColor, palette: _palette),
        darkTheme: AppShadcnTheme.dark(seedColor: seedColor, palette: _palette),
        themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
        localizationsDelegates: const [UIKitStrings.delegate],
        supportedLocales: const [Locale('ru')],
        home: GalleryScreen(
          dark: _dark,
          palette: _palette,
          onThemeChanged: (value) => setState(() => _dark = value),
          onPaletteChanged: (palette) => setState(() => _palette = palette),
        ),
      ),
    );
  }
}

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({
    super.key,
    required this.dark,
    required this.palette,
    required this.onThemeChanged,
    required this.onPaletteChanged,
  });

  final bool dark;
  final AppThemePalette palette;
  final ValueChanged<bool> onThemeChanged;
  final ValueChanged<AppThemePalette> onPaletteChanged;

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  int _selectedIndex = 0;
  bool _notifications = true;
  bool _filtersExpanded = false;
  String _pin = '';
  String _filterKind = 'all';
  String _filterQuery = '';
  String _currency = 'RUB';
  late AppDateRange _period = AppDateRange(
    start: DateTime(DateTime.now().year, DateTime.now().month, 1),
    end: DateTime.now(),
  );

  static String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}.'
      '${date.month.toString().padLeft(2, '0')}.${date.year}';

  static const _titles = <String>[
    'Компоненты',
    'Списки',
    'Финансы',
    'Настройки',
  ];

  static const _destinations = <AppNavigationDestination>[
    AppNavigationDestination(
      label: 'Компоненты',
      icon: LucideIcons.layoutDashboard,
      selectedIcon: LucideIcons.star,
    ),
    AppNavigationDestination(
      label: 'Списки',
      icon: LucideIcons.receiptText,
      selectedIcon: LucideIcons.flag,
    ),
    AppNavigationDestination(
      label: 'Финансы',
      icon: LucideIcons.chartLine,
      selectedIcon: LucideIcons.trendingUp,
    ),
    AppNavigationDestination(
      label: 'Настройки',
      icon: LucideIcons.settings,
      selectedIcon: LucideIcons.circleCheck,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: _titles[_selectedIndex],
      body: AppListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: _buildBody(),
      ),
      bottomNavigationBar: AppNavigationBar(
        destinations: _destinations,
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
      ),
    );
  }

  List<Widget> _buildBody() => switch (_selectedIndex) {
    0 => _componentsTab(),
    1 => _listsTab(),
    2 => _financeTab(),
    _ => _settingsTab(),
  };

  void _toast(String message) => showAppSnackBar(context, message: message);

  Widget _infoCell(String title, String value) => Padding(
    padding: const EdgeInsets.all(AppSpacing.sm),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(title),
        const SizedBox(height: AppSpacing.xxs),
        AppMoneyText(value),
      ],
    ),
  );

  List<Widget> _componentsTab() => [
    AppSection(
      header: 'Кнопки',
      child: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          AppButton(
            label: 'Сохранить',
            icon: LucideIcons.circleCheck,
            onPressed: () => _toast('Сохранено'),
          ),
          AppButton(
            label: 'Вторичное',
            variant: AppButtonVariant.tonal,
            onPressed: () => _toast('Вторичное действие'),
          ),
          AppButton(
            label: 'Удалить',
            variant: AppButtonVariant.destructive,
            onPressed: () => _toast('Удаление'),
          ),
        ],
      ),
    ),
    const SizedBox(height: AppSpacing.lg),
    AppSection(
      header: 'Карточка и деньги',
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppText('Сводка месяца'),
            const SizedBox(height: AppSpacing.xs),
            const AppMoneyText('12 500,00 ₽', tone: AppMoneyTone.income),
            AppMoneyDelta(
              formattedDelta: '1 250,00 ₽',
              directionLabel: 'увеличение',
              tone: AppMoneyTone.income,
            ),
          ],
        ),
      ),
    ),
    const SizedBox(height: AppSpacing.lg),
    AppSection(
      header: 'Информационная сетка',
      child: AppInfoGrid(
        children: [
          _infoCell('Капитал', '1 250 000,00 ₽'),
          _infoCell('Доход', '120 000,00 ₽'),
          _infoCell('Расход', '80 500,00 ₽'),
        ],
      ),
    ),
    const SizedBox(height: AppSpacing.lg),
    AppSection(
      header: 'Поля',
      child: Column(
        children: [
          AppTextField(
            label: 'Название',
            hint: 'Например, вклад',
            onChanged: (_) {},
          ),
          const SizedBox(height: AppSpacing.sm),
          AppSelect<String>(
            label: 'Валюта',
            value: _currency,
            onChanged: (value) => setState(() => _currency = value),
            items: const [
              AppSelectItem(value: 'RUB', label: 'Российский рубль'),
              AppSelectItem(value: 'USD', label: 'Доллар США'),
              AppSelectItem(value: 'EUR', label: 'Евро'),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppPeriodField(
            label: 'Период',
            value: _period,
            today: DateTime.now(),
            earliest: DateTime(2020, 1, 1),
            formatDate: _formatDate,
            onChanged: (range) => setState(() => _period = range),
          ),
        ],
      ),
    ),
    const SizedBox(height: AppSpacing.lg),
    AppSection(
      header: 'PIN-код',
      child: Column(
        children: [
          AppPinDots(
            length: 4,
            filled: _pin.length,
            semanticsLabel: 'Введено ${_pin.length} из 4',
          ),
          const SizedBox(height: AppSpacing.md),
          AppPinKeypad(
            onDigit: (digit) {
              if (_pin.length < 4) setState(() => _pin += digit);
            },
            onBackspace: () {
              if (_pin.isNotEmpty) {
                setState(() => _pin = _pin.substring(0, _pin.length - 1));
              }
            },
            backspaceLabel: 'Стереть',
          ),
        ],
      ),
    ),
    const SizedBox(height: AppSpacing.lg),
    AppSection(
      header: 'Сворачиваемые фильтры',
      child: AppCollapsibleFilterPanel(
        expanded: _filtersExpanded,
        onExpandedChanged: (value) => setState(() => _filtersExpanded = value),
        showLabel: 'Показать все фильтры',
        hideLabel: 'Скрыть фильтры',
        activeCount:
            (_filterQuery.isNotEmpty ? 1 : 0) + (_filterKind != 'all' ? 1 : 0),
        countLabelBuilder: (count) => 'Показать все фильтры ($count)',
        panelPadding: EdgeInsets.zero,
        leading: AppSegmentedControl<String>(
          segments: const [
            AppSegment(value: 'all', label: 'Все'),
            AppSegment(value: 'income', label: 'Доходы'),
            AppSegment(value: 'expense', label: 'Расходы'),
          ],
          selected: {_filterKind},
          onSelectionChanged: (values) =>
              setState(() => _filterKind = values.first),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: 'Поиск по операциям',
              hint: 'Например, продукты',
              onChanged: (value) => setState(() => _filterQuery = value),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppText(
              'Вид операции: ${switch (_filterKind) {
                'income' => 'доходы',
                'expense' => 'расходы',
                _ => 'все',
              }}',
            ),
          ],
        ),
      ),
    ),
  ];

  List<Widget> _listsTab() => [
    AppSection(
      header: 'Строки',
      child: Column(
        children: [
          AppListTile(
            title: 'Банковский счёт',
            subtitle: 'Основной · RUB',
            leading: const AppIcon(
              LucideIcons.landmark,
              color: Color(0xFF2563EB),
            ),
            trailing: const AppMoneyText('100 000,00 ₽'),
            onTap: () => _toast('Открыт счёт'),
          ),
          AppListTile(
            title: 'Наличные',
            subtitle: 'Кошелёк',
            leading: const AppIcon(LucideIcons.wallet),
            trailing: const AppMoneyText('5 000,00 ₽'),
            onTap: () => _toast('Открыты наличные'),
          ),
        ],
      ),
    ),
    const SizedBox(height: AppSpacing.lg),
    AppSection(
      header: 'Загрузка списка',
      child: const AppSkeletonList(
        itemCount: 4,
        itemHeight: 56,
        spacing: AppSpacing.sm,
        padding: EdgeInsets.zero,
      ),
    ),
    const SizedBox(height: AppSpacing.lg),
    AppSection(
      header: 'Карточка списка',
      child: AppListCard(
        children: [
          AppListTile(
            key: const Key('list-card-profile'),
            title: 'Профиль',
            subtitle: 'Имя и аватар',
            leading: const AppIcon(LucideIcons.user),
            trailing: const AppIcon(LucideIcons.chevronRight),
            onTap: () => _toast('Открыт профиль'),
          ),
          AppListTile(
            key: const Key('list-card-security'),
            title: 'Безопасность',
            subtitle: 'PIN и биометрия',
            leading: const AppIcon(LucideIcons.shield),
            trailing: AppPopupMenu<String>(
              tooltip: 'Действия',
              items: const <AppPopupMenuItem<String>>[
                AppPopupMenuItem<String>(value: 'edit', label: 'Изменить'),
                AppPopupMenuItem<String>(value: 'archive', label: 'В архив'),
              ],
              onSelected: (value) => _toast('Выбрано: $value'),
            ),
          ),
          AppListTile(
            title: 'Уведомления',
            subtitle: 'Push и письма',
            leading: const AppIcon(LucideIcons.bell),
            onTap: () => _toast('Открыты уведомления'),
          ),
        ],
      ),
    ),
    const SizedBox(height: AppSpacing.lg),
    AppSection(
      header: 'История ревизий',
      child: const AppRevisionList(
        items: [
          AppRevisionItem(
            title: 'Ревизия 2 · Изменение',
            subtitle: '31.12.2026 · 10:15',
            lines: ['Сумма: 100,00 ₽ → 120,00 ₽', 'Комментарий: обед → ужин'],
          ),
          AppRevisionItem(
            title: 'Ревизия 1 · Создание',
            subtitle: '30.12.2026 · 09:00',
          ),
        ],
      ),
    ),
    const SizedBox(height: AppSpacing.lg),
    AppSection(
      header: 'Пустое состояние',
      child: AppEmptyState(
        title: 'Пока пусто',
        message: 'Добавьте первую запись, чтобы увидеть её в списке.',
        icon: LucideIcons.receiptText,
        actionLabel: 'Добавить',
        onAction: () => _toast('Добавление'),
      ),
    ),
  ];

  List<Widget> _financeTab() => [
    AppSection(
      header: 'Доходы и расходы',
      child: const AppCashflowSummary(
        incomeText: '120 000,00 ₽',
        expenseText: '80 500,00 ₽',
        netText: '39 500,00 ₽',
        periodLabel: 'Ноябрь',
      ),
    ),
    const SizedBox(height: AppSpacing.lg),
    AppSection(
      header: 'Метрики',
      child: AppAdaptiveGrid(
        maxColumns: 2,
        children: const [
          AppMetric(
            label: 'Капитал',
            value: '1 250 000,00 ₽',
            caption: 'на сегодня',
          ),
          AppMetric(
            label: 'Доход',
            value: '120 000,00 ₽',
            tone: AppMoneyTone.income,
          ),
          AppMetric(
            label: 'Расход',
            value: '80 500,00 ₽',
            tone: AppMoneyTone.expense,
          ),
        ],
      ),
    ),
    const SizedBox(height: AppSpacing.lg),
    AppBreakdownSection(
      title: 'Структура операций',
      groups: const [
        AppBreakdownGroup(
          id: 'expense',
          title: 'Расходы',
          centerLabel: 'Расходы',
          items: [
            AppBreakdownItem(
              id: 'transport',
              label: 'Транспорт',
              amountText: '30 000,00 ₽',
              share: 0.6,
              percentText: '60%',
              icon: LucideIcons.car,
              tone: AppMoneyTone.expense,
            ),
            AppBreakdownItem(
              id: 'food',
              label: 'Продукты',
              amountText: '20 000,00 ₽',
              share: 0.4,
              percentText: '40%',
              icon: LucideIcons.shoppingCart,
              tone: AppMoneyTone.expense,
            ),
          ],
        ),
        AppBreakdownGroup(
          id: 'income',
          title: 'Доходы',
          showPie: false,
          items: [
            AppBreakdownItem(
              id: 'salary',
              label: 'Зарплата',
              amountText: '120 000,00 ₽',
              share: 1,
              percentText: '100%',
              icon: LucideIcons.briefcase,
              tone: AppMoneyTone.income,
              badgeLabel: 'Основной',
            ),
          ],
        ),
      ],
    ),
    const SizedBox(height: AppSpacing.lg),
    AppSection(
      header: 'Прогресс цели',
      child: AppGoalCard(
        name: 'Подушка безопасности',
        progressText: '300 000,00 ₽',
        targetText: '600 000,00 ₽',
        ratio: 0.5,
        onTap: () => _toast('Открыта цель'),
      ),
    ),
  ];

  List<Widget> _settingsTab() => [
    AppSection(
      header: 'Оформление',
      child: Column(
        children: [
          AppSwitch(
            label: 'Тёмная тема',
            value: widget.dark,
            onChanged: widget.onThemeChanged,
          ),
          AppSwitch(
            label: 'Весёлая палитра',
            value: widget.palette == AppThemePalette.cheerful,
            onChanged: (value) => widget.onPaletteChanged(
              value ? AppThemePalette.cheerful : AppThemePalette.classic,
            ),
          ),
          AppSwitch(
            label: 'Уведомления',
            value: _notifications,
            onChanged: (value) => setState(() => _notifications = value),
          ),
        ],
      ),
    ),
    const SizedBox(height: AppSpacing.lg),
    AppSection(
      header: 'Inline-сообщения',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppInlineMessage(
            message: 'Черновик сохранён',
            tone: AppStatusTone.success,
          ),
          const SizedBox(height: AppSpacing.xs),
          AppInlineMessage(
            message: 'Резервная копия не настроена',
            tone: AppStatusTone.warning,
            actionLabel: 'Настроить',
            onAction: () => _toast('Настройка резервной копии'),
          ),
          const SizedBox(height: AppSpacing.xs),
          const AppInlineMessage(
            message: 'Не удалось подключиться к серверу',
            tone: AppStatusTone.error,
          ),
        ],
      ),
    ),
    const SizedBox(height: AppSpacing.lg),
    AppSection(
      header: 'Навигация',
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            AppText(
              'AppNavigationBar принимает произвольные destinations, иконки, '
              'selectedIcon и callback — без встроенных маршрутов.',
            ),
          ],
        ),
      ),
    ),
  ];
}
