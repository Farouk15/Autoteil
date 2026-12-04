import 'package:flutter/material.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/theme/app_spacing.dart';
import '../../demo/models/demo_business.dart';
import '../../app/role_exit_guard.dart';
import '../../core/motion/motion_widgets.dart';
import '../customer/parts/store_detail_screen.dart';
import 'customers/customers_screen.dart';
import 'dashboard/service_center_dashboard.dart';
import 'inventory/inventory_screen.dart';
import 'invoices/invoice_screens.dart';
import 'more/business_more_screen.dart';
import 'shared/business_labels.dart';

/// Shared business shell; modules depend on business type (DESIGN.md §5).
/// Bottom navigation on phones, navigation rail on wide screens.
class BusinessShell extends StatefulWidget {
  const BusinessShell({super.key, required this.type});

  final BusinessType type;

  @override
  State<BusinessShell> createState() => _BusinessShellState();
}

class _Destination {
  const _Destination(this.icon, this.selectedIcon, this.label, this.page);

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final Widget page;
}

class _BusinessShellState extends State<BusinessShell> {
  int _index = 0;

  List<_Destination> _destinations(AppLocalizations l10n) {
    final more = _Destination(
      Icons.more_horiz,
      Icons.more_horiz,
      l10n.navMore,
      BusinessMoreScreen(type: widget.type),
    );
    return switch (widget.type) {
      BusinessType.serviceCenter => [
        _Destination(
          Icons.space_dashboard_outlined,
          Icons.space_dashboard,
          l10n.navDashboard,
          const ServiceCenterDashboardScreen(businessId: serviceCenterId),
        ),
        _Destination(
          Icons.people_outline,
          Icons.people,
          l10n.navCustomers,
          const CustomersScreen(businessId: serviceCenterId),
        ),
        _Destination(
          Icons.receipt_long_outlined,
          Icons.receipt_long,
          l10n.navInvoices,
          const InvoicesScreen(businessId: serviceCenterId),
        ),
        _Destination(
          Icons.inventory_2_outlined,
          Icons.inventory_2,
          l10n.navInventory,
          const InventoryScreen(businessId: serviceCenterId),
        ),
        more,
      ],
      // Parts store: products-only sales and a customer-facing storefront.
      BusinessType.partsStore => [
        _Destination(
          Icons.space_dashboard_outlined,
          Icons.space_dashboard,
          l10n.navDashboard,
          const ServiceCenterDashboardScreen(businessId: partsStoreId),
        ),
        _Destination(
          Icons.inventory_2_outlined,
          Icons.inventory_2,
          l10n.navProducts,
          const InventoryScreen(businessId: partsStoreId),
        ),
        _Destination(
          Icons.receipt_long_outlined,
          Icons.receipt_long,
          l10n.navInvoices,
          const InvoicesScreen(businessId: partsStoreId),
        ),
        _Destination(
          Icons.storefront_outlined,
          Icons.storefront,
          l10n.navStorefront,
          const StoreDetailScreen(businessId: partsStoreId, preview: true),
        ),
        more,
      ],
    };
  }

  void _select(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) =>
      RoleExitGuard(child: _buildShell(context));

  Widget _buildShell(BuildContext context) {
    final destinations = _destinations(AppLocalizations.of(context));
    final body = FadeThroughIndexedStack(
      index: _index,
      children: [for (final d in destinations) d.page],
    );
    final isWide =
        MediaQuery.sizeOf(context).width >= AppSizes.wideLayoutBreakpoint;

    if (isWide) {
      return Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              NavigationRail(
                selectedIndex: _index,
                onDestinationSelected: _select,
                labelType: NavigationRailLabelType.all,
                destinations: [
                  for (final d in destinations)
                    NavigationRailDestination(
                      icon: Icon(d.icon),
                      selectedIcon: PopInIcon(d.selectedIcon),
                      label: Text(d.label),
                    ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: body),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: [
          for (final d in destinations)
            NavigationDestination(
              icon: Icon(d.icon),
              selectedIcon: PopInIcon(d.selectedIcon),
              label: d.label,
            ),
        ],
      ),
    );
  }
}
