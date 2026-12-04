import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../icons/app_icon.dart';

enum StatusTone {
  neutral,
  info,
  success,
  warning,
  error;

  /// Foreground colour of this tone in the current theme.
  Color colorIn(AutoTeilColors colors) => switch (this) {
    StatusTone.neutral => colors.textSecondary,
    StatusTone.info => colors.info,
    StatusTone.success => colors.success,
    StatusTone.warning => colors.warning,
    StatusTone.error => colors.error,
  };
}

/// Small pill with icon + text, so status is never conveyed by colour alone
/// (DESIGN.md §8).
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.tone = StatusTone.neutral,
    this.icon,
  });

  final String label;
  final StatusTone tone;
  final AppIcon? icon;

  @override
  Widget build(BuildContext context) {
    final colors = AutoTeilColors.of(context);
    final color = tone.colorIn(colors);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadii.badge),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon case final icon?) ...[
            AppIconView(icon, size: 14, color: color),
            const SizedBox(width: AppSpacing.xs),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
