import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../demo/logic/discovery_search.dart';
import '../../../demo/models/demo_business.dart';
import '../../../demo/models/demo_catalog.dart';
import '../../../demo/models/demo_vehicle.dart';
import '../../../demo/models/localized_text.dart';
import '../../business/shared/business_labels.dart';
import '../shared/customer_labels.dart';
import 'part_detail_screen.dart';
import '../../../core/icons/app_icon.dart';

/// [preview]: opened from a store's own Storefront preview.
void openPart(BuildContext context, String productId, {bool preview = false}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => PartDetailScreen(productId: productId, preview: preview),
    ),
  );
}

/// Badge stating whether a part is listed for the selected vehicle.
class FitmentBadge extends StatelessWidget {
  const FitmentBadge({super.key, required this.product, required this.vehicle});

  final DemoProduct product;
  final DemoVehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (product.isUniversal) {
      return StatusBadge(label: l10n.universalFit, icon: AppIcon.universal);
    }
    return VehicleFitment.productFits(product, vehicle)
        ? StatusBadge(
            label: l10n.fitsYourVehicle(vehicle.displayName),
            tone: StatusTone.success,
            icon: AppIcon.success,
          )
        : StatusBadge(
            label: l10n.notListedForVehicle(vehicle.displayName),
            icon: AppIcon.help,
          );
  }
}

/// Search result: name, brand, condition, indicative price, store,
/// availability and fitment. No cart or order controls.
class PartCard extends StatelessWidget {
  const PartCard({
    super.key,
    required this.product,
    required this.store,
    this.vehicle,
    this.showStore = true,
    this.preview = false,
  });

  final DemoProduct product;
  final DemoBusiness? store;
  final DemoVehicle? vehicle;
  final bool showStore;

  /// Storefront preview: shows listed compatibility instead of a car
  /// owner's vehicle fit.
  final bool preview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = AppFormat.of(context);
    final text = Theme.of(context).textTheme;

    return SurfaceCard(
      onTap: () => openPart(context, product.id, preview: preview),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name.of(context), style: text.titleMedium),
                    Text(
                      '${product.brand} · ${product.category.of(context)}',
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    format.money(product.sellingPrice),
                    style: AppTypography.tabular(text.titleMedium),
                  ),
                  Text(l10n.indicativeDemoPrice, style: text.labelSmall),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              StatusBadge(label: conditionLabel(l10n, product.condition)),
              AvailabilityBadge(product: product),
              if (vehicle != null)
                FitmentBadge(product: product, vehicle: vehicle!),
            ],
          ),
          if (vehicle == null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              product.isUniversal
                  ? l10n.universalFit
                  : l10n.compatibleWith(product.compatibleVehicles.join(', ')),
              style: text.bodySmall,
            ),
          ],
          if (showStore && store != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                const AppIconView(AppIcon.store, size: 16),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    '${store!.name} · ${store!.area.of(context)}',
                    style: text.bodySmall,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
