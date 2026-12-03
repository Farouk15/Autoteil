import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'status_badge.dart';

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
      StatusTone.warning => (colors.warning, Icons.warning_amber_rounded),
      StatusTone.error => (colors.error, Icons.error_outline),
      StatusTone.success => (colors.success, Icons.check_circle_outline),
      StatusTone.info => (colors.info, Icons.info_outline),
      StatusTone.neutral => (colors.textSecondary, Icons.info_outline),
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(message, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    );
  }
}
