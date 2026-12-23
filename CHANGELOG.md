## 0.5.0

### 🚀 New Features

* **Pump strategies** – every action helper (`swipe*`, `longPressOn`, `doubleTapOn`, `dragSliderTo`, `scrollUntilFound`, `pullToRefresh`, `navigateTo`, `goBack`, `dismissDialog`, the golden helpers, and `ScreenRobot.tapOn`/`waitForAnimations`) now takes an optional `pumpStrategy`: `PumpStrategy.settle()`, `PumpStrategy.fixed(duration)` or `PumpStrategy.frames(count)`. Screens with looping animations no longer hang tests.
* **`WidgetTestKit.configure()`** – set a default pump strategy and a default `TestApp` wrapper once per test, group or suite. Values are restored automatically after each test, so they never leak.
* **Shared default wrapper** – `TestApp` uses `WidgetTestKit.defaultWrapper` when no `wrapper` is passed; opt out with `useDefaultWrapper: false`.
* **`ScreenRobot(tester, pumpStrategy: ...)`** – set the pump strategy for every interaction of a robot.
* **`tester.pumpWith(strategy)`** – pump with an explicit or default strategy.

### 🔧 Improvements

* `expectThatEventually` timeouts now report the last matcher failure, how many times it pumped, and how much fake time passed. A `reason` is now added on top of the last failure instead of replacing it.
* A settle that never finishes now fails with a `TestFailure` naming the helper and the strategy, instead of Flutter's bare `pumpAndSettle timed out`.

### ⚠️ Behavior change

* The default settle timeout is now **10 seconds of fake time** (Flutter's `pumpAndSettle` default is 10 minutes). If a test relies on a longer settle, pass `PumpStrategy.settle(timeout: ...)` or configure it as the default.

## 0.4.0

### ⚠️ Breaking Changes

* Migrated from the deprecated `package:flutter/material.dart` (deprecated since Flutter 3.47) to the official [`material_ui`](https://pub.dev/packages/material_ui) package. Finders, matchers, and `TestApp` now use `material_ui` widget types, so apps under test should import `package:material_ui/material_ui.dart`.
* Minimum SDK raised to Dart `3.13.0` and Flutter `3.47.0`.

### 🔧 Improvements

* Resolved all `deprecated_member_use` analyzer infos raised by recent Flutter SDKs.
* Excluded `build/**` from analysis in the package and example app.
* Updated the example app to `material_ui`.

## 0.3.0

### 🚀 New Features

* **Accessibility extensions** – `expectMeetsTapTargetGuideline`, `expectMeetsTextContrastGuideline`, `expectMeetsLabeledTapTargetGuideline`, and the aggregate `expectMeetsAccessibilityGuidelines` wrap Flutter's built-in accessibility guideline checks into single-call assertions.
* **Network image mocking** – `mockNetworkImages()` intercepts `Image.network`/`NetworkImage` requests with an in-memory placeholder so widget and golden tests no longer fail or hang without real network access.
* **`TestApp.wrapper`** – inject `ProviderScope`, `BlocProvider`, or any other ancestor widget around the `MaterialApp` without this package depending on a state-management library.
* **Multi-locale goldens** – `expectGoldenForLocales()` pumps a widget once per locale and captures a golden per locale, for catching RTL/overflow/truncation regressions.
* **More style matchers** – `toHaveElevation`, `toHaveBoxShadow`, `toHaveGradient`, `toHaveTextAlign`, `toHaveFontWeight`, `toHaveMaxLines`.

### 🔧 Improvements

* Added a runnable `example/` app with widget tests demonstrating forms, gestures, the robot pattern, accessibility, and network image mocking.
* Added a GitHub Actions CI workflow running formatting, analysis, and tests for both the package and the example app.
* Enabled `public_member_api_docs` and additional lints in `analysis_options.yaml`.
* Fixed `.gitignore` build/coverage patterns so nested packages (like `example/`) don't leak build artifacts into the published package.

## 0.2.0

### 🚀 New Features

* **Golden path overrides** – `expectGolden` and `expectWidgetGolden` now support custom `goldenPath` values while keeping `goldens/[name].png` as the default.

### 🔧 Improvements

* Hardened finder helpers so documented dropdown, hint, and label lookups behave consistently.
* Improved dialog dismissal, scroll helpers, golden surface cleanup, list matcher failure messages, and direct hidden-widget visibility checks.
* Added focused test coverage for navigation, gestures, goldens, list matchers, style matchers, finder helpers, visibility edge cases, and the `not()` matcher.
* Cleaned package metadata by removing generated template comments from `pubspec.yaml`.

## 0.1.0

### 🚀 New Features

* **Navigation extensions** – `navigateTo`, `goBack`, `expectRoute`, `expectDialog`, `expectNoDialog`, `expectBottomSheet`, `dismissDialog`, `expectSnackBar`.
* **Gesture extensions** – `swipeLeft`, `swipeRight`, `swipeUp`, `swipeDown`, `longPressOn`, `doubleTapOn`, `dragSliderTo`, `scrollUntilFound`, `pullToRefresh`.
* **List/Scrollable matchers** – `toHaveItemCount`, `toContainWidget`, `toBeScrollable`, `toBeEmptyList`.
* **Style/Visual matchers** – `toHaveOpacity`, `toHaveColor`, `toHaveFontSize`, `toHavePadding`, `toHaveDecoration`, `toHaveBorderRadius`, `toHaveAlignment`.
* **ScreenRobot** – abstract base class for the page-object/robot pattern.
* **Golden test extensions** – `expectGolden`, `expectWidgetGolden`, `setScreenSize`, `resetScreenSize`.
* **`not()` matcher combinator** – negate any matcher for expressive assertions.
* **Expanded finders** – `find.iconWidget`, `find.imageAsset`, `find.listTile`, `find.tabWithLabel`, `find.dropdown`, `find.chip`, `find.byHintText`, `find.byLabelText`.

### 🔧 Improvements

* Bumped package to `0.1.0` to signal feature-complete v1 preview.

## 0.0.2

* Initial release.
* **TestApp** – minimal `MaterialApp` + `Scaffold` wrapper for widget tests.
* **Expectation extensions** – `expectThat`, `expectThatSingle`, `shouldBe`, `expectThatEventually`.
* **Form extensions** – `completeForm`, `updateField`, `updateForm`, `submitForm`, `clearForm`, `updateFieldWithRetry`.
* **Finder extensions** – `find.button()` for any `ButtonStyleButton` / `IconButton`.
* **FieldFinders** utility – `byKey`, `byLabel`, `byHint`, `bySemantics`.
* **Matchers**
  * Visibility: `toBeVisible`, `toBeHidden`, `toNotExist`.
  * State: `toBeEnabled`, `toBeDisabled`, `toBeChecked`, `toBeUnchecked`, `toHaveValue`.
  * Content: `toHaveText`, `toContainText`, `toHaveSemantics`.
  * Layout: `toHaveSize`, `toBePositioned`, `toBeWithin`.
