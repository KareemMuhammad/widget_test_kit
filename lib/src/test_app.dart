import 'package:material_ui/material_ui.dart';

import 'widget_test_kit_config.dart';

/// A minimal app wrapper for widget tests.
///
/// Wraps [child] in a [MaterialApp] and [Scaffold], eliminating the
/// boilerplate that every widget test otherwise requires.
///
/// ```dart
/// await tester.pumpWidget(
///   TestApp(
///     child: LoginForm(),
///     theme: ThemeData.dark(),
///     locale: const Locale('fr'),
///   ),
/// );
/// ```
class TestApp extends StatelessWidget {
  /// The widget under test.
  final Widget child;

  /// Optional [ThemeData] applied to the [MaterialApp].
  final ThemeData? theme;

  /// Optional dark [ThemeData] applied to the [MaterialApp].
  final ThemeData? darkTheme;

  /// Optional locale for the app.
  final Locale? locale;

  /// Locales the app supports. Defaults to `[Locale('en')]`.
  final List<Locale>? supportedLocales;

  /// Localization delegates forwarded to [MaterialApp].
  final List<LocalizationsDelegate>? localizationsDelegates;

  /// Navigator observers forwarded to [MaterialApp].
  final List<NavigatorObserver>? navigatorObservers;

  /// Named routes forwarded to [MaterialApp].
  final Map<String, WidgetBuilder>? routes;

  /// Optional outer wrapper applied around the [MaterialApp], e.g. to inject
  /// a `ProviderScope`, `BlocProvider`, or other inherited state without this
  /// package depending on any state-management library directly.
  ///
  /// ```dart
  /// await tester.pumpWidget(
  ///   TestApp(
  ///     wrapper: (app) => ProviderScope(child: app),
  ///     child: LoginForm(),
  ///   ),
  /// );
  /// ```
  ///
  /// When `null`, [WidgetTestKit.defaultWrapper] is used, so a wrapper set
  /// once with [WidgetTestKit.configure] applies to every [TestApp].
  final TestAppWrapper? wrapper;

  /// Whether to fall back to [WidgetTestKit.defaultWrapper] when [wrapper]
  /// is `null`. Set to `false` to render this [TestApp] without it.
  final bool useDefaultWrapper;

  /// Creates a [TestApp] wrapping [child].
  const TestApp({
    super.key,
    required this.child,
    this.theme,
    this.darkTheme,
    this.locale,
    this.supportedLocales,
    this.localizationsDelegates,
    this.navigatorObservers,
    this.routes,
    this.wrapper,
    this.useDefaultWrapper = true,
  });

  @override
  Widget build(BuildContext context) {
    final app = MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      darkTheme: darkTheme,
      locale: locale,
      supportedLocales: supportedLocales ?? const [Locale('en')],
      localizationsDelegates: localizationsDelegates,
      navigatorObservers: navigatorObservers ?? const [],
      routes: routes ?? const {},
      home: Scaffold(body: child),
    );

    final effectiveWrapper =
        wrapper ?? (useDefaultWrapper ? WidgetTestKit.defaultWrapper : null);
    return effectiveWrapper?.call(app) ?? app;
  }
}
