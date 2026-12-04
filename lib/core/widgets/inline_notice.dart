import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'status_badge.dart';
import '../icons/app_icon.dart';

/// Non-blocking inline message (icon + text, never colour alone).
class InlineNotice extends StatelessWidget {
  const InlineNotice({
    super.key,
    required this.message,
    this.tone = StatusTone.warning,
  });

  final String message;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = AutoTeilColors.of(context);
    final (color, icon) = switch (tone) {
      StatusTone.warning => (colors.warning, AppIcon.warning),
      StatusTone.error => (colors.error, AppIcon.error),
      StatusTone.success => (colors.success, AppIcon.success),
      StatusTone.info => (colors.info, AppIcon.info),
      StatusTone.neutral => (colors.textSecondary, AppIcon.info),
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppIconView(icon, size: 18, color: color),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(message, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    );
  }
}
