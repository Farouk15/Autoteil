import 'package:autoteil/app/app.dart';
import 'package:autoteil/app/app_settings.dart';
import 'package:autoteil/demo/data/in_memory_demo_repository.dart';
import 'package:autoteil/demo/state/demo_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fixed date so seed data and assertions are deterministic.
final demoTestToday = DateTime(2026, 6, 15);

/// 360dp-wide phone — the minimum supported width (CLAUDE.md §5).
const smallPhone = Size(360, 740);

class DemoHarness {
  DemoHarness(this.demo, this.settings);

  final DemoController demo;
  final AppSettingsController settings;
}

Future<DemoHarness> pumpDemoApp(
  WidgetTester tester, {
  Size size = smallPhone,
  Locale locale = const Locale('en'),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);

  final demo = DemoController(
    InMemoryDemoRepository(clock: () => demoTestToday),
  );
  final settings = AppSettingsController(locale: locale);
  addTearDown(demo.dispose);
  addTearDown(settings.dispose);

  await tester.pumpWidget(
    AutoTeilDemoApp(demoController: demo, settings: settings),
  );
  await tester.pumpAndSettle();
  return DemoHarness(demo, settings);
}
