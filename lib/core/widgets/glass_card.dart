import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Drop-in replacement for [Card] with a real frosted-glass blur
/// (DESIGN.md §2.2). Fill, border and shadow come from `CardTheme`; this
/// adds a [AppSizes.glassBlur] backdrop blur clipped to the card shape.
///
/// Uses [BackdropFilter.grouped], so cards inside one [BackdropGroup]
/// (see `GlassBackdrop`) share a single backdrop read, keeping long lists
/// smooth. Without a group it falls back to a regular backdrop filter.
class GlassCard extends StatelessWidget {
  const GlassCard({super.key, required this.child, this.clipBehavior});

  final Widget child;

  /// Kept for API parity with [Card]. The blur must stay inside the
  /// rounded shape, so anything other than an anti-aliased clip is
  /// promoted to [Clip.antiAlias].
  final Clip? clipBehavior;

  static final _blur = ImageFilter.blur(
    sigmaX: AppSizes.glassBlur,
    sigmaY: AppSizes.glassBlur,
  );

  @override
  Widget build(BuildContext context) {
    // An opaque fill (light mode) hides the backdrop, so skip the blur.
    final opaque = AutoTeilColors.of(context).glassSurface.a == 1;
    return Card(
      clipBehavior: clipBehavior == Clip.antiAliasWithSaveLayer
          ? Clip.antiAliasWithSaveLayer
          : Clip.antiAlias,
      child: opaque
          ? child
          : BackdropFilter.grouped(filter: _blur, child: child),
    );
  }
}
