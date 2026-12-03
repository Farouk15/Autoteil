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
    // Light mode: flat off-white canvas, nothing to paint.
    if (colors.ambientGlow.a == 0 && colors.ambientGlowSecondary.a == 0) {
      return BackdropGroup(child: child);
    }
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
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
        // One shared backdrop for every GlassCard on the page.
        BackdropGroup(child: child),
      ],
    );
  }
}
