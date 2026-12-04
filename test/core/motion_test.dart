import 'package:autoteil/core/l10n/generated/app_localizations.dart';
import 'package:autoteil/core/motion/app_motion.dart';
import 'package:autoteil/core/motion/motion_widgets.dart';
import 'package:autoteil/core/theme/app_theme.dart';
import 'package:autoteil/core/widgets/layout.dart';
import 'package:autoteil/demo/logic/maintenance_logic.dart';
import 'package:autoteil/demo/models/demo_maintenance.dart';
import 'package:autoteil/demo/models/localized_text.dart';
import 'package:autoteil/features/customer/maintenance/maintenance_widgets.dart';
import 'package:flutter/gestures.dart' show kPressTimeout;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  bool reduceMotion = false,
  Locale locale = const Locale('en'),
  ThemeMode mode = ThemeMode.light,
}) {
  return tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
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
        home: Scaffold(body: child),
      ),
    ),
  );
}

double _scaleOf(WidgetTester tester, Finder of) => tester
    .widget<AnimatedScale>(
      find.ancestor(of: of, matching: find.byType(AnimatedScale)).first,
    )
    .scale;

void main() {
  testWidgets('tappable cards scale while pressed and spring back', (
    tester,
  ) async {
    var taps = 0;
    await _pump(
      tester,
      Center(
        child: SurfaceCard(onTap: () => taps++, child: const Text('card')),
      ),
    );
    final card = find.text('card');
    expect(_scaleOf(tester, card), 1);
    final gesture = await tester.startGesture(tester.getCenter(card));
    await tester.pump(kPressTimeout);
    expect(_scaleOf(tester, card), AppMotion.pressScaleCard);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(_scaleOf(tester, card), 1);
    expect(taps, 1);
  });

  testWidgets('primary buttons scale while pressed', (tester) async {
    await _pump(
      tester,
      Center(
        child: FilledButton(onPressed: () {}, child: const Text('go')),
      ),
    );
    final label = find.text('go');
    final gesture = await tester.startGesture(tester.getCenter(label));
    await tester.pump(kPressTimeout);
    expect(_scaleOf(tester, label), AppMotion.pressScaleButton);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(_scaleOf(tester, label), 1);
  });

  testWidgets('odometer rolls between values and announces the final one', (
    tester,
  ) async {
    Widget count(int v) => AnimatedCount(value: v, format: (n) => '$n km');
    await _pump(tester, count(1000));
    expect(find.text('1000 km'), findsOneWidget); // first value: no roll
    await _pump(tester, count(2000));
    await tester.pump(AppMotion.long ~/ 3);
    final mid = tester.widget<Text>(find.byType(Text)).data!;
    final midValue = int.parse(mid.split(' ').first);
    expect(midValue, inExclusiveRange(1000, 2000));
    expect(find.bySemanticsLabel('2000 km'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('2000 km'), findsOneWidget);
  });

  testWidgets('reduced motion jumps straight to the end state', (tester) async {
    Widget count(int v) => AnimatedCount(value: v, format: (n) => '$n km');
    await _pump(tester, count(1000), reduceMotion: true);
    await _pump(tester, count(2000), reduceMotion: true);
    await tester.pump();
    expect(find.text('2000 km'), findsOneWidget);

    await _pump(
      tester,
      const EntranceTransition(index: 5, child: Text('row')),
      reduceMotion: true,
    );
    final fade = tester.widget<FadeTransition>(
      find
          .ancestor(of: find.text('row'), matching: find.byType(FadeTransition))
          .first,
    );
    expect(fade.opacity.value, 1);
  });

  testWidgets('staggered entrance fades in without leaving timers', (
    tester,
  ) async {
    await _pump(
      tester,
      Column(
        children: [
          for (var i = 0; i < 3; i++)
            EntranceTransition(index: i, child: Text('row $i')),
        ],
      ),
    );
    double opacity(int i) => tester
        .widget<FadeTransition>(
          find
              .ancestor(
                of: find.text('row $i'),
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value;
    await tester.pump(AppMotion.stagger);
    expect(opacity(0), greaterThan(opacity(2))); // later rows wait
    await tester.pumpAndSettle();
    expect([opacity(0), opacity(1), opacity(2)], everyElement(1.0));
    await tester.pumpWidget(const SizedBox()); // disposes cleanly
  });

  testWidgets('tab switch keeps every page mounted (state preserved)', (
    tester,
  ) async {
    Widget stack(int i) => FadeThroughIndexedStack(
      index: i,
      children: const [
        TextField(key: ValueKey('a')),
        Text('b'),
      ],
    );
    await _pump(tester, stack(0));
    await tester.enterText(find.byKey(const ValueKey('a')), 'kept');
    await _pump(tester, stack(1));
    await tester.pumpAndSettle();
    await _pump(tester, stack(0));
    await tester.pumpAndSettle();
    expect(find.text('kept'), findsOneWidget);
  });

  for (final rtl in [false, true]) {
    testWidgets('selection outline paints in ${rtl ? 'RTL' : 'LTR'}', (
      tester,
    ) async {
      await _pump(
        tester,
        const Center(child: SurfaceCard(selected: true, child: Text('car'))),
        locale: Locale(rtl ? 'ar' : 'en'),
        mode: rtl ? ThemeMode.dark : ThemeMode.light,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final opacity = tester.widget<AnimatedOpacity>(
        find.descendant(
          of: find.byType(SelectionOutline),
          matching: find.byType(AnimatedOpacity),
        ),
      );
      expect(opacity.opacity, 1);
    });
  }

  group('reminder service-life share', () {
    MaintenanceEstimate estimate({
      int? intervalKm,
      int? intervalDays,
      int? remainingKm,
      int? remainingDays,
    }) => MaintenanceEstimate(
      item: DemoMaintenanceItem(
        id: 'i',
        vehicleId: 'v',
        name: const LocalizedText('Oil', 'زيت'),
        lastServiceDate: DateTime(2026),
        lastServiceKm: 0,
        intervalKm: intervalKm,
        intervalDays: intervalDays,
      ),
      status: MaintenanceStatus.ok,
      remainingKm: remainingKm,
      remainingDays: remainingDays,
    );

    test('uses distance or time, whichever is further along', () {
      expect(
        ReminderTile.usedShare(estimate(intervalKm: 10000, remainingKm: 2500)),
        0.75,
      );
      expect(
        ReminderTile.usedShare(
          estimate(
            intervalKm: 10000,
            remainingKm: 8000,
            intervalDays: 100,
            remainingDays: 10,
          ),
        ),
        closeTo(0.9, 1e-9),
      );
    });

    test('clamps overdue items and skips unknown intervals', () {
      expect(
        ReminderTile.usedShare(estimate(intervalKm: 10000, remainingKm: -500)),
        1,
      );
      expect(ReminderTile.usedShare(estimate()), isNull);
      expect(ReminderTile.usedShare(estimate(intervalKm: 10000)), isNull);
    });
  });
}
