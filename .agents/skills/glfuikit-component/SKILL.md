---
name: glfuikit-component
description: Правила разработки и ревью компонентов пакета glfuikit (Flutter-дизайн-система на shadcn_flutter) — токены темы, композиция виджетов, публичный API, локализация UIKitStrings, доступность, тесты, синхронизация doc/ и example/. Использовать при добавлении, изменении или рефакторинге виджетов, темы, строк и контрактов glfuikit.
---

# Разработка компонентов glfuikit

Скилл для агента, который меняет код пакета дизайн-системы **glfuikit**.
Перед началом прочитайте:

1. [AGENTS.md](../../../AGENTS.md) — процесс, команды, гейты.
2. [.agents/rules/FLUTTER.md](../../rules/FLUTTER.md) — стиль, state, API.
3. [doc/README.md](../../../doc/README.md) и профильный `doc/*.md`
   (`foundations.md`, `primitives.md`, `inputs.md`, `charts.md`,
   `patterns.md`, `finance.md`) — контракт компонента. **Контракт первичен:**
   при расхождении кода и `doc/` правится в той же задаче.

Пакет — самостоятельная библиотека: никаких зависимостей от приложений
(FinanseApp, его моделей, роутов, БД, `AppLocalizations`/`app_ru.arb`).
Публичный вход — `lib/glfuikit.dart`, импорт — `package:glfuikit/glfuikit.dart`.

## 1. Тема и токены — только `lib/src/theme/`

Единственное место для сырых цветов, радиусов, отступов, размеров шрифта и
длительностей — `lib/src/theme/**`. В `lib/src/widgets/**` и `lib/src/l10n/**`
запрещены `Color(0x…)`, `Colors.*`, `fontSize: <число>`,
`BorderRadius.circular(<число>)`, магические отступы/стили текста.

- Тема читается через `AppTheme.of(context)` → `AppThemeTokens`
  (`colorScheme: AppColorScheme`, `textTheme: AppTextTheme`).
- Семантические цвета — `AppSemanticColors.of(context)` / `AppSemanticColorsScope`
  (`income`, `expense`, `transfer`, `success`, `archived`); деньги не красятся
  в `error`.
- Отступы/размеры — `AppSpacing`, радиусы/форма — `AppShapes`, цвета графиков —
  `ChartSeriesColors`.
- Светлая и тёмная темы обязаны быть корректны обе: проверяйте пары
  foreground/background на контраст, а не только «выглядит нормально».
- Новое значение — это **новый токен** в `lib/src/theme/` + строка в
  `doc/foundations.md`, а не литерал на месте. Не добавляйте новый hex, если
  подходит существующая роль `AppColorScheme`/`AppSemanticColors` (см.
  `doc/foundations.md` §1).
- Никакого Material 3 theme-кода (`ThemeData`, `ColorScheme.fromSeed`,
  Material-виджеты для стилизации): рендер идёт через `shadcn_flutter`.
  `ShadcnApp`/`AppShadcnTheme.light|dark(seedColor:)` — источник темы.
- `AppNavigationBar` и другие компоненты библиотеки не знают о маршрутах и
  иконках приложения: любые destinations/иконки/callbacks передаёт потребитель.

```dart
@override
Widget build(BuildContext context) {
  final scheme = AppTheme.of(context).colorScheme;
  final textTheme = AppTheme.of(context).textTheme;
  final semantic = AppSemanticColors.of(context);
  return Text('12 500,00 ₽',
      style: textTheme.bodyMedium.copyWith(color: semantic.income));
}
```

## 2. Композиция и состояние

- Виджеты immutable: `final`-поля, `const`-конструктор там, где возможно
  (`StatelessWidget`/`StatefulWidget`).
- Сложные части UI — отдельные приватные классы (`_SectionHeader` extends
  `StatelessWidget`), а не `Widget _buildHeader()`-методы: у метода нет своего
  `Element`, его нельзя `const`-ить и находить в тестах.
- `build()` должен оставаться коротким и без I/O, форматирования денег/дат,
  сортировок и бизнес-расчётов — компонент получает готовые строки и значения.
- Состояние — только нативное: `StatefulWidget`, `ValueNotifier`,
  `ChangeNotifier`, `ListenableBuilder`. **Запрещены** Riverpod, Bloc, GetX,
  service locator. Обязательные параметры — в конструктор (DI через виджет).
- Контроллеры, `FocusNode`, `AnimationController`, подписки и таймеры
  освобождаются в `dispose()`; после `await` проверяйте `context.mounted` и
  `mounted` перед `setState`.
- Списки — `ListView.builder` для длинных/переменных данных; для RTL —
  `EdgeInsetsDirectional`/`AlignmentDirectional` вместо `left`/`right`.
- Контролируемые/неконтролируемые паттерны и `didUpdateWidget` — как у соседних
  `App*`-компонентов; не ломайте существующие публичные сигнатуры без semver.

## 3. Публичный API

- Публичные типы — с префиксом `App*` (`AppButton`, `AppCard`,
  `AppNavigationDestination`, …), `PascalCase`/`camelCase`, файлы `snake_case`.
- Экспорт — только через `lib/glfuikit.dart` (`export 'package:glfuikit/src/...'`).
  Новый публичный файл добавьте в barrel; `lib/src/**` по соглашению приватный.
- Каждый публичный элемент (класс, конструктор, метод, геттер, поле, enum,
  typedef, top-level функция) имеет `///`-документацию — см.
  скилл `glfuikit-dartdoc`.
- Публичный API принимает только immutable presentation values (`String`,
  `bool`, `num`, `DateTime`, модели пакета) и callbacks. Доменные модели,
  repositories, DAO, `AppLocalizations` и словари приложений запрещены.
- Совместимость: обратно совместимые optional-параметры можно добавлять без
  смены версии; удаление/переименование/изменение семантики параметра —
  breaking change (semver + `CHANGELOG.md` + `doc/` + `example/`).
- Инварианты, которые нельзя нарушить (например,
  `0 <= selectedIndex < destinations.length`), проверяйте `assert`'ом и
  документируйте в контракте.

## 4. Локализация

- Строки, которые компонент показывает **сам** (tooltip «Назад», barrier label,
  «Отмена»/«Готово», дефолтные подписи color picker), берутся из
  `UIKitStrings.of(context)`; русские дефолты — в `RuUIKitStrings`.
- Видимые бизнес-строки (заголовки, labels, placeholders, подписи серий,
  semanticLabel) приходят **параметрами** от потребителя; у строковых
  параметров допустимы дефолты из `UIKitStrings`/простые русские дефолты, но
  всегда с возможностью переопределения.
- Не добавляйте строки в `app_ru.arb`/`AppLocalizations` — их в пакете быть не
  должно. Не форматируйте бизнес-дату/курс/деньги по собственным правилам:
  компонент показывает переданную готовую строку.

## 5. Доступность (a11y)

- Touch targets — минимум 48×48 dp, соседние цели разнесены минимум на 8 dp
  (`AppSpacing.minTouchTarget` — 48; визуальная высота контрола может быть 36).
- Icon-only действия и декоративные/информативные иконки: `tooltip` и/или
  `Semantics`/`semanticLabel`; чисто декоративная иконка — под
  `ExcludeSemantics`.
- Контраст: текст ≥ 4.5:1, крупный текст/иконки/границы ≥ 3:1 — через роли
  темы в обеих темах (есть тест `test/theme/color_contrast_test.dart`).
- Состояние не передаётся только цветом: нужен второй канал (иконка, текст,
  форма/позиция).
- Текстовая адаптивность: ширина 320 dp, font scale 1.3, длинные русские
  строки — без overflow; не используйте `MediaQuery.withClampedTextScaling`,
  `FittedBox` и `TextOverflow.ellipsis` как способ «уместить» подпись.
- Reduced motion: при `MediaQuery.disableAnimationsOf(context)` анимации и
  переходы схлопываются (`Duration.zero`/мгновенное состояние), бесконечных
  декоративных анимаций нет; skeleton не читается TalkBack как текст.
- Семантика интерактивных элементов — `Semantics(button: true, label: …)` /
  `semanticLabel`, порядок обхода совпадает с визуальным.

## 6. Тесты

- Структура `test/**` зеркалит `lib/src/**` (`test/theme/`, `test/widgets/`).
  Тесты — `flutter_test` (`testWidgets`/`test`), поведение и контракт, а не
  детали реализации.
- Обёртка для виджет-тестов — `ShadcnApp` с `AppShadcnTheme.light()/dark()`,
  `themeMode`, `localizationsDelegates: const [UIKitStrings.delegate]`,
  `supportedLocales: const [Locale('ru')]` (см. `testApp` в
  `test/widgets/primitives_test.dart` и harness в
  `test/widgets/accessibility_test.dart`).
- Проверяйте: callback'и (ровно один вызов на tap), enabled/disabled/pending/
  error/empty/loading, светлую и тёмную темы, 320 dp и text scale 1.3, длинные
  строки, семантику (`Semantics`/`find.bySemanticsLabel`), отсутствие overflow.
- Не используйте `pumpAndSettle` на бесконечных/долгих анимациях — явные
  `pump`/`pump(Duration)`.
- При изменении публичного API/универсального компонента обновите
  `test/widgets/layout_test.dart` или профильный suite.
- Контрастные пары ролей темы проверяются в `test/theme/color_contrast_test.dart`;
  новый цветовой токен должен быть покрыт там же.

## 7. Синхронизация документации

В одной задаче с кодом обновляйте:

- `doc/<область>.md` — сигнатура/поведение/дефолты/ограничения компонента;
- `lib/glfuikit.dart` — экспорт нового публичного файла;
- `README.md` — если изменился quickstart/публичный пример;
- `example/lib/main.dart` — если публичный API должен быть продемонстрирован
  (example обязан компилироваться и проходить `flutter analyze`);
- `CHANGELOG.md` — пользовательские изменения; breaking changes — с явной
  пометкой и по semver.

## Порядок работы

1. Прочитайте контракт в `doc/` и реализацию соседних `App*`-компонентов.
2. Проверьте, есть ли уже нужный токен в `lib/src/theme/`; если нет — добавьте
   токен и опишите его в `doc/foundations.md`.
3. Реализуйте виджет через композицию `App*`/`shadcn_flutter`, без сырых
   значений и без Material-темизации.
4. Добавьте/обновите `///`-доки и `doc/`-контракт.
5. Добавьте/обновите тесты (включая light/dark, 320dp/1.3, семантику).
6. При необходимости обновите `example/` и `CHANGELOG.md`.
7. Прогоните проверки:

```sh
dart format --output=none --set-exit-if-changed lib test example/lib
flutter analyze --fatal-infos
(cd example && flutter pub get && flutter analyze --fatal-infos)
flutter test
dart pub publish --dry-run
```

## Чек-лист готовности

- [ ] Нет сырых цветов/радиусов/отступов/стилей текста вне `lib/src/theme/`.
- [ ] Работает в light и dark темах; контраст проверен.
- [ ] Публичные API имеют `///`-доки; экспорт добавлен в `lib/glfuikit.dart`.
- [ ] Строки виджета — `UIKitStrings` или переопределяемые параметры.
- [ ] Touch targets ≥48dp; icon-only с tooltip/semanticLabel; состояние не
      только цветом; text scale 1.3 и 320dp без overflow; reduced motion учтён.
- [ ] Тесты покрывают поведение, семантику, обе темы и граничные состояния.
- [ ] `doc/`, `example/`, `CHANGELOG.md` синхронизированы.
- [ ] Все команды из блока выше зелёные.

## Анти-паттерны

- `Colors.*`/`Color(0x…)`/`Colors.transparent`-костыли в виджетах вместо
  ролей темы; «временный» hex с `// ignore` — вместо нового токена.
- `Widget _buildXxx()`-методы для крупных частей UI, god-widget на 300 строк.
- Riverpod/Bloc/GetX, `service locator`, `AppLocalizations`/`app_ru.arb` в
  пакете; импорт доменных моделей приложения.
- Правка только кода без `doc/` и тестов; breaking change без `CHANGELOG.md` и
  semver.
- Тесты, проверяющие внутреннюю реализацию вместо поведения/семантики; тесты
  только в светлой теме или только на 800×600.
- `MediaQuery.withClampedTextScaling`, `FittedBox`, `ellipsis` ради того, чтобы
  скрыть overflow.

## Связанные материалы

- [.agents/rules/FLUTTER.md](../../rules/FLUTTER.md)
- [doc/README.md](../../../doc/README.md), [doc/foundations.md](../../../doc/foundations.md)
- Скилл [`glfuikit-dartdoc`](../glfuikit-dartdoc/SKILL.md)
- Субагенты `design-reviewer` и `task-reviewer` (`.agents/agents/`)
