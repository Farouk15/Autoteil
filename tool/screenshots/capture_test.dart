// Renders design screenshots of key screens in light and dark mode.
// Run: flutter test tool/screenshots/capture_test.dart --update-goldens
// Output: tool/screenshots/out/*.png
// ignore_for_file: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test/helpers/pump_demo_app.dart';

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final p in paths) {
    final bytes = File(p).readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

Future<void> _loadFonts() async {
  const inter = 'assets/fonts/inter';
  await _loadFont('Inter', [
    '$inter/Inter-Regular.ttf',
    '$inter/Inter-Medium.ttf',
    '$inter/Inter-SemiBold.ttf',
    '$inter/Inter-Bold.ttf',
  ]);
  final flutterRoot = Platform.environment['FLUTTER_ROOT']!;
  await _loadFont('MaterialIcons', [
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ]);
}

Future<void> _shot(WidgetTester tester, String name) async {
  await tester.pumpAndSettle();
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('out/$name.png'),
  );
}

Future<void> _enterRole(WidgetTester tester, int role) async {
  await tester.tap(find.byType(Card).at(role));
  await tester.pumpAndSettle();
}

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

void main() {
  setUpAll(_loadFonts);

  for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('capture ${mode.name}', (tester) async {
      // Real shadows (tests draw them as solid outlines by default).
      debugDisableShadows = false;
      final h = await pumpDemoApp(tester, size: const Size(390, 844));
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = const Size(780, 1688);
      h.settings.setThemeMode(mode);
      final m = mode.name;
      await _shot(tester, '${m}_0_role_selector');

      await _enterRole(tester, 0);
      final tabs = find.byType(NavigationDestination);
      await _shot(tester, '${m}_1_owner_home');
      await tester.tap(tabs.at(1));
      await _shot(tester, '${m}_2_owner_tab1');
      await tester.tap(tabs.at(2));
      await _shot(tester, '${m}_3_owner_tab2');
      await tester.tap(tabs.at(3));
      await _shot(tester, '${m}_4_owner_tab3');
      await tester.tap(tabs.at(0));
      await tester.pumpAndSettle();
      await _leaveRole(tester);

      await _enterRole(tester, 1);
      await _shot(tester, '${m}_5_center_dashboard');
      await tester.tap(find.byType(NavigationDestination).at(1));
      await _shot(tester, '${m}_6_center_tab1');
      await tester.tap(find.byType(NavigationDestination).at(2));
      await _shot(tester, '${m}_7_center_tab2');
      debugDisableShadows = true;
    });
  }
}
