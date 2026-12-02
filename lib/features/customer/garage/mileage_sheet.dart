import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/format/input_parsing.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../demo/logic/demo_inputs.dart';
import '../../../demo/models/demo_vehicle.dart';
import '../../../demo/state/demo_controller.dart';

/// Local mileage update. A reading lower than the recorded one is rejected.
Future<void> showMileageSheet(BuildContext context, DemoVehicle vehicle) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _MileageSheet(vehicle: vehicle),
  );
}

class _MileageSheet extends StatefulWidget {
  const _MileageSheet({required this.vehicle});

  final DemoVehicle vehicle;

  @override
  State<_MileageSheet> createState() => _MileageSheetState();
}

class _MileageSheetState extends State<_MileageSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _controller = TextEditingController(
    text: '${widget.vehicle.mileageKm}',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      DemoScope.read(context).updateMileage(
        widget.vehicle.id,
        InputParsing.parseInt(_controller.text)!,
      );
    } on MileageRejected {
      // Validation already covers this; keep the sheet open if it happens.
      return;
    }
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(l10n.mileageUpdated)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = AppFormat.of(context);
    final current = widget.vehicle.mileageKm;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${l10n.updateMileage} · ${widget.vehicle.displayName}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.fieldNewMileage,
                helperText: l10n.lastRecordedMileage(format.mileage(current)),
              ),
              validator: (v) {
                final km = InputParsing.parseInt(v ?? '');
                if (km == null) return l10n.validationWholeNumber;
                if (km < current) {
                  return l10n.issueMileageBelow(format.mileage(current));
                }
                return null;
              },
              onFieldSubmitted: (_) => _save(),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(onPressed: _save, child: Text(l10n.actionSave)),
          ],
        ),
      ),
    );
  }
}
