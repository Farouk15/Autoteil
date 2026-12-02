import 'package:autoteil/core/format/money.dart';
import 'package:autoteil/demo/data/demo_seed_data.dart';
import 'package:autoteil/demo/models/localized_text.dart';
import 'package:autoteil/features/customer/parts/part_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_demo_app.dart';

/// Tall phone so lazily built lists are fully laid out; 360dp overflow is
/// checked separately in p3_layout_test.
const _tallPhone = Size(360, 2400);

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

/// Pops nested screens, then leaves the role via the exit confirmation.
Future<void> _leaveRole(WidgetTester tester) async {
  while (find.byType(BackButton).evaluate().isNotEmpty) {
    await tester.tap(find.byType(BackButton).first);
    await tester.pumpAndSettle();
  }
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
  await _tap(tester, find.widgetWithText(FilledButton, 'Leave'));
}

/// Metric cards expose "label: value" to screen readers.
Finder _metric(String label, String value) => find.byWidgetPredicate(
  (w) => w is Semantics && w.properties.label == '$label: $value',
);

/// The AutoHub card among customer search results.
Finder _autoHubCard(String productName) => find.ancestor(
  of: find.text('AutoHub Parts · Nasr City'),
  matching: find.byWidgetPredicate(
    (w) => w is PartCard && w.product.name.en == productName,
  ),
);

void main() {
  testWidgets('add product, adjust stock and record a products-only sale', (
    tester,
  ) async {
    final harness = await pumpDemoApp(tester, size: _tallPhone);
    final data = harness.demo.data;

    await _tapText(tester, 'Spare Parts Store');
    // Seed: one AutoHub sale in the last 30 days (2 × … = EGP 1,770).
    expect(_metric('Gross sales', 'EGP 1,770'), findsOneWidget);
    expect(_metric('Invoices', '1'), findsOneWidget);
    expect(_metric('Products', '4'), findsOneWidget);
    expect(_metric('Low stock', '1'), findsOneWidget);
    expect(_metric('Customers', '0'), findsNothing);

    // 1. Add a product.
    await _tapNav(tester, 'Products');
    expect(find.widgetWithText(AppBar, 'Products'), findsOneWidget);
    await _tap(
      tester,
      find.widgetWithText(FloatingActionButton, 'Add product'),
    );
    await _enter(tester, 'Product name', 'Cabin air filter');
    await _enter(tester, 'Manufacturer / brand', 'DemoBrand');
    await _tap(tester, find.byType(DropdownButtonFormField<LocalizedText>));
    await _tap(tester, find.text('Filters').last);
    await _enter(tester, 'Purchase cost (EGP)', '150');
    await _enter(tester, 'Selling price (EGP)', '260');
    await _enter(tester, 'Initial quantity', '5');
    await _enter(
      tester,
      'Compatible vehicles (optional)',
      'Hyundai Elantra (2019–2023)',
    );
    await _tap(tester, find.widgetWithText(FilledButton, 'Save'));
    expect(find.text('Cabin air filter'), findsOneWidget);
    final added = data.productsOf(DemoIds.autoHub).last;
    expect(added.name.en, 'Cabin air filter');
    expect(added.quantity, 5);

    // 2. Adjust stock with a reason.
    await _tapText(tester, 'Cabin air filter');
    await _tap(tester, find.widgetWithText(FilledButton, 'Adjust stock'));
    await _tap(tester, find.text('Remove'));
    await _enter(tester, 'Quantity', '1');
    await _tap(tester, find.widgetWithText(ActionChip, 'Damaged item'));
    await _tap(tester, find.widgetWithText(FilledButton, 'Save'));
    expect(data.productById(added.id)!.quantity, 4);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // 3. Products-only sale: no services, customer records or vehicles.
    await _tapNav(tester, 'Dashboard');
    await _tap(tester, find.widgetWithText(FilledButton, 'New demo invoice'));
    expect(find.widgetWithText(OutlinedButton, 'Add service'), findsNothing);
    expect(find.byType(DropdownButtonFormField<String?>), findsNothing);
    expect(find.byType(ChoiceChip), findsNothing);

    // Validation: a name and at least one line are required.
    await _tap(
      tester,
      find.widgetWithText(FilledButton, 'Create Demo Invoice'),
    );
    expect(find.text('Select a customer or enter a name.'), findsOneWidget);
    expect(data.invoicesOf(DemoIds.autoHub).length, 4);

    await _enter(tester, 'Customer name', 'Walk-in buyer');
    await _tap(tester, find.widgetWithText(OutlinedButton, 'Add part'));
    await _tapText(tester, 'Cabin air filter');
    await _tap(tester, find.byTooltip('Increase quantity').last);
    expect(find.text('EGP 520'), findsWidgets); // 2 × 260
    await _tap(
      tester,
      find.widgetWithText(FilledButton, 'Create Demo Invoice'),
    );

    expect(find.text('Demo invoice created'), findsWidgets);
    expect(find.textContaining('DEMO-AHP-0005'), findsWidgets);
    await _tap(tester, find.widgetWithText(FilledButton, 'Done'));

    // 4. Dashboard and stock are derived from the saved invoice.
    expect(data.productById(added.id)!.quantity, 2);
    expect(_metric('Gross sales', 'EGP 2,290'), findsOneWidget);
    expect(_metric('Invoices', '2'), findsOneWidget);
    expect(_metric('Products', '5'), findsOneWidget);
    expect(_metric('Low stock', '2'), findsOneWidget);

    await _tapNav(tester, 'Invoices');
    expect(find.textContaining('DEMO-AHP-0005'), findsOneWidget);
  });

  testWidgets('store edits reach customer search and the storefront', (
    tester,
  ) async {
    final harness = await pumpDemoApp(tester, size: _tallPhone);
    final data = harness.demo.data;

    // Store: raise the oil filter price and sell out the brake pads.
    await _tapText(tester, 'Spare Parts Store');
    await _tapNav(tester, 'Products');
    await _tapText(tester, 'Oil filter');
    await _tap(tester, find.byTooltip('Edit product'));
    await _enter(tester, 'Selling price (EGP)', '350');
    await _tap(tester, find.widgetWithText(FilledButton, 'Save'));
    expect(
      data.productById('prd-autohub-filter')!.sellingPrice,
      const Money.egp(350),
    );
    harness.demo.adjustStock(
      productId: 'prd-autohub-pads',
      quantityDelta: -12,
      reason: 'Damaged item',
    );
    await tester.pumpAndSettle();

    // Storefront preview shows the same live data, without a back arrow
    // or any car owner's vehicle.
    await _leaveToStorefront(tester);
    expect(find.byType(BackButton), findsNothing);
    expect(find.textContaining('this is how car owners see'), findsOneWidget);
    expect(
      find.descendant(
        of: _storefrontCard('Oil filter'),
        matching: find.text('EGP 350'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: _storefrontCard('Front brake pads'),
        matching: find.text('Out of stock'),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Compatible with: '), findsWidgets);
    expect(find.textContaining('Fits my'), findsNothing);

    await _tap(tester, find.widgetWithText(FilledButton, 'Contact'));
    expect(find.text('01X-XXXX-2001'), findsWidgets);
    await _tap(tester, find.widgetWithText(FilledButton, 'Close'));

    await _tapText(tester, 'Oil filter');
    expect(find.textContaining('Fits my'), findsNothing);
    expect(find.textContaining('Not listed for'), findsNothing);
    expect(find.text('Store'), findsNothing); // already in the store
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Car owner: customer search shows the new price and availability.
    await _leaveRole(tester);
    await _tapText(tester, 'Car Owner');
    await _tapNav(tester, 'Parts');
    final search = find.widgetWithText(
      TextField,
      'Search parts, brands or categories',
    );
    await tester.enterText(search, 'oil filter');
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: _autoHubCard('Oil filter'),
        matching: find.text('EGP 350'),
      ),
      findsOneWidget,
    );
    await tester.enterText(search, 'brake pads');
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: _autoHubCard('Front brake pads'),
        matching: find.text('Out of stock'),
      ),
      findsOneWidget,
    );
    // No cart, order or comparison controls appear.
    for (final label in ['Add to cart', 'Order', 'Buy', 'Compare']) {
      expect(find.text(label), findsNothing, reason: label);
    }
  });

  testWidgets('store reports omit services; reset restores the store', (
    tester,
  ) async {
    final harness = await pumpDemoApp(tester, size: _tallPhone);
    final data = harness.demo.data;
    final oil = data.productById('prd-autohub-oil')!.quantity;

    await _tapText(tester, 'Spare Parts Store');
    await _tapNav(tester, 'More');
    await _tapText(tester, 'Reports');
    expect(find.text('Most frequent services'), findsNothing);
    expect(find.text('Service revenue'), findsNothing);
    expect(find.text('Top-selling parts'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // A sale changes the data …
    await _tapNav(tester, 'Dashboard');
    await _tap(tester, find.widgetWithText(FilledButton, 'New demo invoice'));
    await _enter(tester, 'Customer name', 'Walk-in buyer');
    await _tap(tester, find.widgetWithText(OutlinedButton, 'Add part'));
    await _tapText(tester, 'Engine oil 5W-40 (4L)');
    await _tap(
      tester,
      find.widgetWithText(FilledButton, 'Create Demo Invoice'),
    );
    await _tap(tester, find.widgetWithText(FilledButton, 'Done'));
    expect(data.productById('prd-autohub-oil')!.quantity, oil - 1);
    expect(_metric('Invoices', '2'), findsOneWidget);

    // … and Reset demo data restores it.
    await _tapNav(tester, 'More');
    await _tapText(tester, 'Settings');
    await _tapText(tester, 'Reset demo data');
    await tester.tap(find.widgetWithText(FilledButton, 'Reset'));
    await tester.pumpAndSettle();
    expect(data.productById('prd-autohub-oil')!.quantity, oil);
    expect(data.invoicesOf(DemoIds.autoHub).length, 4);
  });
}

/// From any store screen, open the Storefront tab.
Future<void> _leaveToStorefront(WidgetTester tester) async {
  while (find.byType(BackButton).evaluate().isNotEmpty) {
    await tester.tap(find.byType(BackButton).first);
    await tester.pumpAndSettle();
  }
  await _tapNav(tester, 'Storefront');
}

Finder _storefrontCard(String productName) => find.byWidgetPredicate(
  (w) => w is PartCard && w.preview && w.product.name.en == productName,
);
