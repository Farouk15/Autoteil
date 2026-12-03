import 'package:autoteil/core/theme/app_colors.dart';
import 'package:autoteil/features/demo_entry/welcome_hero.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_demo_app.dart';

Color _canvasBehind(WidgetTester tester, Finder finder) {
  final box = tester.widget<ColoredBox>(
    find.ancestor(of: finder, matching: find.byType(ColoredBox)).first,
  );
  return box.color;
}

void main() {
  testWidgets('light welcome page is light from top to bottom', (tester) async {
    await pumpDemoApp(tester);
    final context = tester.element(find.byType(WelcomeHero));
    expect(Theme.of(context).brightness, Brightness.light);
    // The hero no longer forces a dark section above the light role list:
    // it is transparent over the light scaffold canvas.
    expect(
      _canvasBehind(tester, find.text('Precision care for the car you love.')),
      AppPalette.transparentBlack,
    );
    expect(Theme.of(context).scaffoldBackgroundColor, AppPalette.lightCanvas);
    expect(tester.takeException(), isNull);
  });

  testWidgets('light home at 360dp: off-white canvas, glass cards', (
    tester,
  ) async {
    await pumpDemoApp(tester); // 360 x 740
    final role = find.text('Car Owner').last;
    await tester.ensureVisible(role);
    await tester.pumpAndSettle();
    await tester.tap(role);
    await tester.pumpAndSettle();

    final context = tester.element(find.text('BMW 320i').first);
    expect(Theme.of(context).scaffoldBackgroundColor, AppPalette.lightCanvas);

    final colors = AutoTeilColors.of(context);
    // Hot-pink glows behind content.
    expect(colors.ambientGlow, AppPalette.lightAmbientGlow);
    expect(colors.ambientGlowSecondary, AppPalette.lightAmbientGlowPink);

    // Cards are frosted (translucent + blurred), with a consistent fill.
    final fills = tester
        .widgetList<Material>(find.byType(Material))
        .where((m) => m.type == MaterialType.card)
        .map((m) => m.color)
        .toSet();
    expect(fills, {AppPalette.lightGlassSurface});
    expect(AppPalette.lightGlassSurface.a, lessThan(1));
    expect(find.byType(BackdropFilter), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  test('dark mode glass values are unchanged', () {
    const d = AutoTeilColors.dark;
    expect(d.canvas, AppPalette.graphiteBlack);
    expect(d.glassSurface, const Color(0x4D25292E));
    expect(d.glassShadow, const Color(0x66000000));
    expect(d.ambientGlow, const Color(0x24FF2D8D));
    expect(d.ambientGlowSecondary, const Color(0x12D71920));
    expect(d.glassEdgeHighlight, const Color(0x59FF2D8D));
    expect(d.glassSheen, const Color(0x0DFF2D8D));
  });
}
