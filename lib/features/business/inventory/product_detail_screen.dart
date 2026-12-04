import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/layout.dart';
import '../../../demo/models/localized_text.dart';
import '../../../demo/state/demo_controller.dart';
import '../shared/business_labels.dart';
import 'product_form_screen.dart';
import 'stock_adjustment_sheet.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/icons/app_icon.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = DemoScope.of(context).data;
    final product = data.productById(productId);
    if (product == null) return const Scaffold();
    final format = AppFormat.of(context);
    final text = Theme.of(context).textTheme;
    final adjustments = data
        .stockAdjustmentsOf(product.businessId)
        .where((a) => a.productId == product.id)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(product.name.of(context)),
        actions: [
          IconButton(
            tooltip: l10n.editProduct,
            icon: const AppIconView(AppIcon.edit),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ProductFormScreen(
                  businessId: product.businessId,
                  product: product,
                ),
              ),
            ),
          ),
        ],
      ),
      body: PageBody(
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.quantityInStock(
                          AppFormat.integer(product.quantity, format.locale),
                        ),
                        style: AppTypography.tabular(text.headlineSmall),
                      ),
                    ),
                    StockBadge(product: product),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  spacing: AppSpacing.xl,
                  runSpacing: AppSpacing.md,
                  children: [
                    LabeledValue(label: l10n.labelBrand, value: product.brand),
                    LabeledValue(
                      label: l10n.labelCategory,
                      value: product.category.of(context),
                    ),
                    LabeledValue(
                      label: l10n.labelCondition,
                      value: conditionLabel(l10n, product.condition),
                    ),
                    LabeledValue(
                      label: l10n.labelPurchaseCost,
                      value: format.money(product.purchaseCost),
                      tabular: true,
                    ),
                    LabeledValue(
                      label: l10n.labelSellingPrice,
                      value: format.money(product.sellingPrice),
                      tabular: true,
                    ),
                    LabeledValue(
                      label: l10n.labelLowStockThreshold,
                      value: AppFormat.integer(
                        product.lowStockThreshold,
                        format.locale,
                      ),
                      tabular: true,
                    ),
                  ],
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
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: () => showStockAdjustmentSheet(context, product),
            icon: const AppIconView.mono(AppIcon.filters),
            label: Text(l10n.adjustStock),
          ),
          SectionHeader(l10n.stockAdjustments),
          if (adjustments.isEmpty)
            Text(l10n.noStockAdjustments, style: text.bodySmall)
          else
            GlassCard(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (var i = 0; i < adjustments.length; i++) ...[
                    if (i > 0) const Divider(),
                    ListTile(
                      leading: AppIconView(
                        adjustments[i].quantityDelta > 0
                            ? AppIcon.addCircle
                            : AppIcon.removeCircle,
                      ),
                      title: Text(adjustments[i].reason),
                      subtitle: Text(format.date(adjustments[i].createdAt)),
                      trailing: Text(
                        '${adjustments[i].quantityDelta > 0 ? '+' : '−'}'
                        '${AppFormat.integer(adjustments[i].quantityDelta.abs(), format.locale)}',
                        style: AppTypography.tabular(text.titleSmall),
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
