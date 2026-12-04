import 'package:autoteil/core/l10n/generated/app_localizations.dart';
import 'package:autoteil/core/theme/app_theme.dart';
import 'package:autoteil/core/widgets/autoteil_wordmark.dart';
import 'package:autoteil/core/widgets/loading/autoteil_loading_screen.dart';
import 'package:autoteil/core/widgets/loading/spinning_wheel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_demo_app.dart';

Future<void> _pump(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode mode = ThemeMode.light,
  bool reduceMotion = false,
}) async {
  await tester.binding.setSurfaceSize(smallPhone);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(size: smallPhone, disableAnimations: reduceMotion),
      child: MaterialApp(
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
        themeMode: mode,
        home: const AutoTeilLoadingScreen(),
      ),
    ),
  );
  await tester.pump();
}

double _turns(WidgetTester tester) => tester
    .widget<RotationTransition>(
      find.descendant(
        of: find.byType(SpinningWheel),
        matching: find.byType(RotationTransition),
      ),
    )
    .turns
    .value;

void main() {
  testWidgets('wordmark above the wheel, message under it', (tester) async {
    await _pump(tester);
    final logo = tester.getRect(find.byType(AutoTeilWordmark));
    final wheel = tester.getRect(find.byType(SpinningWheel));
    final text = tester.getRect(find.text('Getting your ride ready…'));
    expect(logo.bottom, lessThanOrEqualTo(wheel.top));
    expect(text.top, greaterThanOrEqualTo(wheel.bottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets('wheel turns continuously and wraps without stopping', (
    tester,
  ) async {
    await _pump(tester);
    final start = _turns(tester);
    await tester.pump(SpinningWheel.turnDuration * 0.25);
    final quarter = _turns(tester);
    expect(quarter, closeTo(start + 0.25, 0.01));
    // Past a full turn the controller restarts at 0 (same angle) and keeps
    // running.
    await tester.pump(SpinningWheel.turnDuration);
    expect(_turns(tester), closeTo(quarter, 0.01));
    await tester.pump(SpinningWheel.turnDuration * 0.25);
    expect(_turns(tester), closeTo(quarter + 0.25, 0.01));
  });

  testWidgets('stays still when the platform asks to reduce motion', (
    tester,
  ) async {
    await _pump(tester, reduceMotion: true);
    final start = _turns(tester);
    await tester.pump(SpinningWheel.turnDuration * 0.5);
    expect(_turns(tester), start);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('disposes its controller when removed', (tester) async {
    await _pump(tester);
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpWidget(const SizedBox());
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.takeException(), isNull);
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('Arabic RTL, ${mode.name} mode, fits 360dp', (tester) async {
      await _pump(tester, locale: const Locale('ar'), mode: mode);
      expect(find.text('نجهّز سيارتك…'), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.byType(SpinningWheel))),
        TextDirection.rtl,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
