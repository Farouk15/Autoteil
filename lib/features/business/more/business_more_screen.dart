import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/widgets/layout.dart';
import '../../../demo/models/demo_business.dart';
import '../../settings/settings_screen.dart';
import '../services/services_screen.dart';
import '../shared/business_labels.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/icons/app_icon.dart';

/// Secondary business modules. Modules from later phases are shown disabled
/// with the reason, never as dead buttons (DEMO_IMPLEMENTATION.md §9).
class BusinessMoreScreen extends StatelessWidget {
  const BusinessMoreScreen({super.key, required this.type});

  final BusinessType type;

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isCenter = type == BusinessType.serviceCenter;

    return Scaffold(
      // Root tab: no back arrow; "Switch demo role" returns to the selector.
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l10n.navMore),
      ),
      body: PageBody(
        children: [
          GlassCard(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                if (isCenter) ...[
                  ListTile(
                    leading: const AppIconView(AppIcon.service),
                    title: Text(l10n.navServices),
                    trailing: const AppIconView(AppIcon.chevronForward),
                    onTap: () => _push(
                      context,
                      const ServicesScreen(businessId: serviceCenterId),
                    ),
                  ),
                  const Divider(),
                ],
                ListTile(
                  leading: const AppIconView(AppIcon.settings),
                  title: Text(l10n.navSettings),
                  trailing: const AppIconView(AppIcon.chevronForward),
                  onTap: () => _push(context, const SettingsScreen()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
