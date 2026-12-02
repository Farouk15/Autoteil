import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/inline_notice.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../demo/models/demo_business.dart';
import '../../../demo/models/localized_text.dart';

/// SIMULATED contact sheet: shows the masked placeholder number and opening
/// hours. It never dials, messages or opens another app (DEMO_SCOPE.md §4.4).
Future<void> showContactSheet(BuildContext context, DemoBusiness business) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      final text = Theme.of(context).textTheme;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.contactSheetTitle(business.name),
                style: text.titleLarge,
              ),
              const SizedBox(height: AppSpacing.lg),
              LabeledValue(
                label: l10n.labelPhone,
                value: business.phonePlaceholder,
                tabular: true,
              ),
              const SizedBox(height: AppSpacing.md),
              LabeledValue(
                label: l10n.labelOpeningHours,
                value: business.openingHours.of(context),
              ),
              const SizedBox(height: AppSpacing.md),
              LabeledValue(
                label: l10n.labelArea,
                value: business.area.of(context),
              ),
              const SizedBox(height: AppSpacing.lg),
              InlineNotice(
                message: l10n.contactSheetNote,
                tone: StatusTone.info,
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.actionClose),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Name, rating and area header shared by center and store details.
class BusinessHeader extends StatelessWidget {
  const BusinessHeader({super.key, required this.business});

  final DemoBusiness business;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(business.name, style: text.headlineSmall),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            StatusBadge(
              label: l10n.demoRating(business.rating.toStringAsFixed(1)),
              tone: StatusTone.info,
              icon: Icons.star_outline,
            ),
            StatusBadge(
              label: business.area.of(context),
              icon: Icons.place_outlined,
            ),
          ],
        ),
        if (business.description != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(business.description!.of(context), style: text.bodyMedium),
        ],
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.locationNote, style: AppTypography.tabular(text.bodySmall)),
      ],
    );
  }
}
