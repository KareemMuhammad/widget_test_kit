import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pump_strategy.dart';

/// Wraps the `MaterialApp` built by `TestApp`, e.g. to inject a
/// `ProviderScope` or `BlocProvider`.
typedef TestAppWrapper = Widget Function(Widget app);

/// Package-wide defaults for widget_test_kit.
///
/// Define your setup **once** instead of repeating it in every test:
///
/// ```dart
/// void main() {
///   setUp(() {
///     WidgetTestKit.configure(
///       wrapper: (app) => ProviderScope(overrides: testOverrides, child: app),
///     );
///   });
///
///   testWidgets('login', (tester) async {
///     // Wrapped in the ProviderScope automatically.
///     await tester.pumpWidget(const TestApp(child: LoginScreen()));
///   });
/// }
/// ```
///
/// For a default across the **whole test suite**, set the fields directly in
/// `test/flutter_test_config.dart`:
///
/// ```dart
/// Future<void> testExecutable(FutureOr<void> Function() testMain) async {
///   WidgetTestKit.defaultWrapper = (app) => ProviderScope(child: app);
///   await testMain();
/// }
/// ```
abstract final class WidgetTestKit {
  /// The [PumpStrategy] used by action helpers when none is passed.
  ///
  /// Defaults to [PumpStrategy.settle].
  static PumpStrategy defaultPumpStrategy = const PumpStrategy.settle();

  /// The wrapper applied by every `TestApp` that does not pass its own
  /// `wrapper` (and does not set `useDefaultWrapper: false`).
  static TestAppWrapper? defaultWrapper;

  /// Sets defaults for the current test, or for the current group when called
  /// from `setUpAll`. Previous values are restored automatically when the
  /// test (or group) finishes, so defaults never leak between tests.
  ///
  /// Must be called inside a test, `setUp` or `setUpAll`. Arguments left
  /// `null` keep their current value.
  static void configure({PumpStrategy? pumpStrategy, TestAppWrapper? wrapper}) {
    final previousPumpStrategy = defaultPumpStrategy;
    final previousWrapper = defaultWrapper;

    if (pumpStrategy != null) defaultPumpStrategy = pumpStrategy;
    if (wrapper != null) defaultWrapper = wrapper;

    addTearDown(() {
      defaultPumpStrategy = previousPumpStrategy;
      defaultWrapper = previousWrapper;
    });
  }

  /// Restores the built-in defaults: [PumpStrategy.settle] and no wrapper.
  static void reset() {
    defaultPumpStrategy = const PumpStrategy.settle();
    defaultWrapper = null;
  }
}
