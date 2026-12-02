import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:autoteil/main.dart';

void main() {
  testWidgets('Home screen shows greeting and button', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Hello Car Service!'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Click Me'), findsOneWidget);

    await tester.tap(find.text('Click Me'));
    await tester.pump();

    expect(find.text('Button clicked!'), findsOneWidget);
  });
}
