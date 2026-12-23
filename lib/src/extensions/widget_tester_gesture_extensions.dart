import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pump_strategy.dart';

/// Extensions on [WidgetTester] for gesture and interaction helpers.
///
/// ```dart
/// await tester.swipeLeft(find.byType(Dismissible));
/// await tester.longPressOn(find.byKey(Key('item')));
/// await tester.doubleTapOn(find.text('Like'));
/// ```
extension WidgetTesterGestureExtensions on WidgetTester {
  // ---------------------------------------------------------------------------
  // Swipe gestures
  // ---------------------------------------------------------------------------
  /// Flings the widget to the **left** (e.g. dismiss, next page).
  ///
  /// ```dart
  /// await tester.swipeLeft(find.byType(Dismissible));
  /// ```
  Future<void> swipeLeft(
    Finder finder, {
    double velocity = 1000,
    PumpStrategy? pumpStrategy,
  }) async {
    await fling(finder, const Offset(-300, 0), velocity);
    await pumpWith(pumpStrategy, action: 'swipeLeft');
  }

  /// Flings the widget to the **right**.
  ///
  /// ```dart
  /// await tester.swipeRight(find.byType(Dismissible));
  /// ```
  Future<void> swipeRight(
    Finder finder, {
    double velocity = 1000,
    PumpStrategy? pumpStrategy,
  }) async {
    await fling(finder, const Offset(300, 0), velocity);
    await pumpWith(pumpStrategy, action: 'swipeRight');
  }

  /// Flings the widget **up** (e.g. scroll up, dismiss bottom sheet).
  ///
  /// ```dart
  /// await tester.swipeUp(find.byType(ListView));
  /// ```
  Future<void> swipeUp(
    Finder finder, {
    double velocity = 1000,
    PumpStrategy? pumpStrategy,
  }) async {
    await fling(finder, const Offset(0, -300), velocity);
    await pumpWith(pumpStrategy, action: 'swipeUp');
  }

  /// Flings the widget **down** (e.g. pull to refresh).
  ///
  /// ```dart
  /// await tester.swipeDown(find.byType(RefreshIndicator));
  /// ```
  Future<void> swipeDown(
    Finder finder, {
    double velocity = 1000,
    PumpStrategy? pumpStrategy,
  }) async {
    await fling(finder, const Offset(0, 300), velocity);
    await pumpWith(pumpStrategy, action: 'swipeDown');
  }

  // ---------------------------------------------------------------------------
  // Tap variants
  // ---------------------------------------------------------------------------
  /// Performs a **long press** on [finder] and pumps.
  ///
  /// ```dart
  /// await tester.longPressOn(find.byKey(Key('item')));
  /// ```
  Future<void> longPressOn(Finder finder, {PumpStrategy? pumpStrategy}) async {
    await longPress(finder);
    await pumpWith(pumpStrategy, action: 'longPressOn');
  }

  /// Performs a **double tap** on [finder] and pumps.
  ///
  /// ```dart
  /// await tester.doubleTapOn(find.text('word'));
  /// ```
  Future<void> doubleTapOn(Finder finder, {PumpStrategy? pumpStrategy}) async {
    await tap(finder);
    await pump(const Duration(milliseconds: 50));
    await tap(finder);
    await pumpWith(pumpStrategy, action: 'doubleTapOn');
  }

  // ---------------------------------------------------------------------------
  // Slider
  // ---------------------------------------------------------------------------
  /// Drags a [Slider] to the given [value] (expected range 0.0-1.0).
  ///
  /// ```dart
  /// await tester.dragSliderTo(find.byType(Slider), 0.75);
  /// ```
  Future<void> dragSliderTo(
    Finder finder,
    double value, {
    PumpStrategy? pumpStrategy,
  }) async {
    expect(
      finder,
      findsOneWidget,
      reason: 'Expected a Slider widget to exist for dragSliderTo.',
    );
    final sliderRect = getRect(finder);
    final currentCenter = getCenter(finder);
    final targetX =
        sliderRect.left + (sliderRect.width * value.clamp(0.0, 1.0));
    final offset = Offset(targetX - currentCenter.dx, 0);
    await drag(finder, offset);
    await pumpWith(pumpStrategy, action: 'dragSliderTo');
  }

  // ---------------------------------------------------------------------------
  // Scroll helpers
  // ---------------------------------------------------------------------------
  /// Scrolls until [finder] becomes visible.
  ///
  /// ```dart
  /// await tester.scrollUntilFound(find.text('Item 99'));
  /// ```
  Future<void> scrollUntilFound(
    Finder finder, {
    Finder? scrollable,
    double delta = 100,
    int maxScrolls = 50,
    PumpStrategy? pumpStrategy,
  }) async {
    final scrollableFinder = scrollable ?? find.byType(Scrollable).last;
    final scrollableState = state<ScrollableState>(scrollableFinder);

    for (var i = 0; i < maxScrolls; i++) {
      if (finder.evaluate().isNotEmpty) {
        await ensureVisible(finder);
        await pumpWith(pumpStrategy, action: 'scrollUntilFound');
        return;
      }

      final position = scrollableState.position;
      final nextOffset = (position.pixels + delta).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      );

      if (nextOffset == position.pixels) break;

      position.jumpTo(nextOffset);
      await pump();
    }

    expect(
      finder,
      findsWidgets,
      reason: 'scrollUntilFound: widget not found after $maxScrolls scrolls.',
    );
    await pumpWith(pumpStrategy, action: 'scrollUntilFound');
  }

  // ---------------------------------------------------------------------------
  // Pull to refresh
  // ---------------------------------------------------------------------------
  /// Simulates a **pull-to-refresh** gesture.
  ///
  /// ```dart
  /// await tester.pullToRefresh(find.byType(RefreshIndicator));
  /// ```
  Future<void> pullToRefresh(
    Finder finder, {
    double distance = 300,
    PumpStrategy? pumpStrategy,
  }) async {
    await drag(finder, Offset(0, distance));
    await pumpWith(pumpStrategy, action: 'pullToRefresh');
  }
}
