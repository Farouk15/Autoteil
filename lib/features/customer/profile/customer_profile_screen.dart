import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/layout.dart';
import '../../../demo/models/localized_text.dart';
import '../../../demo/state/demo_controller.dart';
import '../../settings/settings_screen.dart';

/// Car-owner profile: fictional account summary plus demo settings.
class CustomerProfileScreen extends StatelessWidget {
  const CustomerProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final owner = DemoScope.of(context).data.carOwner;
    final colors = AutoTeilColors.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      // Root tab: no back arrow; "Switch demo role" returns to the selector.
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l10n.navProfile),
      ),
      body: PageBody(
        children: [
          SurfaceCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: colors.accent.withValues(alpha: 0.18),
                  child: Icon(Icons.person, color: colors.accent),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(owner.name.of(context), style: text.titleMedium),
                      Text(l10n.demoUserNote, style: text.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const SettingsSections(),
        ],
      ),
    );
  }
}
