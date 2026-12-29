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

