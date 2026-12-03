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

Future<void> _open(WidgetTester tester, String role) async {
  final f = find.text(role).last;
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(_loadFonts);
  // Phone at 360dp (smallest supported width), light/dark, English/Arabic.
  const size = Size(360, 780);
  for (final dark in [false, true]) {
    for (final lang in ['en', 'ar']) {
      for (final page in ['welcome', 'car', 'service']) {
        if (lang == 'ar' && page == 'service') continue;
        final name = 'glass_${page}_${lang}_${dark ? 'dark' : 'light'}';
        testWidgets(name, (tester) async {
          debugDisableShadows = false;
          final h = await pumpDemoApp(tester, size: size, locale: Locale(lang));
          if (dark) h.settings.setThemeMode(ThemeMode.dark);
          await tester.pumpAndSettle();
          if (page == 'welcome') {
            await tester.runAsync(() async {
              await precacheImage(
                const AssetImage(WelcomeHero.imageAsset),
                tester.element(find.byType(WelcomeHero)),
              );
            });
          } else {
            await _open(
              tester,
              lang == 'ar'
                  ? 'مالك السيارة'
                  : page == 'car'
                  ? 'Car Owner'
                  : 'Service Center',
            );
          }
          tester.view.devicePixelRatio = 2;
          tester.view.physicalSize = size * 2;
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
