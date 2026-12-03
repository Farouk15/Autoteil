import 'package:autoteil/core/format/money.dart';
import 'package:autoteil/demo/data/demo_seed_data.dart';
import 'package:autoteil/demo/logic/demo_inputs.dart';
import 'package:autoteil/demo/models/demo_catalog.dart';
import 'package:autoteil/demo/models/localized_text.dart';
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

const _historyAdded =
    "A service entry was added to the customer's AutoTeil vehicle history (demo).";
const _historyWithheld =
    "Saved in this center's records only. It was not added to the customer's "
    'AutoTeil vehicle history because the customer has not approved access.';
const _belowCostLine =
    'Below purchase cost (EGP 500). This line sells at a loss; saving is '
    'still allowed.';
const _belowCostForm =
    'Selling price is below the purchase cost. Saving is still allowed.';

/// Steps 1–7 of the presenter flow: BMW customer, mileage, service + 2 oil.
Future<void> _createBmwInvoice(WidgetTester tester) async {
  await _tap(tester, find.widgetWithText(FilledButton, 'New demo invoice'));
  await _tap(tester, find.byType(DropdownButtonFormField<String?>));
  await _tapText(tester, 'Youssef Adel');
  await _tap(tester, find.widgetWithText(ChoiceChip, 'BMW 320i · DEMO-0001'));
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Current mileage (km)'),
    '69000',
  );
  await tester.pumpAndSettle();
  await _tap(tester, find.widgetWithText(OutlinedButton, 'Add service'));
  await _tapText(tester, 'Periodic maintenance');
  await _tap(tester, find.widgetWithText(OutlinedButton, 'Add part'));
  await _tapText(tester, 'Engine oil 5W-40 (4L)');
  await _tap(tester, find.byTooltip('Increase quantity').last);
  // Summary: 2,500 + 2 × 1,600.
  expect(find.text('EGP 5,700'), findsOneWidget);
  await _tap(tester, find.widgetWithText(FilledButton, 'Create Demo Invoice'));
}

/// Metric cards expose "label: value" to screen readers.
Finder _metric(String label, String value) => find.byWidgetPredicate(
  (w) => w is Semantics && w.properties.label == '$label: $value',
);

/// Scrolls the (lazy) dashboard from the top until the metric is built.
Future<void> _expectMetric(
  WidgetTester tester,
  String label,
  String value,
) async {
  final page = find.byType(Scrollable).first;
  await tester.fling(page, const Offset(0, 3000), 3000);
  await tester.pumpAndSettle();
  await tester.dragUntilVisible(
    _metric(label, value),
    page,
    const Offset(0, -200),
  );
  expect(_metric(label, value), findsOneWidget);
  await tester.fling(page, const Offset(0, 3000), 3000);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('presenter creates a mixed invoice end to end', (tester) async {
    final harness = await pumpDemoApp(tester);
    final data = harness.demo.data;
    final oilBefore = data.productById('prd-apex-oil')!.quantity;
    final historyBefore = data.historyOf(DemoIds.bmw).length;

    await _tapText(tester, 'Service Center');
    // Seed: two invoices in the last 30 days (EGP 350 + EGP 2,880).
    await _expectMetric(tester, 'Gross sales', 'EGP 3,230');
    await _expectMetric(tester, 'Invoices', '2');

    await _createBmwInvoice(tester);

    // 8. Success + preview. Consent was never approved, so the invoice is
    // kept in the center's records only.
    expect(find.text('Demo invoice created'), findsWidgets);
    expect(find.text('Demo Invoice — Not a Tax Invoice'), findsOneWidget);
    expect(find.text('DEMO-APX-0007'), findsOneWidget);
    expect(find.text(_historyAdded), findsNothing);
    expect(find.text(_historyWithheld), findsOneWidget);

    await _tap(tester, find.widgetWithText(FilledButton, 'Done'));

    // 9. Dashboard totals and recent list come from the saved invoice.
    await _expectMetric(tester, 'Gross sales', 'EGP 8,930');
    await _expectMetric(tester, 'Invoices', '3');
    await _tapNav(tester, 'Invoices');
    expect(find.textContaining('DEMO-APX-0007'), findsOneWidget);

    // 10. Stock decreased; 11. customer history untouched without consent.
    expect(data.productById('prd-apex-oil')!.quantity, oilBefore - 2);
    expect(data.historyOf(DemoIds.bmw).length, historyBefore);
    expect(data.vehicleById(DemoIds.bmw)!.mileageKm, 69000);
  });

  testWidgets('after customer approval the invoice reaches the history', (
    tester,
  ) async {
    final harness = await pumpDemoApp(tester);
    final data = harness.demo.data;
    final historyBefore = data.historyOf(DemoIds.bmw).length;

    await _tapText(tester, 'Service Center');
    await _tapNav(tester, 'Customers');
    await _tapText(tester, 'Youssef Adel');
    await _tap(tester, find.widgetWithText(OutlinedButton, 'Request access'));
    // The customer approves (customer-side UI: access_request_flow_test).
    harness.demo.respondToAccessRequest('cust-apex-1', approve: true);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await _tapNav(tester, 'Dashboard');

    await _createBmwInvoice(tester);

    expect(find.text(_historyAdded), findsOneWidget);
    expect(find.text(_historyWithheld), findsNothing);
    expect(data.historyOf(DemoIds.bmw).length, historyBefore + 1);
  });

  testWidgets('selling below cost shows a warning but still saves', (
    tester,
  ) async {
    final harness = await pumpDemoApp(tester);
    harness.demo.addProduct(
      DemoIds.apex,
      const ProductInput(
        name: LocalizedText.same('Clearance gasket'),
        brand: 'Demo',
        category: LocalizedText('Filters', 'الفلاتر'),
        condition: ProductCondition.newPart,
        purchaseCost: Money.egp(500),
        sellingPrice: Money.egp(400),
        lowStockThreshold: 1,
        initialQuantity: 3,
      ),
    );
    final before = harness.demo.data.invoicesOf(DemoIds.apex).length;

    await _tapText(tester, 'Service Center');
    await _tap(tester, find.widgetWithText(FilledButton, 'New demo invoice'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Customer name'),
      'Walk-in test',
    );
    await _tap(tester, find.widgetWithText(OutlinedButton, 'Add part'));
    // The picker list is lazy; search for the new part.
    await tester.enterText(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      ),
      'Clearance',
    );
    await tester.pumpAndSettle();
    await _tapText(tester, 'Clearance gasket');

    expect(find.text(_belowCostLine), findsOneWidget);

    await _tap(
      tester,
      find.widgetWithText(FilledButton, 'Create Demo Invoice'),
    );
    expect(find.text('Demo invoice created'), findsWidgets);
    expect(harness.demo.data.invoicesOf(DemoIds.apex).length, before + 1);
  });

  testWidgets('product form warns about a price below cost', (tester) async {
    final harness = await pumpDemoApp(tester);
    await _tapText(tester, 'Service Center');
    await _tapNav(tester, 'Inventory');
    await _tap(
      tester,
      find.widgetWithText(FloatingActionButton, 'Add product'),
    );

    Future<void> enter(String label, String value) async {
      final field = find.widgetWithText(TextFormField, label);
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      await tester.enterText(field, value);
      await tester.pumpAndSettle();
    }

    // Fill top to bottom so lazily built fields exist when reached.
    await enter('Product name', 'Clearance part');
    await enter('Manufacturer / brand', 'Demo');
    await _tap(tester, find.byType(DropdownButtonFormField<LocalizedText>));
    await _tap(tester, find.text('Filters').last);
    await enter('Purchase cost (EGP)', '500');
    await enter('Selling price (EGP)', '600');
    expect(find.text(_belowCostForm), findsNothing);

    await enter('Selling price (EGP)', '400');
    expect(find.text(_belowCostForm), findsOneWidget);

    // The warning does not block saving.
    final productsBefore = harness.demo.data.productsOf(DemoIds.apex).length;
    await enter('Initial quantity', '2');
    await _tap(tester, find.widgetWithText(FilledButton, 'Save'));
    expect(
      harness.demo.data.productsOf(DemoIds.apex).length,
      productsBefore + 1,
    );
    final saved = harness.demo.data.productsOf(DemoIds.apex).last;
    expect(saved.sellingPrice, const Money.egp(400));
    expect(saved.purchaseCost, const Money.egp(500));
  });

  testWidgets('cancelling an invoice leaves all data unchanged', (
    tester,
  ) async {
    final harness = await pumpDemoApp(tester);
    final data = harness.demo.data;
    final invoicesBefore = data.invoicesOf(DemoIds.apex).length;
    final oilBefore = data.productById('prd-apex-oil')!.quantity;

    await _tapText(tester, 'Service Center');
    await _tap(tester, find.widgetWithText(FilledButton, 'New demo invoice'));
    await _tap(tester, find.widgetWithText(OutlinedButton, 'Add part'));
    await _tapText(tester, 'Engine oil 5W-40 (4L)');

    // Back with unsaved lines asks first.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Discard this invoice?'), findsOneWidget);
    await _tap(tester, find.widgetWithText(FilledButton, 'Discard'));

    expect(find.text('New demo invoice'), findsOneWidget); // dashboard button
    expect(data.invoicesOf(DemoIds.apex).length, invoicesBefore);
    expect(data.productById('prd-apex-oil')!.quantity, oilBefore);
  });

  testWidgets('validation errors are shown instead of saving', (tester) async {
    final harness = await pumpDemoApp(tester);
    final before = harness.demo.data.invoicesOf(DemoIds.apex).length;

    await _tapText(tester, 'Service Center');
    await _tap(tester, find.widgetWithText(FilledButton, 'New demo invoice'));
    await _tap(
      tester,
      find.widgetWithText(FilledButton, 'Create Demo Invoice'),
    );

    expect(find.text('Select a customer or enter a name.'), findsOneWidget);
    expect(find.text('Add at least one service or part.'), findsOneWidget);
    expect(harness.demo.data.invoicesOf(DemoIds.apex).length, before);
  });

  testWidgets('the center can only request access; the customer answers', (
    tester,
  ) async {
    final harness = await pumpDemoApp(tester);
    await _tapText(tester, 'Service Center');
    await _tapNav(tester, 'Customers');
    await _tapText(tester, 'Youssef Adel');

    expect(find.textContaining('is private'), findsOneWidget);
    expect(find.text('Tyre rotation'), findsNothing);

    // No approve/reject actions exist on the center side.
    for (final label in [
      'Approve',
      'Reject',
      'Simulate approval',
      'Simulate rejection',
    ]) {
      expect(find.text(label), findsNothing, reason: label);
    }

    // Request: pending status, no further center action, history hidden.
    await _tap(tester, find.widgetWithText(OutlinedButton, 'Request access'));
    expect(find.textContaining('Access request sent'), findsOneWidget);
    expect(
      find.text('Access requested — awaiting customer (simulated)'),
      findsOneWidget,
    );
    expect(find.textContaining('Waiting for the customer'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Request access'), findsNothing);
    expect(find.text('Tyre rotation'), findsNothing);

    // The customer rejects (customer-side UI: access_request_flow_test).
    harness.demo.respondToAccessRequest('cust-apex-1', approve: false);
    await tester.pumpAndSettle();
    expect(find.text('Customer declined access (simulated)'), findsOneWidget);
    expect(find.text('Tyre rotation'), findsNothing);

    // The center may ask again; once the customer approves, the center
    // sees the history immediately.
    await _tap(tester, find.widgetWithText(OutlinedButton, 'Request access'));
    harness.demo.respondToAccessRequest('cust-apex-1', approve: true);
    await tester.pumpAndSettle();
    expect(find.text('Access approved (simulated)'), findsOneWidget);
    expect(find.text('Tyre rotation'), findsOneWidget);
  });

  testWidgets('inventory search, low-stock filter and stock adjustment', (
    tester,
  ) async {
    final harness = await pumpDemoApp(tester);
    await _tapText(tester, 'Service Center');
    await _tapNav(tester, 'Inventory');

    await _tap(tester, find.widgetWithText(ChoiceChip, 'Low stock'));
    expect(find.text('Front suspension link'), findsOneWidget);
    expect(find.text('Oil filter'), findsNothing);

    await _tap(tester, find.widgetWithText(ChoiceChip, 'All'));
    await tester.enterText(find.byType(TextField).first, 'filter');
    await tester.pumpAndSettle();
    expect(find.text('Oil filter'), findsOneWidget);
    expect(find.text('Front brake pads'), findsNothing);

    await _tapText(tester, 'Oil filter');
    await _tap(tester, find.widgetWithText(FilledButton, 'Adjust stock'));
    await _tap(tester, find.text('Remove'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Quantity'),
      '50',
    );
    await _tap(tester, find.widgetWithText(FilledButton, 'Save'));
    // Negative stock blocked; reason also required.
    expect(
      find.text('Stock cannot go below zero (available: 11).'),
      findsOneWidget,
    );
    expect(find.text('Required'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Quantity'), '1');
    await _tap(tester, find.widgetWithText(ActionChip, 'Damaged item'));
    await _tap(tester, find.widgetWithText(FilledButton, 'Save'));
    expect(harness.demo.data.productById('prd-apex-filter')!.quantity, 10);
    expect(find.text('Damaged item'), findsOneWidget); // adjustment history
  });

  testWidgets('reports show transparent gross profit on parts', (tester) async {
    await pumpDemoApp(tester);
    await _tapText(tester, 'Service Center');
    await _tap(tester, find.widgetWithText(OutlinedButton, 'Reports'));

    expect(find.text('Gross profit on parts'), findsWidgets);
    expect(find.text('EGP 3,630'), findsOneWidget);
    expect(find.textContaining('This is not net profit'), findsOneWidget);
    expect(find.textContaining('net profit', findRichText: true), findsWidgets);
  });

  testWidgets('services can be added locally', (tester) async {
    final harness = await pumpDemoApp(tester);
    await _tapText(tester, 'Service Center');
    await _tapNav(tester, 'More');
    await _tapText(tester, 'Services');
    await _tap(
      tester,
      find.widgetWithText(FloatingActionButton, 'Add service'),
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Service name'),
      'AC check',
    );
    await _tap(tester, find.text('Variable price'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Starting price (EGP)'),
      '300',
    );
    await _tap(tester, find.widgetWithText(FilledButton, 'Save'));

    expect(find.text('AC check'), findsOneWidget);
    expect(find.text('From EGP 300'), findsOneWidget);
    expect(harness.demo.data.servicesOf(DemoIds.apex), hasLength(6));
  });
}
