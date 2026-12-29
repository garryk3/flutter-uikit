# flutter_uikit

Reusable Flutter design system extracted from FinanseApp: theming on
`shadcn_flutter`, primitives, inputs/selects, feedback, charts and finance
presentation widgets. Components keep the `App*` prefix.

## Features

- `AppShadcnTheme.light/dark(seedColor: ...)` — Zinc shadcn presets with a
  configurable brand seed, compact typography, semantic colors and chart tokens.
- 70+ widgets: scaffold/app bar, cards, lists, buttons, dialogs/sheets/popups,
  inputs and anchored selects, filters, charts, money/asset/operation widgets.
- `AppNavigationBar` is fully universal: pass any
  `AppNavigationDestination(label, icon, selectedIcon)`, `selectedIndex` and
  `onDestinationSelected`. No routes or icons are baked in.
- Most visible labels are explicit parameters; strings the components render
  themselves come from `UIKitStrings` (Russian defaults, overridable via a
  `LocalizationsDelegate<UIKitStrings>`).
- No dependency on FinanseApp domain models or localization dictionaries.

## Getting started

Add the package to your app:

```yaml
dependencies:
  flutter_uikit:
    path: ../flutter-uikit # or a git/pub dependency
  shadcn_flutter: ^0.0.55
```

Wrap your app with `ShadcnApp`, apply the theme and register
`UIKitStrings.delegate`:

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_uikit/flutter_uikit.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

const seedColor = Color(0xFF2563EB);

ShadcnApp buildApp(BuildContext context) => ShadcnApp(
  title: 'My App',
  theme: AppShadcnTheme.light(seedColor: seedColor),
  darkTheme: AppShadcnTheme.dark(seedColor: seedColor),
  themeMode: ThemeMode.system,
  localizationsDelegates: const [UIKitStrings.delegate],
  supportedLocales: const [Locale('ru')],
  home: const HomeScreen(),
);
```

(Replace `ShadcnApp` with `ShadcnApp` in the snippet above.)

Then build screens from the `App*` components:

```dart
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Главная',
      body: AppListView(
        children: [
          AppSection(
            header: 'Быстрые действия',
            child: AppButton(
              label: 'Сохранить',
              onPressed: () => showAppSnackBar(context, message: 'Сохранено'),
            ),
          ),
          const AppSection(
            header: 'Сводка',
            child: AppMetric(
              label: 'Баланс',
              value: '12 500,00 ₽',
              tone: AppMoneyTone.neutral,
            ),
          ),
        ],
      ),
    );
  }
}
```

### Universal bottom navigation

```dart
AppNavigationBar(
  destinations: const [
    AppNavigationDestination(
      label: 'Главная',
      icon: LucideIcons.house,
      selectedIcon: LucideIcons.star,
    ),
    AppNavigationDestination(label: 'Поиск', icon: LucideIcons.search),
    AppNavigationDestination(label: 'Настройки', icon: LucideIcons.settings),
  ],
  selectedIndex: selectedIndex,
  onDestinationSelected: (index) => setState(() => selectedIndex = index),
)
```

The bar visually floats above the content, has no labels under icons (the label
is exposed through tooltip and semantics), and highlights the selected icon.
`AppScaffold` automatically reserves the bottom content inset when the bar is
passed as `bottomNavigationBar`.

## Localization

Visible business strings (`label`, `title`, `placeholder`, `semanticLabel`,
chart labels, etc.) are passed by the caller. Strings that the design system
renders on its own (back tooltip, dialog barrier label, cancel/done, color
default) are read from `UIKitStrings.of(context)`. The package ships
`RuUIKitStrings`; override by providing a custom `UIKitStrings` implementation
and delegate in `ShadcnApp`.

## Package layout

- `lib/src/theme/` — tokens, `AppShadcnTheme`, semantic colors, typography,
  spacing/shapes, chart colors.
- `lib/src/widgets/` — primitives, layout, inputs, overlays, feedback, charts
  and finance widgets.
- `lib/src/l10n/` — `UIKitStrings`, `RuUIKitStrings`, delegate.
- `doc/` — component contracts and design rules (start at `doc/README.md`).
- `example/` — runnable gallery demonstrating theming, widgets and
  `AppNavigationBar`.

## Development

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test example/lib
flutter analyze --fatal-infos
flutter test
dart pub publish --dry-run
```

## License

MIT — see [LICENSE](LICENSE).
