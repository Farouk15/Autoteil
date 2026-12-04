import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/search_field.dart';
import '../../../demo/models/demo_business.dart';
import '../../../demo/models/demo_catalog.dart';
import '../../../demo/models/localized_text.dart';
import '../../../demo/state/demo_controller.dart';
import '../shared/business_labels.dart';
import 'product_detail_screen.dart';
import 'product_form_screen.dart';
import '../../../core/icons/app_icon.dart';

void openProduct(BuildContext context, DemoProduct product) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ProductDetailScreen(productId: product.id),
    ),
  );
}

/// Root "Inventory" tab: searchable product list with low-stock filter.
class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key, required this.businessId});

  final String businessId;

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String _query = '';
  bool _lowStockOnly = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = DemoScope.of(context).data;
    final all = data.productsOf(widget.businessId);
    // Match the bottom-navigation label: "Products" for a parts store.
    final isStore =
        data.businessById(widget.businessId)?.type == BusinessType.partsStore;
    final q = _query.trim().toLowerCase();
    final products = all
        .where(
          (p) =>
              (q.isEmpty ||
                  p.name.matches(q) ||
                  p.brand.toLowerCase().contains(q)) &&
              (!_lowStockOnly || p.isLowStock),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(isStore ? l10n.navProducts : l10n.navInventory),
      ),
      floatingActionButton: FloatingActionButton.extended(
        // Several tabs keep a FAB alive in the IndexedStack; avoid hero clashes.
        heroTag: null,
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ProductFormScreen(businessId: widget.businessId),
          ),
        ),
        icon: const AppIconView.mono(AppIcon.add),
        label: Text(l10n.addProduct),
      ),
      body: all.isEmpty
          ? EmptyState(
              icon: AppIcon.inventory,
              title: l10n.noProductsTitle,
              message: l10n.noProductsBody,
            )
          : PageBody(
              children: [
                AppSearchField(
                  hintText: l10n.inventorySearchHint,
                  onChanged: (v) => setState(() => _query = v),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    ChoiceChip(
                      label: Text(l10n.filterAll),
                      selected: !_lowStockOnly,
                      onSelected: (_) => setState(() => _lowStockOnly = false),
                    ),
                    ChoiceChip(
                      label: Text(l10n.filterLowStock),
                      selected: _lowStockOnly,
                      onSelected: (_) => setState(() => _lowStockOnly = true),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                if (products.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xl),
                    child: EmptyState(
                      icon: AppIcon.noResults,
                      title: l10n.noResultsTitle,
                      message: l10n.noResultsBody,
                    ),
                  )
                else
                  for (final p in products)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: ProductRow(product: p),
                    ),
                const SizedBox(height: 72),
              ],
            ),
    );
  }
}

/// Inventory row: name, brand, condition, prices, quantity and stock status.
class ProductRow extends StatelessWidget {
  const ProductRow({super.key, required this.product});

  final DemoProduct product;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = AppFormat.of(context);
    final text = Theme.of(context).textTheme;
    return SurfaceCard(
      onTap: () => openProduct(context, product),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(product.name.of(context), style: text.titleSmall),
              ),
              const SizedBox(width: AppSpacing.sm),
              StockBadge(product: product),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            '${product.brand} · ${conditionLabel(l10n, product.condition)}',
            style: text.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.xs,
            children: [
              Text(
                l10n.quantityInStock(
                  AppFormat.integer(product.quantity, format.locale),
                ),
                style: AppTypography.tabular(text.bodyMedium),
              ),
              Text(
                '${l10n.labelPurchaseCost}: ${format.money(product.purchaseCost)}',
                style: AppTypography.tabular(text.bodySmall),
              ),
              Text(
                '${l10n.labelSellingPrice}: ${format.money(product.sellingPrice)}',
                style: AppTypography.tabular(text.bodySmall),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
