import 'package:autoteil/demo/data/demo_seed_data.dart';
import 'package:autoteil/demo/state/demo_controller.dart';
import 'package:autoteil/features/business/inventory/product_detail_screen.dart';
import 'package:autoteil/features/business/inventory/product_form_screen.dart';
import 'package:autoteil/features/business/invoices/create_invoice_screen.dart';
import 'package:autoteil/features/business/invoices/invoice_screens.dart';
import 'package:autoteil/features/business/reports/reports_screen.dart';
import 'package:autoteil/features/customer/parts/part_detail_screen.dart';
import 'package:autoteil/core/icons/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_demo_app.dart';
import '../helpers/app_icon_finder.dart';

/// Opens every Spare Parts Store tab and nested screen at 360×740 and fails
/// on any layout overflow, in English (LTR) and Arabic (RTL).
void main() {
  for (final (locale, direction) in const [
    (Locale('en'), TextDirection.ltr),
    (Locale('ar'), TextDirection.rtl),
  ]) {
    testWidgets('P3 store screens fit 360dp ($locale)', (tester) async {
      await pumpDemoApp(tester, locale: locale);

      Future<void> check(String what) async {
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: what);
        final scrollable = find.byType(Scrollable);
        if (scrollable.evaluate().isNotEmpty) {
          await tester.fling(scrollable.last, const Offset(0, -3000), 3000);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$what (scrolled)');
        }
      }

      // Enter the store role from the selector (third role card).
      final roleCards = find.byType(Card);
      await tester.ensureVisible(roleCards.at(2));
      await tester.pumpAndSettle();
      await tester.tap(roleCards.at(2));
      await tester.pumpAndSettle();
      expect(
        Directionality.of(tester.element(find.byType(NavigationBar))),
        direction,
      );

      // Every bottom tab: Dashboard, Products, Invoices, Storefront, More.
      final tabs = find.byType(NavigationDestination);
      expect(tabs, findsNWidgets(5));
      for (var i = 0; i < 5; i++) {
        await tester.tap(tabs.at(i));
        await check('tab $i');
      }

      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      final demo = DemoScope.read(tester.element(find.byType(Scaffold).last));

      Future<void> open(Widget page) async {
        navigator.push(MaterialPageRoute<void>(builder: (_) => page));
        await check('$page');
        navigator.pop();
        await tester.pumpAndSettle();
      }

      await open(const ProductDetailScreen(productId: 'prd-autohub-filter'));
      await open(const ProductFormScreen(businessId: DemoIds.autoHub));
      await open(
        ProductFormScreen(
          businessId: DemoIds.autoHub,
          product: demo.data.productById('prd-autohub-link'),
        ),
      );
      await open(const ReportsScreen(businessId: DemoIds.autoHub));
      await open(const InvoiceDetailScreen(invoiceId: 'inv-autohub-2'));
      await open(
        const PartDetailScreen(productId: 'prd-autohub-pads', preview: true),
      );

      // Stock adjustment sheet.
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) =>
              const ProductDetailScreen(productId: 'prd-autohub-oil'),
        ),
      );
      await tester.pumpAndSettle();
      final adjust = find.byType(FilledButton).last;
      await tester.ensureVisible(adjust);
      await tester.pumpAndSettle();
      await tester.tap(adjust);
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'stock sheet');
      navigator.pop();
      await tester.pumpAndSettle();
      navigator.pop();
      await tester.pumpAndSettle();

      // Products-only sale with two lines.
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) =>
              const CreateInvoiceScreen(businessId: DemoIds.autoHub),
        ),
      );
      await tester.pumpAndSettle();
      expect(findAppIcon(AppIcon.service), findsNothing);
      for (var i = 0; i < 2; i++) {
        final addPart = findAppIcon(AppIcon.addBox).first;
        await tester.ensureVisible(addPart);
        await tester.pumpAndSettle();
        await tester.tap(addPart);
        await tester.pumpAndSettle();
        await tester.tap(find.byType(ListTile).at(i));
        await tester.pumpAndSettle();
      }
      await check('store invoice with lines');
    });
  }
}
