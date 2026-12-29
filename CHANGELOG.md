## 0.3.0

- Added `AppThemePalette` (`classic`, `cheerful`) and `AppThemePaletteScope`.
  `cheerful` is a warm high-contrast palette (cream surfaces, orange primary,
  teal secondary, berry tertiary) with WCAG AA light/dark roles.
- `AppShadcnTheme.light/dark/of`, `AppColorScheme.fromShadcn` and
  `AppThemeTokens.fromShadcn` accept `palette:`. `AppShadcnTheme.light/dark/of`
  now accept nullable `seedColor`; when omitted, `classic` uses
  `AppTheme.defaultSeedColor` and `cheerful` uses its palette primary; an
  explicit `seedColor` overrides primary and the foreground is chosen for
  contrast.
- `AppShadcnThemeScope.palette` and `AppShadcnLocalTheme.palette` accept an
  optional palette; `AppShadcnThemeScope` inherits an enclosing
  `AppThemePaletteScope` when `palette` is omitted. `AppShadcnLocalTheme`
  applies `palette` only when it installs the theme (no shadcn `Theme` above).
- Public API note: `AppShadcnThemeScope.seedColor` and
  `AppShadcnLocalTheme.seedColor` are now `Color?` (default `null`); callers
  passing a `Color` are unchanged, while field readers must handle `null`.
- `AppFilterBar` preserves the active shadcn theme/palette inside its local
  scrollbar scope.
- Added palette/contrast tests and documented palettes in `README.md`,
  `doc/guide.md`, and `doc/foundations.md`.

## 0.2.1

- `AppRadioListTile`: 48dp minimum touch target and semantics (`checked`,
  `inMutuallyExclusiveGroup`, `enabled`).
- `AppExchangeRateText`: manual rate is announced in semantics via
  `manualLabel` / `UIKitStrings.manualRate`; no duplicated text in semantics.
- `AppCurrencySelect`: `disabledReason` is announced once via semantics.
- Added developer guide (`doc/guide.md`) and expanded tests (widgets, theme
  contracts, app smoke test and example smoke test).

## 0.2.0

- Renamed the package to `glfuikit`: import
  `package:glfuikit/glfuikit.dart`.
- First pub.dev publication.

## 0.1.0

- Initial release: `AppShadcnTheme` light/dark with configurable `seedColor`,
  `AppTheme` tokens, `UIKitStrings` localization delegate with Russian defaults.
- Primitives, layout, feedback, inputs, selects, charts and finance widgets.
- Universal `AppNavigationBar` accepting arbitrary destinations, icons and callbacks.

