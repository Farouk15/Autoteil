// Renders the welcome hero at phone / tablet / desktop sizes.
// Run: flutter test tool/screenshots/hero_capture_test.dart --update-goldens
// Output: tool/screenshots/out/hero_*.png
// ignore_for_file: invalid_use_of_visible_for_testing_member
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
  const noto = 'assets/fonts/noto_sans_arabic';
  await _loadFont('Inter', [
    '$inter/Inter-Regular.ttf',
    '$inter/Inter-Medium.ttf',
    '$inter/Inter-SemiBold.ttf',
    '$inter/Inter-Bold.ttf',
  ]);
  await _loadFont('NotoSansArabic', [
    '$noto/NotoSansArabic-Regular.ttf',
    '$noto/NotoSansArabic-Medium.ttf',
    '$noto/NotoSansArabic-SemiBold.ttf',
    '$noto/NotoSansArabic-Bold.ttf',
  ]);
  final flutterRoot = Platform.environment['FLUTTER_ROOT']!;
  await _loadFont('MaterialIcons', [
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ]);
}

Future<void> _open(WidgetTester tester, String role) async {
  final f = find.text(role).last;
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(_loadFonts);
  for (final dark in [false, true]) {
    for (final role in ['Car Owner', 'Service Center']) {
      for (final lang in ['en', 'ar']) {
        if (lang == 'ar' && role == 'Service Center') continue;
        final name =
            'glass_${role.split(' ').first.toLowerCase()}_${lang}_${dark ? 'dark' : 'light'}';
        testWidgets(name, (tester) async {
          debugDisableShadows = false;
          final h = await pumpDemoApp(tester, size: const Size(390, 844));
          if (dark) h.settings.setThemeMode(ThemeMode.dark);
          await tester.pumpAndSettle();
          await _open(tester, role);
          if (lang == 'ar') {
            h.settings.setLocale(const Locale('ar'));
            await tester.pumpAndSettle();
          }
          tester.view.devicePixelRatio = 2;
          tester.view.physicalSize = const Size(780, 1688);
          await tester.pumpAndSettle();
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('out/$name.png'),
          );
          debugDisableShadows = true;
        });
      }
    }
  }
}
