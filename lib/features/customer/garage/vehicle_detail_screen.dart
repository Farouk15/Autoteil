import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../demo/state/demo_controller.dart';
import '../maintenance/maintenance_screen.dart';
import 'mileage_sheet.dart';
import 'vehicle_form_screen.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/brand_logos/vehicle_showcase.dart';
import '../../../core/icons/app_icon.dart';

class VehicleDetailScreen extends StatelessWidget {
  const VehicleDetailScreen({super.key, required this.vehicleId});

  final String vehicleId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final demo = DemoScope.of(context);
    final vehicle = demo.data.vehicleById(vehicleId);
    final format = AppFormat.of(context);
    final text = Theme.of(context).textTheme;

    if (vehicle == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: AppIcon.car,
          title: l10n.noResultsTitle,
          message: l10n.noResultsBody,
        ),
      );
    }
    final selected = vehicle.id == demo.data.selectedVehicleId;

    return Scaffold(
      appBar: AppBar(
        title: Text(vehicle.displayName),
        actions: [
          IconButton(
            tooltip: l10n.editVehicle,
            icon: const AppIconView(AppIcon.edit),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => VehicleFormScreen(vehicleId: vehicle.id),
              ),
            ),
          ),
        ],
      ),
      body: PageBody(
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VehicleShowcase(
                  make: vehicle.make,
                  displayName: vehicle.displayName,
                  nameStyle: text.titleLarge,
                  trailing: selected
                      ? StatusBadge(
                          label: l10n.vehicleSelectedBadge,
                          tone: StatusTone.info,
                          icon: AppIcon.check,
                        )
                      : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  spacing: AppSpacing.xl,
                  runSpacing: AppSpacing.md,
                  children: [
                    LabeledValue(
                      label: l10n.labelYear,
                      value: '${vehicle.year}',
                      tabular: true,
                    ),
                    LabeledValue(
                      label: l10n.labelEngine,
                      value: vehicle.engineDisplacement,
                    ),
                    if (vehicle.engineCode != null)
                      LabeledValue(
                        label: l10n.labelEngineCode,
                        value: vehicle.engineCode!,
                      ),
                    LabeledValue.count(
                      label: l10n.labelMileage,
                      count: vehicle.mileageKm,
                      formatCount: format.mileage,
                    ),
                    LabeledValue(label: l10n.labelPlate, value: vehicle.plate),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.mileageLastUpdated(
                    format.date(vehicle.mileageUpdatedAt),
                  ),
                  style: text.bodySmall,
                ),
                Text(l10n.platePlaceholderNote, style: text.bodySmall),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: () => showMileageSheet(context, vehicle),
            icon: const AppIconView.mono(AppIcon.gauge),
            label: Text(l10n.updateMileage),
          ),
          if (!selected) ...[
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: () {
                demo.selectVehicle(vehicle.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      l10n.vehicleSelectedDone(vehicle.displayName),
                    ),
                  ),
                );
              },
              icon: const AppIconView(AppIcon.success),
              label: Text(l10n.setAsSelected),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          GlassCard(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: const AppIconView(AppIcon.toolbox),
              title: Text(l10n.vehicleMaintenance),
              trailing: const AppIconView(AppIcon.chevronForward),
              onTap: () => openMaintenance(context, vehicle.id),
            ),
          ),
        ],
      ),
    );
  }
}
