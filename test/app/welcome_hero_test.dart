import 'package:autoteil/features/demo_entry/welcome_hero.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_demo_app.dart';

void main() {
  for (final size in const [smallPhone, Size(1440, 900)]) {
    testWidgets('hero shows copy and Get started reveals the roles at '
        '${size.width.toInt()}w', (tester) async {
      await pumpDemoApp(tester, size: size);

      expect(find.byType(WelcomeHero), findsOneWidget);
      expect(find.text('Precision care for the car you love.'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Red sports car on a desert road'),
        findsOneWidget,
      );

      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();

      final title = tester.getRect(find.text('Choose a demo experience'));
      final viewport = tester.view.physicalSize / tester.view.devicePixelRatio;
      expect(title.top, greaterThanOrEqualTo(0));
      expect(title.bottom, lessThanOrEqualTo(viewport.height));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('hero renders in Arabic without overflow', (tester) async {
    await pumpDemoApp(tester, locale: const Locale('ar'));
    expect(find.text('عناية دقيقة بالسيارة التي تحبها.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
