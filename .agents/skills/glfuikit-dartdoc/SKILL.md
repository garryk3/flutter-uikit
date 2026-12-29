---
name: glfuikit-dartdoc
description: Правила dartdoc-документации публичного API glfuikit — `///` на каждом публичном типе, конструкторе, методе, геттере, поле и enum, одно предложение-summary, смысл/единицы/диапазоны/исключения, резолвящиеся `[ссылки]`, библиотечный док в `lib/glfuikit.dart`, `//` только про «почему». Использовать при добавлении/изменении публичного API или подготовке пакета к публикации.
---

# Dartdoc для публичного API glfuikit

Публичный API пакета — контракт для потребителей. Символ без ведущего `_`
читается по документации, без открытия реализации. Правило действует для
каждого нового/изменённого публичного объявления; в одной задаче с кодом
обновляется и документация.

Публичная документация пакета — на английском (см. `AGENTS.md`); процессные
`doc/*.md` и отчёты — на русском. Не переписывайте существующие русские
комментарии в несвязанной задаче; в новом публичном API следуйте правилу
языка.

## Обязательные правила

1. **`///` на каждом публичном элементе**: класс, конструктор, метод, геттер,
   поле, enum и его значения, typedef, top-level функция/константа. Нет
   публичного элемента без документации «потому что и так понятно»: либо
   описывайте смысл/ограничения, либо делайте элемент приватным (`_`).
2. **Только `///`, не `/** */`**: блок-комментарий dartdoc игнорирует.
3. **Первая строка — законченное предложение с точкой**, отдельным абзацем.
   В списках API показывается только она. Методы/функции — с глагола:
   `Returns…`, `Creates…`, `Shows…`; булевы геттеры — `Whether…`.
4. **Не пересказывайте имя.** Вместо «Returns the label» для `label` опишите
   то, что не следует из типа: единицы, диапазоны, nullability, дефолты,
   `assert`/исключения, побочные эффекты, инвариант, кто владеет контроллером.
5. **Ссылки в `[квадратных скобках]`** должны резолвиться в существующий
   публичный символ (`[AppTheme.of]`, `[UIKitStrings]`). Не резолвящиеся
   ссылки ломают dartdoc (pub.dev/pana показывает warning).
6. **Библиотечный док** — один на публичный вход `lib/glfuikit.dart`, над
   `library;`. Не оставляйте «висячий» `///` над `export`.
7. **`//` в теле объясняет «почему», а не «что».** Если строка обеспечивает
   инвариант (assert, границу диапазона, порядок вызовов, источник магического
   числа) — короткий `//` на месте проверки обязателен.
8. **Документация меняется в том же diff, что и код.** Устаревший док хуже
   отсутствующего: обновите сигнатуру, дефолты, упомянутые в `doc/*.md`
   контракты, `CHANGELOG.md` и `example/`.
9. **Документируйте поведение виджета**: когда callback не передан/disabled,
   что означает изменение контролируемого параметра, кто владеет
   `TextEditingController`/`FocusNode`, какие ограничения на вход
   (`selectedIndex`, длины, nullability), какое состояние показывается.

## Примеры

```dart
/// Destination of [AppNavigationBar].
///
/// When [selectedIcon] is omitted, [icon] is used for both states. [label] is
/// a caller-provided string shown in the tooltip and announced by semantics.
class AppNavigationDestination {
  /// Creates a navigation destination.
  const AppNavigationDestination({
    required this.label,
    required this.icon,
    this.selectedIcon,
  });

  /// Text shown in tooltip and announced by screen readers.
  final String label;
}

/// Bottom navigation bar for arbitrary destinations.
///
/// [selectedIndex] must satisfy `0 <= selectedIndex < destinations.length`;
/// the invariant is enforced by an assert.
class AppNavigationBar extends StatelessWidget {
  /// Creates a bottom navigation bar.
  ///
  /// Throws an [AssertionError] in debug mode when [selectedIndex] is out of
  /// range or destinations are empty.
  const AppNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
  }) : assert(selectedIndex >= 0 && selectedIndex < destinations.length);
}
```

```dart
/// Whether the control is currently disabled.
///
/// Disabled controls ignore taps and are excluded from focus traversal.
bool get isDisabled => ...;

/// Shows a confirmation dialog and resolves to `true` when confirmed.
///
/// Returns `false` when the dialog is dismissed via barrier or back.
Future<bool> showAppConfirmDialog(...) async { ... }
```

Плохо / хорошо:

```dart
// Плохо: пересказ имени, нет ограничений.
/// The width.
final double width;

// Хорошо: что значит null, единицы, дефолт.
/// Maximum width in logical pixels.
///
/// When null, the widget fills the available width.
final double? maxWidth;
```

## Проверка

- `flutter analyze --fatal-infos` — без ошибок/инфо (включая `comment_references`,
  если правило включено).
- `dart pub publish --dry-run` — без warnings; спорные места и ссылки
  проверяйте сгенерированным dartdoc (или `pana`, как в CI публикации).
- Перед PR пройдитесь по diff и сверьте: каждое новое публичное объявление
  покрыто `///`; первая строка самостоятельна; все `[ссылки]` существуют;
  `lib/glfuikit.dart` документирован; `doc/*.md` и `CHANGELOG.md` отражают
  изменение.

## Чек-лист

- [ ] Все новые/изменённые публичные классы, конструкторы, методы, геттеры,
      поля, enum-значения и typedef имеют `///`.
- [ ] Первая строка — одно самостоятельное предложение; методы — с глагола;
      булевы геттеры — `Whether…`.
- [ ] Указаны существенные детали: единицы, диапазоны, nullability, дефолты,
      assert/исключения, побочные эффекты, владение ресурсами.
- [ ] Нет нерезолвящихся `[ссылок]`; библиотечный док над `library;` в
      `lib/glfuikit.dart`.
- [ ] `//` в коде объясняют причину/инвариант; у зашитых чисел указан источник.
- [ ] `doc/*.md`, `CHANGELOG.md`, `example/` обновлены синхронно.
