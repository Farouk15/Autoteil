import 'package:autoteil/demo/data/demo_seed_data.dart';
import 'package:autoteil/demo/models/demo_business.dart';
import 'package:autoteil/demo/state/demo_controller.dart';
import 'package:autoteil/features/customer/centers/center_detail_screen.dart';
import 'package:autoteil/features/customer/garage/mileage_sheet.dart';
import 'package:autoteil/features/customer/garage/vehicle_detail_screen.dart';
import 'package:autoteil/features/customer/garage/vehicle_form_screen.dart';
import 'package:autoteil/features/customer/maintenance/maintenance_screen.dart';
import 'package:autoteil/features/customer/maintenance/manual_service_screen.dart';
import 'package:autoteil/features/customer/maintenance/record_detail_screen.dart';
import 'package:autoteil/features/customer/notifications/notifications_screen.dart';
import 'package:autoteil/features/customer/parts/part_detail_screen.dart';
import 'package:autoteil/features/customer/parts/parts_filter_sheet.dart';
import 'package:autoteil/features/customer/parts/store_detail_screen.dart';
import 'package:autoteil/features/customer/shared/contact_sheet.dart';
import 'package:autoteil/features/customer/shared/vehicle_switcher.dart';
import 'package:autoteil/demo/logic/discovery_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_demo_app.dart';

/// Opens every nested P2 screen and sheet at 360×740 and fails on any
/// layout overflow, in English and Arabic.
void main() {
  for (final locale in const [Locale('en'), Locale('ar')]) {
    testWidgets('P2 screens fit 360dp ($locale)', (tester) async {
      await pumpDemoApp(tester, locale: locale);
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      BuildContext ctx() => tester.element(find.byType(Scaffold).last);

      Future<void> settleAndCheck(String what, {bool scroll = true}) async {
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: what);
        final scrollable = find.byType(Scrollable);
        if (scroll && scrollable.evaluate().isNotEmpty) {
          await tester.fling(scrollable.last, const Offset(0, -2000), 3000);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$what (scrolled)');
        }
      }

      Future<void> open(Widget page) async {
        navigator.push(MaterialPageRoute<void>(builder: (_) => page));
        await settleAndCheck('$page');
        navigator.pop();
        await tester.pumpAndSettle();
      }

      Future<void> sheet(String what, void Function(BuildContext) show) async {
        show(ctx());
        await settleAndCheck(what, scroll: false);
        navigator.pop();
        await tester.pumpAndSettle();
      }

      await open(const VehicleDetailScreen(vehicleId: DemoIds.bmw));
      await open(const VehicleFormScreen());
      await open(const VehicleFormScreen(vehicleId: DemoIds.elantra));
      await open(const MaintenanceScreen(vehicleId: DemoIds.bmw));
      await open(const MaintenanceScreen(vehicleId: DemoIds.elantra));
      await open(
        const RecordDetailScreen(vehicleId: DemoIds.bmw, recordId: 'rec-bmw-2'),
      );
      await open(
        const RecordDetailScreen(vehicleId: DemoIds.bmw, recordId: 'rec-bmw-1'),
      );
      await open(const ManualServiceScreen(vehicleId: DemoIds.bmw));
      // With a pending access request card.
      DemoScope.read(ctx()).requestConsent('cust-apex-1');
      await open(const NotificationsScreen());
      for (final id in [DemoIds.apex, DemoIds.nile, DemoIds.prime]) {
        await open(CenterDetailScreen(businessId: id));
      }
      for (final id in ['prd-gearbox-alternator', 'prd-motorline-plugs']) {
        await open(PartDetailScreen(productId: id));
      }
      for (final id in [DemoIds.autoHub, DemoIds.gearBox, DemoIds.motorLine]) {
        await open(StoreDetailScreen(businessId: id));
      }

      final data = DemoScope.read(ctx()).data;
      await sheet(
        'mileage sheet',
        (c) => showMileageSheet(c, data.vehicleById(DemoIds.bmw)!),
      );
      await sheet('vehicle switcher', showVehicleSwitcher);
      await sheet(
        'contact sheet',
        (c) => showContactSheet(
          c,
          data.businesses(type: BusinessType.serviceCenter).first,
        ),
      );
      await sheet(
        'parts filters',
        (c) => showPartsFilterSheet(c, const PartsQuery()),
      );
    });
  }
}
