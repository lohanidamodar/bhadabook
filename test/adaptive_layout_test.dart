import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:bhadabook/features/ledger/widgets/add_room_dialog.dart';
import 'package:bhadabook/features/ledger/widgets/room_detail_pane.dart';

import 'support/test_app.dart';

void main() {
  const mobileViewport = Size(390, 844);
  const tabletViewport = Size(800, 1024);
  const desktopViewport = Size(1280, 800);

  group('BhadaBook adaptive viewports', () {
    testWidgets('Mobile 390x844 renders NavigationBar, FAB, and single-column list', (
      tester,
    ) async {
      await pumpApp(tester, size: mobileViewport);

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.byType(NavigationDrawer), findsNothing);
      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.byKey(const ValueKey('ledger-mobile-list')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Tablet 800x1024 renders NavigationRail and two-column grid', (
      tester,
    ) async {
      await pumpApp(tester, size: tabletViewport);

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byType(NavigationDrawer), findsNothing);
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.byKey(const ValueKey('ledger-tablet-grid')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'Desktop/Web 1280x800 renders persistent NavigationDrawer + master-detail split pane',
      (tester) async {
        await pumpApp(tester, size: desktopViewport);

        expect(find.byType(NavigationDrawer), findsOneWidget);
        expect(find.byType(NavigationRail), findsNothing);
        expect(find.byType(NavigationBar), findsNothing);
        expect(
          find.byKey(const ValueKey('ledger-master-detail')),
          findsOneWidget,
        );
        expect(find.byType(RoomDetailPane), findsOneWidget);

        // Selecting a different room updates the right-hand detail pane.
        await tester.tap(find.text('Bikash Gurung'));
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(RoomDetailPane),
            matching: find.text('Bikash Gurung'),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('Ctrl+K shortcut opens AddRoomDialog on Desktop/Web', (
      tester,
    ) async {
      await pumpApp(tester, size: desktopViewport);

      // Focus an element inside the shell, then trigger Ctrl+K.
      await tester.tap(find.text('Sita Shrestha').first);
      await tester.pumpAndSettle();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expect(find.byType(AddRoomDialog), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Quick Meter Entry updates live preview and validates backwards reading', (
      tester,
    ) async {
      await pumpApp(tester, size: mobileViewport);

      // Tap mobile FAB to jump to Quick Meter Entry.
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('meter-reading-input')), findsOneWidget);
      expect(find.byKey(const ValueKey('meter-live-preview')), findsOneWidget);

      // Enter a lower reading than Room 101's previous reading (1240) -> error shown.
      await tester.enterText(
        find.byKey(const ValueKey('meter-reading-input')),
        '1200',
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('meter-live-preview')), findsNothing);
      expect(
        find.textContaining('cannot be lower than previous reading'),
        findsOneWidget,
      );

      // Enter a valid higher reading (1300 -> 60 units * 15 = Rs. 900) -> preview updates.
      await tester.enterText(
        find.byKey(const ValueKey('meter-reading-input')),
        '1300',
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('meter-live-preview')), findsOneWidget);
      expect(find.text('Rs. 900'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Settings Reset Demo Data restores 4 sample rooms after edits', (
      tester,
    ) async {
      await pumpApp(tester, size: desktopViewport);

      // Open Add Room dialog via toolbar button and add Room 401.
      await tester.tap(find.byIcon(Icons.add_home_outlined));
      await tester.pumpAndSettle();
      expect(find.byType(AddRoomDialog), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Room number'),
        '401',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Tenant name'),
        'Dipak Lama',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Add'));
      await tester.pumpAndSettle();
      expect(find.text('Dipak Lama'), findsWidgets);

      // Navigate to Settings and trigger Reset Demo Data.
      await openSettings(tester);
      await tester.tap(find.text('Reset demo data'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Confirm'));
      await tester.pumpAndSettle();

      // Return to Ledger and verify Room 401 is gone and 4 demo rooms remain.
      await tester.tap(find.byIcon(Icons.apartment_outlined).last);
      await tester.pumpAndSettle();
      expect(find.text('Dipak Lama'), findsNothing);
      expect(find.text('Sita Shrestha'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });
}
