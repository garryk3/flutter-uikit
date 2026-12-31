# docs/REPO_CONTEXT.md — контекст репозитория для субагентов

Читай целиком при старте в репозитории `garryk3/flutter-uikit` (публичный
Flutter-пакет дизайн-системы). Это контекст пакета, а не приложения-потребителя.

## Что это

- `glfuikit` 0.4.x — переиспользуемый Flutter-пакет дизайн-системы,
  извлечённый из FinanseApp: тема на `shadcn_flutter` (Zinc-пресеты + seed),
  примитивы, inputs/selects, overlays, feedback, charts, finance-виджеты.
- Публичный вход: **`package:glfuikit/glfuikit.dart`** (barrel
  `lib/glfuikit.dart`). Внутреннее — `lib/src/**`.
- Пакет ничего не знает о FinanseApp: никаких его доменных моделей, роутов,
  БД, DI, `app_ru.arb`/`AppLocalizations`. Потребитель приносит свой seed,
  строки и данные.
- Публичный репозиторий: `https://github.com/garryk3/flutter-uikit`.
  Распространение — релизный тег `vX.Y.Z`; пуш тега запускает автопубликацию в
  pub.dev (`.github/workflows/publish.yml`, OIDC) по решению владельца.

## Раскладка

- `lib/glfuikit.dart` — экспорт публичного API.
- `lib/src/theme/` — `AppTheme`, `AppShadcnTheme`, `AppColorScheme`,
  `AppSemanticColors`, `AppSpacing`, `AppShapes`, `AppTextTheme`,
  `ChartSeriesColors`; тема читается через `AppTheme.of(context)`.
- `lib/src/widgets/` — компоненты `App*`: scaffold/top bar, card/list/section,
  buttons/inputs/selects, dialogs/sheets/popups, navigation bar, charts,
  money/asset/operation widgets.
- `lib/src/l10n/uikit_strings.dart` — `UIKitStrings` (русские дефолты
  `RuUIKitStrings`, override через `LocalizationsDelegate<UIKitStrings>`).
- `test/theme/**`, `test/widgets/**` — unit/widget-тесты перенесённые из
  FinanseApp (`flutter test`).
- `example/` — gallery-приложение: кастомный seed, секции, `AppNavigationBar` с
  произвольными иконками/`selectedIcon`; отдельный `pubspec.yaml` и smoke-тест
  `example/test/`.
- `doc/*.md` — контракты компонентов и правила дизайн-системы (источник истины
  для API и визуальных правил; `doc/README.md` — карта, `doc/guide.md` —
  человекочитаемый гайд для пользователей пакета).
- `README.md` — quickstart для потребителей, `CHANGELOG.md` — история версий.
- `PLAN.md` — план текущего этапа и задачи (процессный файл, в pub-архив не
  входит; `PLAN_ARCHIVE.md` — архив завершённых этапов после релиза).
- `.agents/` — `rules/FLUTTER.md`, `agents/*.md` (субагенты), `skills/`
  (общие Dart/Flutter/impeccable скиллы). Процессные `docs/`, `PLAN.md` и
  `PLAN_ARCHIVE.md` в публикацию не входят (`.pubignore`).

## Правила кода и дизайна

- Стиль/state — `.agents/rules/FLUTTER.md`: immutable/const виджеты,
  композиция, native-first state (`ValueNotifier`/`ChangeNotifier`/`StatefulWidget`),
  без Riverpod/Bloc/GetX,manual DI через конструкторы виджетов.
- Тема — только токены `lib/src/theme/`: никаких `Colors.*`/`Color(0x…)`,
  магических радиусов/отступов/стилей в `lib/src/widgets/**`.
- Публичные классы — с префиксом `App*`; публичные API с `///`-документацией.
- Строки самого виджета — `UIKitStrings`/`RuUIKitStrings` или параметры;
  русские дефолты, переопределение делегатом. Не тащить app-локализацию.
- `AppNavigationBar` универсален: принимает любые
  `AppNavigationDestination(label, icon, selectedIcon)`, `selectedIndex`,
  `onDestinationSelected`; без зашитых иконок/маршрутов. Инвариант
  `0 <= selectedIndex < destinations.length` проверяется assert'ом.
- A11y: touch targets ≥48dp, `semanticLabel`/tooltip у icon-only, контраст
  ≥4.5:1, text scale 1.3, reduced motion, светлая/тёмная темы.
- Breaking changes — semver, `CHANGELOG.md`, обновление `doc/` и `example/`.
- Новый код покрывается widget/unit-тестами, проверяющими поведение и a11y, а
  не реализацию.
- **Каждый новый публичный компонент/API обязан иметь два слоя документации с
  примерами использования:** для людей — `doc/guide.md`/`README.md` и
  рабочая демонстрация в `example/lib/main.dart`; для агентов и
  разработчиков — профильный `doc/*.md` с фактической сигнатурой,
  поведением/ограничениями, a11y и примером, плюс карта `doc/README.md` и
  запись в `CHANGELOG.md`. Отсутствие любого слоя/примера — блокер релиза
  (проверяет `release-manager` до слияния в `main`).

## Команды (CI — `.github/workflows/ci.yml`)

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test example/lib example/test
flutter analyze --fatal-infos
(cd example && flutter pub get && flutter analyze --fatal-infos)
(cd example && flutter test)
flutter test
dart pub publish --dry-run
```

## Процесс разработки

- Ветка этапа — `release/<version>` от `main`; задача — `task/<NN.NN>-<slug>`
  от `release/<version>` → PR в `release/<version>` → зелёный CI → squash
  merge. Синхронизация только `git merge`, никогда не `rebase`.
- Перед PR — проверить очередь открытых PR (зелёный сначала смержить); не
  ждать CI вхолостую, начинать следующую задачу.
- Гейты ревью один раз на релиз, в релизной ветке: `task-reviewer`, при
  изменении виджетов/темы/строк/`doc/` — `design-reviewer`, перед релизом —
  `plan-review`; слияние/версия/тег — `release-manager`. Ревьюерам передаётся
  готовый diff/список файлов; полный `flutter test`/`flutter analyze` они не
  гоняют (это CI). `release-manager` перед слиянием в `main` отдельно
  проверяет документацию новых компонентов (людям + агентам + примеры) и
  останавливает релиз при пропуске.
- Публикация в pub.dev/тег — только после явного решения владельца; пуш тега
  `vX.Y.Z` запускает автопубликацию в pub.dev через workflow.

## Подводные камни

- `example/` — отдельный пакет со своим `pubspec.yaml`/`.dart_tool`; после
  изменения публичного API проверяй `cd example && flutter analyze --fatal-infos`.
- `pubspec.lock` и `example/pubspec.lock` — локальные, в git не коммитятся.
- `dart pub publish --dry-run` требует чистого git-состояния и не должен
  включать процессные файлы (`.pubignore`).
- Flutter/Dart stable без пина; CI — источник истины по версии и гейтам.
