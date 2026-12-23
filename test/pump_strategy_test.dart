import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widget_test_kit/widget_test_kit.dart';

/// A screen that never settles: an indeterminate spinner loops forever.
class _SpinnerScreen extends StatelessWidget {
  const _SpinnerScreen({required this.onLongPress});

  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const CircularProgressIndicator(),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onLongPress: onLongPress,
          child: const SizedBox(width: 80, height: 80),
        ),
      ],
    );
  }
}

class _SpinnerRobot extends ScreenRobot {
  _SpinnerRobot(super.tester, {super.pumpStrategy});

  Future<void> pressBox() => tapOn(find.byType(GestureDetector));
}

void main() {
  group('PumpStrategy', () {
    testWidgets('fixed advances fake time by exactly the duration', (
      tester,
    ) async {
      await tester.pumpWidget(const TestApp(child: SizedBox()));
      final before = tester.binding.clock.now();

      await tester.pumpWith(
        const PumpStrategy.fixed(Duration(milliseconds: 300)),
      );

      expect(
        tester.binding.clock.now().difference(before),
        const Duration(milliseconds: 300),
      );
    });

    testWidgets('frames pumps count x frameDuration', (tester) async {
      await tester.pumpWidget(const TestApp(child: SizedBox()));
      final before = tester.binding.clock.now();

      await tester.pumpWith(const PumpStrategy.frames(3));

      expect(
        tester.binding.clock.now().difference(before),
        const Duration(milliseconds: 48),
      );
    });

    testWidgets('settle fails with a clear message instead of hanging', (
      tester,
    ) async {
      await tester.pumpWidget(
        TestApp(child: _SpinnerScreen(onLongPress: () {})),
      );

      await expectLater(
        () => tester.longPressOn(
          find.byType(GestureDetector),
          pumpStrategy: const PumpStrategy.settle(
            timeout: Duration(seconds: 1),
          ),
        ),
        throwsA(
          isA<TestFailure>().having(
            (e) => e.message,
            'message',
            allOf(
              contains('longPressOn: the widget tree never settled'),
              contains('PumpStrategy.settle(step: 100ms, timeout: 1s)'),
              contains('~10 frames'),
              contains('PumpStrategy.frames'),
              contains('raise the limit: PumpStrategy.settle(timeout: ...)'),
            ),
          ),
        ),
      );
    });

    testWidgets('frames works on a screen that never settles', (tester) async {
      var pressed = false;
      await tester.pumpWidget(
        TestApp(child: _SpinnerScreen(onLongPress: () => pressed = true)),
      );

      await tester.longPressOn(
        find.byType(GestureDetector),
        pumpStrategy: const PumpStrategy.frames(3),
      );

      expect(pressed, isTrue);
    });

    test('describe() is readable', () {
      expect(
        const PumpStrategy.settle().describe(),
        'PumpStrategy.settle(step: 100ms, timeout: 10s)',
      );
      expect(
        const PumpStrategy.fixed(Duration(milliseconds: 250)).describe(),
        'PumpStrategy.fixed(250ms)',
      );
      expect(
        const PumpStrategy.frames(2).describe(),
        'PumpStrategy.frames(2, frameDuration: 16ms)',
      );
    });
  });

  group('WidgetTestKit.configure', () {
    testWidgets('sets the default pump strategy for the current test', (
      tester,
    ) async {
      WidgetTestKit.configure(pumpStrategy: const PumpStrategy.frames(3));
      var pressed = false;
      await tester.pumpWidget(
        TestApp(child: _SpinnerScreen(onLongPress: () => pressed = true)),
      );

      // No per-call strategy: the configured default is used.
      await tester.longPressOn(find.byType(GestureDetector));

      expect(pressed, isTrue);
    });

    test('restores the previous default after the test', () {
      expect(WidgetTestKit.defaultPumpStrategy, isA<SettlePumpStrategy>());
      expect(WidgetTestKit.defaultWrapper, isNull);
    });
  });

  group('ScreenRobot pumpStrategy', () {
    testWidgets('robot-level strategy is used by tapOn', (tester) async {
      await tester.pumpWidget(
        TestApp(child: _SpinnerScreen(onLongPress: () {})),
      );

      final robot = _SpinnerRobot(
        tester,
        pumpStrategy: const PumpStrategy.frames(2),
      );

      // Would fail with the default settle strategy because of the spinner.
      await robot.pressBox();
      robot.verify(
        find.byType(CircularProgressIndicator),
        matchers: [toBeVisible()],
      );
    });
  });
}
