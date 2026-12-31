# glfuikit

Reusable Flutter design system built on
[`shadcn_flutter`](https://pub.dev/packages/shadcn_flutter): theming on a
configurable brand seed, 70+ `App*` widgets, localized UI chrome and
accessibility built into the components.

- **Theming** — `AppShadcnTheme.light()` / `.dark()` with a configurable
  `seedColor`; colors, spacing, shapes, typography and chart tokens are read
  through `AppTheme.of(context)`.
- **Widgets** — scaffolding, layout, lists, cards, buttons, inputs, selects,
  filters, dialogs/sheets/popups, snackbars, loading/empty/error states,
  charts and finance presentation widgets.
- **Universal navigation** — `AppNavigationBar` takes arbitrary
  `AppNavigationDestination(label, icon, selectedIcon)`, `selectedIndex` and
  `onDestinationSelected`; no routes or icons are baked in.
- **Localization hooks** — chrome strings come from `UIKitStrings` with
  Russian defaults (`RuUIKitStrings`) and can be overridden with a
  `LocalizationsDelegate<UIKitStrings>`; business strings are explicit
  parameters.
- **Presentation-only** — no dependency on any application's domain models,
  routes, database or localization dictionaries.

## Installation

```yaml
dependencies:
  glfuikit: ^0.4.1
```

Requires Flutter stable and Dart `^3.14.0`. `glfuikit` re-exports the
app-root and theme types its API exposes (`ShadcnApp`, `ThemeMode`,
`LucideIcons`, `ThemeData`, `ColorScheme`, `Typography`), so applications do
not need a direct dependency on the underlying implementation package.

## Quick start

Wrap your app in `ShadcnApp`, apply the theme and register
`UIKitStrings.delegate`:

```dart
import 'package:flutter/widgets.dart';
import 'package:glfuikit/glfuikit.dart';

const seedColor = Color(0xFF2563EB);

ShadcnApp buildApp() => ShadcnApp(
  title: 'My App',
  theme: AppShadcnTheme.light(seedColor: seedColor),
  darkTheme: AppShadcnTheme.dark(seedColor: seedColor),
  themeMode: ThemeMode.system,
  localizationsDelegates: const [UIKitStrings.delegate],
  supportedLocales: const [Locale('ru')],
  home: const HomeScreen(),
);
```

Then build screens from the `App*` building blocks:

```dart
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Home',
      body: AppListView(
        children: [
          AppSection(
            header: 'Quick actions',
            child: AppButton(
              label: 'Save',
              icon: LucideIcons.circleCheck,
              onPressed: () => showAppSnackBar(context, message: 'Saved'),
            ),
          ),
          const AppSection(
            header: 'Summary',
            child: AppMetric(
              label: 'Balance',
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

## Core concepts

### Theme and tokens

```dart
final tokens = AppTheme.of(context);
final scheme = tokens.colorScheme; // AppColorScheme
final text = tokens.textTheme;     // AppTextTheme
```

- `AppColorScheme` — semantic color roles (`primary`, `onSurface`,
  `surfaceContainerHighest`, `error`, `outline`, ...).
- `AppSemanticColors.of(context)` — `income` / `expense` / `transfer` /
  `success` / `archived` roles plus `resolveMoneyToneColor` and
  `resolveStatusToneColor`. Expenses use the tertiary role, never `error`.
- `AppSpacing` (`minTouchTarget = 48`, `controlHeight = 36`, 4/8/12/16/24/32/48
  scale), `AppRadii` / `AppShapes`, `ChartSeriesColors`.
- `AppThemePalette` — built-in palettes: `classic` (default: Zinc neutrals
  with green accents) and `cheerful` (warm cream surfaces with orange, teal
  and berry accents). Both light and dark variants pass WCAG AA contrast
  checks.

Both light and dark themes are supported. Components read theme values from
`lib/src/theme/`; do not hard-code colors, radii, spacing or text styles.

### Choosing a palette

Pass `palette:` to the theme builders and wrap the tree in
`AppThemePaletteScope` (or wrap the app in `AppShadcnThemeScope`, which
installs the theme, palette scope and semantic colors together):

```dart
AppThemePaletteScope(
  palette: AppThemePalette.cheerful,
  child: ShadcnApp(
    theme: AppShadcnTheme.light(palette: AppThemePalette.cheerful),
    darkTheme: AppShadcnTheme.dark(palette: AppThemePalette.cheerful),
    // localizationsDelegates, supportedLocales, home ...
  ),
)
```

- Without a palette argument the `classic` palette and the default seed are
  used, so existing apps keep their colors.
- An explicit `seedColor` still overrides the palette's `primary` (in both
  palettes; the foreground is chosen for contrast).
- `AppThemePaletteScope` and the theme passed to `ShadcnApp` must use the same
  palette. Without a matching scope, `AppTheme.of(context)` falls back to
  `classic` accent roles while shadcn controls use the supplied theme, which
  mixes roles; `AppShadcnThemeScope(palette: ...)` avoids the mismatch.

### Universal bottom navigation

```dart
AppNavigationBar(
  destinations: const [
    AppNavigationDestination(
      label: 'Home',
      icon: LucideIcons.house,
      selectedIcon: LucideIcons.star,
    ),
    AppNavigationDestination(label: 'Search', icon: LucideIcons.search),
    AppNavigationDestination(label: 'Settings', icon: LucideIcons.settings),
  ],
  selectedIndex: selectedIndex,
  onDestinationSelected: (index) => setState(() => selectedIndex = index),
)
```

The bar floats above content, shows no labels under icons (labels are exposed
via tooltip and semantics), and highlights the selected icon. Pass it to
`AppScaffold.bottomNavigationBar` so list content reserves the bottom inset
automatically.

### Localization

- Component chrome strings (back tooltip, dialog barrier label, cancel/done,
  period labels, default color) come from `UIKitStrings.of(context)`.
- Russian defaults ship in `RuUIKitStrings`; register a custom
  `UIKitStrings` implementation and delegate to change language.
- Business strings (`label`, `title`, `placeholder`, `semanticLabel`, chart
  labels, ...) are parameters supplied by your app.

### Accessibility

- Interactive targets are at least 48dp; icon-only actions need tooltips or
  `semanticLabel`s.
- State is not communicated by color alone.
- Layouts are tested at 320dp width and text scale 1.3; charts provide
  `accessibleSummary` text alternatives.
- Reduced motion (`MediaQuery.disableAnimationsOf`) disables/short-circuits
  animations.

## Components overview

All public APIs are exported by `package:glfuikit/glfuikit.dart`.

| Area | Key components |
|---|---|
| Layout and content | `AppScaffold`, `AppTopAppBar`, `AppBreadcrumbs`, `AppListView`, `AppGridView`, `AppAdaptiveGrid`, `AppEqualHeightRow`, `AppInfoGrid`, `AppSection`, `AppCard`, `AppListTile`, `AppListCard`, `AppRevisionList`, `AppDivider`, `AppBox`, `AppText`, `AppIcon`, `AppImage` |
| Actions and controls | `AppButton` (`filled`/`tonal`/`outlined`/`text`/`destructive`), `AppIconButton`, `AppFloatingActionButton`, `AppSwitch`, `AppCheckbox`, `AppRadioListTile`, `AppSegmentedControl`, `AppChip`, `AppFilterChip`, `AppCategoryChip`, `AppTooltip` |
| Inputs and filters | `AppTextField`, `AppSearchField`, `AppAmountField`, `AppDatePickerField`, `AppPeriodField` (+ `AppDateRange`, `AppPeriodPreset`, `AppPeriodSelection`, `showAppPeriodDialog`), `AppPinDots`, `AppPinKeypad`, `AppSelect`, `AppMultiSelect`, `AppSelectField`, `AppFormSection`, `AppFilterBar`, `AppFilterField`, `AppCollapsibleFilterPanel`, `AppColorPicker` |
| Finance selects and money | `AppCurrencySelect`, `AppCategorySelect`, `AppAssetSelect`, `AppMoneyText`, `AppMoneyDelta`, `AppExchangeRateText`, `AppAmountBlur`, `AppMoneyVisibility`, `AppMetric`, `AppSummaryCard`, `AppCashflowSummary`, `AppGoalCard`, `AppAssetListTile`, `AppOperationListTile`, `AppDateHeader`, `AppBreakdownSection` |
| Overlays and feedback | `AppDialog` / `showAppDialog`, `AppConfirmDialog`, `AppBottomSheet` / `showAppBottomSheet`, `AppPopupMenu`, `showAppAnchoredPopup`, `showAppSnackBar`, `AppSkeleton`, `AppSkeletonList`, `AppProgress`, `AppSpinner`, `AppEmptyState`, `AppErrorState`, `AppWarningBanner`, `AppInlineMessage` |
| Charts | `AppChartFrame`, `AppChartLegend`, `AppChartTooltip`, `AppLineChart`, `AppCashflowChart`, `AppPieChart` and their presentation models |
| Navigation | `AppNavigationBar`, `AppNavigationDestination`, `AppNavigationBackScope` |

See [doc/guide.md](doc/guide.md) for recipes and usage examples, and
[doc/README.md](doc/README.md) for the full component contracts.

## Example app

The `example/` directory contains a runnable gallery demonstrating theming,
primitives, inputs, lists, finance widgets and `AppNavigationBar`:

```sh
cd example
flutter pub get
flutter create --platforms=linux .   # add the platform runner if it is missing
flutter run -d linux
```

Replace `linux` with another platform (for example `android`, `ios`, `macos`,
`windows`, `web`) if needed.

`example/test/` contains a smoke test of the gallery.

## Documentation

- [doc/guide.md](doc/guide.md) — human-oriented developer guide: setup,
  concepts, recipes, component catalog.
- [doc/README.md](doc/README.md) — contract index and component map.
- [doc/foundations.md](doc/foundations.md) — colors, tokens, typography,
  spacing, shapes.
- [doc/primitives.md](doc/primitives.md) — layout, buttons, navigation,
  overlays, states.
- [doc/inputs.md](doc/inputs.md) — fields, selects, filters, forms.
- [doc/finance.md](doc/finance.md) — money and finance widgets.
- [doc/charts.md](doc/charts.md) — chart models, widgets, accessibility.
- [doc/patterns.md](doc/patterns.md) — loading/empty/error/confirm patterns
  and the widget-test matrix for screens.

## Package layout

- `lib/src/theme/` — tokens, themes, semantic colors, typography, spacing,
  shapes, chart colors.
- `lib/src/widgets/` — `App*` components.
- `lib/src/l10n/` — `UIKitStrings`, `RuUIKitStrings`, delegate.
- `doc/` — developer guide and component contracts.
- `example/` — runnable gallery app with `AppNavigationBar`.
- `test/` — unit and widget tests (theme and widget suites).

## Development and testing

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test example/lib example/test
flutter analyze --fatal-infos
(cd example && flutter pub get && flutter analyze --fatal-infos && flutter test)
flutter test
dart pub publish --dry-run
```

- Public API changes update `lib/glfuikit.dart`, `doc/`, `example/` and
  `CHANGELOG.md` in the same change.
- Breaking changes follow semantic versioning.

## License

MIT — see [LICENSE](LICENSE).
