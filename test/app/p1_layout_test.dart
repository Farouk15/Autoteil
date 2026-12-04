import 'package:autoteil/demo/data/demo_seed_data.dart';
import 'package:autoteil/demo/state/demo_controller.dart';
import 'package:autoteil/features/business/customers/customer_detail_screen.dart';
import 'package:autoteil/features/business/customers/vehicle_intake_screen.dart';
import 'package:autoteil/features/business/inventory/product_detail_screen.dart';
import 'package:autoteil/features/business/inventory/product_form_screen.dart';
import 'package:autoteil/features/business/invoices/create_invoice_screen.dart';
import 'package:autoteil/features/business/invoices/invoice_screens.dart';
import 'package:autoteil/features/business/reports/reports_screen.dart';
import 'package:autoteil/features/business/services/services_screen.dart';
import 'package:autoteil/core/icons/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_demo_app.dart';
import '../helpers/app_icon_finder.dart';

/// Opens every nested P1 screen at 360dp and fails on any layout overflow.
void main() {
  for (final locale in const [Locale('en'), Locale('ar')]) {
    testWidgets('P1 screens fit 360dp ($locale)', (tester) async {
      await pumpDemoApp(tester, locale: locale);
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));

      Future<void> open(Widget page) async {
        navigator.push(MaterialPageRoute<void>(builder: (_) => page));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$page');
        // Scroll to the end to lay out every child.
        final scrollable = find.byType(Scrollable);
        if (scrollable.evaluate().isNotEmpty) {
          await tester.fling(scrollable.first, const Offset(0, -2000), 3000);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$page (scrolled)');
        }
      }

      Future<void> close() async {
        navigator.pop();
        await tester.pumpAndSettle();
      }

      final demo = DemoScope.read(tester.element(find.byType(Scaffold).first));

      await open(const CustomerDetailScreen(customerId: 'cust-apex-1'));
      demo.requestConsent('cust-apex-1');
      demo.respondToAccessRequest('cust-apex-1', approve: true);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'approved history');
      await close();

      await open(const VehicleIntakeScreen(businessId: DemoIds.apex));
      await close();
      await open(const ProductDetailScreen(productId: 'prd-apex-link'));
      await close();
      await open(const ProductFormScreen(businessId: DemoIds.apex));
      await close();
      await open(const ServicesScreen(businessId: DemoIds.apex));
      await close();
      await open(const ReportsScreen(businessId: DemoIds.apex));
      await close();
      await open(const InvoiceDetailScreen(invoiceId: 'inv-apex-1'));
      await close();

      // Create-invoice screen with a vehicle, mileage field and lines.
      await open(
        const CreateInvoiceScreen(
          businessId: DemoIds.apex,
          initialCustomerId: 'cust-apex-1',
        ),
      );
      await tester.tap(find.byType(ChoiceChip).first);
      await tester.pumpAndSettle();
      for (final icon in [AppIcon.service, AppIcon.addBox]) {
        final button = findAppIcon(icon).first;
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
        await tester.tap(find.byType(ListTile).first);
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull, reason: 'invoice with lines');
    });
  }
}
