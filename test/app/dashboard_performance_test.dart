import 'package:autoteil/demo/data/demo_seed_data.dart';
import 'package:autoteil/demo/logic/business_metrics.dart';
import 'package:autoteil/demo/logic/period_comparison.dart';
import 'package:autoteil/core/icons/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../helpers/pump_demo_app.dart';
import '../helpers/app_icon_finder.dart';

/// Tall phone so the whole lazily built dashboard is laid out.
const _tallPhone = Size(360, 2600);

Future<void> _openCenterDashboard(WidgetTester tester) async {
  final card = find.byType(Card).at(1); // role selector: service center
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  await tester.tap(card);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

String _pct(double p) =>
    NumberFormat.percentPattern('en').format(p.abs() / 100);

void main() {
  testWidgets('headline tiles and sentence state the comparison', (
    tester,
  ) async {
    final harness = await pumpDemoApp(tester, size: _tallPhone);
    final c = PeriodComparison.of(
      harness.demo.data.invoicesOf(DemoIds.apex),
      SalesPeriod.last30Days,
      demoTestToday,
    );
    await _openCenterDashboard(tester);

    expect(find.text('Gross sales & gross profit'), findsOneWidget);
    final sales = c.grossSales;
    final word = sales.direction == ChangeDirection.up ? 'up' : 'down';
    expect(
      find.text(
        'Gross sales are $word ${_pct(sales.percent!)} compared with '
        'the previous 30 days.',
      ),
      findsOneWidget,
    );

    // Screen readers get the value plus the direction in words.
    final tile = tester.widget<Semantics>(
      find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == 'Gross sales: EGP 3,230',
      ),
    );
    expect(
      tile.properties.value,
      '${word == 'up' ? 'Up' : 'Down'} ${_pct(sales.percent!)}, '
      'vs the previous 30 days',
    );
    expect(find.text('vs the previous 30 days'), findsNWidgets(2));
    expect(find.textContaining('This is not net profit'), findsOneWidget);
  });

  testWidgets('this year has no earlier data to compare', (tester) async {
    await pumpDemoApp(tester, size: _tallPhone);
    await _openCenterDashboard(tester);
    await _tap(tester, find.text('This year'));
    expect(find.text('No earlier data'), findsNWidgets(2));
    expect(
      find.text(
        'No sales were recorded in the same period last year, so there is '
        'nothing to compare yet.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('selecting a month updates the readout; table view', (
    tester,
  ) async {
    await pumpDemoApp(tester, size: _tallPhone);
    await _openCenterDashboard(tester);

    // Latest month is selected by default (test clock: June 2026).
    expect(find.text('June 2026'), findsOneWidget);
    final january = find.bySemanticsLabel(RegExp('^January 2026: '));
    expect(january, findsOneWidget);
    await _tap(tester, january);
    expect(find.text('January 2026'), findsOneWidget);
    expect(find.text('June 2026'), findsNothing);

    await _tap(tester, find.text('Show as table'));
    expect(find.text('Month'), findsOneWidget);
    expect(find.byType(Table), findsOneWidget);
    for (final m in ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun']) {
      expect(find.text('$m 2026'), findsOneWidget, reason: m);
    }
    await _tap(tester, find.text('Show as chart'));
    expect(find.byType(Table), findsNothing);
    expect(find.text('January 2026'), findsOneWidget); // selection kept
  });

  group('fits 360dp', () {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      for (final theme in const [ThemeMode.dark, ThemeMode.light]) {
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
              size: const Size(360, 3200),
              locale: locale,
            );
            harness.settings.setThemeMode(theme);
            await tester.pumpAndSettle();
            await _openCenterDashboard(tester);
            expect(tester.takeException(), isNull);
            expect(
              Directionality.of(tester.element(find.byType(NavigationBar))),
              locale.languageCode == 'ar'
                  ? TextDirection.rtl
                  : TextDirection.ltr,
            );

            // Every period, then the table view.
            for (final segment
                in find
                    .descendant(
                      of: find.byType(SegmentedButton<SalesPeriod>),
                      matching: find.byType(Text),
                    )
                    .evaluate()
                    .toList()) {
              await tester.tap(find.byWidget(segment.widget));
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull);
            }
            await _tap(tester, findAppIcon(AppIcon.table));
            expect(find.byType(Table), findsOneWidget);
            expect(tester.takeException(), isNull);
          });
        }
      }
    }
  });
}
