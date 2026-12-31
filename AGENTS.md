# AGENTS.md — ядро правил glfuikit

Краткие правила, нужные каждой сессии в репозитории пакета. Детали по ссылкам:
- `docs/AGENTS_DETAILS.md` — окружение, публикация, запуск субагентов, симлинки opencode.
- `docs/REPO_CONTEXT.md` — контекст репозитория для субагентов (читают целиком при старте).
- `doc/README.md` — контракты компонентов и дизайн-системы пакета (единственный источник).
- `README.md` — быстрый старт для потребителей; `CHANGELOG.md` — история версий.

## Repo layout

- **Git root = Flutter package root** (`pubspec.yaml`, `lib/`, `test/`, `example/`, `doc/`). Все `flutter`/`dart` команды — из корня; для example — из `example/`.
- `lib/glfuikit.dart` — единственный публичный вход (`package:glfuikit/glfuikit.dart`).
- `lib/src/theme/` — токены и темы (`AppShadcnTheme`, `AppTheme`, `AppColorScheme`, `AppSemanticColors`, spacing/shapes/text/chart tokens).
- `lib/src/widgets/` — компоненты с префиксом `App*`; `lib/src/l10n/` — `UIKitStrings` (русские дефолты + delegate).
- `doc/` — контракты компонентов и правила дизайн-системы; `doc/guide.md` — человекочитаемый гайд для пользователей пакета; `example/` — gallery-приложение с кастомным seed и `AppNavigationBar`.
- `PLAN.md` — план текущего этапа и задачи (процессный файл, исключён из pub-архива); `PLAN_ARCHIVE.md` — архив завершённых этапов после релиза.
- `.agents/`: `rules/FLUTTER.md` (стиль/state/API), `skills/` (скиллы, в т.ч. `impeccable` для design-reviewer и проектные `glfuikit-component`, `glfuikit-dartdoc`), `agents/` (субагенты).
- `.agents/rules/FLUTTER.md` соблюдать: виджеты immutable/const, тема только через токены, `ValueNotifier`/`ChangeNotifier`/`StatefulWidget`, **без Riverpod/Bloc/GetX**, публичные API документированы, без зависимостей от FinanseApp.

## Commands (CI in `.github/workflows/ci.yml` is the source of truth)

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test example/lib example/test
flutter analyze --fatal-infos
(cd example && flutter pub get && flutter analyze --fatal-infos)
(cd example && flutter test)
flutter test
dart pub publish --dry-run
```

- Single test: `flutter test test/<path>_test.dart`.
- Пакет — библиотека: Android-сборки, APK и emulator-тестов нет; `example/` проверяется `flutter analyze` и smoke-тестом (`example/test/`), при желании запускается как обычное Flutter-приложение.
- Stack: Flutter/Dart stable (без пина), `shadcn_flutter`, `fl_chart`, `flutter_lints`; тесты — `flutter_test`. Окружение и подводные камни — `docs/AGENTS_DETAILS.md`.

## Workflow & conventions

- **Язык:** публичные docs/комментарии/CHANGELOG — английский (пакет публичный); процессные docs и отчёты субагентов — русский. Commit messages: `task/<NN.NN>: <описание>`, `release: поднять версию до vX.Y.Z`, `chore: <описание>`.
- **Никаких зависимостей от приложений-потребителей:** пакет не знает о FinanseApp, его роутах, БД, доменных моделях и `app_ru.arb`. `AppNavigationBar` универсален (любые `IconData`/destinations/callback), строки виджетов — параметры или `UIKitStrings`.
- **Модель этапа — релизная ветка:** этап ведётся в `release/<version>` от `main`, где `<version>` — **полная версия следующего релиза пакета** (semver, напр. `release/0.2.0`). Уровень подъёма (major/minor/patch) определяет владелец при создании ветки. Задача = ветка `task/<NN.NN>-<slug>` от `release/<version>` → PR **в `release/<version>`** → зелёный CI → squash merge, в порядке зависимостей. Перед коммитом/PR ветка синхронизируется с `origin/release/<version>` через **`git merge origin/release/<version>` (никогда не `rebase`)**; реальный diff задачи — только фактически изменённые файлы (`git diff --name-status origin/release/<version>..HEAD`). `release/<version>` периодически синхронизируется с `origin/main` тем же merge.
- **Пока проверяется PR — не простаивать:** статус CI/ревью контролирует watcher PR (разбудит при зелёном/красном/конфликте/комментарии), а в это время начинай **следующую задачу этапа** в новой ветке. Задача, зависящая от открытого PR, ветвится от его ветки (stack); нижний PR сливается первым, верхний потом синхронизируется обычным merge. CI **не ждать вхолостую** — без `sleep`, циклов ожидания и `gh --watch`.
- **Перед открытием PR — проверить очередь:** посмотреть незакрытые PR в `release/<version>`; если у какого-то валидация успешна (зелёный CI) — сначала смержить его (squash, в порядке зависимостей), и только потом открывать следующий PR. Незакрытые PR с успешной валидацией не накапливать.
- **Состояние задачи фиксируется до открытия PR** (в описании PR/плана, если план ведётся).
- **Гейты ревью (субагенты, `.agents/agents/`) — один раз на релиз, в релизной ветке:**
  - Перед слиянием `release/<version>` → `main` — **`task-reviewer`** по релизному диффу (`git diff --name-status origin/main...release/<version>`); вердикт `DO NOT SHIP` блокирует слияние.
  - Если в релизе есть изменения `lib/src/theme/**`, `lib/src/widgets/**`, `lib/src/l10n/**` или `doc/**` — также **`design-reviewer`** по тем же diff-файлам; вердикт `REDESIGN REQUIRED` блокирует, а не закрытые `High` из `APPROVE WITH FIXES` обязательны до слияния в `main`.
  - Область ревью — только изменённые/новые файлы; ревьюеры **не** запускают полный `flutter test`/`flutter analyze` (это CI) — только точечные проверки под гипотезу; родитель передаёт им готовый дифф/список файлов в промпте.
  - **Перед релизом — `plan-review`** (полнота контрактов `doc/`, `CHANGELOG.md`, описания PR и соответствие коду).
  - **Гейт документации новых компонентов — `release-manager` до слияния в `main`:** для каждого нового публичного компонента/API в релизном диффе обязательны (1) документация для людей — `doc/guide.md` и/или `README.md` с примером использования, (2) рабочая демонстрация в `example/lib/main.dart`, (3) контракт для агентов/разработчиков в профильном `doc/*.md` с фактической сигнатурой, поведением/ограничениями, a11y и примером использования, (4) карта `doc/README.md` и запись в `CHANGELOG.md`. Нет любого пункта — `release-manager` останавливает релиз (не сливает в `main`, не поднимает версию/тег и не публикует).
  - **Слияние и публикация — `release-manager`**: `release/<version>` → `main`, версия/`CHANGELOG.md`, тег `vX.Y.Z`; пуш тега запускает автопубликацию в pub.dev (`.github/workflows/publish.yml`, OIDC, `environment: pub.dev`) — только по явному решению владельца до пуша тега. Ручной `dart pub publish` — только если автопубликация отключена/недоступна и владелец явно решил. После релиза `release-manager` переносит итог в `CHANGELOG.md` и синхронизирует `doc/` с фактическим API.
- **Перед пушем релизного тега спросите владельца** о готовности (тег `vX.Y.Z` = публикация в pub.dev через workflow). Молча не публиковать; после пуша проверьте статус workflow и пакета на pub.dev.
- **Дизайн-система:** изменения темы — только через `lib/src/theme/`; виджеты не содержат хардкода цветов/радиусов/отступов/стилей текста. Публичные API обновляют `doc/` и `example/`; breaking change — в `CHANGELOG.md` и semver.
- **UI-строки виджетов** — через `UIKitStrings` (русские дефолты в `RuUIKitStrings`) или параметры виджета; никакой зависимости от `app_ru.arb`/`AppLocalizations` приложения.
- **Проверка публикации:** `dart pub publish --dry-run` должен быть без warnings (допустим hint про null-safety). `.pubignore` исключает `.agents/`, `.opencode/`, `docs/`, `AGENTS.md`, `opencode.json`, `skills-lock.json`.
- **Generated-кода в пакете нет**; `pubspec.lock`/`example/pubspec.lock` — локальные артефакты (gitignored).
