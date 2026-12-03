import 'dart:async';

import 'package:autoteil/app/app.dart';
import 'package:autoteil/app/app_settings.dart';
import 'package:autoteil/core/location/location_service.dart';
import 'package:autoteil/demo/data/in_memory_demo_repository.dart';
import 'package:autoteil/demo/state/demo_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fixed date so seed data and assertions are deterministic.
final demoTestToday = DateTime(2026, 6, 15);

/// 360dp-wide phone — the minimum supported width (CLAUDE.md §5).
const smallPhone = Size(360, 740);

/// Scripted device location: no GPS, plugin or permission prompt in tests.
class FakeLocationService implements LocationService {
  FakeLocationService([this.result = const LocationResult.unavailable()]);

  /// Returned by every request; replace [pending] to hold the answer back.
  final LocationResult result;
  Completer<LocationResult>? pending;
  int requests = 0;

  @override
  Future<LocationResult> currentLocation() {
    requests++;
    return pending?.future ?? Future.value(result);
  }
}

class DemoHarness {
  DemoHarness(this.demo, this.settings, this.location);

  final DemoController demo;
  final AppSettingsController settings;
  final FakeLocationService location;
}

Future<DemoHarness> pumpDemoApp(
  WidgetTester tester, {
  Size size = smallPhone,
  Locale locale = const Locale('en'),
  FakeLocationService? location,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);

  final demo = DemoController(
    InMemoryDemoRepository(clock: () => demoTestToday),
  );
  final settings = AppSettingsController(locale: locale);
  final fakeLocation = location ?? FakeLocationService();
  addTearDown(demo.dispose);
  addTearDown(settings.dispose);

  await tester.pumpWidget(
    AutoTeilDemoApp(
      demoController: demo,
      settings: settings,
      locationService: fakeLocation,
      mapNetworkTiles: false,
    ),
  );
  await tester.pumpAndSettle();
  return DemoHarness(demo, settings, fakeLocation);
}
