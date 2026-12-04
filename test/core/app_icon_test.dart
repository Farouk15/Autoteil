import 'package:autoteil/core/brand_logos/vehicle_showcase.dart';
import 'package:autoteil/core/icons/app_icon.dart';
import 'package:autoteil/core/motion/motion_widgets.dart';
import 'package:autoteil/core/theme/app_colors.dart';
import 'package:autoteil/core/theme/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  bool reduceMotion = false,
}) {
  return tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: MaterialApp(
        theme: AppTheme.light(const Locale('en')),
        home: Directionality(
          textDirection: direction,
          child: Scaffold(body: Center(child: child)),
        ),
      ),
    ),
  );
}

bool _vivid(WidgetTester tester, Finder f) =>
    tester.widget<AppIconView>(f).isVivid(tester.element(f));

void main() {
  testWidgets('every bundled icon renders, vivid and mono', (tester) async {
    await _pump(
      tester,
      Wrap(
        children: [
          for (final icon in AppIcon.values) ...[
            AppIconView(icon),
            AppIconView.mono(icon),
          ],
        ],
      ),
    );
    // Let flutter_svg parse every picture.
    await tester.runAsync(() => Future<void>.delayed(Durations.long2));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(SvgPicture), findsNWidgets(AppIcon.values.length * 2));
  });

  testWidgets('feature icons are vivid; colour, mono and glyphs are not', (
    tester,
  ) async {
    await _pump(
      tester,
      const Column(
        children: [
          AppIconView(AppIcon.car, key: ValueKey('feature')),
          AppIconView(AppIcon.car, key: ValueKey('tinted'), color: Colors.red),
          AppIconView.mono(AppIcon.car, key: ValueKey('mono')),
          AppIconView(AppIcon.chevronForward, key: ValueKey('glyph')),
          AppIconView(AppIcon.success, key: ValueKey('status')),
          IconTheme(
            data: IconThemeData(color: Color(0x61000000)), // disabled
            child: AppIconView(AppIcon.car, key: ValueKey('disabled')),
          ),
        ],
      ),
    );
    expect(_vivid(tester, find.byKey(const ValueKey('feature'))), isTrue);
    for (final key in ['tinted', 'mono', 'glyph', 'status', 'disabled']) {
      expect(_vivid(tester, find.byKey(ValueKey(key))), isFalse, reason: key);
    }
  });

  testWidgets('directional icons mirror in RTL, others do not', (tester) async {
    bool flipped(String key) => find
        .descendant(
          of: find.byKey(ValueKey(key)),
          matching: find.byWidgetPredicate(
            (w) => w is Transform && w.transform.storage[0] == -1,
          ),
        )
        .evaluate()
        .isNotEmpty;
    const icons = Column(
      children: [
        AppIconView(AppIcon.chevronForward, key: ValueKey('chevron')),
        AppIconView(AppIcon.home, key: ValueKey('home')),
      ],
    );
    await _pump(tester, icons);
    expect(flipped('chevron'), isFalse);
    await _pump(tester, icons, direction: TextDirection.rtl);
    expect(flipped('chevron'), isTrue);
    expect(flipped('home'), isFalse);
  });

  testWidgets('icons are silent to screen readers unless labelled', (
    tester,
  ) async {
    await _pump(
      tester,
      const Row(
        children: [
          AppIconView(AppIcon.home),
          AppIconView(AppIcon.notifications, semanticLabel: 'Alerts'),
        ],
      ),
    );
    expect(find.bySemanticsLabel('Alerts'), findsOneWidget);
  });

  group('bell swing', () {
    double turns(WidgetTester tester) => tester
        .widget<RotationTransition>(
          find.descendant(
            of: find.byType(BellSwing),
            matching: find.byType(RotationTransition),
          ),
        )
        .turns
        .value;

    Widget bell(int unread) =>
        BellSwing(unread: unread, child: const Text('bell'));

    testWidgets('rings when unread items appear or grow, then rests', (
      tester,
    ) async {
      await _pump(tester, bell(0));
      await tester.pump(BellSwing.duration ~/ 6);
      expect(turns(tester), 0); // nothing unread: still

      await _pump(tester, bell(2));
      await tester.pump(BellSwing.duration ~/ 6);
      expect(turns(tester), isNot(0)); // swinging
      await tester.pumpAndSettle();
      expect(turns(tester), 0); // back at rest, no loop

      await _pump(tester, bell(1)); // fewer: no ring
      await tester.pump(BellSwing.duration ~/ 6);
      expect(turns(tester), 0);
    });

    testWidgets('stays still when motion is reduced', (tester) async {
      await _pump(tester, bell(3), reduceMotion: true);
      await tester.pump(BellSwing.duration ~/ 6);
      expect(turns(tester), 0);
    });
  });

  group('no decoration around icons', () {
    for (final dark in [false, true]) {
      final mode = dark ? 'dark' : 'light';
      final theme = dark
          ? AppTheme.dark(const Locale('en'))
          : AppTheme.light(const Locale('en'));

      test('navigation has no indicator pill ($mode)', () {
        expect(
          theme.navigationBarTheme.indicatorColor,
          AppPalette.transparentBlack,
        );
        expect(theme.navigationRailTheme.useIndicator, isFalse);
      });
    }

    testWidgets('brand logo has no plate, ring, glow or shadow', (
      tester,
    ) async {
      await _pump(tester, const BrandLogo(make: 'BMW'));
      await tester.pumpAndSettle();
      final decorated = find.descendant(
        of: find.byType(BrandLogo),
        matching: find.byWidgetPredicate(
          (w) =>
              (w is Container && w.decoration != null) ||
              (w is DecoratedBox && w.decoration is BoxDecoration),
        ),
      );
      expect(decorated, findsNothing);
    });
  });

  test('Phosphor licence is registered for the licences page', () async {
    registerIconLicenses();
    final entries = await LicenseRegistry.licenses.toList();
    expect(entries.any((e) => e.packages.contains('Phosphor Icons')), isTrue);
  });
}
