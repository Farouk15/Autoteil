import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

@immutable
class BarDatum {
  const BarDatum({required this.label, required this.value, this.valueLabel});

  final String label;
  final double value;

  /// Formatted value used for accessibility (e.g. "EGP 4,480").
  final String? valueLabel;
}

/// Minimal bar chart built from layout widgets (no chart dependency).
/// Exposes a text summary to screen readers.
class SimpleBarChart extends StatelessWidget {
  const SimpleBarChart({super.key, required this.data, this.height = 150});

  final List<BarDatum> data;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = AutoTeilColors.of(context);
    final text = Theme.of(context).textTheme;
    final max = data.fold<double>(0, (m, d) => d.value > m ? d.value : m);
    final summary = data
        .map((d) => '${d.label}: ${d.valueLabel ?? d.value}')
        .join(', ');

    return Semantics(
      label: AppLocalizations.of(context).chartSemantics(summary),
      excludeSemantics: true,
      child: SizedBox(
        height: height,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final d in data)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            heightFactor: max == 0 ? 0 : d.value / max,
                            widthFactor: 0.7,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.emphasis,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(AppSpacing.xs),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Container(height: 1, color: colors.border),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        d.label,
                        style: text.labelSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
