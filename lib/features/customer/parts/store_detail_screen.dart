import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/inline_notice.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../demo/models/localized_text.dart';
import '../../../demo/state/demo_controller.dart';
import '../shared/contact_sheet.dart';
import 'part_card.dart';
import '../../../core/icons/app_icon.dart';

/// Customer view of a fictional parts store: details, simulated contact and
/// its listed products.
///
/// With [preview] it is the store's own Storefront tab: a root tab (no back
/// arrow) showing what car owners see, without any car owner's vehicle.
class StoreDetailScreen extends StatelessWidget {
  const StoreDetailScreen({
    super.key,
    required this.businessId,
    this.preview = false,
  });

  final String businessId;
  final bool preview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = DemoScope.of(context).data;
    final store = data.businessById(businessId);
    final text = Theme.of(context).textTheme;
    if (store == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: AppIcon.store,
          title: l10n.noResultsTitle,
          message: l10n.noResultsBody,
        ),
      );
    }
    final products = data.productsOf(store.id).toList()
      ..sort((a, b) => a.name.en.compareTo(b.name.en));
    final vehicle = preview ? null : data.vehicleById(data.selectedVehicleId);

    return Scaffold(
      appBar: preview
          ? AppBar(
              automaticallyImplyLeading: false,
              title: Text(l10n.navStorefront),
            )
          : AppBar(title: Text(store.name)),
      body: PageBody(
        children: [
          if (preview) ...[
            InlineNotice(
              message: l10n.storefrontPreviewNote,
              tone: StatusTone.info,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          BusinessHeader(business: store),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: () => showContactSheet(context, store),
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
                  value: store.openingHours.of(context),
                ),
                const SizedBox(height: AppSpacing.md),
                LabeledValue(
                  label: l10n.labelPhone,
                  value: store.phonePlaceholder,
                  tabular: true,
                ),
                Text(l10n.phonePlaceholderNote, style: text.bodySmall),
              ],
            ),
          ),
          SectionHeader(l10n.storeProductsTitle),
          if (products.isEmpty)
            Text(l10n.noStoreProducts, style: text.bodySmall)
          else
            for (final p in products)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: PartCard(
                  product: p,
                  store: store,
                  vehicle: vehicle,
                  showStore: false,
                  preview: preview,
                ),
              ),
        ],
      ),
    );
  }
}
