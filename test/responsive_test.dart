import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bhadabook/core/app.dart';
import 'package:bhadabook/core/util/responsive.dart';
import 'package:bhadabook/core/settings/settings_controller.dart';

/// The app adapts to width, not to operating system.
///
/// PROJECT.md sets a proof obligation: an important screen is checked at a
/// phone width *and* a desktop width. This is that check for the app shell,
/// and the pattern to copy for a feature screen — pump at both sizes and
/// assert on what actually renders, rather than trusting that a breakpoint
/// helper was called.
void main() {
  /// Pump the app at [size] logical pixels.
  ///
  /// The view is reset afterwards; leaking a surface size into the next test
  /// makes failures depend on execution order.
  Future<void> pumpAt(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: const BhadabookApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  // Across the 600 and 1024 breakpoints in core/util/responsive.dart.
  const phone = Size(390, 844);
  const tablet = Size(800, 1024);
  const desktop = Size(1440, 900);

  testWidgets('a phone gets the bottom bar, not the rail', (tester) async {
    await pumpAt(tester, phone);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(NavigationDrawer), findsNothing);
  });

  testWidgets('a tablet gets the navigation rail', (tester) async {
    await pumpAt(tester, tablet);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(NavigationDrawer), findsNothing);
  });

  testWidgets('a desktop window gets the persistent drawer, not the bottom bar', (
    tester,
  ) async {
    await pumpAt(tester, desktop);
    expect(find.byType(NavigationDrawer), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('content stays a readable column on a wide window', (
    tester,
  ) async {
    await pumpAt(tester, desktop);
    // Nothing may span the full 1440: prose and forms are capped so they do
    // not become one very long line.
    for (final element in find.byType(ContentWidth).evaluate()) {
      expect(
        tester.getSize(find.byElementPredicate((e) => e == element)).width,
        lessThan(desktop.width),
      );
    }
  });
}
