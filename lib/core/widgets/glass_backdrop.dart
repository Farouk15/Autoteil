import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Faint, soft-edged pink and red glows behind page content, so the
/// translucent glass cards above them read as glass (DESIGN.md §2.2).
///
/// Purely decorative: it ignores pointers and is excluded from semantics.
/// Mirrors with the text direction (the pink glow sits at the top-end).
class GlassBackdrop extends StatelessWidget {
  const GlassBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = AutoTeilColors.of(context);
    final direction = Directionality.of(context);
    final end = direction == TextDirection.rtl ? -1.0 : 1.0;
    final light = Theme.of(context).brightness == Brightness.light;
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: _TopFade(
                enabled: light,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      // Centred below the top edge so the glow has faded out
                      // where the body meets the opaque app bar (no seam).
                      center: Alignment(end, -0.2),
                      radius: 0.9,
                      colors: [
                        colors.ambientGlow,
                        colors.ambientGlow.withValues(alpha: 0),
                      ],
                    ),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment(-end, 1),
                        radius: 0.9,
                        colors: [
                          colors.ambientGlowSecondary,
                          colors.ambientGlowSecondary.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        // One shared backdrop for every GlassCard on the page.
        BackdropGroup(child: child),
      ],
    );
  }
}

/// Fades [child] in over the top [_fadeHeight] px (light mode only), so the
/// stronger light-mode glow never ends in a seam under the app bar.
class _TopFade extends StatelessWidget {
  const _TopFade({required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  static const _fadeHeight = 160.0;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) {
        final stop = (_fadeHeight / bounds.height).clamp(0.0, 1.0);
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [AppPalette.transparentBlack, AppPalette.opaqueBlack],
          stops: [0, stop],
        ).createShader(bounds);
      },
      child: child,
    );
  }
}
