## 0.4.1

- `AppDatePickerField` is now fully controlled: the field always renders
  `valueText` from the feature layer (including after picking a date), opens the
  calendar in `AppDialog` with `DatePickerDialog`, aligns the value and
  calendar icon on one vertical center, and scales the calendar to fit
  320/360dp screens without overflowing the weekday columns.
- `AppPeriodField` custom-range fields therefore keep the app-provided
  `formatDate` format after date selection and stay aligned with their icons.

## 0.4.0

- Added `AppBreakdownSection` (`AppBreakdownGroup`, `AppBreakdownItem`): a
  titled category breakdown with optional donut chart per group, colored
  badge/icon and label/percent, optional badge chip, tone-aware right-aligned
  amounts, merged row semantics and narrow-width stacking.
- Added `AppSkeletonList`: a standard primary-loading placeholder list that
  renders `itemCount` (default 4) full-width `AppSkeleton` blocks of
  `itemHeight` (default 56) with token-driven `spacing` and `padding`,
  `itemCount: 0` renders nothing, and blocks stay excluded from semantics.
- Added `AppInlineMessage`: a compact inline status/error/hint line without a
  banner container, with `AppStatusTone` coloring via `resolveStatusToneColor`,
  tone-default leading icons for error/warning, optional paired text action
  (`AppButton` with ≥48dp target), `liveRegion` and `semanticLabel` support.
- Added `AppRevisionItem` and `AppRevisionList`: an append-only revision
  history list with title/subtitle/diff lines per item, dividers between
  items, one merged semantic node per item, and an optional empty-state text.
- Added `AppPinDots` and `AppPinKeypad`: a PIN dots indicator (`length`,
  `filled`, `semanticsLabel`, `hasError`) and a 0–9/backspace keypad whose
  digit/backspace keys are individual semantic buttons with ≥48dp targets and
  ≥8dp gaps, disabled callbacks when `enabled: false`, and token-driven
  `AppSpacing.pinDotSize`/`AppSpacing.pinKeySize` sizing.
- Added `AppListCard`: a card that groups list rows (`AppListTile`) in a
  single `AppCard` with zero padding, a stretched column and dividers only
  between adjacent children with matching `dividerIndent`; an empty list
  renders nothing and a single row has no divider.
- Added `AppInfoGrid`: a single `AppCard` info grid that switches between one
  column and two equal-height columns with dividers based on its container
  width (600dp breakpoint), spans an odd last cell across the row, and renders
  nothing for an empty list.
- Added `AppCollapsibleFilterPanel`: a collapsible filter section with an
  `AppButton` toggle (`Semantics(expanded:)`), optional `leading` block and
  active-filter count via `countLabelBuilder`. The expanded panel is limited
  to the available height minus `minContentExtent`, scrolls internally without
  leaking scroll notifications to `AppScrollAwareArea`, and skips its size
  animation under reduced motion. Collapsed content stays mounted via
  `Offstage`/`TickerMode`/`ExcludeFocus` to preserve uncontrolled field state
  without keeping focus or semantics, and the panel keeps a minimum
  touch-target height on short screens.
- `AppScrollAwareSection` now keeps its header visible while focus is inside
  it (OR-ing that with external `forceVisible`) and bounds the header to the
  section height so nested collapsible filter panels can limit their scroll.
- Added `AppPeriodField`, `AppDateRange`, `AppPeriodPreset`,
  `AppPeriodSelection` and `showAppPeriodDialog`: a period filter field that
  shows an exact `start–end` range and opens a dialog with Month / Year / All
  time presets and a custom date range. Date formatting is delegated to the
  consumer via `formatDate`; custom picks are bounded by `earliest` and
  `today`; `onSelected` and `onChanged` are optional (one required), trigger
  and disabled state expose proper semantics, and `from`/`to` labels default
  via `UIKitStrings.periodFrom/periodTo`. Presets and range fields stack on
  narrow widths and large text scale; dialog title uses `titleLarge`.
- Added `AppSpacing.dividerThickness` (1dp), used by `AppDivider` and
  `AppInfoGrid`; `AppPinDots` empty dots use `onSurfaceVariant` for ≥3:1
  non-text contrast, and `AppInlineMessage` exposes message and action as
  separate semantic nodes. `AppFilterField` gained `enabled` (disabled
  styling/semantics without tap action) and `placeholderAsValue`;
  `AppButton`/`AppChip` no longer duplicate labels or add false tap actions
  in Semantics. Added `UIKitStrings.periodFrom/periodTo` for period dialog
  range labels.

## 0.3.1

- `AppDatePickerField`: fixed the date picker dialog overflowing narrow mobile
  portrait screens (e.g. Android at 360dp/320dp with shadcn's 1.25 mobile
  scaling): the calendar was shifted right and its last weekday column fell
  outside the grid's hit-test bounds. Dialog padding/scaling now adapts to the
  available width so all seven columns stay visible and tappable.
- Consumers no longer need a direct `shadcn_flutter` dependency or import:
  `package:glfuikit/glfuikit.dart` now selectively re-exports the
  consumer-facing symbols from the implementation package (`ShadcnApp`,
  `ThemeMode`, `LucideIcons`, `ThemeData`, `ColorScheme`, `Typography`).
  The example app, README and developer guide use only `glfuikit` and Flutter
  imports.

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

