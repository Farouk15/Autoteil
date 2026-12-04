import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// A car alloy wheel with its tyre, turning in a seamless 360° loop over a
/// soft Hot Pink Deep glow (DESIGN.md §2.2 loading screen).
///
/// Drawn entirely with [CustomPainter]s, so it costs no asset or network
/// request. Only the wheel layer rotates; the brake rotor, caliper and the
/// light reflection stay still, as on a real turning wheel. The rotating
/// layer sits behind a [RepaintBoundary], so each frame is a transform of a
/// cached picture rather than a repaint.
///
/// The [AnimationController] repeats forever (one turn = 0 → 1, so the
/// wrap-around is invisible) and is disposed with the widget. Tickers pause
/// automatically while the route is hidden or the app is in the background,
/// and the wheel stays still when the platform asks to reduce motion.
class SpinningWheel extends StatefulWidget {
  const SpinningWheel({super.key, this.size = defaultSize});

  static const double defaultSize = 168;

  /// Time for one full turn.
  static const turnDuration = Duration(milliseconds: 1400);

  final double size;

  @override
  State<SpinningWheel> createState() => _SpinningWheelState();
}

class _SpinningWheelState extends State<SpinningWheel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turns = AnimationController(
    vsync: this,
    duration: SpinningWheel.turnDuration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _turns.stop();
    } else if (!_turns.isAnimating) {
      _turns.repeat();
    }
  }

  @override
  void dispose() {
    _turns.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final light = Theme.of(context).brightness == Brightness.light;
    final glow = light ? AppPalette.lightWheelGlow : AppPalette.darkWheelGlow;
    final size = widget.size;
    // The glow extends past the tyre; the wheel itself is [size] wide.
    final glowSize = size * 1.6;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: glowSize,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: 0.5,
                    colors: [glow, glow, glow.withValues(alpha: 0)],
                    stops: const [0, 0.55, 1],
                  ),
                ),
              ),
            ),
            SizedBox.square(
              dimension: size,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const CustomPaint(painter: _BrakePainter()),
                  RotationTransition(
                    turns: _turns,
                    child: const RepaintBoundary(
                      child: CustomPaint(painter: _WheelPainter()),
                    ),
                  ),
                  const CustomPaint(painter: _SpecularPainter()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Proportions of the wheel, as fractions of its radius.
const _tyreInner = 0.70;
const _rimOuter = 0.72;
const _barrel = 0.68;
const _rotor = 0.52;
const _hub = 0.19;
const _spokeCount = 5;

/// Static layer: dark rim barrel, drilled brake rotor and the caliper.
class _BrakePainter extends CustomPainter {
  const _BrakePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final c = size.center(Offset.zero);

    canvas.drawCircle(c, r * _barrel, Paint()..color = AppPalette.wheelBarrel);

    final rotor = Paint()
      ..shader = RadialGradient(
        colors: const [AppPalette.wheelRimShade, AppPalette.wheelRotor],
      ).createShader(Rect.fromCircle(center: c, radius: r * _rotor));
    canvas.drawCircle(c, r * _rotor, rotor);
    final holes = Paint()..color = AppPalette.wheelBarrel;
    for (var i = 0; i < 24; i++) {
      final a = i * 2 * math.pi / 24;
      final ring = i.isEven ? 0.40 : 0.33;
      canvas.drawCircle(
        c + Offset(math.cos(a), math.sin(a)) * r * ring,
        r * 0.018,
        holes,
      );
    }

    // Caliper hugging the rotor at the top-end, like a real brake.
    final caliperRect = Rect.fromCircle(center: c, radius: r * 0.47);
    final caliper = Paint()
      ..color = AppPalette.wheelCaliper
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.15
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      caliperRect,
      -math.pi * 0.42,
      math.pi * 0.36,
      false,
      caliper,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Rotating layer: tyre with tread, rim lip, five twin spokes, hub, lug
/// nuts and a Hot Pink centre cap.
class _WheelPainter extends CustomPainter {
  const _WheelPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final c = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: c, radius: r);

    _paintTyre(canvas, c, r, rect);

    // Rim lip: a bright machined ring.
    canvas.drawCircle(
      c,
      (r * _rimOuter + r * (_barrel - 0.02)) / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * (_rimOuter - _barrel + 0.02)
        ..shader = const SweepGradient(
          colors: [
            AppPalette.wheelRimLight,
            AppPalette.wheelRimShade,
            AppPalette.wheelRim,
            AppPalette.wheelRimShade,
            AppPalette.wheelRimLight,
          ],
        ).createShader(rect),
    );

    _paintSpokes(canvas, c, r);
    _paintHub(canvas, c, r);
  }

  void _paintTyre(Canvas canvas, Offset c, double r, Rect rect) {
    final sidewall = (1 + _tyreInner) / 2;
    canvas.drawCircle(
      c,
      r * sidewall,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * (1 - _tyreInner)
        ..shader = RadialGradient(
          colors: const [
            AppPalette.wheelTire,
            AppPalette.wheelTread,
            AppPalette.wheelTire,
          ],
          stops: const [_tyreInner, 0.86, 1],
        ).createShader(rect),
    );
    // Tread blocks on the outer edge: the cue that the wheel is turning.
    final tread = Paint()
      ..color = AppPalette.wheelTread
      ..strokeWidth = r * 0.035
      ..strokeCap = StrokeCap.round;
    const blocks = 40;
    for (var i = 0; i < blocks; i++) {
      final a = i * 2 * math.pi / blocks;
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(c + dir * r * 0.93, c + dir * r * 0.985, tread);
    }
  }

  void _paintSpokes(Canvas canvas, Offset c, double r) {
    final fill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppPalette.wheelRimLight,
          AppPalette.wheelRim,
          AppPalette.wheelRimShade,
        ],
      ).createShader(Rect.fromCircle(center: c, radius: r));
    final edge = Paint()
      ..color = AppPalette.wheelRimShade
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.01;

    Offset at(double angle, double radius) =>
        c + Offset(math.cos(angle), math.sin(angle)) * radius;

    for (var i = 0; i < _spokeCount; i++) {
      final base = -math.pi / 2 + i * 2 * math.pi / _spokeCount;
      // Twin spokes: two tapered arms splitting from the hub.
      for (final side in const [-1.0, 1.0]) {
        final centre = base + side * 0.13;
        final root = base + side * 0.14;
        final path = Path()
          ..addPolygon([
            at(root - 0.14, r * _hub),
            at(centre - 0.085, r * _barrel),
            at(centre + 0.085, r * _barrel),
            at(root + 0.14, r * _hub),
          ], true);
        canvas
          ..drawPath(path, fill)
          ..drawPath(path, edge);
      }
    }
  }

  void _paintHub(Canvas canvas, Offset c, double r) {
    canvas.drawCircle(
      c,
      r * (_hub + 0.04),
      Paint()
        ..shader = const RadialGradient(
          colors: [AppPalette.wheelRimLight, AppPalette.wheelRimShade],
        ).createShader(Rect.fromCircle(center: c, radius: r * _hub)),
    );
    final nut = Paint()..color = AppPalette.wheelBarrel;
    for (var i = 0; i < _spokeCount; i++) {
      final a = -math.pi / 2 + (i + 0.5) * 2 * math.pi / _spokeCount;
      canvas.drawCircle(
        c + Offset(math.cos(a), math.sin(a)) * r * 0.14,
        r * 0.026,
        nut,
      );
    }
    final cap = Rect.fromCircle(center: c, radius: r * 0.08);
    canvas.drawCircle(
      c,
      r * 0.08,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppPalette.hotPink, AppPalette.hotPinkDeep],
        ).createShader(cap),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Static layer: a soft light reflection across the upper-start of the
/// wheel, which stays put while the wheel turns under it.
class _SpecularPainter extends CustomPainter {
  const _SpecularPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final c = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: c, radius: r * _rimOuter);
    canvas.drawCircle(
      c,
      r * _rimOuter,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.center,
          colors: [AppPalette.wheelSpecular, AppPalette.transparentBlack],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
