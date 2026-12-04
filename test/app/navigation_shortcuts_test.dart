import 'package:autoteil/demo/data/demo_seed_data.dart';
import 'package:autoteil/features/business/reports/reports_screen.dart';
import 'package:autoteil/features/customer/garage/garage_screen.dart';
import 'package:autoteil/core/icons/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_demo_app.dart';
import '../helpers/app_icon_finder.dart';

/// Role cards on the selector, in order: car owner, center, store.
Future<void> _enterRole(WidgetTester tester, int role) async {
  final card = find.byType(Card).at(role);
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  await tester.tap(card);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _back(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();
}

void main() {
  group('Reports shortcut on business dashboards', () {
    for (final (role, name, businessId) in const [
      (1, 'service center', DemoIds.apex),
      (2, 'parts store', DemoIds.autoHub),
    ]) {
      testWidgets('$name: dashboard opens Reports; More no longer lists it', (
        tester,
      ) async {
        await pumpDemoApp(tester);
        await _enterRole(tester, role);

        final shortcut = find.widgetWithText(OutlinedButton, 'Reports');
        expect(shortcut, findsOneWidget);
        await _tap(tester, shortcut);
        final reports = tester.widget<ReportsScreen>(
          find.byType(ReportsScreen),
        );
        expect(reports.businessId, businessId);
        expect(find.widgetWithText(AppBar, 'Reports'), findsOneWidget);
        await _back(tester);
        expect(find.byType(ReportsScreen), findsNothing);

        // The dashboard is the single entry point; More has no duplicate.
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text('More'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.widgetWithText(ListTile, 'Reports'), findsNothing);
        expect(find.widgetWithText(ListTile, 'Settings'), findsOneWidget);
      });
    }

    testWidgets('wide screens put the two dashboard actions side by side', (
      tester,
    ) async {
      await pumpDemoApp(tester, size: const Size(1280, 800));
      await _enterRole(tester, 1);
      final invoice = tester.getRect(
        find.widgetWithText(FilledButton, 'New demo invoice'),
      );
      final reports = tester.getRect(
        find.widgetWithText(OutlinedButton, 'Reports'),
      );
      expect(invoice.top, reports.top);
    });
  });

  group('My Garage on the car owner home', () {
    testWidgets('no Garage tab; My Garage opens the garage', (tester) async {
      final harness = await pumpDemoApp(tester, size: const Size(360, 1600));
      await _enterRole(tester, 0);

      final tabs = find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byType(NavigationDestination),
      );
      expect(tabs, findsNWidgets(4));
      for (final label in ['Home', 'Centers', 'Parts', 'Profile']) {
        expect(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text(label),
          ),
          findsOneWidget,
          reason: label,
        );
      }

      await _tap(tester, find.widgetWithText(FilledButton, 'My Garage'));
      expect(find.byType(GarageScreen), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing); // pushed above tabs
      expect(find.text('2 registered vehicles'), findsOneWidget);
      expect(
        find.widgetWithText(FloatingActionButton, 'Add vehicle'),
        findsOneWidget,
      );

      // Selecting a vehicle in the garage switches the home vehicle.
      await _tap(tester, find.text('Hyundai Elantra').last);
      await _tap(
        tester,
        find.widgetWithText(OutlinedButton, 'Set as selected vehicle'),
      );
      expect(harness.demo.data.selectedVehicleId, DemoIds.elantra);
      await _back(tester);
      await _back(tester);
      expect(find.byType(GarageScreen), findsNothing);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('Hyundai Elantra'), findsOneWidget); // home card
    });
  });

  group('fits 360dp', () {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      for (final theme in const [ThemeMode.dark, ThemeMode.light]) {
        testWidgets('${locale.languageCode} ${theme.name}', (tester) async {
          final harness = await pumpDemoApp(tester, locale: locale);
          harness.settings.setThemeMode(theme);
          await tester.pumpAndSettle();

          // Car owner home and the pushed garage.
          await _enterRole(tester, 0);
          expect(tester.takeException(), isNull);
          final garage = findAppIcon(AppIcon.garage);
          await _tap(tester, garage);
          expect(find.byType(GarageScreen), findsOneWidget);
          expect(tester.takeException(), isNull);
          await _back(tester);
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          await tester.tap(
            find.descendant(
              of: find.byType(AlertDialog),
              matching: find.byType(FilledButton),
            ),
          );
          await tester.pumpAndSettle();

          // Both business dashboards: stacked actions, Reports opens.
          for (final role in [1, 2]) {
            await _enterRole(tester, role);
            expect(tester.takeException(), isNull);
            await _tap(tester, findAppIcon(AppIcon.reports).first);
            expect(find.byType(ReportsScreen), findsOneWidget);
            expect(tester.takeException(), isNull);
            await _back(tester);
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
        });
      }
    }
  });
}
