import 'package:autoteil/demo/data/demo_seed_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_demo_app.dart';

Future<void> _tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).first);
  await tester.pumpAndSettle();
  await tester.tap(find.text(text).first);
  await tester.pumpAndSettle();
}

/// Taps a bottom-navigation destination by label.
Future<void> _tapNav(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('role selector offers the three demo roles', (tester) async {
    await pumpDemoApp(tester);

    expect(find.text('Choose a demo experience'), findsOneWidget);
    expect(
      find.text('Demo shortcut — this is not a real sign-in.'),
      findsOneWidget,
    );
    expect(find.text('Demo mode'), findsOneWidget);
    expect(find.text('Car Owner'), findsOneWidget);
    expect(find.text('Service Center'), findsOneWidget);
    expect(find.text('Spare Parts Store'), findsOneWidget);
  });

  testWidgets('car owner role opens home and returns via Switch role', (
    tester,
  ) async {
    await pumpDemoApp(tester);

    await _tapText(tester, 'Car Owner');
    expect(find.text('Hello, Youssef Adel'), findsOneWidget);
    expect(find.text('2 registered vehicles'), findsOneWidget);
    expect(find.text('BMW 320i'), findsOneWidget);
    expect(find.text('68,450 km'), findsOneWidget);

    await _tapNav(tester, 'Profile');
    expect(find.text('Demo mode'), findsOneWidget);

    await _tapText(tester, 'Switch demo role');
    expect(find.text('Choose a demo experience'), findsOneWidget);
    // Role stack is cleared: nothing to pop back into.
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('service center role opens its dashboard and settings', (
    tester,
  ) async {
    await pumpDemoApp(tester);

    await _tapText(tester, 'Service Center');
    expect(find.text('Apex German Auto'), findsOneWidget);
    expect(find.text('Branch: Main Branch (demo)'), findsOneWidget);
    expect(find.text('Customers'), findsWidgets);

    await _tapNav(tester, 'Customers');
    expect(find.text('Mariam Hassan'), findsOneWidget);
    expect(find.text('Coming in a later demo phase'), findsNothing);

    // Reports opens from the dashboard shortcut, no longer from More.
    await _tapNav(tester, 'More');
    expect(find.widgetWithText(ListTile, 'Reports'), findsNothing);

    await _tapText(tester, 'Settings');
    expect(find.text('Reset demo data'), findsOneWidget);
    await _tapText(tester, 'Switch demo role');
    expect(find.text('Choose a demo experience'), findsOneWidget);
  });

  testWidgets('parts store More has no Reports entry', (tester) async {
    await pumpDemoApp(tester);
    await _tapText(tester, 'Spare Parts Store');
    expect(find.widgetWithText(OutlinedButton, 'Reports'), findsOneWidget);
    await _tapNav(tester, 'More');
    expect(find.widgetWithText(ListTile, 'Reports'), findsNothing);
    expect(find.widgetWithText(ListTile, 'Settings'), findsOneWidget);
  });

  testWidgets('system back on a role root asks before leaving', (tester) async {
    await pumpDemoApp(tester);
    await _tapText(tester, 'Car Owner');

    // Simulate the Android back button.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Leave this demo role?'), findsOneWidget);

    await _tapText(tester, 'Cancel');
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Leave'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a demo experience'), findsOneWidget);
  });

  testWidgets('system back on a nested screen pops without a dialog', (
    tester,
  ) async {
    await pumpDemoApp(tester);
    await _tapText(tester, 'Service Center');
    await _tapNav(tester, 'More');
    await _tapText(tester, 'Settings');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Leave this demo role?'), findsNothing);
    expect(find.widgetWithText(ListTile, 'Settings'), findsOneWidget);
  });

  testWidgets('nested screens keep normal back navigation', (tester) async {
    await pumpDemoApp(tester);
    await _tapText(tester, 'Service Center');
    await _tapNav(tester, 'More');
    expect(find.byType(BackButton), findsNothing);

    await _tapText(tester, 'Settings');
    expect(find.byType(BackButton), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'Settings'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('parts store role opens its dashboard', (tester) async {
    await pumpDemoApp(tester);

    await _tapText(tester, 'Spare Parts Store');
    expect(find.text('AutoHub Parts'), findsOneWidget);
    expect(find.text('Storefront'), findsOneWidget);
    expect(find.text('New demo invoice'), findsOneWidget);
  });

  testWidgets('reset demo data restores the initial state after confirm', (
    tester,
  ) async {
    final harness = await pumpDemoApp(tester);
    await _tapText(tester, 'Car Owner');

    harness.demo.selectVehicle(DemoIds.elantra);
    await tester.pumpAndSettle();
    expect(find.text('Hyundai Elantra'), findsOneWidget);

    await _tapNav(tester, 'Profile');
    await _tapText(tester, 'Reset demo data');
    expect(find.text('Reset demo data?'), findsOneWidget);

    // Cancel keeps the change.
    await _tapText(tester, 'Cancel');
    expect(harness.demo.data.selectedVehicleId, DemoIds.elantra);

    await _tapText(tester, 'Reset demo data');
    await tester.tap(find.widgetWithText(FilledButton, 'Reset'));
    await tester.pumpAndSettle();
    expect(find.text('Demo data has been reset.'), findsOneWidget);
    expect(harness.demo.data.selectedVehicleId, DemoIds.bmw);

    await _tapNav(tester, 'Home');
    expect(find.text('BMW 320i'), findsOneWidget);
  });

  testWidgets('language toggle switches to Arabic and right-to-left', (
    tester,
  ) async {
    await pumpDemoApp(tester);

    await tester.tap(find.byTooltip('Change language'));
    await tester.pumpAndSettle();

    expect(find.text('اختر تجربة العرض'), findsOneWidget);
    final direction = Directionality.of(
      tester.element(find.text('اختر تجربة العرض')),
    );
    expect(direction, TextDirection.rtl);
  });

  testWidgets('theme defaults to light and toggles to dark and back', (
    tester,
  ) async {
    await pumpDemoApp(tester);
    BuildContext ctx() => tester.element(find.text('Car Owner'));

    expect(Theme.of(ctx()).brightness, Brightness.light);
    await tester.tap(find.byTooltip('Dark'));
    await tester.pumpAndSettle();
    expect(Theme.of(ctx()).brightness, Brightness.dark);
    await tester.tap(find.byTooltip('Light'));
    await tester.pumpAndSettle();
    expect(Theme.of(ctx()).brightness, Brightness.light);
  });

  testWidgets('wide screens use a navigation rail for business roles', (
    tester,
  ) async {
    await pumpDemoApp(tester, size: const Size(1280, 800));
    await _tapText(tester, 'Service Center');

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  for (final locale in const [Locale('en'), Locale('ar')]) {
    testWidgets('root tabs: no overflow at 360dp, no back arrow ($locale)', (
      tester,
    ) async {
      await pumpDemoApp(tester, locale: locale);

      for (var role = 0; role < 3; role++) {
        final cards = find.byType(Card);
        await tester.ensureVisible(cards.at(role));
        await tester.pumpAndSettle();
        await tester.tap(cards.at(role));
        await tester.pumpAndSettle();

        final destinations = find.descendant(
          of: find.byType(NavigationBar),
          matching: find.byType(NavigationDestination),
        );
        final count = destinations.evaluate().length;
        expect(count, role == 0 ? 4 : 5); // car owner has no Garage tab
        for (var i = 0; i < count; i++) {
          await tester.tap(destinations.at(i));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.byType(BackButton), findsNothing, reason: 'tab $i');
        }

        // Switch role is the explicit way back to the selector.
        final switchRole = find.text(
          locale.languageCode == 'ar' ? 'تبديل دور العرض' : 'Switch demo role',
        );
        if (role > 0) {
          // Business roles: More → Settings (a nested screen).
          await tester.tap(find.byType(ListTile).last);
          await tester.pumpAndSettle();
        }
        await tester.ensureVisible(switchRole);
        await tester.pumpAndSettle();
        await tester.tap(switchRole);
        await tester.pumpAndSettle();
        expect(find.byType(NavigationBar), findsNothing);
      }
    });
  }
}
