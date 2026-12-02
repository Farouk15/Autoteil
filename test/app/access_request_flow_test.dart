import 'package:autoteil/demo/models/demo_people.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_demo_app.dart';

/// Tall phone so lazily built lists are fully laid out.
const _tallPhone = Size(360, 2400);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, String text) =>
    _tap(tester, find.text(text).last);

Future<void> _tapNav(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

/// Pops nested screens, then leaves the role via the exit confirmation.
Future<void> _leaveRole(WidgetTester tester) async {
  while (find.byType(BackButton).evaluate().isNotEmpty) {
    await tester.tap(find.byType(BackButton).first);
    await tester.pumpAndSettle();
  }
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
  await _tap(tester, find.widgetWithText(FilledButton, 'Leave'));
}

/// Service center opens Youssef Adel's record.
Future<void> _openYoussefAtCenter(WidgetTester tester) async {
  await _tapText(tester, 'Service Center');
  await _tapNav(tester, 'Customers');
  await _tapText(tester, 'Youssef Adel');
}

/// The center sends a request, which stays pending until the customer
/// answers.
Future<void> _centerRequestsAccess(WidgetTester tester) async {
  await _openYoussefAtCenter(tester);
  await _tap(tester, find.widgetWithText(OutlinedButton, 'Request access'));
  expect(
    find.text('Access requested — awaiting customer (simulated)'),
    findsOneWidget,
  );
  await _leaveRole(tester);
}

/// The owner opens notifications and answers the request.
Future<void> _ownerResponds(WidgetTester tester, String action) async {
  await _tapText(tester, 'Car Owner');
  // 2 unread reminders + 1 pending request.
  await _tap(tester, find.byTooltip('3 unread notifications'));
  expect(find.text('Service history access requests'), findsOneWidget);
  expect(
    find.text(
      'Apex German Auto asks to view your service history for: BMW 320i',
    ),
    findsOneWidget,
  );
  await _tap(tester, find.widgetWithText(_buttonFor(action), action));
  expect(find.text('Service history access requests'), findsNothing);
}

Type _buttonFor(String action) =>
    action == 'Approve' ? FilledButton : OutlinedButton;

void main() {
  testWidgets('owner approves: the center immediately sees the history', (
    tester,
  ) async {
    final harness = await pumpDemoApp(tester, size: _tallPhone);
    await _centerRequestsAccess(tester);
    await _ownerResponds(tester, 'Approve');
    expect(
      find.text('Apex German Auto can now see your service history.'),
      findsOneWidget,
    );
    expect(
      harness.demo.data.customerById('cust-apex-1')!.consent,
      DemoConsentState.approved,
    );

    await _leaveRole(tester);
    await _openYoussefAtCenter(tester);
    expect(find.text('Access approved (simulated)'), findsOneWidget);
    expect(find.text('Tyre rotation'), findsOneWidget);
  });

  testWidgets('owner rejects: the center sees rejection, history private', (
    tester,
  ) async {
    final harness = await pumpDemoApp(tester, size: _tallPhone);
    await _centerRequestsAccess(tester);
    await _ownerResponds(tester, 'Reject');
    expect(
      find.text(
        'Request from Apex German Auto rejected. Your history stays '
        'private.',
      ),
      findsOneWidget,
    );
    expect(
      harness.demo.data.customerById('cust-apex-1')!.consent,
      DemoConsentState.rejected,
    );

    await _leaveRole(tester);
    await _openYoussefAtCenter(tester);
    expect(find.text('Customer declined access (simulated)'), findsOneWidget);
    expect(find.textContaining('is private'), findsOneWidget);
    expect(find.text('Tyre rotation'), findsNothing);
  });

  testWidgets('no requests: notifications show no request section', (
    tester,
  ) async {
    await pumpDemoApp(tester, size: _tallPhone);
    await _tapText(tester, 'Car Owner');
    await _tap(tester, find.byTooltip('2 unread notifications'));
    expect(find.text('Service history access requests'), findsNothing);
    expect(find.text('Air filter due'), findsOneWidget);
  });
}
