import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'app_motion.dart';
import '../icons/app_icon.dart';

/// Scales its child down while [pressed] and springs back on release.
/// Purely visual: gestures stay with the child's own [InkWell] or button.
class PressScale extends StatelessWidget {
  const PressScale({
    super.key,
    required this.pressed,
    required this.child,
    this.scale = AppMotion.pressScaleCard,
  });

  final bool pressed;
  final double scale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: pressed ? scale : 1,
      duration: AppMotion.of(
        context,
        pressed ? AppMotion.press : AppMotion.short,
      ),
      curve: pressed ? Curves.easeOut : AppMotion.spring,
      child: child,
    );
  }
}

/// Fades and lifts its child in once, when first built. [index] staggers
/// items of a list; only the first [maxStaggered] items wait, so long lists
/// never feel slow.
class EntranceTransition extends StatefulWidget {
  const EntranceTransition({
    super.key,
    required this.child,
    this.index = 0,
    this.maxStaggered = 8,
  });

  final Widget child;
  final int index;
  final int maxStaggered;

  /// Vertical travel of the lift.
  static const double offset = AppSpacing.md;

  @override
  State<EntranceTransition> createState() => _EntranceTransitionState();
}

class _EntranceTransitionState extends State<EntranceTransition>
    with SingleTickerProviderStateMixin {
  // One controller covers the stagger delay plus the move, so there is no
  // timer to cancel: the item simply holds still for the first part.
  late final int _slot = widget.index.clamp(0, widget.maxStaggered);
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.medium + AppMotion.stagger * _slot,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      (AppMotion.stagger * _slot).inMicroseconds /
          _controller.duration!.inMicroseconds,
      1,
      curve: AppMotion.ease,
    ),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    AppMotion.reduced(context) ? _controller.value = 1 : _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curve,
      child: AnimatedBuilder(
        animation: _curve,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, EntranceTransition.offset * (1 - _curve.value)),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}

/// Plays a soft fade-through when [index] changes (tab switch), keeping
/// every child mounted like an [IndexedStack].
class FadeThroughIndexedStack extends StatefulWidget {
  const FadeThroughIndexedStack({
    super.key,
    required this.index,
    required this.children,
  });

  final int index;
  final List<Widget> children;

  @override
  State<FadeThroughIndexedStack> createState() =>
      _FadeThroughIndexedStackState();
}

class _FadeThroughIndexedStackState extends State<FadeThroughIndexedStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.medium,
    value: 1,
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.ease,
  );
  late final Animation<double> _scale = Tween<double>(
    begin: 0.985,
    end: 1,
  ).animate(_fade);

  @override
  void didUpdateWidget(FadeThroughIndexedStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index && !AppMotion.reduced(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: ScaleTransition(
        scale: _scale,
        child: IndexedStack(index: widget.index, children: widget.children),
      ),
    );
  }
}

/// Icon that pops in with a small spring when it appears. Used as a
/// navigation destination's selected icon, so the pop plays on selection.
class PopInIcon extends StatefulWidget {
  const PopInIcon(this.icon, {super.key});

  final AppIcon icon;

  @override
  State<PopInIcon> createState() => _PopInIconState();
}

class _PopInIconState extends State<PopInIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.medium,
  );
  late final Animation<double> _scale = Tween<double>(
    begin: 0.8,
    end: 1,
  ).animate(CurvedAnimation(parent: _controller, curve: AppMotion.spring));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.isDismissed) {
      AppMotion.reduced(context)
          ? _controller.value = 1
          : _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _scale, child: AppIconView(widget.icon));
}

/// An integer that rolls from its previous value to the new one, like an
/// odometer (UI Moments "Odometer Stepper"). The first value shows as is;
/// only changes animate. Figures should be tabular so digits don't jitter.
class AnimatedCount extends StatelessWidget {
  const AnimatedCount({
    super.key,
    required this.value,
    required this.format,
    this.style,
  });

  final int value;
  final String Function(int value) format;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      // Announce the final value, not every frame.
      label: format(value),
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: value.toDouble()),
        duration: AppMotion.of(context, AppMotion.long),
        curve: AppMotion.ease,
        builder: (context, v, _) => Text(format(v.round()), style: style),
      ),
    );
  }
}

/// A slim bar that fills from empty to [value] (0–1) on first build and
/// animates between later values.
class AnimatedProgressBar extends StatelessWidget {
  const AnimatedProgressBar({
    super.key,
    required this.value,
    required this.color,
  });

  final double value;
  final Color color;

  static const double height = 4;

  @override
  Widget build(BuildContext context) {
    final track = AutoTeilColors.of(context).surfaceNested;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0, 1)),
      duration: AppMotion.of(context, AppMotion.long),
      curve: AppMotion.ease,
      builder: (context, v, _) => ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.badge),
        child: LinearProgressIndicator(
          value: v,
          minHeight: height,
          color: color,
          backgroundColor: track,
        ),
      ),
    );
  }
}

/// Shimmering placeholder for content that is still loading (skeleton
/// state). Static when motion is reduced.
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({super.key, this.shape = BoxShape.rectangle});

  final BoxShape shape;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AutoTeilColors.of(context);
    final base = colors.surfaceNested;
    final shine = colors.glassSheen;
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value * 3 - 1; // sweep from -1 to 2
          return DecoratedBox(
            decoration: BoxDecoration(
              shape: widget.shape,
              borderRadius: widget.shape == BoxShape.rectangle
                  ? BorderRadius.circular(AppRadii.control)
                  : null,
              gradient: LinearGradient(
                begin: Alignment(t - 1, 0),
                end: Alignment(t + 1, 0),
                colors: [base, Color.alphaBlend(shine, base), base],
                stops: const [0.35, 0.5, 0.65],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Rounded outline in the vivid Hot Pink gradient that fades in while
/// [selected] (selected cards, DESIGN.md §2.2). Paints over its child and
/// ignores pointers.
class SelectionOutline extends StatelessWidget {
  const SelectionOutline({
    super.key,
    required this.selected,
    required this.child,
    this.radius = AppRadii.card,
  });

  final bool selected;
  final double radius;
  final Widget child;

  static const double width = 1.5;

  @override
  Widget build(BuildContext context) {
    final gradient = AutoTeilColors.of(context).accentGradientVivid;
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: selected ? 1 : 0,
              duration: AppMotion.of(context, AppMotion.short),
              curve: AppMotion.ease,
              child: CustomPaint(
                painter: _OutlinePainter(
                  gradient,
                  radius,
                  Directionality.of(context),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _OutlinePainter extends CustomPainter {
  const _OutlinePainter(this.gradient, this.radius, this.direction);

  final Gradient gradient;
  final double radius;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(SelectionOutline.width / 2),
      Radius.circular(radius),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = SelectionOutline.width
        ..shader = gradient.createShader(rect, textDirection: direction),
    );
  }

  @override
  bool shouldRepaint(_OutlinePainter old) =>
      old.gradient != gradient ||
      old.radius != radius ||
      old.direction != direction;
}

/// Swings its child like a ringing bell (UI Moments "Bell Toggle"): once
/// when it first appears with [unread] > 0, and again whenever [unread]
/// grows. Never loops; still when motion is reduced.
class BellSwing extends StatefulWidget {
  const BellSwing({super.key, required this.unread, required this.child});

  final int unread;
  final Widget child;

  /// Swing angles in degrees, settling to rest.
  static const angles = [0.0, 18.0, -15.0, 11.0, -7.0, 3.0, 0.0];
  static const duration = Duration(milliseconds: 760);

  @override
  State<BellSwing> createState() => _BellSwingState();
}

class _BellSwingState extends State<BellSwing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: BellSwing.duration,
  );
  late final Animation<double> _turns = TweenSequence<double>([
    for (var i = 0; i < BellSwing.angles.length - 1; i++)
      TweenSequenceItem(
        tween: Tween(
          begin: BellSwing.angles[i] / 360,
          end: BellSwing.angles[i + 1] / 360,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 1,
      ),
  ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  bool _started = false;

  void _ring() {
    if (!AppMotion.reduced(context)) _controller.forward(from: 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.unread > 0) _ring();
  }

  @override
  void didUpdateWidget(BellSwing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.unread > oldWidget.unread) _ring();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
    turns: _turns,
    alignment: Alignment.topCenter,
    child: widget.child,
  );
}
