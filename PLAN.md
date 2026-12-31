# PLAN.md — glfuikit

Живой план этапа разработки пакета. Завершённые этапы после релиза
архивируются в `PLAN_ARCHIVE.md`; нумерация задач сохраняется.
Процессный файл, в pub-архив не входит (`.pubignore`).

## Как выполнять задачу

1. Найти только свою секцию (`grep -n -E '^### 1\.' PLAN.md`), прочитать
   контракты `doc/` по теме и исходники FinanseApp из блока «Источники».
   Не переносить доменные модели, `LocalDate`/`Money`, `AppLocalizations`,
   роуты, ViewModel и БД приложения — только presentation-компоненты и
   примитивы пакета.
2. Задача — ветка `task/<NN.NN>-<slug>` от `release/<version>` → PR в
   `release/<version>` → зелёный CI → squash merge, в порядке зависимостей.
   Синхронизация только `git merge origin/release/<version>`, не `rebase`.
3. Публичный API экспортируется из `lib/glfuikit.dart`, имеет `///`-документацию
   и тесты, зеркальные `lib/src/**`. Строки самого виджета — параметры или
   `UIKitStrings`/`RuUIKitStrings`; цвета/отступы/радиусы/типографика — только
   токены `lib/src/theme/`.
4. **Гейт документации (обязателен для каждого нового компонента/публичного
   API, иначе релиз блокируется `release-manager`):**
   - **для людей:** `doc/guide.md` (каталог + пример использования) и/или
     `README.md`; работающая демонстрация в `example/lib/main.dart`;
   - **для агентов и разработчиков:** `doc/*.md` по теме с фактической
     сигнатурой, поведением/ограничениями, a11y и примером использования;
     обновлённая карта `doc/README.md`;
   - `CHANGELOG.md` отражает пользовательское изменение.
5. DoD задачи: `flutter pub get`; `dart format --output=none
   --set-exit-if-changed lib test example/lib example/test`; `flutter analyze
   --fatal-infos`; `(cd example && flutter pub get && flutter analyze
   --fatal-infos && flutter test)`; `flutter test`; `dart pub publish
   --dry-run` (0 warnings). Тесты покрывают поведение, semantics/a11y,
   светлую/тёмную темы, 320dp и text scale 1.3, edge-состояния (пусто/
   disabled/длинный текст), а не реализацию.
6. Commit message: `task/<NN.NN>: <краткое описание>`. Статус задачи в этом
   файле отмечается `[x]` с датой до открытия PR. Если контракт невозможно
   выполнить, зафиксировать blocker и остановиться.

## Индекс этапов

| Этап | Название | Задачи | Статус | Дата |
|---|---|---|---|---|
| 1 | Компоненты FinanseApp, выносимые в glfuikit (0.4.0) | 1.1–1.9 | 🚧 в работе | 1.1 закрыта 2026-12-31 |

Миграция FinanseApp на новые компоненты — отдельные задачи в PLAN.md
приложения после публикации `glfuikit 0.4.0`, в этот этап не входят.

### 1.1 AppPeriodField и AppDateRange — [x] 2026-12-31

- **Суть:** вынесены `AppPeriodField`, `AppDateRange`, `AppPeriodPreset`,
  `AppPeriodSelection`, `showAppPeriodDialog` — поле периода с пресетами
  «Месяц/Год/Всё время» и произвольным диапазоном на `DateTime`; форматирование
  дат и строки пресетов/диалога — через параметры и `UIKitStrings`.
- **Источники:** `finanseapp/lib/core/presentation/app_period_field.dart`;
  вызовы в `transactions_screen.dart`, `cashflow_screen.dart`,
  `asset_comparison_screen.dart`, `analytics_screen.dart` и др.
- **Files:** Create: `lib/src/widgets/app_period_field.dart`,
  `test/widgets/app_period_field_test.dart`; Modify: `lib/glfuikit.dart`,
  `test/public_exports_test.dart`, `doc/inputs.md`, `doc/README.md`,
  `doc/guide.md`, `README.md`, `example/lib/main.dart`, `CHANGELOG.md`.
- **Статус:** закрыта коммитом `7bdaf8e` (PR #1). Примеры использования для
  людей и контракт добавлены в `doc/guide.md` и `doc/inputs.md`.

### 1.2 AppCollapsibleFilterPanel и удержание шапки при фокусе — [x] 2026-12-31

- **Суть:** единый сворачиваемый блок фильтров (табы/сегменты сверху,
  кнопка «Показать/Скрыть» со счётчиком, панель полей) + автоматическое
  удержание `AppScrollAwareSection` видимым, пока фокус внутри шапки. Убрать
  дублирование `_filtersExpanded`, `MergeSemantics`/`Semantics(expanded:)`,
  ручных `maxPanelHeight` и `_headerFocused` из экранов-потребителей.
- **Источники (FinanseApp):** `transactions_screen.dart` (свёрнутый фильтр,
  `maxPanelHeight`, внутренний скролл), `cashflow_screen.dart` (тот же
  паттерн), `asset_comparison_screen.dart` (`NotificationListener`,
  `_headerFocused`, `Focus`), `analytics_screen.dart` и `assets_screen.dart`
  (`_headerFocused`).
- **Проект API:**
  ```dart
  class AppCollapsibleFilterPanel extends StatelessWidget {
    const AppCollapsibleFilterPanel({
      super.key,
      required this.expanded,
      required this.onExpandedChanged,
      required this.showLabel,
      required this.hideLabel,
      this.activeCount = 0,
      this.countLabelBuilder,
      this.leading,
      this.minContentExtent = 120,
      this.panelPadding = const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
      ),
      required this.child,
    });
    final bool expanded;
    final ValueChanged<bool> onExpandedChanged;
    final String showLabel, hideLabel;
    final int activeCount;
    final String Function(int activeCount)? countLabelBuilder;
    final Widget? leading;
    final double minContentExtent;
    final EdgeInsetsGeometry panelPadding;
    final Widget child;
  }
  ```
  Контракт: `MergeSemantics` + `Semantics(expanded:)` на текстовой кнопке с
  `chevronDown/chevronUp`; при `activeCount > 0` — подпись счётчика через
  `countLabelBuilder`; `LayoutBuilder` ограничивает высоту панели доступной
  высотой минус `minContentExtent` (без магических `64 + 48`), панель
  скроллится внутри; внутренние `ScrollNotification` не всплывают к
  `AppScrollAwareArea`; анимация раскрытия уважает
  `MediaQuery.disableAnimationsOf`. `child` — готовые поля фильтров
  потребителя, `leading` — табы/сегменты над переключателем.
  В `AppScrollAwareSection` добавить внутренний учёт фокуса в шапке и
  объединять его с внешним `forceVisible` (OR), не ломая сброс
  `AppScrollAwareController` и существующие вызовы.
- **Тесты:** collapsed/expanded и semantics, счётчик и callback один раз,
  `leading`, ограничение высоты и внутренний скролл на 320×640/1.3 без
  overflow, внутренний скролл не прячет шапку, фокус в шапке удерживает её и
  отпускает после ухода, reduced motion, светлая/тёмная темы.
- **Документация/пример:** `doc/inputs.md` (сигнатура, поведение, пример),
  `doc/patterns.md` (обновить раздел scroll-aware), `doc/README.md`,
  `doc/guide.md` (каталог + пример), `README.md` (каталог),
  `example/lib/main.dart`, `CHANGELOG.md`.
- **DoD:** общий DoD; миграция экранов FinanseApp в этот этап не входит.

### 1.3 AppInfoGrid — [x] 2026-12-31

- **Суть:** информационная карточка-сетка: одна `AppCard` с ячейками и
  разделителями; на узком контейнере — одна колонка, на широком — две
  равные по высоте колонки с вертикальным разделителем. Никаких доменных
  данных — только `List<Widget>`.
- **Источники (FinanseApp):** `dashboard_info_grid.dart` (заменить
  `MediaQuery.sizeOf(context).width` на `LayoutBuilder` по фактической ширине
  контейнера).
- **Проект API:**
  ```dart
  class AppInfoGrid extends StatelessWidget {
    const AppInfoGrid({super.key, required this.children});
    final List<Widget> children;
  }
  ```
  Пустой список — `SizedBox.shrink()`; ширина `< AppSpacing.twoColumnBreakpoint`
  — одна колонка, `>=` — две; нечётная последняя ячейка занимает всю ширину
  строки. Использовать `AppCard(padding: EdgeInsets.zero)`, `AppDivider` и
  `AppEqualHeightRow`; толщина/зазор разделителя — из токенов темы, не
  магический литерал в виджете.
- **Тесты:** 0/1/2/3 ячейки; переключение по ширине контейнера (в том числе
  внутри узкой области при широком окне), равная высота в строке, границы
  карточки/разделители, длинный текст 320dp/1.3, светлая/тёмная темы.
- **Документация/пример:** `doc/primitives.md` (сигнатура, раскладка, пример),
  `doc/README.md`, `doc/guide.md` (каталог + пример), `README.md`,
  `example/lib/main.dart`, `CHANGELOG.md`.

### 1.4 AppListCard — [x] 2026-12-31

- **Суть:** группа строк списка в одной карточке: `AppCard(padding:
  EdgeInsets.zero)` + `Column(stretch)` + `AppDivider` с одинаковым
  `indent/endIndent` между строками (`AppListTile` и др. остаются детьми).
- **Источники (FinanseApp):** `more_screen.dart`, `settings_screen.dart`,
  `categories_screen.dart`, `subgroups_screen.dart` (повторяющийся паттерн
  `AppCard + Column + AppDivider(indent: md, endIndent: md)`).
- **Проект API:**
  ```dart
  class AppListCard extends StatelessWidget {
    const AppListCard({
      super.key,
      required this.children,
      this.dividerIndent = AppSpacing.md,
    });
    final List<Widget> children;
    final double dividerIndent;
  }
  ```
  Пустой список — `SizedBox.shrink()`; один ребёнок — без разделителя;
  разделители только между детьми, не после последнего; `dividerIndent`
  применяется с обеих сторон. Отдельный `AppListGroup` не вводить, чтобы не
  дублировать API.
- **Тесты:** 0/1/2/3 строки, количество и отступы разделителей, tap по
  `AppListTile` и popup-menu действиям, semantics, длинные подписи 320dp/1.3,
  светлая/тёмная темы.
- **Документация/пример:** `doc/primitives.md` (сигнатура, пример),
  `doc/README.md`, `doc/guide.md` (каталог + пример), `README.md`,
  `example/lib/main.dart`, `CHANGELOG.md`.

### 1.5 AppPinDots и AppPinKeypad — [x] 2026-12-31

- **Суть:** presentation-примитивы PIN-экрана: индикатор точек и цифровая
  клавиатура 0–9 + стирание. Логика PIN, lockout, биометрия и длина кода
  остаются в приложении; строки/семантика приходят готовыми.
- **Источники (FinanseApp):** `applock/ui/pin_dots.dart`,
  `applock/ui/pin_keypad.dart`; использование — `applock_screen.dart`,
  `applock_manage_screen.dart`.
- **Проект API:**
  ```dart
  class AppPinDots extends StatelessWidget {
    const AppPinDots({
      super.key,
      required this.length,
      required this.filled,
      required this.semanticsLabel,
      this.hasError = false,
    });
    final int length, filled;
    final String semanticsLabel;
    final bool hasError;
  }

  class AppPinKeypad extends StatelessWidget {
    const AppPinKeypad({
      super.key,
      required this.onDigit,
      required this.onBackspace,
      required this.backspaceLabel,
      this.enabled = true,
    });
    final ValueChanged<String> onDigit;
    final VoidCallback onBackspace;
    final String backspaceLabel;
    final bool enabled;
  }
  ```
  Точки: `Semantics(label: semanticsLabel)`; состояние ошибки — не только
  цветом (текст/семантика у потребителя, в виджете — error-цвет токена);
  `length > 0`, `0 <= filled <= length` (assert/clamp). Клавиатура: кнопки
  ≥48dp, зазоры ≥8dp, цифры и backspace — отдельные семантические кнопки
  (`ExcludeSemantics` для визуального текста/иконки), disabled не вызывает
  callback, размеры/цвета/типографика — из токенов (при необходимости
  добавить токены в `lib/src/theme/`, не хардкодить в виджете).
- **Тесты:** все цифры 0–9 и backspace, `enabled: false` блокирует callbacks,
  semantics labels, ошибка/заполнение, 320dp и 1.3 без overflow, светлая/
  тёмная темы.
- **Документация/пример:** `doc/primitives.md` (или отдельный раздел
  примитивов с сигнатурами и примером), `doc/README.md`, `doc/guide.md`,
  `README.md`, `example/lib/main.dart`, `CHANGELOG.md`.

### 1.6 AppRevisionList — [x] 2026-12-31

- **Суть:** append-only список ревизий с заголовком, подзаголовком и строками
  diff; presentation-модель вместо доменных `Revision`/`LocalDate`/`Money`.
  Diff-логика, форматирование даты/денег и локализация остаются в приложении.
- **Источники (FinanseApp):** `audit/ui/asset_revision_list.dart`,
  `audit/ui/cashflow_revision_list.dart`; вызовы — детали операций/доходов-
  расходов.
- **Проект API:**
  ```dart
  class AppRevisionItem {
    const AppRevisionItem({
      required this.title,
      this.subtitle,
      this.lines = const <String>[],
    });
    final String title;
    final String? subtitle;
    final List<String> lines;
  }

  class AppRevisionList extends StatelessWidget {
    const AppRevisionList({
      super.key,
      required this.items,
      this.emptyText,
    });
    final List<AppRevisionItem> items;
    final String? emptyText;
  }
  ```
  Заголовок — `titleSmall`, подзаголовок и строки diff — `bodySmall`
  (подзаголовок — `onSurfaceVariant`), вертикальные отступы и `AppDivider`
  между элементами; пустой список показывает `emptyText` (если задан) или
  `SizedBox.shrink()`; семантика читает заголовок/подзаголовок/строки без
  дублирования.
- **Тесты:** пустой список с/без `emptyText`, один/несколько элементов,
  разделители только между, длинные строки 320dp/1.3, semantics, светлая/
  тёмная темы.
- **Документация/пример:** `doc/primitives.md` или `doc/patterns.md`
  (сигнатура, пример), `doc/README.md`, `doc/guide.md`, `README.md`,
  `example/lib/main.dart`, `CHANGELOG.md`.

### 1.7 AppSkeletonList — [x] 2026-12-31

- **Суть:** стандартный список заглушек первичной загрузки вместо
  повторяющегося цикла `for (i < 4) AppSkeleton(width: infinity, height: 56)
  + SizedBox(height: sm)` на экранах списков.
- **Источники (FinanseApp):** `transactions_screen.dart`,
  `cashflow_screen.dart`, `assets_screen.dart`, `goals_screen.dart`,
  `categories_screen.dart`, `currencies_screen.dart`,
  `base_currency_screen.dart`, `notifications_screen.dart`,
  `key_rates_screen.dart`, `subgroups_screen.dart`, `exchange_rate_history_
  screen.dart`; для нестандартных блоков (`dashboard_screen.dart`,
  `analytics_screen.dart`) `AppSkeleton` остаётся.
- **Проект API:**
  ```dart
  class AppSkeletonList extends StatelessWidget {
    const AppSkeletonList({
      super.key,
      this.itemCount = 4,
      this.itemHeight = 56,
      this.spacing = AppSpacing.sm,
      this.padding = const EdgeInsets.all(AppSpacing.md),
    }) : assert(itemCount >= 0);
    final int itemCount;
    final double itemHeight, spacing;
    final EdgeInsetsGeometry padding;
  }
  ```
  Рендерит `Column` из `AppSkeleton(width: double.infinity, height:
  itemHeight)` с зазорами; пустой `itemCount: 0` — `SizedBox.shrink()`;
  заглушки исключены из Semantics (наследуется от `AppSkeleton`), без
  анимаций; `itemHeight`/`spacing`/`padding` — параметры с дефолтами из
  токенов.
- **Тесты:** количество/высота/зазор/отступы, `itemCount: 0`, отсутствие
  семантики, 320dp/1.3 без overflow, светлая/тёмная темы.
- **Документация/пример:** `doc/primitives.md` или `doc/patterns.md`
  (сигнатура и пример в loading-состоянии), `doc/README.md`, `doc/guide.md`,
  `README.md`, `example/lib/main.dart`, `CHANGELOG.md`.

### 1.8 AppInlineMessage — [x] 2026-12-31

- **Суть:** компактная inline-строка статуса/ошибки/подсказки без
  контейнера-плашки: тон `AppStatusTone`, опциональная иконка, опциональное
  текстовое действие, `liveRegion` для динамических статусов. Не дублирует
  `AppWarningBanner` (плашка с рамкой/фоном) и `AppErrorState` (полноценное
  состояние с retry): здесь — строка внутри формы/секции.
- **Источники (FinanseApp):** `backup_section.dart` (`_statusWidget`),
  `update_section.dart` (статус проверки), `onboarding_screen.dart`
  (`_saveFailed`), `goal_form_screen.dart` (inline-ошибка активов).
- **Проект API:**
  ```dart
  class AppInlineMessage extends StatelessWidget {
    const AppInlineMessage({
      super.key,
      required this.message,
      this.tone = AppStatusTone.neutral,
      this.icon,
      this.actionLabel,
      this.onAction,
      this.liveRegion = false,
      this.semanticLabel,
    }) : assert(
           (actionLabel == null) == (onAction == null),
           'actionLabel и onAction задаются вместе',
         );
    final String message;
    final AppStatusTone tone;
    final IconData? icon;
    final String? actionLabel;
    final VoidCallback? onAction;
    final bool liveRegion;
    final String? semanticLabel;
  }
  ```
  Использовать `resolveStatusToneColor` и роли темы; по умолчанию для
  error/warning показывать ведущую иконку (чтобы смысл не был только цветом),
  `null` — без иконки; `Semantics(container: true, liveRegion: liveRegion,
  label: semanticLabel)`; текст переносится, действие — `AppButton` text или
  компактный action с touch target ≥48dp; `actionLabel`/`onAction` только
  парой.
- **Тесты:** все тона, иконка по умолчанию и override, действие/без действия,
  `liveRegion`, semantics, длинный текст 320dp/1.3, светлая/тёмная темы,
  контраст через токены.
- **Документация/пример:** `doc/patterns.md` (отличие от
  `AppWarningBanner`/`AppErrorState`, сигнатура, пример), `doc/README.md`,
  `doc/guide.md`, `README.md`, `example/lib/main.dart`, `CHANGELOG.md`.

### 1.9 AppBreakdownSection — [ ] (опционально, после проектирования API)

- **Суть:** секция разбивки сумм по категориям: заголовок, опциональная
  кольцевая диаграмма и строки с цветным бейджем/иконкой, подписью, долей/
  процентом, суммой и опциональным бейджем. Доменные `CategoryTotal`,
  `CashflowCategory`, группировка «доходы/расходы» и сортировка остаются в
  FinanseApp; пакет получает только presentation-модель.
- **Источники (FinanseApp):** `analytics/ui/category_totals_section.dart`;
  существующие пакетные `AppPieChart`, `appPieChartSummary`, `AppMoneyText`,
  `AppChip`, `AppSection`, `resolveCategoryPaletteColor`,
  `contrastOnEntityColor`.
- **Проект API (нужна финализация в контракте до кода):**
  ```dart
  final class AppBreakdownItem {
    const AppBreakdownItem({
      required this.id,
      required this.label,
      required this.amountText,
      required this.share,
      this.percentText,
      this.icon,
      this.color,
      this.tone = AppMoneyTone.neutral,
      this.badgeLabel,
      this.semanticLabel,
    });
    final Object id;
    final String label, amountText;
    final double share;
    final String? percentText, badgeLabel, semanticLabel;
    final IconData? icon;
    final Color? color;
    final AppMoneyTone tone;
  }

  final class AppBreakdownGroup {
    const AppBreakdownGroup({
      required this.id,
      required this.title,
      required this.items,
      this.centerLabel,
      this.showPie = true,
      this.emptyText,
    });
    final Object id;
    final String title;
    final List<AppBreakdownItem> items;
    final String? centerLabel, emptyText;
    final bool showPie;
  }

  class AppBreakdownSection extends StatelessWidget {
    const AppBreakdownSection({
      super.key,
      required this.title,
      required this.groups,
      this.emptyText,
    });
    final String title;
    final List<AppBreakdownGroup> groups;
    final String? emptyText;
  }
  ```
  Требования к модели: готовые строки (`label`, `amountText`, `percentText`,
  `badgeLabel`), `share` для геометрии диаграммы, опциональный цвет
  сущности/тона; никаких `CashflowKind`/категорий приложения. Строки
  выравниваются как в источнике, сумма — `AppMoneyText` с тоном и
  семантикой; диаграмма — `AppPieChart` с текстовой альтернативой
  `appPieChartSummary`; `MediaQuery.disableAnimations` соблюдается.
- **Тесты:** пустые groups/items, группа без диаграммы, несколько групп,
  длинные подписи 320dp/1.3 без overflow, semantics (включая сумму и
  проценты), светлая/тёмная темы.
- **Документация/пример:** `doc/charts.md` или `doc/finance.md` (сигнатура,
  модель, пример), `doc/README.md`, `doc/guide.md`, `README.md`,
  `example/lib/main.dart`, `CHANGELOG.md`.
- **Примечание:** если API не проходит ревью или не нужен потребителям —
  зафиксировать решение в этой секции и не добавлять компонент.
