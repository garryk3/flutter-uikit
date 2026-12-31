# AI Rules for Flutter — glfuikit

You are an expert Flutter and Dart developer building a reusable, publishable
widget package. The package targets Flutter stable, depends on
`shadcn_flutter` and `fl_chart`, and must stay independent from any consuming
application (no FinanseApp domain models, routes, database, or localization
dictionaries).

## Interaction Guidelines
* **User Persona:** Assume the user is familiar with programming concepts but may be new to Dart.
* **Explanations:** When generating code, explain Dart-specific features like null safety, futures, and streams.
* **Clarification:** If a request is ambiguous, ask for clarification about the intended widget API, target platform or backwards-compatibility impact.
* **Dependencies:** Explain the benefits before adding a dependency from `pub.dev`. Keep the dependency surface small; never add app-only packages.
* **Formatting:** Always run `dart format` on `lib`, `test`, `example/lib`.
* **Static analysis:** `flutter analyze --fatal-infos` is a merge gate. Keep `flutter_lints` clean.
* **Tests:** `flutter test` is a merge gate; every public widget/theme behavior change needs a widget/unit test.

## Package API
* **Public surface:** Everything consumers may use is exported from `lib/glfuikit.dart`. Keep `lib/src/**` private by convention.
* **Naming:** Public UI classes keep the `App*` prefix (`AppButton`, `AppText`, `AppCard`, …). `PascalCase` classes, `camelCase` members, `snake_case` files.
* **Documentation:** Public APIs have `///` doc comments. Start with a single-sentence summary. Document non-obvious parameters, constraints and defaults.
* **Compatibility:** Treat public API changes as semver changes. Document breaking changes in `CHANGELOG.md` and update `doc/` contracts and `example/`.
* **Independence:** Never import FinanseApp code, `AppLocalizations`, domain models (`LocalDate`, `Money`, …) or app-specific icons/routes into the package.

## Flutter Style Guide
* **SOLID Principles:** Apply SOLID principles throughout the codebase.
* **Concise and Declarative:** Write concise, modern, technical Dart code. Prefer functional and declarative patterns.
* **Composition over Inheritance:** Favor composition for building complex widgets and logic.
* **Immutability:** Prefer immutable data structures. Widgets (especially `StatelessWidget`) are immutable. Expose `final` fields and `const` constructors where possible.
* **Widgets are for UI:** Compose complex UIs from smaller, reusable widgets. Put helpers in private `StatelessWidget` classes or pure functions, not `build()` methods.
* **State:** Keep state local unless the API needs a controller. Use `ValueNotifier`/`ChangeNotifier`/`ListenableBuilder` or `StatefulWidget`; dispose controllers, focus nodes and subscriptions. Do NOT use Riverpod, Bloc or GetX in this package.
* **Callbacks:** Widgets stay controlled/dumb where possible; stateful components accept callbacks and do not reach into app state.
* **Error Handling:** Anticipate and handle potential errors. Don't fail silently. Use `dart:developer` `log` instead of `print`.
* **Async:** Use `Future`, `async`, `await`; check `context.mounted` after awaits before using `BuildContext`.
* **Null Safety:** Write sound null-safe code. Avoid `!` unless guaranteed; prefer patterns and explicit defaults.

## Theming (design system source of truth)
* **Tokens only:** Colors, spacing, radii, text styles, shadows and chart colors come from `lib/src/theme/` via `AppTheme.of(context)` (`AppColorScheme`, `AppSemanticColors`, `AppSpacing`, `AppShapes`, `AppTextTheme`, chart tokens).
* **No raw literals in widgets:** No `Color(0x…)`, `Colors.*`, magic radii/spacing or ad-hoc text styles in `lib/src/widgets/**`; add/extend a token in `lib/src/theme/` instead.
* **Seeded themes:** `AppShadcnTheme.light/dark(seedColor: ...)` build the shadcn Zinc presets with a configurable seed. Default seed lives in `AppTheme.defaultSeedColor`.
* **Light and dark:** Every widget must look correct in both themes; test both where the token differs.
* **No Material 3 theme code:** This package renders through `shadcn_flutter`; do not add `ThemeData`/`ColorScheme.fromSeed`/Material widgets just to style components.

## Localization
* **No app dictionaries:** Component-rendered strings (back tooltip, dialog labels, color names, etc.) come from `UIKitStrings.of(context)` with Russian defaults in `RuUIKitStrings`. Consumer labels are explicit widget parameters.
* **Custom strings:** Consumers can override `UIKitStrings` through a `LocalizationsDelegate<UIKitStrings>`; keep the delegate API stable.
* Never reference `app_ru.arb` or generated `AppLocalizations` from this package.

## Layout & Accessibility
* **Layout:** Prefer `ListView.builder` for long lists, `LayoutBuilder` for responsive decisions, `Wrap`/`Flexible`/`Expanded` to avoid overflow, and `OverlayPortal` for overlays.
* **Touch targets:** Interactive controls ≥48dp with ≥8dp gaps; icon-only actions need tooltips and semantic labels.
* **Text scaling:** Must remain usable at font scale 1.3 and narrow widths (320dp) without overflow.
* **Contrast:** Text contrast ≥4.5:1 and large/UI contrast ≥3:1 through theme roles.
* **Semantics:** Provide `Semantics`/`semanticLabel` for charts, icon-only buttons and stateful controls; announcements must not rely on color alone.
* **Motion:** Respect reduced-motion/`MediaQuery.disableAnimations`; no infinite decorative animations.

## Testing
* Mirror `lib/src/**` structure in `test/**` (`test/widgets/...`, `test/theme/...`).
* Use `flutter_test` + `WidgetTester`; pump the widget inside `ShadcnApp`/`AppTheme` and required `UIKitStrings` delegate when relevant.
* Test behavior, semantics/accessibility, light/dark, font scaling and edge states (empty/loading/error/disabled/long labels), not implementation details.
* Avoid timer-dependent flakes (`pumpAndSettle` on infinite animations / explicit long pumps).
* Update `test/widgets/layout_test.dart` or the relevant suite when a public API or universal component changes.

## Documentation & Example
* `doc/` holds the public component contracts and design rules. When a widget contract, token or pattern changes, update the matching `doc/*.md` file.
* **Every new public component/API ships with two documentation layers and runnable examples:**
  - **For people:** the component is in the `doc/guide.md` and/or `README.md` catalog with at least one concrete usage example.
  - **For agents/developers:** the matching `doc/*.md` contract contains the actual signature, behavior/constraints, accessibility notes and at least one usage example; `doc/README.md` component map is updated.
  - **Runnable example:** `example/lib/main.dart` demonstrates the component using `package:glfuikit/glfuikit.dart`; the example stays analyzable and covered by `example/test/`.
  - **History/strings:** add a user-visible `CHANGELOG.md` entry; widget-owned strings use `UIKitStrings`/`RuUIKitStrings` or explicit parameters.
  Missing either layer or usage examples is a release blocker for `release-manager`.
* Keep `example/lib/main.dart` compiling and demonstrating the public API; CI analyzes the example.
* Update `CHANGELOG.md` for user-visible changes. Keep `README.md` quickstart and snippets accurate.
