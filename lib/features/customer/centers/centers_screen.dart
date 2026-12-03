import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/search_field.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../demo/logic/discovery_search.dart';
import '../../../demo/models/demo_business.dart';
import '../../../demo/models/localized_text.dart';
import '../../../demo/state/demo_controller.dart';
import 'center_detail_screen.dart';
import 'centers_map_screen.dart';

/// Browse, search and filter fictional service centers, with a separate
/// OpenStreetMap view ("Map view"). No distances (DEMO_SCOPE.md §4.4).
class CentersScreen extends StatefulWidget {
  const CentersScreen({super.key});

  @override
  State<CentersScreen> createState() => _CentersScreenState();
}

class _CentersScreenState extends State<CentersScreen> {
  String _query = '';
  String? _make;
  LocalizedText? _specialty;

  /// Bumped by "Clear filters" so the dropdowns rebuild with no selection.
  int _filterGeneration = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = DemoScope.of(context).data;
    final all = data.businesses(type: BusinessType.serviceCenter);
    final makes = {for (final c in all) ...c.supportedMakes}.toList()..sort();
    final specialties = {for (final c in all) ...c.specialties}.toList()
      ..sort((a, b) => a.of(context).compareTo(b.of(context)));
    final centers = CenterSearch.apply(
      all,
      text: _query,
      make: _make,
      specialty: _specialty,
    );
    final hasFilters = _make != null || _specialty != null;

    return Scaffold(
      // Root tab: no back arrow; "Switch demo role" returns to the selector.
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l10n.navCenters),
      ),
      body: PageBody(
        children: [
          AppSearchField(
            hintText: l10n.centersSearchHint,
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String?>(
                  key: ValueKey('make-$_filterGeneration'),
                  initialValue: _make,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.filterMake),
                  items: [
                    DropdownMenuItem(value: null, child: Text(l10n.filterAny)),
                    for (final m in makes)
                      DropdownMenuItem(value: m, child: Text(m)),
                  ],
                  onChanged: (v) => setState(() => _make = v),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: DropdownButtonFormField<LocalizedText?>(
                  key: ValueKey('specialty-$_filterGeneration'),
                  initialValue: _specialty,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.filterSpecialty),
                  items: [
                    DropdownMenuItem(value: null, child: Text(l10n.filterAny)),
                    for (final s in specialties)
                      DropdownMenuItem(
                        value: s,
                        child: Text(
                          s.of(context),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => _specialty = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          // Wraps "Clear filters" to its own line when space is short.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              OutlinedButton.icon(
                onPressed: () => openCentersMap(context),
                icon: const Icon(Icons.map_outlined),
                label: Text(l10n.mapViewButton),
              ),
              if (hasFilters)
                TextButton(
                  onPressed: () => setState(() {
                    _filterGeneration++;
                    _make = null;
                    _specialty = null;
                  }),
                  child: Text(l10n.clearFilters),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (centers.isEmpty)
            EmptyState(
              icon: Icons.search_off,
              title: l10n.noResultsTitle,
              message: l10n.noResultsBody,
            )
          else
            for (final c in centers)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _CenterCard(center: c),
              ),
        ],
      ),
    );
  }
}

class _CenterCard extends StatelessWidget {
  const _CenterCard({required this.center});

  final DemoBusiness center;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return SurfaceCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CenterDetailScreen(businessId: center.id),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(center.name, style: text.titleMedium)),
              const Icon(Icons.chevron_right),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              StatusBadge(
                label: l10n.demoRating(center.rating.toStringAsFixed(1)),
                tone: StatusTone.info,
                icon: Icons.star_outline,
              ),
              StatusBadge(
                label: center.area.of(context),
                icon: Icons.place_outlined,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(center.supportedMakes.join(' · '), style: text.bodySmall),
          Text(
            center.specialties.map((s) => s.of(context)).join(' · '),
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }
}
