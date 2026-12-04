import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/glass_backdrop.dart';
import '../../core/icons/app_icon.dart';

/// Cinematic welcome hero: headline above a full-width car photo that melts
/// into the canvas. Follows the app theme (light or dark).
///
/// The photo is never cropped or stretched: it always fits the available
/// width (max [_maxImageWidth]) at its native aspect ratio, because the car
/// spans almost the full frame and any `cover` crop would cut it.
class WelcomeHero extends StatefulWidget {
  const WelcomeHero({
    super.key,
    required this.scrollController,
    required this.onGetStarted,
  });

  /// Scroll position of the page, used for a subtle parallax.
  final ScrollController scrollController;
  final VoidCallback onGetStarted;

  static const imageAsset = 'assets/images/hero_gt3rs.jpg';

  /// Width / height of [imageAsset] (2000 × 860).
  static const imageAspectRatio = 2000 / 860;

  @override
  State<WelcomeHero> createState() => _WelcomeHeroState();
}

const _maxImageWidth = 1600.0;
const _wideBreakpoint = 700.0;
const _desktopBreakpoint = 1100.0;
const _entranceDuration = Duration(milliseconds: 1600);

class _WelcomeHeroState extends State<WelcomeHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: _entranceDuration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_entrance.isAnimating || _entrance.isCompleted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _entrance.value = 1;
    } else {
      _entrance.forward();
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  /// Scroll offset for parallax; 0 when reduced motion is requested.
  double _scrollOffset() {
    if (MediaQuery.disableAnimationsOf(context)) return 0;
    final c = widget.scrollController;
    if (!c.hasClients || c.positions.length != 1) return 0;
    return math.max(0, c.offset);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AutoTeilColors.of(context);
    final light = Theme.of(context).brightness == Brightness.light;
    // Light mode: the hero sits on the same hot-pink glow as the rest of
    // the page. Dark mode keeps its flat Graphite Black canvas.
    final hero = ColoredBox(
      color: light ? AppPalette.transparentBlack : colors.canvas,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final wide = width >= _wideBreakpoint;
          final desktop = width >= _desktopBreakpoint;
          final margin = desktop
              ? AppSpacing.xxl * 2
              : wide
              ? AppSpacing.xxl
              : AppSpacing.screenMargin;
          final imageWidth = math.min(width, _maxImageWidth);

          return AnimatedBuilder(
            animation: Listenable.merge([_entrance, widget.scrollController]),
            builder: (context, _) {
              final offset = _scrollOffset();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      margin,
                      desktop ? AppSpacing.xxl * 2 : AppSpacing.xxl,
                      margin,
                      wide ? AppSpacing.lg : AppSpacing.sm,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.topStart,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: _maxImageWidth,
                        ),
                        child: Opacity(
                          // Copy fades gently as the page scrolls away.
                          opacity: (1 - offset / 420).clamp(0.0, 1.0),
                          child: _HeroCopy(
                            entrance: _entrance,
                            wide: wide,
                            desktop: desktop,
                            onGetStarted: widget.onGetStarted,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: _HeroImage(
                      entrance: _entrance,
                      width: imageWidth,
                      parallax: offset * 0.18,
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
    return light ? GlassBackdrop(child: hero) : hero;
  }
}

/// Staggered fade-and-rise for one element of the copy.
class _Reveal extends StatelessWidget {
  const _Reveal({
    required this.entrance,
    required this.start,
    required this.child,
  });

  final Animation<double> entrance;
  final double start;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = Curves.easeOutCubic.transform(
      ((entrance.value - start) / 0.5).clamp(0.0, 1.0),
    );
    return Opacity(
      opacity: t,
      child: Transform.translate(
        offset: Offset(0, (1 - t) * AppSpacing.xl),
        child: child,
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({
    required this.entrance,
    required this.wide,
    required this.desktop,
    required this.onGetStarted,
  });

  final Animation<double> entrance;
  final bool wide;
  final bool desktop;
  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    final colors = AutoTeilColors.of(context);
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final latin = Localizations.localeOf(context).languageCode != 'ar';

    final titleSize = desktop
        ? 60.0
        : wide
        ? 46.0
        : 34.0;

    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _Reveal(
          entrance: entrance,
          start: 0,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: AppSpacing.xl,
                height: 2,
                decoration: BoxDecoration(gradient: colors.accentGradientVivid),
              ),
              const SizedBox(width: AppSpacing.md),
              Flexible(
                child: Text(
                  l10n.heroEyebrow,
                  style: text.labelMedium?.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w600,
                    letterSpacing: latin ? 2.4 : 0,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _Reveal(
          entrance: entrance,
          start: 0.1,
          child: Semantics(
            header: true,
            child: _GradientText(
              gradient: _titleGradient(
                colors.textPrimary,
                Theme.of(context).brightness == Brightness.dark
                    ? AppPalette.hotPink
                    : AppPalette.hotPinkDeep,
                light: Theme.of(context).brightness == Brightness.light,
              ),
              child: Text(
                l10n.heroTitle,
                style: text.displaySmall?.copyWith(
                  color: colors.textPrimary,
                  fontSize: titleSize,
                  fontWeight: FontWeight.w700,
                  height: latin ? 1.05 : 1.3,
                  letterSpacing: latin ? -titleSize * 0.025 : 0,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _Reveal(
          entrance: entrance,
          start: 0.2,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Text(
              l10n.heroSubtitle,
              style: (wide ? text.bodyLarge : text.bodyMedium)?.copyWith(
                color: colors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
        ),
      ],
    );

    final cta = _Reveal(
      entrance: entrance,
      start: 0.3,
      child: FilledButton.icon(
        onPressed: onGetStarted,
        icon: const AppIconView.mono(AppIcon.arrowDown, size: AppSizes.iconSm),
        label: Text(l10n.heroCta),
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        ),
      ),
    );

    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          heading,
          const SizedBox(height: AppSpacing.xl),
          cta,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: heading,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.xl),
        cta,
      ],
    );
  }
}

class _HeroImage extends StatelessWidget {
  const _HeroImage({
    required this.entrance,
    required this.width,
    required this.parallax,
  });

  final Animation<double> entrance;
  final double width;
  final double parallax;

  @override
  Widget build(BuildContext context) {
    final canvas = AutoTeilColors.of(context).canvas;
    final height = width / WelcomeHero.imageAspectRatio;
    final t = Curves.easeOutCubic.transform(
      (entrance.value / 0.85).clamp(0.0, 1.0),
    );

    return Semantics(
      image: true,
      label: AppLocalizations.of(context).heroImageLabel,
      child: SizedBox(
        width: width,
        height: height,
        child: ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: Offset(0, parallax),
                  child: Transform.scale(
                    scale: 1.04 - 0.04 * t,
                    alignment: Alignment.bottomCenter,
                    child: Image.asset(
                      WelcomeHero.imageAsset,
                      width: width,
                      height: height,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.medium,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
              // Melt the bright sky into the canvas, settle the road into
              // shadow, and soften the side edges on wide screens.
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      canvas,
                      canvas.withValues(alpha: 0.7),
                      canvas.withValues(alpha: 0.15),
                      canvas.withValues(alpha: 0),
                      canvas.withValues(alpha: 0.4),
                      canvas,
                    ],
                    stops: const [0, 0.14, 0.34, 0.55, 0.85, 1],
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      canvas.withValues(alpha: 0.5),
                      canvas.withValues(alpha: 0),
                      canvas.withValues(alpha: 0),
                      canvas.withValues(alpha: 0.5),
                    ],
                    stops: const [0, 0.05, 0.95, 1],
                  ),
                ),
              ),
              // Racing Red → Hot Pink light pooling on the road under the car.
              Opacity(
                opacity: t,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, 1.1),
                      radius: 0.9,
                      colors: [
                        AppPalette.hotPink.withValues(alpha: 0.28),
                        AppPalette.racingRed.withValues(alpha: 0.12),
                        AppPalette.racingRed.withValues(alpha: 0),
                      ],
                      stops: const [0, 0.45, 1],
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Opacity(
                  opacity: t,
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppPalette.racingRed.withValues(alpha: 0),
                          AppPalette.racingRed,
                          AppPalette.hotPink,
                          AppPalette.hotPink.withValues(alpha: 0),
                        ],
                        stops: const [0, 0.3, 0.7, 1],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hero headline: the text colour warming into pink towards the line end.
/// Dark: white into Hot Pink (5.3:1 on Graphite Black). Light: a wider
/// hot-pink run, Hot Pink Deep (4.8:1 on the light canvas) into Hot Pink
/// (3.3:1, above the 3:1 large-text minimum at this size and weight).
LinearGradient _titleGradient(Color text, Color pink, {required bool light}) =>
    LinearGradient(
      begin: AlignmentDirectional.centerStart,
      end: AlignmentDirectional.centerEnd,
      colors: light
          ? [text, text, AppPalette.hotPinkDeep, AppPalette.hotPink]
          : [text, text, pink],
      stops: light ? const [0, 0.3, 0.7, 1] : const [0, 0.45, 1],
    );

/// Paints [child] (text) with [gradient], resolving start/end for RTL.
class _GradientText extends StatelessWidget {
  const _GradientText({required this.gradient, required this.child});

  final LinearGradient gradient;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) =>
          gradient.createShader(bounds, textDirection: direction),
      child: child,
    );
  }
}
