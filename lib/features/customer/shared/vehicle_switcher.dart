import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../demo/state/demo_controller.dart';

/// Bottom sheet listing the owner's vehicles; picking one selects it.
Future<void> showVehicleSwitcher(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      final demo = DemoScope.of(context);
      final data = demo.data;
      final format = AppFormat.of(context);
      final vehicles = data.vehiclesOfOwner(data.carOwner.id);
      return SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(
                l10n.switchVehicle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final v in vehicles)
              ListTile(
                leading: Icon(
                  v.id == data.selectedVehicleId
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                ),
                title: Text('${v.displayName} · ${v.year}'),
                subtitle: Text(format.mileage(v.mileageKm)),
                onTap: () {
                  demo.selectVehicle(v.id);
                  Navigator.of(context).pop();
                },
              ),
          ],
        ),
      );
    },
  );
}
