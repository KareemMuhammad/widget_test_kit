import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'widget_test_kit_config.dart';

/// Decides how the widget tree is pumped after an action helper (a tap, a
/// swipe, a navigation, a golden capture) has run.
///
/// The default, [PumpStrategy.settle], calls `pumpAndSettle` — the right
/// choice for most screens. Screens that never settle (an indeterminate
/// progress indicator, a looping animation, a periodic ticker) should use
/// [PumpStrategy.fixed] or [PumpStrategy.frames] instead, either per call:
///
/// ```dart
/// await tester.tapOn(
///   find.text('Refresh'),
///   pumpStrategy: const PumpStrategy.frames(3),
/// );
/// ```
///
/// or for the whole test / group via [WidgetTestKit.configure]:
///
/// ```dart
/// setUp(() {
///   WidgetTestKit.configure(
///     pumpStrategy: const PumpStrategy.fixed(Duration(milliseconds: 500)),
///   );
/// });
/// ```
sealed class PumpStrategy {
  const PumpStrategy();

  /// Pumps until no more frames are scheduled (`pumpAndSettle`), failing
  /// with a descriptive [TestFailure] if the tree is still busy after
  /// [timeout] of fake time.
  const factory PumpStrategy.settle({Duration step, Duration timeout}) =
      SettlePumpStrategy;

  /// Pumps one frame, then advances fake time by exactly [duration].
  ///
  /// Never hangs, even when animations loop forever.
  const factory PumpStrategy.fixed(Duration duration) = FixedPumpStrategy;

  /// Pumps exactly [count] frames, each [frameDuration] apart.
  ///
  /// Never hangs, even when animations loop forever.
  const factory PumpStrategy.frames(int count, {Duration frameDuration}) =
      FramesPumpStrategy;

  /// Pumps [tester] according to this strategy.
  ///
  /// [action] names the helper that triggered the pump (e.g. `'tapOn'`) and
  /// is only used to make failure messages point at the right call.
  Future<void> pumpAfter(WidgetTester tester, {String? action});

  /// A short, human-readable description used in failure messages,
  /// e.g. `PumpStrategy.frames(3, frameDuration: 16ms)`.
  String describe();

  @override
  String toString() => describe();
}

/// See [PumpStrategy.settle].
final class SettlePumpStrategy extends PumpStrategy {
  /// Creates a settle strategy.
  const SettlePumpStrategy({
    this.step = const Duration(milliseconds: 100),
    this.timeout = const Duration(seconds: 10),
  });

  /// Fake time advanced between frames while settling.
  final Duration step;

  /// Maximum fake time to wait before failing.
  final Duration timeout;

  @override
  Future<void> pumpAfter(WidgetTester tester, {String? action}) async {
    try {
      await tester.pumpAndSettle(
        step,
        EnginePhase.sendSemanticsUpdate,
        timeout,
      );
    } on FlutterError catch (error) {
      if (!error.message.contains('pumpAndSettle timed out')) rethrow;
      final frames = timeout.inMicroseconds ~/ step.inMicroseconds;
      throw TestFailure(
        [
          '${action ?? 'pumpWith'}: the widget tree never settled.',
          'Strategy: ${describe()}. Gave up after '
              '${formatTestDuration(timeout)} of fake time (~$frames frames).',
          'Something keeps scheduling frames, usually a looping animation '
              'such as an indeterminate progress indicator.',
          'Use PumpStrategy.fixed(...) or PumpStrategy.frames(...) for this '
              'call, or set it for the whole test with '
              'WidgetTestKit.configure(pumpStrategy: ...).',
          'If the animation does finish but needs longer, raise the limit: '
              'PumpStrategy.settle(timeout: ...).',
        ].join('\n'),
      );
    }
  }

  @override
  String describe() =>
      'PumpStrategy.settle(step: ${formatTestDuration(step)}, '
      'timeout: ${formatTestDuration(timeout)})';
}

/// See [PumpStrategy.fixed].
final class FixedPumpStrategy extends PumpStrategy {
  /// Creates a fixed-duration strategy.
  const FixedPumpStrategy(this.duration);

  /// Fake time advanced after the first frame.
  final Duration duration;

  @override
  Future<void> pumpAfter(WidgetTester tester, {String? action}) async {
    await tester.pump();
    await tester.pump(duration);
  }

  @override
  String describe() => 'PumpStrategy.fixed(${formatTestDuration(duration)})';
}

/// See [PumpStrategy.frames].
final class FramesPumpStrategy extends PumpStrategy {
  /// Creates a fixed-frame-count strategy.
  const FramesPumpStrategy(
    this.count, {
    this.frameDuration = const Duration(milliseconds: 16),
  }) : assert(count > 0, 'count must be greater than zero');

  /// Number of frames to pump.
  final int count;

  /// Fake time advanced per frame.
  final Duration frameDuration;

  @override
  Future<void> pumpAfter(WidgetTester tester, {String? action}) async {
    for (var i = 0; i < count; i++) {
      await tester.pump(frameDuration);
    }
  }

  @override
  String describe() =>
      'PumpStrategy.frames($count, '
      'frameDuration: ${formatTestDuration(frameDuration)})';
}

/// Pumping with an explicit or default [PumpStrategy].
extension WidgetTesterPumpStrategyExtensions on WidgetTester {
  /// Pumps using [strategy], or [WidgetTestKit.defaultPumpStrategy] when
  /// [strategy] is `null`.
  ///
  /// ```dart
  /// await tester.pumpWith(const PumpStrategy.frames(5));
  /// ```
  Future<void> pumpWith(PumpStrategy? strategy, {String? action}) {
    return (strategy ?? WidgetTestKit.defaultPumpStrategy).pumpAfter(
      this,
      action: action,
    );
  }
}

/// Formats [duration] compactly for failure messages: `5s`, `250ms`, `16ms`.
String formatTestDuration(Duration duration) {
  if (duration == Duration.zero) return '0ms';
  final ms = duration.inMilliseconds;
  if (ms >= 1000 && ms % 1000 == 0) return '${ms ~/ 1000}s';
  if (ms > 0) return '${ms}ms';
  return '${duration.inMicroseconds}µs';
}
