import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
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
import '../shared/customer_labels.dart';
import 'part_card.dart';
import 'store_detail_screen.dart';
import '../../../core/widgets/glass_card.dart';

/// Product details for one store listing. The store is contacted directly
/// (simulated); there is no cart, order or price comparison.
class PartDetailScreen extends StatelessWidget {
  const PartDetailScreen({
    super.key,
    required this.productId,
    this.preview = false,
  });

  final String productId;

  /// Opened from the store's own Storefront preview: no car owner vehicle
  /// fit and no link back to the same store.
  final bool preview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = DemoScope.of(context).data;
    final product = data.productById(productId);
    final store = product == null
        ? null
        : data.businessById(product.businessId);
    final format = AppFormat.of(context);
    final text = Theme.of(context).textTheme;

    if (product == null || store == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.inventory_2_outlined,
          title: l10n.noResultsTitle,
          message: l10n.noResultsBody,
        ),
      );
    }
    final vehicle = preview ? null : data.vehicleById(data.selectedVehicleId);

    return Scaffold(
      appBar: AppBar(title: Text(product.name.of(context))),
      body: PageBody(
        children: [
          Text(product.name.of(context), style: text.headlineSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(product.brand, style: text.bodyMedium),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              StatusBadge(label: conditionLabel(l10n, product.condition)),
              AvailabilityBadge(product: product),
              if (vehicle != null)
                FitmentBadge(product: product, vehicle: vehicle),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  format.money(product.sellingPrice),
                  style: AppTypography.tabular(text.headlineSmall),
                ),
                Text(l10n.indicativeDemoPrice, style: text.bodySmall),
                const SizedBox(height: AppSpacing.lg),
                LabeledValue(
                  label: l10n.labelCategory,
                  value: product.category.of(context),
                ),
                const SizedBox(height: AppSpacing.md),
                LabeledValue(
                  label: l10n.labelCompatibility,
                  value: product.isUniversal
                      ? l10n.universalFit
                      : product.compatibleVehicles.join('\n'),
                ),
              ],
            ),
          ),
          if (!preview) ...[
            SectionHeader(l10n.labelStore),
            GlassCard(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: const Icon(Icons.storefront_outlined),
                title: Text(store.name),
                subtitle: Text(store.area.of(context)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => StoreDetailScreen(businessId: store.id),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: () => showContactSheet(context, store),
            icon: const Icon(Icons.call_outlined),
            label: Text(l10n.contactAction),
          ),
          const SizedBox(height: AppSpacing.md),
          InlineNotice(
            message: l10n.partsSearchOnlyNote,
            tone: StatusTone.info,
          ),
        ],
      ),
    );
  }
}
