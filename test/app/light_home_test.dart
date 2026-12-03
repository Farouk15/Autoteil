import 'package:autoteil/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_demo_app.dart';

void main() {
  testWidgets('light-mode home: off-white canvas, opaque white cards', (
    tester,
  ) async {
    await pumpDemoApp(tester);
    final role = find.text('Car Owner').last;
    await tester.ensureVisible(role);
    await tester.pumpAndSettle();
    await tester.tap(role);
    await tester.pumpAndSettle();

    final context = tester.element(find.text('BMW 320i').first);
    final theme = Theme.of(context);
    expect(theme.brightness, Brightness.light);
    expect(theme.scaffoldBackgroundColor, const Color(0xFFF8F7FA));

    // No tinted page glow in light mode: the background stays off-white.
    final colors = AutoTeilColors.of(context);
    expect(colors.ambientGlow.a, 0);
    expect(colors.ambientGlowSecondary.a, 0);

    // Every card on the home screen is clean, opaque white and unblurred.
    final cards = tester.widgetList<Material>(
      find.descendant(of: find.byType(Card), matching: find.byType(Material)),
    );
    expect(cards, isNotEmpty);
    for (final m in cards.where((m) => m.type == MaterialType.card)) {
      expect(m.color, AppPalette.white);
    }
    expect(find.byType(BackdropFilter), findsNothing);
  });

  test('dark mode glass values are unchanged', () {
    const d = AutoTeilColors.dark;
    expect(d.canvas, AppPalette.graphiteBlack);
    expect(d.glassSurface, const Color(0x4D25292E));
    expect(d.ambientGlow, const Color(0x24FF2D8D));
    expect(d.ambientGlowSecondary, const Color(0x12D71920));
  });
}
