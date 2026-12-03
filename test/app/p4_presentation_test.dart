import 'dart:convert';
import 'dart:io';

import 'package:autoteil/core/format/money.dart';
import 'package:autoteil/demo/data/demo_seed_data.dart';
import 'package:autoteil/demo/logic/demo_inputs.dart';
import 'package:autoteil/demo/models/demo_catalog.dart';
import 'package:autoteil/demo/models/localized_text.dart';
import 'package:autoteil/demo/state/demo_controller.dart';
import 'package:autoteil/features/business/customers/vehicle_intake_screen.dart';
import 'package:autoteil/features/business/inventory/product_form_screen.dart';
import 'package:autoteil/features/business/invoices/create_invoice_screen.dart';
import 'package:autoteil/features/business/invoices/invoice_screens.dart';
import 'package:autoteil/features/customer/garage/mileage_sheet.dart';
import 'package:autoteil/features/customer/garage/vehicle_form_screen.dart';
import 'package:autoteil/features/customer/maintenance/manual_service_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_demo_app.dart';

/// P4 presentation checks (DEMO_IMPLEMENTATION.md §6 Priority 4): every
/// role in both languages and themes, wide layouts, keyboard, labels,
/// no dead buttons, demo mode and reset.

/// Role cards on the selector, in order: car owner, center, store.
const _roles = ['owner', 'center', 'store'];

Future<void> _enterRole(WidgetTester tester, int role) async {
  final card = find.byType(Card).at(role);
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  await tester.tap(card);
  await tester.pumpAndSettle();
}

/// Leaves a role root through the exit confirmation (any language).
Future<void> _leaveRole(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(FilledButton),
    ),
  );
  await tester.pumpAndSettle();
}

/// Tappable destinations of the bottom bar or, on wide screens, the rail.
Finder _destinations() {
  final bar = find.byType(NavigationDestination);
  if (bar.evaluate().isNotEmpty) return bar;
  return find.descendant(
    of: find.byType(NavigationRail),
    matching: find.byType(Text),
  );
}

/// Visible buttons that look actionable but do nothing.
List<String> _deadButtons(WidgetTester tester) => [
  for (final e in find.byType(ButtonStyleButton).evaluate())
    if ((e.widget as ButtonStyleButton).onPressed == null) '${e.widget}',
  for (final e in find.byType(IconButton).evaluate())
    if ((e.widget as IconButton).onPressed == null) '${e.widget}',
  for (final e in find.byType(FloatingActionButton).evaluate())
    if ((e.widget as FloatingActionButton).onPressed == null) '${e.widget}',
];

/// Opens every root tab of every role and checks layout and buttons.
Future<void> _visitAllRoles(WidgetTester tester, String label) async {
  for (var role = 0; role < _roles.length; role++) {
    await _enterRole(tester, role);
    final count = _destinations().evaluate().length;
    // Car owner: Home, Centers, Parts, Profile; businesses have five.
    expect(
      count,
      role == 0 ? 4 : 5,
      reason: '${_roles[role]} destinations ($label)',
    );
    for (var i = 0; i < count; i++) {
      await tester.tap(_destinations().at(i));
      await tester.pumpAndSettle();
      final where = '${_roles[role]} tab $i ($label)';
      expect(tester.takeException(), isNull, reason: where);
      expect(_deadButtons(tester), isEmpty, reason: where);
      final scrollable = find.byType(Scrollable);
      if (scrollable.evaluate().isNotEmpty) {
        await tester.fling(scrollable.first, const Offset(0, -3000), 3000);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$where (scrolled)');
        expect(_deadButtons(tester), isEmpty, reason: '$where (scrolled)');
      }
    }
    await tester.tap(_destinations().first);
    await tester.pumpAndSettle();
    await _leaveRole(tester);
  }
}

void main() {
  group('every role, language and theme at 360dp', () {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      for (final theme in const [ThemeMode.dark, ThemeMode.light]) {
        testWidgets('${locale.languageCode} ${theme.name}', (tester) async {
          final harness = await pumpDemoApp(tester, locale: locale);
          harness.settings.setThemeMode(theme);
          await tester.pumpAndSettle();
          final context = tester.element(find.byType(Scaffold).first);
          expect(
            Theme.of(context).brightness,
            theme == ThemeMode.dark ? Brightness.dark : Brightness.light,
          );
          expect(
            Directionality.of(context),
            locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          );
          await _visitAllRoles(tester, '${locale.languageCode} ${theme.name}');
        });
      }
    }
  });

  group('wide layouts (tablet / web)', () {
    for (final size in const [Size(1280, 800), Size(800, 1280)]) {
      testWidgets('${size.width.toInt()}×${size.height.toInt()}', (
        tester,
      ) async {
        await pumpDemoApp(tester, size: size);
        await _visitAllRoles(tester, '$size');
      });
    }

    testWidgets('business roles switch to a navigation rail', (tester) async {
      await pumpDemoApp(tester, size: const Size(1280, 800));
      await _enterRole(tester, 1);
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });
  });

  group('keyboard', () {
    /// A 360×740 phone with the on-screen keyboard open.
    Future<NavigatorState> pumpWithKeyboard(WidgetTester tester) async {
      await pumpDemoApp(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: 320);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      return tester.state<NavigatorState>(find.byType(Navigator).first);
    }

    testWidgets('forms stay usable with the keyboard open', (tester) async {
      final navigator = await pumpWithKeyboard(tester);
      final forms = <Widget>[
        const VehicleFormScreen(),
        const ManualServiceScreen(vehicleId: DemoIds.bmw),
        const ProductFormScreen(businessId: DemoIds.apex),
        const VehicleIntakeScreen(businessId: DemoIds.apex),
      ];
      for (final form in forms) {
        navigator.push(MaterialPageRoute<void>(builder: (_) => form));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$form');
        // The save button at the end of the form scrolls above the keyboard.
        final save = find.byType(FilledButton).last;
        await tester.ensureVisible(save);
        await tester.pumpAndSettle();
        expect(save.hitTestable(), findsOneWidget, reason: '$form save');
        navigator.pop();
        await tester.pumpAndSettle();
      }

      // The invoice confirm bar sits above the keyboard.
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => const CreateInvoiceScreen(businessId: DemoIds.apex),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'create invoice');
      expect(
        find.widgetWithText(FilledButton, 'Create Demo Invoice').hitTestable(),
        findsOneWidget,
      );
    });

    testWidgets('the mileage sheet rises above the keyboard', (tester) async {
      await pumpWithKeyboard(tester);
      final context = tester.element(find.byType(Scaffold).first);
      showMileageSheet(
        context,
        DemoScope.read(context).data.vehicleById(DemoIds.bmw)!,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final field = find.byType(TextFormField);
      expect(field.hitTestable(), findsOneWidget);
      final save = find.byType(FilledButton).last;
      await tester.ensureVisible(save);
      expect(save.hitTestable(), findsOneWidget);
    });
  });

  group('labels', () {
    Map<String, dynamic> arb(String lang) =>
        jsonDecode(File('lib/core/l10n/app_$lang.arb').readAsStringSync())
            as Map<String, dynamic>;
    // Named placeholders only ({name} or {count, plural, …}), not ICU
    // plural text such as "=1{1 part found}".
    Set<String> placeholders(String s) => {
      for (final m in RegExp(r'\{([A-Za-z_]\w*)[},]').allMatches(s))
        m.group(1)!,
    };

    test('every English label has an Arabic translation', () {
      final en = arb('en');
      final ar = arb('ar');
      final keys = en.keys.where((k) => !k.startsWith('@'));
      expect(ar.keys.where((k) => !k.startsWith('@')).toSet(), keys.toSet());
      // Brand, language names and a numeric range are intentionally equal.
      const sameByDesign = {'appTitle', 'languageEnglish', 'priceBetween'};
      for (final k in keys) {
        final value = ar[k] as String;
        expect(value.trim(), isNotEmpty, reason: k);
        expect(placeholders(value), placeholders(en[k] as String), reason: k);
        if (!sameByDesign.contains(k)) {
          expect(
            RegExp(r'[؀-ۿ]').hasMatch(value),
            isTrue,
            reason: '$k is not translated',
          );
        }
      }
    });
  });

  group('demo mode and empty states', () {
    testWidgets('demo mode is identifiable in every role', (tester) async {
      await pumpDemoApp(tester, size: const Size(360, 2400));
      expect(find.text('Demo mode'), findsOneWidget); // role selector

      // Car owner: Profile; businesses: More → Settings.
      await _enterRole(tester, 0);
      await tester.tap(_destinations().last);
      await tester.pumpAndSettle();
      expect(find.text('Demo mode'), findsOneWidget);
      await tester.tap(_destinations().first);
      await tester.pumpAndSettle();
      await _leaveRole(tester);

      for (final role in [1, 2]) {
        await _enterRole(tester, role);
        await tester.tap(_destinations().last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Settings'));
        await tester.pumpAndSettle();
        expect(find.text('Demo mode'), findsOneWidget);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        await tester.tap(_destinations().first);
        await tester.pumpAndSettle();
        await _leaveRole(tester);
      }
    });

    testWidgets('an unknown invoice shows an empty state, not a blank page', (
      tester,
    ) async {
      await pumpDemoApp(tester);
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .push(
            MaterialPageRoute<void>(
              builder: (_) => const InvoiceDetailScreen(invoiceId: 'missing'),
            ),
          );
      await tester.pumpAndSettle();
      expect(find.text('No matching results'), findsOneWidget);
    });
  });

  group('reset demo data', () {
    testWidgets('a parts filter on a brand removed by reset does not crash', (
      tester,
    ) async {
      final harness = await pumpDemoApp(tester, size: const Size(360, 2400));
      // The store lists a product under a new brand.
      harness.demo.addProduct(
        DemoIds.autoHub,
        const ProductInput(
          name: LocalizedText.same('Cabin air filter'),
          brand: 'ZetaBrand',
          category: LocalizedText('Filters', 'الفلاتر'),
          condition: ProductCondition.newPart,
          purchaseCost: Money.egp(150),
          sellingPrice: Money.egp(260),
          lowStockThreshold: 2,
          initialQuantity: 5,
        ),
      );

      // The car owner filters by that brand.
      await _enterRole(tester, 0);
      await tester.tap(find.text('Parts').last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ActionChip, 'Filters'));
      await tester.pumpAndSettle();
      final brand = find.byType(DropdownButtonFormField<String?>);
      await tester.ensureVisible(brand);
      await tester.pumpAndSettle();
      await tester.tap(brand);
      await tester.pumpAndSettle();
      await tester.tap(find.text('ZetaBrand').last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Show results'));
      await tester.pumpAndSettle();
      expect(find.text('1 part found'), findsOneWidget);

      // Reset from the Profile tab removes the product and its brand.
      await tester.tap(find.text('Profile').last);
      await tester.pumpAndSettle();
      final reset = find.text('Reset demo data');
      await tester.ensureVisible(reset);
      await tester.pumpAndSettle();
      await tester.tap(reset);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Reset'));
      await tester.pumpAndSettle();
      expect(harness.demo.data.productsOf(DemoIds.autoHub).length, 4);

      // Reopening the filters works and shows the brand as "Any".
      await tester.tap(find.text('Parts').last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ActionChip, 'Filters (1)'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('ZetaBrand'), findsNothing);
      await tester.tap(find.widgetWithText(FilledButton, 'Show results'));
      await tester.pumpAndSettle();
      expect(find.text('14 parts found'), findsOneWidget);
    });

    testWidgets('reset from each business role restores all roles\' data', (
      tester,
    ) async {
      final harness = await pumpDemoApp(tester, size: const Size(360, 2400));
      final demo = harness.demo;
      final seedInvoices = {
        for (final id in [DemoIds.apex, DemoIds.autoHub])
          id: demo.data.invoicesOf(id).length,
      };

      for (final role in [1, 2]) {
        // Change data across all three roles.
        demo
          ..selectVehicle(DemoIds.elantra)
          ..updateMileage(DemoIds.elantra, 50000)
          ..markNotificationsRead()
          ..requestConsent('cust-apex-1')
          ..adjustStock(
            productId: 'prd-autohub-oil',
            quantityDelta: -2,
            reason: 'Damaged item',
          );

        await _enterRole(tester, role);
        await tester.tap(_destinations().last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Settings'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Reset demo data'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Reset'));
        await tester.pumpAndSettle();
        expect(find.text('Demo data has been reset.'), findsOneWidget);

        final data = demo.data;
        expect(data.selectedVehicleId, DemoIds.bmw, reason: 'role $role');
        expect(data.vehicleById(DemoIds.elantra)!.mileageKm, 42100);
        expect(data.notifications.every((n) => !n.isRead), isFalse);
        expect(data.pendingAccessRequests(DemoIds.carOwner), isEmpty);
        expect(data.productById('prd-autohub-oil')!.quantity, 20);
        expect(data.stockAdjustmentsOf(DemoIds.autoHub), isEmpty);
        for (final e in seedInvoices.entries) {
          expect(data.invoicesOf(e.key).length, e.value);
        }

        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        await tester.tap(_destinations().first);
        await tester.pumpAndSettle();
        await _leaveRole(tester);
      }
    });
  });
}
