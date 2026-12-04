import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/search_field.dart';
import '../../../demo/models/demo_catalog.dart';
import '../../../demo/models/localized_text.dart';
import '../shared/business_labels.dart';
import '../../../core/icons/app_icon.dart';

/// Bottom sheet listing services; resolves to the chosen service.
Future<DemoService?> pickService(
  BuildContext context,
  List<DemoService> services,
) {
  final l10n = AppLocalizations.of(context);
  return _showPicker<DemoService>(
    context,
    title: l10n.selectServiceTitle,
    searchHint: l10n.searchServicesHint,
    items: services,
    matches: (s, q) => s.name.matches(q),
    tile: (context, s) => ListTile(
      leading: const AppIconView(AppIcon.service),
      title: Text(s.name.of(context)),
      subtitle: Text(pricingLabel(l10n, s.pricingType)),
      trailing: Text(servicePriceText(context, s)),
      onTap: () => Navigator.of(context).pop(s),
    ),
  );
}

/// Bottom sheet listing products; out-of-stock items are disabled.
/// [reserved] is the quantity of each product already on the invoice.
Future<DemoProduct?> pickProduct(
  BuildContext context,
  List<DemoProduct> products, {
  required Map<String, int> reserved,
}) {
  final l10n = AppLocalizations.of(context);
  return _showPicker<DemoProduct>(
    context,
    title: l10n.selectPartTitle,
    searchHint: l10n.searchPartsHint,
    items: products,
    matches: (p, q) =>
        p.name.matches(q) || p.brand.toLowerCase().contains(q.toLowerCase()),
    tile: (context, p) {
      final free = p.quantity - (reserved[p.id] ?? 0);
      final format = AppFormat.of(context);
      return ListTile(
        enabled: free > 0,
        leading: const AppIconView(AppIcon.parts),
        title: Text(p.name.of(context)),
        subtitle: Text(
          '${p.brand} · ${conditionLabel(l10n, p.condition)} · '
          '${l10n.availableCount(AppFormat.integer(free < 0 ? 0 : free, format.locale))}',
        ),
        trailing: Text(format.money(p.sellingPrice)),
        onTap: free > 0 ? () => Navigator.of(context).pop(p) : null,
      );
    },
  );
}

Future<T?> _showPicker<T>(
  BuildContext context, {
  required String title,
  required String searchHint,
  required List<T> items,
  required bool Function(T item, String query) matches,
  required Widget Function(BuildContext context, T item) tile,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => _PickerBody<T>(
      title: title,
      searchHint: searchHint,
      items: items,
      matches: matches,
      tile: tile,
    ),
  );
}

class _PickerBody<T> extends StatefulWidget {
  const _PickerBody({
    required this.title,
    required this.searchHint,
    required this.items,
    required this.matches,
    required this.tile,
  });

  final String title;
  final String searchHint;
  final List<T> items;
  final bool Function(T item, String query) matches;
  final Widget Function(BuildContext context, T item) tile;

  @override
  State<_PickerBody<T>> createState() => _PickerBodyState<T>();
}

class _PickerBodyState<T> extends State<_PickerBody<T>> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final visible = widget.items
        .where((i) => widget.matches(i, _query))
        .toList();
    return FractionallySizedBox(
      heightFactor: 0.8,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Text(
                widget.title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: AppSearchField(
                hintText: widget.searchHint,
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            Expanded(
              child: visible.isEmpty
                  ? Center(child: Text(l10n.noResultsTitle))
                  : ListView.separated(
                      itemCount: visible.length,
                      separatorBuilder: (_, _) => const Divider(),
                      itemBuilder: (context, i) =>
                          widget.tile(context, visible[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
