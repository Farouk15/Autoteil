import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/search_field.dart';
import '../../../demo/models/demo_people.dart';
import '../../../demo/models/localized_text.dart';
import '../../../demo/state/demo_controller.dart';
import 'customer_detail_screen.dart';
import 'vehicle_intake_screen.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/icons/app_icon.dart';

/// Root "Customers" tab with local search and the intake action.
class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key, required this.businessId});

  final String businessId;

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = DemoScope.of(context).data;
    final all = data.customersOf(widget.businessId);
    final q = _query.trim().toLowerCase();

    bool matches(DemoCustomer c) {
      if (q.isEmpty) return true;
      if (c.name.matches(q) || c.phonePlaceholder.toLowerCase().contains(q)) {
        return true;
      }
      return c.vehicleIds.any((id) {
        final v = data.vehicleById(id);
        return v != null &&
            ('${v.displayName} ${v.plate}').toLowerCase().contains(q);
      });
    }

    final customers = all.where(matches).toList();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l10n.navCustomers),
      ),
      floatingActionButton: FloatingActionButton.extended(
        // Several tabs keep a FAB alive in the IndexedStack; avoid hero clashes.
        heroTag: null,
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => VehicleIntakeScreen(businessId: widget.businessId),
          ),
        ),
        icon: const AppIconView.mono(AppIcon.road),
        label: Text(l10n.vehicleIntake),
      ),
      body: all.isEmpty
          ? EmptyState(
              icon: AppIcon.customers,
              title: l10n.noCustomersTitle,
              message: l10n.noCustomersBody,
            )
          : PageBody(
              children: [
                AppSearchField(
                  hintText: l10n.customersSearchHint,
                  onChanged: (v) => setState(() => _query = v),
                ),
                const SizedBox(height: AppSpacing.md),
                if (customers.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xl),
                    child: EmptyState(
                      icon: AppIcon.noResults,
                      title: l10n.noResultsTitle,
                      message: l10n.noResultsBody,
                    ),
                  )
                else
                  GlassCard(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (var i = 0; i < customers.length; i++) ...[
                          if (i > 0) const Divider(),
                          ListTile(
                            leading: const SizedBox.square(
                              dimension: 40,
                              child: Center(
                                child: AppIconView(AppIcon.profile),
                              ),
                            ),
                            title: Text(customers[i].name.of(context)),
                            subtitle: Text(
                              customers[i].vehicleIds
                                  .map(
                                    (id) => data.vehicleById(id)?.displayName,
                                  )
                                  .whereType<String>()
                                  .join(', '),
                            ),
                            trailing: const AppIconView(AppIcon.chevronForward),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => CustomerDetailScreen(
                                  customerId: customers[i].id,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                const SizedBox(height: 72),
              ],
            ),
    );
  }
}
