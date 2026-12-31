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
| 1 | Компоненты FinanseApp, выносимые в glfuikit (0.4.0) | 1.1–1.9 | ✅ выпущен 0.4.0, архив в `PLAN_ARCHIVE.md` | 2026-12-31 |

Миграция FinanseApp на новые компоненты — отдельные задачи в PLAN.md
приложения после публикации `glfuikit 0.4.0`, в этот этап не входят.

Текущего активного этапа нет: этап 1 выпущен и перенесён в `PLAN_ARCHIVE.md`.
