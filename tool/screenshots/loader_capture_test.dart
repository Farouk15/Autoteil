// Renders the full-screen loading state (wheel mid-turn).
// Run: flutter test tool/screenshots/loader_capture_test.dart --update-goldens
// Output: tool/screenshots/out/loader_*.png
import 'dart:io';

import 'package:autoteil/core/l10n/generated/app_localizations.dart';
import 'package:autoteil/core/theme/app_theme.dart';
import 'package:autoteil/core/widgets/loading/autoteil_loading_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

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

void main() {
  setUpAll(_loadFonts);
  const size = Size(360, 780);
  for (final dark in [false, true]) {
    for (final lang in ['en', 'ar']) {
      final name = 'loader_${lang}_${dark ? 'dark' : 'light'}';
      testWidgets(name, (tester) async {
        debugDisableShadows = false;
        tester.view.devicePixelRatio = 2;
        tester.view.physicalSize = size * 2;
        addTearDown(tester.view.reset);
        final locale = Locale(lang);
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: locale,
            supportedLocales: const [Locale('en'), Locale('ar')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.light(locale),
            darkTheme: AppTheme.dark(locale),
            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
            home: const AutoTeilLoadingScreen(),
          ),
        );
        await tester.pump(const Duration(milliseconds: 150));
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('out/$name.png'),
        );
        debugDisableShadows = true;
      });
    }
  }
}
