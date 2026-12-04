import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../motion/app_motion.dart';
import '../motion/motion_widgets.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'brand_logo_resolver.dart';

/// Loads the bundled asset list once and exposes a [BrandLogoResolver].
abstract final class BrandLogos {
  static Future<BrandLogoResolver>? _resolver;

  static Future<BrandLogoResolver> resolver([AssetBundle? bundle]) {
    return _resolver ??= AssetManifest.loadFromAssetBundle(bundle ?? rootBundle)
        .then((m) => BrandLogoResolver(m.listAssets().toSet()));
  }

  /// Test hook: forget the cached manifest.
  @visibleForTesting
  static void reset() => _resolver = null;
}

/// The vehicle's brand logo with the vehicle name underneath
/// (DESIGN.md §2.2 vehicle showcase). The logo sits on a light circular
/// plate over a soft pink glow, so every logo (including dark ones) reads
/// in light and dark mode.
class VehicleShowcase extends StatelessWidget {
  const VehicleShowcase({
    super.key,
    required this.make,
    required this.displayName,
    this.nameStyle,
    this.trailing,
  });

  final String make;

  /// Shown under the logo (e.g. "BMW 340i").
  final String displayName;
  final TextStyle? nameStyle;

  /// Optional widget at the end of the name row (chevron, badge).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Switching vehicles swaps the logo with a soft scale-and-fade and
        // cross-fades the name.
        SizedBox(
          height: AppSizes.brandLogoArea,
          child: AnimatedSwitcher(
            duration: AppMotion.of(context, AppMotion.medium),
            switchInCurve: AppMotion.spring,
            switchOutCurve: AppMotion.ease,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.85, end: 1).animate(animation),
                child: child,
              ),
            ),
            child: BrandLogo(key: ValueKey(make), make: make),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: AppMotion.of(context, AppMotion.short),
                child: Text(
                  displayName,
                  key: ValueKey(displayName),
                  style: nameStyle ?? Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ],
    );
  }
}

/// A make's logo on a circular plate; a monogram when no logo is bundled.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, required this.make});

  final String make;

  @override
  Widget build(BuildContext context) {
    final colors = AutoTeilColors.of(context);
    return Semantics(
      label: make,
      image: true,
      excludeSemantics: true,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft pink glow behind the plate (glassmorphism accent).
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  radius: 0.5,
                  colors: [
                    colors.ambientGlow,
                    colors.ambientGlow.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Container(
            width: AppSizes.brandLogoPlate,
            height: AppSizes.brandLogoPlate,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppPalette.brandLogoPlate,
              border: Border.all(color: colors.glassEdgeHighlight),
              boxShadow: [
                BoxShadow(
                  color: colors.glassShadow,
                  blurRadius: AppSpacing.lg,
                  offset: const Offset(0, AppSpacing.xs),
                ),
              ],
            ),
            child: FutureBuilder<BrandLogoResolver>(
              future: BrandLogos.resolver(DefaultAssetBundle.of(context)),
              // Skeleton while the asset list loads, then a cross-fade to
              // the logo (or its monogram).
              builder: (context, snapshot) => AnimatedSwitcher(
                duration: AppMotion.of(context, AppMotion.short),
                child: _logoContent(make, snapshot),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// What the logo plate shows for [snapshot]: a skeleton while loading,
/// then the logo, or the monogram when there is none.
Widget _logoContent(String make, AsyncSnapshot<BrandLogoResolver> snapshot) {
  final resolver = snapshot.data;
  if (resolver == null) {
    return snapshot.hasError
        ? _Monogram(make: make)
        : const SkeletonBox(shape: BoxShape.circle);
  }
  final path = resolver.resolve(make);
  if (path == null) return _Monogram(make: make);
  return Image.asset(
    path,
    key: ValueKey(path),
    fit: BoxFit.contain,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
    errorBuilder: (context, error, stack) => _Monogram(make: make),
  );
}

/// Fallback when a make has no bundled logo: its short mark (BMW, MB, VW).
class _Monogram extends StatelessWidget {
  const _Monogram({required this.make});

  final String make;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FittedBox(
        child: Text(
          BrandLogoResolver.monogram(make),
          textDirection: TextDirection.ltr,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
            fontSize: 22,
            letterSpacing: 0.5,
            color: AppPalette.graphiteBlack,
          ),
        ),
      ),
    );
  }
}
