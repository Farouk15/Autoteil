import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Temporary text wordmark ("Auto" + Racing Red → Hot Pink "Teil") until the brand asset is
/// supplied. Always rendered left-to-right, also in Arabic.
class AutoTeilWordmark extends StatelessWidget {
  const AutoTeilWordmark({super.key, this.fontSize = 22});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final colors = AutoTeilColors.of(context);
    final style = TextStyle(
      fontFamily: 'Inter',
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
      color: colors.textPrimary,
    );
    return Semantics(
      label: 'AutoTeil',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.ltr,
        children: [
          Text('Auto', style: style, textDirection: TextDirection.ltr),
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (bounds) => colors.accentGradientForeground
                .createShader(bounds, textDirection: TextDirection.ltr),
            child: Text('Teil', style: style, textDirection: TextDirection.ltr),
          ),
        ],
      ),
    );
  }
}
