import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../demo/logic/discovery_search.dart';
import '../../../demo/models/demo_business.dart';
import '../../../demo/models/demo_catalog.dart';
import '../../../demo/models/localized_text.dart';
import '../../../demo/state/demo_controller.dart';
import '../../business/shared/business_labels.dart';
import '../shared/customer_labels.dart';

/// Price, condition, brand and category filters. Returns the new query, or
/// null when dismissed without applying.
Future<PartsQuery?> showPartsFilterSheet(
  BuildContext context,
  PartsQuery current,
) {
  return showModalBottomSheet<PartsQuery>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _PartsFilterSheet(initial: current),
  );
}

class _PartsFilterSheet extends StatefulWidget {
  const _PartsFilterSheet({required this.initial});

  final PartsQuery initial;

  @override
  State<_PartsFilterSheet> createState() => _PartsFilterSheetState();
}

class _PartsFilterSheetState extends State<_PartsFilterSheet> {
  late PartsQuery _draft = widget.initial;

  /// Bumped by "Clear filters" so the dropdowns rebuild empty.
  int _generation = 0;

  void _toggleCondition(ProductCondition c, bool on) {
    final next = {..._draft.conditions};
    on ? next.add(c) : next.remove(c);
    setState(() => _draft = _draft.copyWith(conditions: next));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final data = DemoScope.of(context).data;
    final storeIds = {
      for (final b in data.businesses(type: BusinessType.partsStore)) b.id,
    };
    final listed = data.allProducts.where(
      (p) => storeIds.contains(p.businessId),
    );
    final brands = {for (final p in listed) p.brand}.toList()..sort();
    final categories = {for (final p in listed) p.category}.toList()
      ..sort((a, b) => a.of(context).compareTo(b.of(context)));
    // A chosen brand or category can disappear (e.g. after Reset demo data);
    // drop it so the dropdowns never hold a value that is not listed.
    if (_draft.brand != null && !brands.contains(_draft.brand)) {
      _draft = _draft.copyWith(brand: () => null);
    }
    if (_draft.category != null && !categories.contains(_draft.category)) {
      _draft = _draft.copyWith(category: () => null);
    }

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.filtersButton, style: text.titleLarge),
              const SizedBox(height: AppSpacing.lg),
              Text(l10n.filterPrice, style: text.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final band in PriceBand.values)
                    ChoiceChip(
                      label: Text(priceBandLabel(context, band)),
                      selected: _draft.priceBand == band,
                      onSelected: (_) => setState(
                        () => _draft = _draft.copyWith(priceBand: band),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(l10n.labelCondition, style: text.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final c in ProductCondition.values)
                    FilterChip(
                      label: Text(conditionLabel(l10n, c)),
                      selected: _draft.conditions.contains(c),
                      onSelected: (on) => _toggleCondition(c, on),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              DropdownButtonFormField<String?>(
                key: ValueKey('brand-$_generation'),
                initialValue: _draft.brand,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.labelBrand),
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text(l10n.filterAllBrands),
                  ),
                  for (final b in brands)
                    DropdownMenuItem(value: b, child: Text(b)),
                ],
                onChanged: (v) =>
                    setState(() => _draft = _draft.copyWith(brand: () => v)),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<LocalizedText?>(
                key: ValueKey('category-$_generation'),
                initialValue: _draft.category,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.labelCategory),
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text(l10n.filterAllCategories),
                  ),
                  for (final c in categories)
                    DropdownMenuItem(value: c, child: Text(c.of(context))),
                ],
                onChanged: (v) =>
                    setState(() => _draft = _draft.copyWith(category: () => v)),
              ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() {
                        _generation++;
                        _draft = _draft.clearFilters();
                      }),
                      child: Text(l10n.clearFilters),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(_draft),
                      child: Text(l10n.showResults),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
