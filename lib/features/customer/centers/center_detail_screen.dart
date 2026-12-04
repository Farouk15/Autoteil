import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/inline_notice.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../demo/models/localized_text.dart';
import '../../../demo/state/demo_controller.dart';
import '../../business/shared/business_labels.dart';
import '../shared/contact_sheet.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/icons/app_icon.dart';

/// Service-center details: contact placeholder, hours, supported brands,
/// specialties and services with indicative demo prices. No booking.
class CenterDetailScreen extends StatelessWidget {
  const CenterDetailScreen({super.key, required this.businessId});

  final String businessId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = DemoScope.of(context).data;
    final center = data.businessById(businessId);
    final text = Theme.of(context).textTheme;
    if (center == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: AppIcon.store,
          title: l10n.noResultsTitle,
          message: l10n.noResultsBody,
        ),
      );
    }
    final services = data.servicesOf(center.id);

    return Scaffold(
      appBar: AppBar(title: Text(center.name)),
      body: PageBody(
        children: [
          BusinessHeader(business: center),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: () => showContactSheet(context, center),
            icon: const AppIconView.mono(AppIcon.call),
            label: Text(l10n.contactAction),
          ),
          const SizedBox(height: AppSpacing.lg),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LabeledValue(
                  label: l10n.labelOpeningHours,
                  value: center.openingHours.of(context),
                ),
                const SizedBox(height: AppSpacing.md),
                LabeledValue(
                  label: l10n.labelPhone,
                  value: center.phonePlaceholder,
                  tabular: true,
                ),
                Text(l10n.phonePlaceholderNote, style: text.bodySmall),
              ],
            ),
          ),
          SectionHeader(l10n.labelSupportedMakes),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final m in center.supportedMakes) StatusBadge(label: m),
            ],
          ),
          SectionHeader(l10n.labelSpecialties),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final s in center.specialties)
                StatusBadge(label: s.of(context), tone: StatusTone.info),
            ],
          ),
          SectionHeader(l10n.centerServicesTitle),
          if (services.isEmpty)
            Text(l10n.noCenterServices, style: text.bodySmall)
          else ...[
            GlassCard(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final (i, s) in services.indexed) ...[
                    if (i > 0) const Divider(),
                    ListTile(
                      title: Text(s.name.of(context)),
                      subtitle: Text(pricingLabel(l10n, s.pricingType)),
                      trailing: Text(
                        servicePriceText(context, s),
                        style: AppTypography.tabular(text.bodyMedium),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.indicativeDemoPrice, style: text.bodySmall),
          ],
          const SizedBox(height: AppSpacing.md),
          InlineNotice(message: l10n.noBookingNote, tone: StatusTone.info),
        ],
      ),
    );
  }
}
