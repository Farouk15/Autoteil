import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/inline_notice.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../demo/state/demo_controller.dart';
import '../../../core/icons/app_icon.dart';

/// A center's pending request to view the owner's service history. The
/// owner approves or rejects; the shared demo state updates the center's
/// view immediately. Demo only: no real authorization is performed.
class AccessRequestCard extends StatelessWidget {
  const AccessRequestCard({super.key, required this.customerId});

  /// The center's customer record that links to this owner.
  final String customerId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final demo = DemoScope.of(context);
    final data = demo.data;
    final customer = data.customerById(customerId);
    final center = customer == null
        ? null
        : data.businessById(customer.businessId);
    if (customer == null || center == null) return const SizedBox.shrink();

    final ownerVehicleIds = {
      for (final v in data.vehiclesOfOwner(data.carOwner.id)) v.id,
    };
    final vehicles = [
      for (final id in customer.vehicleIds)
        if (ownerVehicleIds.contains(id)) data.vehicleById(id)!.displayName,
    ];

    void respond({required bool approve}) {
      final messenger = ScaffoldMessenger.of(context);
      demo.respondToAccessRequest(customer.id, approve: approve);
      // Replace any earlier message (e.g. one left from another role).
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              approve
                  ? l10n.accessApprovedDone(center.name)
                  : l10n.accessRejectedDone(center.name),
            ),
          ),
        );
    }

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: StatusBadge(
              label: l10n.consentPending,
              tone: StatusTone.warning,
              icon: AppIcon.pending,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(center.name, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.accessRequestBody(center.name, vehicles.join(', '))),
          const SizedBox(height: AppSpacing.sm),
          InlineNotice(
            message: l10n.accessRequestExplain,
            tone: StatusTone.info,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => respond(approve: false),
                  child: Text(l10n.actionReject),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilledButton(
                  onPressed: () => respond(approve: true),
                  child: Text(l10n.actionApprove),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
