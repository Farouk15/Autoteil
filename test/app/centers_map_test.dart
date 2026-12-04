import 'dart:async';

import 'package:autoteil/core/location/location_service.dart';
import 'package:autoteil/demo/data/demo_seed_data.dart';
import 'package:autoteil/demo/models/demo_business.dart';
import 'package:autoteil/features/customer/centers/center_detail_screen.dart';
import 'package:autoteil/features/customer/centers/centers_map_screen.dart';
import 'package:autoteil/features/customer/centers/centers_screen.dart';
import 'package:autoteil/core/icons/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_demo_app.dart';
import '../helpers/app_icon_finder.dart';

const _cairo = GeoPoint(30.0444, 31.2357);

const _denied =
    "Location permission was not given, so your position isn't shown. "
    'You can still browse all centers on the map.';
const _unavailable =
    "Your location is unavailable right now, so your position isn't shown. "
    'You can still browse all centers on the map.';
const _shown = 'Your approximate location is shown in blue.';

/// Car owner → Centers tab.
Future<void> _openCenters(WidgetTester tester) async {
  final card = find.byType(Card).at(0);
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  await tester.tap(card);
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: findAppIcon(AppIcon.serviceCenter),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openMap(WidgetTester tester) async {
  await _openCenters(tester);
  await _tap(tester, find.widgetWithText(OutlinedButton, 'Map view'));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _marker(String name) => find.bySemanticsLabel(RegExp('^$name, '));

/// Center pins by key, independent of the (localized) label.
Finder _pin(String id) => find.byKey(ValueKey('map-marker-$id'));

final _centerMarkers = find.byWidgetPredicate(
  (w) =>
      w.key is ValueKey<String> &&
      (w.key! as ValueKey<String>).value.startsWith('map-marker-'),
);

void main() {
  testWidgets('Map view opens from Centers; List view returns', (tester) async {
    await pumpDemoApp(tester);
    await _openCenters(tester);
    expect(find.byType(CentersMapScreen), findsNothing);

    await _tap(tester, find.widgetWithText(OutlinedButton, 'Map view'));
    expect(find.byType(CentersMapScreen), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Centers map'), findsOneWidget);
    // Every demo service center, and no parts stores.
    expect(_centerMarkers, findsNWidgets(3));
    for (final name in [
      'Apex German Auto',
      'Nile Motor Works',
      'Prime Garage',
    ]) {
      expect(_marker(name), findsOneWidget, reason: name);
    }
    expect(_marker('AutoHub Parts'), findsNothing);
    expect(
      find.text('Demo map positions are fictional and approximate.'),
      findsOneWidget,
    );

    await _tap(tester, find.widgetWithText(TextButton, 'List view'));
    expect(find.byType(CentersMapScreen), findsNothing);
    expect(find.byType(CentersScreen), findsOneWidget);

    // The back arrow also returns to the list.
    await _tap(tester, find.widgetWithText(OutlinedButton, 'Map view'));
    await _tap(tester, find.byType(BackButton));
    expect(find.byType(CentersScreen), findsOneWidget);
  });

  testWidgets('marker opens an info card and the existing details', (
    tester,
  ) async {
    await pumpDemoApp(tester);
    await _openMap(tester);
    expect(find.text('View center details'), findsNothing);

    await _tap(tester, _marker('Apex German Auto'));
    final selected = tester.widget<Semantics>(
      find.ancestor(
        of: findAppIcon(AppIcon.serviceCenter),
        matching: find.byWidgetPredicate(
          (w) =>
              w is Semantics &&
              (w.properties.label ?? '').startsWith('Apex German Auto, '),
        ),
      ),
    );
    expect(selected.properties.selected, isTrue);
    expect(find.text('Apex German Auto'), findsOneWidget);
    expect(find.text('New Cairo'), findsOneWidget);
    expect(find.text('4.7 demo rating'), findsOneWidget);
    expect(
      find.text('German cars · Brakes · Engine diagnostics'),
      findsOneWidget,
    );

    // Close, then pick another center from the overview (selecting Apex
    // centred the map on it, so far-away Sheikh Zayed is off-screen).
    await _tap(tester, find.byTooltip('Close'));
    expect(find.text('View center details'), findsNothing);
    await _tap(tester, find.byTooltip('Show all centers'));
    await _tap(tester, _marker('Prime Garage'));
    expect(find.text('Prime Garage'), findsOneWidget);
    expect(find.text('Sheikh Zayed'), findsOneWidget);

    await _tap(tester, find.text('View center details'));
    final detail = tester.widget<CenterDetailScreen>(
      find.byType(CenterDetailScreen),
    );
    expect(detail.businessId, DemoIds.prime);

    // Back from details lands on the map with the card still open.
    await _tap(tester, find.byType(BackButton));
    expect(find.byType(CentersMapScreen), findsOneWidget);
    expect(find.text('View center details'), findsOneWidget);
  });

  testWidgets('location granted: user marker and my-location control', (
    tester,
  ) async {
    await pumpDemoApp(
      tester,
      location: FakeLocationService(const LocationResult.available(_cairo)),
    );
    await _openMap(tester);
    expect(find.byKey(const ValueKey('map-user-marker')), findsOneWidget);
    expect(find.text(_shown), findsOneWidget);
    expect(_centerMarkers, findsNWidgets(3));

    for (final control in [
      'Go to my location',
      'Zoom in',
      'Zoom out',
      'Show all centers',
    ]) {
      await _tap(tester, find.byTooltip(control));
      expect(tester.takeException(), isNull, reason: control);
    }
  });

  for (final (name, result, message) in const [
    ('denied', LocationResult.denied(), _denied),
    ('unavailable', LocationResult.unavailable(), _unavailable),
  ]) {
    testWidgets('location $name: centers still shown with a message', (
      tester,
    ) async {
      await pumpDemoApp(tester, location: FakeLocationService(result));
      await _openMap(tester);
      expect(find.text(message), findsOneWidget);
      expect(find.byKey(const ValueKey('map-user-marker')), findsNothing);
      expect(find.byTooltip('Go to my location'), findsNothing);
      expect(_centerMarkers, findsNWidgets(3));
      await _tap(tester, _marker('Nile Motor Works'));
      expect(find.text('View center details'), findsOneWidget);
    });
  }

  testWidgets('waiting for location shows progress, then the answer', (
    tester,
  ) async {
    final location = FakeLocationService()
      ..pending = Completer<LocationResult>();
    await pumpDemoApp(tester, location: location);
    await _openCenters(tester);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Map view'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Finding your location…'), findsOneWidget);
    expect(_centerMarkers, findsNWidgets(3)); // map is usable meanwhile

    location.pending!.complete(const LocationResult.denied());
    await tester.pumpAndSettle();
    expect(find.text('Finding your location…'), findsNothing);
    expect(find.text(_denied), findsOneWidget);
  });

  testWidgets('permission is requested once per session', (tester) async {
    final harness = await pumpDemoApp(
      tester,
      location: FakeLocationService(const LocationResult.denied()),
    );
    expect(harness.location.requests, 0, reason: 'not before the map opens');
    await _openMap(tester);
    await _tap(tester, find.widgetWithText(TextButton, 'List view'));
    await _tap(tester, find.widgetWithText(OutlinedButton, 'Map view'));
    await _tap(tester, find.byType(BackButton));
    await _tap(tester, find.widgetWithText(OutlinedButton, 'Map view'));
    expect(find.text(_denied), findsOneWidget);
    expect(harness.location.requests, 1);
  });

  group('SessionLocation', () {
    test('memoizes the first answer', () async {
      final service = FakeLocationService(
        const LocationResult.available(_cairo),
      );
      final session = SessionLocation(service);
      final a = await session.result;
      final b = await session.result;
      expect(identical(a, b), isTrue);
      expect(a.position, _cairo);
      expect(service.requests, 1);
    });

    test('a failing service becomes "unavailable"', () async {
      final session = SessionLocation(_ThrowingLocation());
      expect((await session.result).status, LocationStatus.unavailable);
    });
  });

  group('fits 360dp', () {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      for (final theme in const [ThemeMode.light, ThemeMode.dark]) {
        for (final scale in const [1.0, 1.3]) {
          testWidgets('${locale.languageCode} ${theme.name} ×$scale', (
            tester,
          ) async {
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );
            final harness = await pumpDemoApp(
              tester,
              locale: locale,
              location: FakeLocationService(
                const LocationResult.available(_cairo),
              ),
            );
            harness.settings.setThemeMode(theme);
            await tester.pumpAndSettle();
            await _openCenters(tester);
            await _tap(tester, findAppIcon(AppIcon.map));
            expect(tester.takeException(), isNull);
            expect(
              Directionality.of(tester.element(find.byType(CentersMapScreen))),
              locale.languageCode == 'ar'
                  ? TextDirection.rtl
                  : TextDirection.ltr,
            );
            expect(_centerMarkers.evaluate().length, 3);

            // Each pin is reachable (not hidden under the controls) and
            // opens its card without overflow.
            for (final id in [DemoIds.apex, DemoIds.nile, DemoIds.prime]) {
              final name = harness.demo.data.businessById(id)!.name;
              await _tap(tester, findAppIcon(AppIcon.fitAll));
              expect(find.text(name), findsNothing, reason: 'card closed');
              await _tap(tester, _pin(id));
              expect(find.text(name), findsOneWidget, reason: name);
              expect(tester.takeException(), isNull);
            }
            await _tap(tester, findAppIcon(AppIcon.store));
            expect(find.byType(CenterDetailScreen), findsOneWidget);
          });
        }
      }
    }
  });
}

class _ThrowingLocation implements LocationService {
  @override
  Future<LocationResult> currentLocation() => Future.error(StateError('x'));
}
