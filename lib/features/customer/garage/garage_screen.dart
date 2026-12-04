import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/motion/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../demo/models/demo_vehicle.dart';
import '../../../demo/state/demo_controller.dart';
import 'vehicle_detail_screen.dart';
import '../../../core/brand_logos/vehicle_showcase.dart';
import 'vehicle_form_screen.dart';
import '../../../core/icons/app_icon.dart';

void openVehicle(BuildContext context, String vehicleId) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => VehicleDetailScreen(vehicleId: vehicleId),
    ),
  );
}

/// Opens the garage from the Home "My Garage" button.
void openGarage(BuildContext context) {
  Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const GarageScreen()));
}

/// Car owner's garage: all vehicles, the selected one marked. Opened from
/// Home; tap a vehicle to view, edit or set it as the selected vehicle.
class GarageScreen extends StatelessWidget {
  const GarageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = DemoScope.of(context).data;
    final vehicles = data.vehiclesOfOwner(data.carOwner.id);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.myGarage)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const VehicleFormScreen()),
        ),
        icon: const AppIconView.mono(AppIcon.add),
        label: Text(l10n.addVehicle),
      ),
      body: vehicles.isEmpty
          ? EmptyState(
              icon: AppIcon.car,
              title: l10n.noVehiclesTitle,
              message: l10n.noVehiclesBody,
            )
          : PageBody(
              children: [
                Text(
                  l10n.vehicleCount(vehicles.length),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                for (final v in vehicles)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: VehicleCard(
                      vehicle: v,
                      selected: v.id == data.selectedVehicleId,
                      onTap: () => openVehicle(context, v.id),
                    ),
                  ),
                const SizedBox(height: 72),
              ],
            ),
    );
  }
}

class VehicleCard extends StatelessWidget {
  const VehicleCard({
    super.key,
    required this.vehicle,
    required this.selected,
    this.onTap,
  });

  final DemoVehicle vehicle;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = AppFormat.of(context);
    final text = Theme.of(context).textTheme;

    return SurfaceCard(
      onTap: onTap,
      selected: selected,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VehicleShowcase(
            make: vehicle.make,
            displayName: vehicle.displayName,
            nameStyle: text.titleMedium,
            trailing: onTap != null
                ? const AppIconView(AppIcon.chevronForward)
                : null,
          ),
          Text(
            '${vehicle.year} · ${vehicle.engineDisplacement} · '
            '${format.mileage(vehicle.mileageKm)}',
            style: text.bodySmall,
            textAlign: TextAlign.center,
          ),
          // The "Selected" badge grows in and out with the selection.
          AnimatedSize(
            duration: AppMotion.of(context, AppMotion.short),
            curve: AppMotion.ease,
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: AppMotion.of(context, AppMotion.short),
              switchInCurve: AppMotion.spring,
              switchOutCurve: AppMotion.ease,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(scale: animation, child: child),
              ),
              child: selected
                  ? Padding(
                      key: const ValueKey('selected'),
                      padding: const EdgeInsets.only(top: AppSpacing.xs),
                      child: Center(
                        child: StatusBadge(
                          label: l10n.vehicleSelectedBadge,
                          tone: StatusTone.info,
                          icon: AppIcon.check,
                        ),
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ),
        ],
      ),
    );
  }
}
