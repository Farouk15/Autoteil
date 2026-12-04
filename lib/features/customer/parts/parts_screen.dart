import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/inline_notice.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/search_field.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../demo/logic/discovery_search.dart';
import '../../../demo/models/demo_business.dart';
import '../../../demo/state/demo_controller.dart';
import 'part_card.dart';
import 'parts_filter_sheet.dart';
import '../../../core/icons/app_icon.dart';

/// Spare-parts discovery across fictional stores. SEARCH AND FILTER ONLY:
/// no comparison view, cart, checkout or ordering (owner decision, P2).
class PartsScreen extends StatefulWidget {
  const PartsScreen({super.key});

  @override
  State<PartsScreen> createState() => _PartsScreenState();
}

class _PartsScreenState extends State<PartsScreen> {
  PartsQuery _query = const PartsQuery();

  Future<void> _openFilters() async {
    final result = await showPartsFilterSheet(context, _query);
    if (result != null) setState(() => _query = result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = DemoScope.of(context).data;
    final stores = {
      for (final b in data.businesses(type: BusinessType.partsStore)) b.id: b,
    };
    final listed = data.allProducts.where(
      (p) => stores.containsKey(p.businessId),
    );
    final vehicle = data.vehicleById(data.selectedVehicleId);
    final results = PartsSearch.apply(
      listed,
      _query,
      vehicle: vehicle,
      storeName: (p) => stores[p.businessId]!.name,
    );
    final filterCount = _query.activeFilterCount;

    return Scaffold(
      // Root tab: no back arrow; "Switch demo role" returns to the selector.
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l10n.navParts),
      ),
      body: PageBody(
        children: [
          AppSearchField(
            hintText: l10n.partsSearchHint,
            onChanged: (v) => setState(() => _query = _query.copyWith(text: v)),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              if (vehicle != null)
                FilterChip(
                  label: Text(l10n.fitsMyVehicle(vehicle.displayName)),
                  selected: _query.fitsVehicle,
                  onSelected: (v) =>
                      setState(() => _query = _query.copyWith(fitsVehicle: v)),
                ),
              ActionChip(
                avatar: const AppIconView(AppIcon.filters, size: 18),
                label: Text(
                  filterCount == 0
                      ? l10n.filtersButton
                      : l10n.filtersCount(filterCount),
                ),
                onPressed: _openFilters,
              ),
              if (filterCount > 0)
                ActionChip(
                  avatar: const AppIconView(AppIcon.close, size: 18),
                  label: Text(l10n.clearFilters),
                  onPressed: () =>
                      setState(() => _query = _query.clearFilters()),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          InlineNotice(
            message: l10n.partsSearchOnlyNote,
            tone: StatusTone.info,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.partsCount(results.length),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (results.isEmpty)
            EmptyState(
              icon: AppIcon.noResults,
              title: l10n.noResultsTitle,
              message: l10n.noResultsBody,
            )
          else
            for (final p in results)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: PartCard(
                  product: p,
                  store: stores[p.businessId],
                  vehicle: vehicle,
                ),
              ),
        ],
      ),
    );
  }
}
