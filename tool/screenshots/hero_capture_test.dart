// Renders the welcome hero at phone / tablet / desktop sizes.
// Run: flutter test tool/screenshots/hero_capture_test.dart --update-goldens
// Output: tool/screenshots/out/hero_*.png
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';

import 'package:autoteil/features/demo_entry/welcome_hero.dart';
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

const _cases = {
  'phone': Size(390, 844),
  'tablet': Size(834, 1112),
  'desktop': Size(1440, 900),
};

void main() {
  setUpAll(_loadFonts);

  for (final locale in const [Locale('en'), Locale('ar')]) {
    for (final entry in _cases.entries) {
      if (locale.languageCode == 'ar' && entry.key == 'tablet') continue;
      final name = 'hero_${locale.languageCode}_${entry.key}';
      testWidgets(name, (tester) async {
        // Real shadows (tests draw them as solid outlines by default).
        debugDisableShadows = false;
        await pumpDemoApp(tester, size: entry.value, locale: locale);
        final dpr = entry.key == 'desktop' ? 1.0 : 2.0;
        tester.view.devicePixelRatio = dpr;
        tester.view.physicalSize = entry.value * dpr;
        await tester.runAsync(() async {
          await precacheImage(
            const AssetImage(WelcomeHero.imageAsset),
            tester.element(find.byType(WelcomeHero)),
          );
        });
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
