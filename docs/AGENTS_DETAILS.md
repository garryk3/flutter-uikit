# docs/AGENTS_DETAILS.md — детали правил для агентов (читается по ссылке из AGENTS.md)

Сюда вынесены разделы `AGENTS.md`, которые нужны не каждой сессии:
окружение, проверки, публикация, протокол запуска субагентов и симлинки
opencode.

## Окружение

- Flutter/Dart stable **без пина** (репо в ногу со stable); CI —
  `.github/workflows/ci.yml`. Локальный SDK может отставать от CI —
  синхронизируйте при первых расхождениях гейтов.
- Все команды пакета — из корня репозитория (`flutter pub get`,
  `flutter analyze`, `flutter test`). Команды example — из `example/`.
- Пакет не собирает Android/iOS-приложение и не имеет integration/e2e-тестов;
  `example/` — gallery-приложение, проверяется `flutter analyze` и smoke-тестом
  (`example/test/`) и при желании запускается как обычное Flutter-приложение
  (`cd example && flutter create --platforms=linux . && flutter run -d linux`).
- Публикация:
  - Релизный тег `vX.Y.Z`, запушенный в
    `https://github.com/garryk3/flutter-uikit`, запускает
    `.github/workflows/publish.yml` (OIDC, `environment: pub.dev`) и
    автоматически публикует версию в pub.dev; решение владельца требуется
    **до пуша тега**.
  - `dart pub publish --dry-run` — обязательная проверка (0 warnings; hint про
    null-safety допустим).
  - Ручной `dart pub publish` — только если автопубликация отключена/недоступна
    и владелец явно решил (нужна авторизация pub.dev).
  - `.pubignore` исключает из архива `.agents/`, `.opencode/`, `docs/`,
    `AGENTS.md`, `opencode.json`, `skills-lock.json`.
- `pubspec.lock`/`example/pubspec.lock` — локальные артефакты (gitignored).
- `example/` — отдельный пакет (`flutter pub get` из `example/`); CI
  анализирует его и запускает `flutter test` отдельными шагами.

## Проверки перед PR (локально; CI — источник истины)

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
- Для изменений публичного API/темы/виджетов приложите список затронутых
  `doc/*.md` и тестов; breaking changes — в `CHANGELOG.md` и версии.
- Полные `flutter test`/`flutter analyze` в субагентах-ревьюерах не
  запускаются (это CI); только точечные проверки под гипотезу.

## Симлинки opencode

`opencode` грузит markdown-агентов только из `.opencode/agents/` (gitignored).
Держим их симлинками на `.agents/agents/`, чтобы opencode был синхронен с
закоммиченными определениями:

```sh
# from repo root, if .opencode/agents is missing:
mkdir -p .opencode/agents
ln -sf ../../.agents/agents/task-reviewer.md   .opencode/agents/task-reviewer.md
ln -sf ../../.agents/agents/design-reviewer.md .opencode/agents/design-reviewer.md
ln -sf ../../.agents/agents/plan-review.md     .opencode/agents/plan-review.md
ln -sf ../../.agents/agents/release-manager.md .opencode/agents/release-manager.md
```

`.opencode/` в `.gitignore`; `opencode.json` в корне подключает
`.agents/rules/FLUTTER.md` и MCP-серверы (git, dart, context7).

## Субагенты и гейты

Все определения — `.agents/agents/*.md`; запускать через `@`/delegate с
готовым диффом и списком файлов в промпте.

- **`task-reviewer`** — ревью реализации: соответствие задаче/плану, архитектура
  по `.agents/rules/FLUTTER.md`, публичный API/документация/тесты/a11y,
  tier-система WILL BREAK / WILL COST / WILL ROT; вердикт
  `SHIP` / `SHIP WITH FIXES` / `DO NOT SHIP`. Гейт релизной ветки перед merge
  в `main`; `DO NOT SHIP` блокирует.
- **`design-reviewer`** — дизайн/контракт-ревью изменений темы, виджетов и
  `doc/` по `doc/` + native-референсам `impeccable`: API компонентов,
  токены, состояния, a11y, визуальная согласованность, gallery-example;
  вердикт `APPROVE` / `APPROVE WITH FIXES` / `REDESIGN REQUIRED`.
  `REDESIGN REQUIRED` и незакрытые `High` блокируют merge в `main`.
- **`plan-review`** — проверка полноты и синхронизации плана/контрактов с
  кодом: описание задачи/PR (и `PLAN.md`, если он есть), `doc/*.md`,
  `doc/guide.md`, `README.md`, `example/lib/main.dart`, `CHANGELOG.md`, тесты,
  семверсия; вердикт `PASS` / `WARNINGS` / `BLOCKING`. Запускается перед
  релизом.
- **`release-manager`** — публикация релиза: проверки, гейты ревью, **гейт
  документации новых компонентов** (для каждого нового публичного
  компонента/API — человекочитаемые `doc/guide.md`/`README.md` с примером,
  рабочая демонстрация в `example/lib/main.dart`, контракт в `doc/*.md` с
  сигнатурой/поведением/a11y и примером, `doc/README.md`, `CHANGELOG.md`;
  нет любого слоя — стоп до слияния в `main`), merge `release/<version>` →
  `main`, версия в `pubspec.yaml`/`CHANGELOG.md`, тег `vX.Y.Z`, проверка
  tags; пуш тега запускает автопубликацию в pub.dev (решение владельца — до
  пуша тега).

### Как запускать

- Ревью релиза — один раз на релиз, в ветке `release/<version>`:
  `git diff --name-status origin/main...release/<version>` + diff передать в
  промпте. `task-reviewer` всегда; `design-reviewer` — если в diff есть
  `lib/src/theme/**`, `lib/src/widgets/**`, `lib/src/l10n/**` или `doc/**`;
  `plan-review` — перед мержем релиза. Ревьюеры не правят код.
- Не смешивайте роли: `task-reviewer` — архитектура/логика/API/тесты,
  `design-reviewer` — визуальные и accessibility-контракты дизайн-системы.
- Отчёт субагента — markdown с вердиктом и конкретными `path:line`; родитель
  обязан остановить релиз при блокирующем вердикте и передать обязательные
  пункты на фикс.
- В opencode суб-агенты второго уровня недоступны (лимит глубины 1);
  `design-reviewer` штатно работает двухфазным инлайном (A зафиксирована до B).

## Публикация и версии

- Версия — semver в `pubspec.yaml` + `CHANGELOG.md`; тег `vX.Y.Z` — на
  bump-коммите в `main` (`release: поднять версию до vX.Y.Z`), запушен **до**
  публикации. Пуш тега запускает workflow `Publish to pub.dev`. Проверка перед
  пушем: `git show vX.Y.Z:pubspec.yaml | grep 'version:'`.
- Уровень подъёма (major/minor/patch) определяет владелец при создании
  `release/<version>`; `release-manager` фиксирует решение в отчёте.
- Публикация в pub.dev — только по явному решению владельца **до пуша тега**;
  после пуша проверьте workflow `Publish to pub.dev`, `dart pub publish --dry-run`
  на чистом дереве, статус CI и наличие версии на pub.dev.
