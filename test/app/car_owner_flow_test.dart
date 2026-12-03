import 'package:autoteil/core/widgets/layout.dart';
import 'package:autoteil/demo/data/demo_seed_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_demo_app.dart';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, String text) =>
    _tap(tester, find.text(text).last);

Future<void> _tapNav(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, String label, String value) async {
  final field = find.widgetWithText(TextFormField, label);
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.enterText(field, value);
  await tester.pumpAndSettle();
}

/// Types into the search field with [hint], scrolling it back into view.
Future<void> _search(WidgetTester tester, String hint, String text) async {
  final field = find.byWidgetPredicate(
    (w) => w is TextField && w.decoration?.hintText == hint,
    skipOffstage: false,
  );
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

Future<void> _back(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();
}

/// Metric cards expose "label: value" to screen readers.
Finder _metric(String label, String value) => find.byWidgetPredicate(
  (w) => w is Semantics && w.properties.label == '$label: $value',
);

const _centersHint = 'Search centers, areas or brands';
const _partsHint = 'Search parts, brands or categories';

/// Phone width with a tall view so lazily built lists are fully laid out;
/// overflow at real phone size is covered by p2_layout_test.dart.
const _tallPhone = Size(360, 2400);

Future<DemoHarness> _enterCarOwner(WidgetTester tester) async {
  final harness = await pumpDemoApp(tester, size: _tallPhone);
  await _tapText(tester, 'Car Owner');
  return harness;
}

void main() {
  testWidgets('home shows vehicle, spending, maintenance and notifications', (
    tester,
  ) async {
    await _enterCarOwner(tester);

    expect(find.text('BMW 320i'), findsOneWidget);
    expect(find.text('2 registered vehicles'), findsOneWidget);
    expect(_metric('Spent this year', 'EGP 4,730'), findsOneWidget);
    expect(_metric('Since joining AutoTeil', 'EGP 6,680'), findsOneWidget);
    // Only items needing attention are listed; pads are OK.
    expect(find.text('Air filter'), findsOneWidget);
    expect(find.text('Overdue'), findsOneWidget);
    expect(find.text('Engine oil'), findsOneWidget);
    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.text('Front brake pads'), findsNothing);
    expect(find.textContaining('are estimates'), findsOneWidget);

    await _tap(tester, find.byTooltip('2 unread notifications'));
    expect(find.text('Air filter due'), findsOneWidget);
    expect(find.textContaining('No real push notifications'), findsOneWidget);
    await _back(tester);
    expect(find.byTooltip('No unread notifications'), findsOneWidget);
  });

  testWidgets('switching vehicle in My Garage updates home', (tester) async {
    final harness = await _enterCarOwner(tester);
    expect(find.text('Switch vehicle'), findsNothing);
    await _tap(tester, find.widgetWithText(FilledButton, 'My Garage'));
    expect(find.widgetWithText(AppBar, 'My Garage'), findsOneWidget);
    await _tapText(tester, 'Hyundai Elantra');
    await _tap(
      tester,
      find.widgetWithText(OutlinedButton, 'Set as selected vehicle'),
    );
    await _back(tester); // vehicle detail
    await _back(tester); // garage

    expect(harness.demo.data.selectedVehicleId, DemoIds.elantra);
    expect(find.text('Hyundai Elantra'), findsOneWidget);
    expect(find.text('Due soon'), findsOneWidget);
  });

  testWidgets('home shortcuts open tabs and history', (tester) async {
    await _enterCarOwner(tester);
    // Garage is no longer a tab or a shortcut; it opens from My Garage.
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Garage'),
      ),
      findsNothing,
    );
    expect(find.widgetWithText(SurfaceCard, 'Garage'), findsNothing);
    await _tap(tester, find.widgetWithText(SurfaceCard, 'Centers'));
    expect(find.widgetWithText(AppBar, 'Centers'), findsOneWidget);

    await _tapNav(tester, 'Home');
    await _tap(tester, find.text('Service history'));
    expect(find.text('Maintenance reminders'), findsOneWidget);
  });

  testWidgets('garage: add, edit, select and update mileage', (tester) async {
    final harness = await _enterCarOwner(tester);
    final data = harness.demo.data;
    await _tap(tester, find.widgetWithText(FilledButton, 'My Garage'));
    expect(find.byType(BackButton), findsOneWidget); // pushed, not a tab

    // Add.
    await _tap(
      tester,
      find.widgetWithText(FloatingActionButton, 'Add vehicle'),
    );
    await _tap(tester, find.widgetWithText(FilledButton, 'Save'));
    expect(find.text('Required'), findsWidgets, reason: 'validation');
    await _enter(tester, 'Make', 'Kia');
    await _enter(tester, 'Model', 'Sportage');
    await _enter(tester, 'Model year', '2022');
    await _enter(tester, 'Engine (e.g. 1.6L)', '1.6L');
    await _enter(tester, 'Current mileage (km)', '30500');
    await _tap(tester, find.widgetWithText(FilledButton, 'Save'));
    expect(find.text('Kia Sportage'), findsOneWidget);
    expect(find.text('3 registered vehicles'), findsOneWidget);

    // Select it.
    await _tapText(tester, 'Kia Sportage');
    await _tap(
      tester,
      find.widgetWithText(OutlinedButton, 'Set as selected vehicle'),
    );
    expect(data.vehicleById(data.selectedVehicleId)!.model, 'Sportage');

    // Edit.
    await _tap(tester, find.byTooltip('Edit vehicle'));
    await _enter(tester, 'Model year', '2023');
    await _tap(tester, find.widgetWithText(FilledButton, 'Save'));
    expect(data.vehicleById(data.selectedVehicleId)!.year, 2023);
    expect(find.text('2023'), findsOneWidget);

    // Mileage: lower rejected, higher saved.
    await _tap(tester, find.widgetWithText(FilledButton, 'Update mileage'));
    await _enter(tester, 'New mileage (km)', '1000');
    await _tap(tester, find.widgetWithText(FilledButton, 'Save'));
    expect(
      find.text('Mileage cannot be lower than the last recorded 30,500 km.'),
      findsOneWidget,
    );
    await _enter(tester, 'New mileage (km)', '31200');
    await _tap(tester, find.widgetWithText(FilledButton, 'Save'));
    expect(find.text('31,200 km'), findsOneWidget);
    expect(data.vehicleById(data.selectedVehicleId)!.mileageKm, 31200);
  });

  testWidgets('past service is added to history and updates summaries', (
    tester,
  ) async {
    final harness = await _enterCarOwner(tester);
    await _tap(tester, find.text('View all'));
    await _tap(
      tester,
      find.widgetWithText(FloatingActionButton, 'Add past service'),
    );

    await _enter(tester, 'Service performed', 'Air filter replaced');
    await _enter(tester, 'Mileage at service (km)', '68400');
    await _enter(tester, 'Amount (EGP, optional)', '600');
    await _enter(tester, 'Parts replaced (optional)', 'Engine air filter');
    await _tap(tester, find.byType(DropdownButtonFormField<String?>));
    await _tapText(tester, 'Air filter');
    await _tap(tester, find.widgetWithText(FilledButton, 'Save'));

    // History and reminders on the maintenance screen.
    expect(find.text('Air filter replaced'), findsOneWidget);
    expect(find.text('Overdue'), findsNothing);
    expect(harness.demo.data.historyOf(DemoIds.bmw), hasLength(4));

    // Home summary.
    await _back(tester);
    expect(_metric('Spent this year', 'EGP 5,330'), findsOneWidget);
    expect(find.text('Air filter'), findsNothing);
  });

  testWidgets('history entry shows services, parts and provider', (
    tester,
  ) async {
    await _enterCarOwner(tester);
    await _tap(tester, find.text('Service history'));
    await _tapText(tester, 'Periodic maintenance');

    expect(find.text('Service details'), findsOneWidget);
    expect(find.text('Apex German Auto'), findsOneWidget);
    expect(find.text('62,000 km'), findsOneWidget);
    expect(find.text('EGP 4,480'), findsOneWidget);
    expect(find.text('Periodic maintenance'), findsWidgets);
    expect(find.text('Engine oil 5W-40 (4L)\nOil filter'), findsOneWidget);
    expect(find.text('From demo invoice DEMO-APX-0001'), findsOneWidget);
  });

  testWidgets('service centers: search, filter, detail and contact', (
    tester,
  ) async {
    await _enterCarOwner(tester);
    await _tapNav(tester, 'Centers');
    expect(find.text('Apex German Auto'), findsOneWidget);

    await _search(tester, _centersHint, 'nasr');
    expect(find.text('Nile Motor Works'), findsOneWidget);
    expect(find.text('Apex German Auto'), findsNothing);
    await _search(tester, _centersHint, '');

    await _tap(tester, find.byType(DropdownButtonFormField<String?>));
    await _tapText(tester, 'Hyundai');
    expect(find.text('Apex German Auto'), findsNothing);
    expect(find.text('Prime Garage'), findsOneWidget);

    await _tapText(tester, 'Prime Garage');
    expect(find.text('Services and indicative prices'), findsOneWidget);
    expect(find.text('Indicative demo price'), findsOneWidget);
    expect(find.textContaining('no appointment booking'), findsOneWidget);

    await _tap(tester, find.widgetWithText(FilledButton, 'Contact'));
    expect(find.text('Contact Prime Garage'), findsOneWidget);
    expect(find.textContaining('No call or message is made'), findsOneWidget);
    await _tap(tester, find.widgetWithText(FilledButton, 'Close'));
    expect(find.text('Contact Prime Garage'), findsNothing);

    // Clear filters restores the full list.
    await _back(tester);
    await _tap(tester, find.widgetWithText(TextButton, 'Clear filters'));
    expect(find.text('Apex German Auto'), findsOneWidget);
  });

  testWidgets('spare parts: search and filter only, product and store', (
    tester,
  ) async {
    await _enterCarOwner(tester);
    await _tapNav(tester, 'Parts');
    expect(find.text('14 parts found'), findsOneWidget);

    await _tap(tester, find.widgetWithText(FilterChip, 'Fits my BMW 320i'));
    expect(find.text('12 parts found'), findsOneWidget);

    await _search(tester, _partsHint, 'pads');
    expect(find.text('3 parts found'), findsOneWidget);
    await _search(tester, _partsHint, '');

    await _tap(tester, find.widgetWithText(ActionChip, 'Filters'));
    await _tap(tester, find.widgetWithText(FilterChip, 'Used'));
    await _tap(tester, find.widgetWithText(FilledButton, 'Show results'));
    expect(find.text('1 part found'), findsOneWidget);
    expect(find.widgetWithText(ActionChip, 'Filters (1)'), findsOneWidget);

    await _tapText(tester, 'Alternator');
    expect(find.text('Fits your BMW 320i'), findsOneWidget);
    expect(find.text('Indicative demo price'), findsOneWidget);

    await _tapText(tester, 'GearBox Spare Parts');
    expect(find.text('Products from this store'), findsOneWidget);
    await _tap(tester, find.widgetWithText(FilledButton, 'Contact'));
    expect(find.text('Contact GearBox Spare Parts'), findsOneWidget);
    await _tap(tester, find.widgetWithText(FilledButton, 'Close'));

    // Search-and-filter only: no comparison, cart or order controls.
    for (final word in ['Compare', 'Add to cart', 'Order', 'Checkout', 'Buy']) {
      expect(find.textContaining(word), findsNothing, reason: word);
    }
  });

  testWidgets('owner history stays private from the service center', (
    tester,
  ) async {
    await _enterCarOwner(tester);
    await _tap(tester, find.text('Service history'));
    await _tap(
      tester,
      find.widgetWithText(FloatingActionButton, 'Add past service'),
    );
    await _enter(tester, 'Service performed', 'Private wash');
    await _enter(tester, 'Mileage at service (km)', '68000');
    await _tap(tester, find.widgetWithText(FilledButton, 'Save'));
    expect(find.text('Private wash'), findsOneWidget);

    // Leave the role and enter the service center.
    await _back(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await _tap(tester, find.widgetWithText(FilledButton, 'Leave'));
    await _tapText(tester, 'Service Center');
    await _tapNav(tester, 'Customers');
    await _tapText(tester, 'Youssef Adel');

    expect(find.textContaining('is private'), findsOneWidget);
    expect(find.text('Private wash'), findsNothing);
    expect(find.text('Tyre rotation'), findsNothing);
  });
}
