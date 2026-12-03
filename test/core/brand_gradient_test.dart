import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:autoteil/core/theme/app_colors.dart';
import 'package:autoteil/core/theme/app_theme.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  test('every colour in the button gradient keeps white labels at AA', () {
    for (final c in [AutoTeilColors.light, AutoTeilColors.dark]) {
      expect(c.accentGradient.colors.first, AppPalette.racingRed);
      for (final stop in c.accentGradient.colors) {
        expect(_contrast(c.onAccent, stop), greaterThanOrEqualTo(4.5));
      }
      expect(c.accentGradientVivid.colors, [
        AppPalette.hotPink,
        AppPalette.hotPinkDeep,
      ]);
    }
  });

  testWidgets('enabled filled buttons paint the brand gradient', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(const Locale('en')),
        home: Scaffold(
          body: Column(
            children: [
              FilledButton(onPressed: () {}, child: const Text('Go')),
              const FilledButton(onPressed: null, child: Text('Off')),
            ],
          ),
        ),
      ),
    );

    Iterable<DecoratedBox> gradientBoxes(String label) => tester
        .widgetList<DecoratedBox>(
          find.ancestor(
            of: find.text(label),
            matching: find.byType(DecoratedBox),
          ),
        )
        .where(
          (b) =>
              b.decoration is BoxDecoration &&
              (b.decoration as BoxDecoration).gradient ==
                  AutoTeilColors.light.accentGradient,
        );

    expect(gradientBoxes('Go'), hasLength(1));
    expect(gradientBoxes('Off'), isEmpty);
  });
}
