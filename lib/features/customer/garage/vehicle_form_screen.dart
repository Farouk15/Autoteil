import 'package:flutter/material.dart';

import '../../../core/format/input_parsing.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/layout.dart';
import '../../../demo/logic/demo_inputs.dart';
import '../../../demo/state/demo_controller.dart';

/// Add a vehicle to the garage, or edit an existing one ([vehicleId]).
/// Mileage is entered only when adding; afterwards use "Update mileage".
class VehicleFormScreen extends StatefulWidget {
  const VehicleFormScreen({super.key, this.vehicleId});

  final String? vehicleId;

  @override
  State<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends State<VehicleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _existing = widget.vehicleId == null
      ? null
      : DemoScope.read(context).data.vehicleById(widget.vehicleId!);
  late final _make = TextEditingController(text: _existing?.make);
  late final _model = TextEditingController(text: _existing?.model);
  late final _year = TextEditingController(
    text: _existing == null ? '' : '${_existing.year}',
  );
  late final _engine = TextEditingController(
    text: _existing?.engineDisplacement,
  );
  late final _engineCode = TextEditingController(text: _existing?.engineCode);
  final _mileage = TextEditingController();

  bool get _isEdit => _existing != null;

  @override
  void dispose() {
    for (final c in [_make, _model, _year, _engine, _engineCode, _mileage]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final demo = DemoScope.read(context);
    final input = VehicleInput(
      make: _make.text,
      model: _model.text,
      year: InputParsing.parseInt(_year.text)!,
      engineDisplacement: _engine.text,
      engineCode: _engineCode.text,
      mileageKm: _isEdit ? 0 : InputParsing.parseInt(_mileage.text)!,
    );
    if (_isEdit) {
      demo.updateOwnerVehicle(_existing!.id, input);
    } else {
      demo.addOwnerVehicle(input);
    }
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(l10n.vehicleSaved)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final maxYear = DemoScope.of(context).data.now().year + 1;
    const minYear = DemoLimits.minVehicleYear;

    String? required(String? v) =>
        (v == null || v.trim().isEmpty) ? l10n.validationRequired : null;

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? l10n.editVehicle : l10n.addVehicle)),
      body: Form(
        key: _formKey,
        child: FormPageBody(
          children: [
            TextFormField(
              controller: _make,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l10n.fieldMake),
              validator: required,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _model,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l10n.fieldModel),
              validator: required,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _year,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l10n.fieldYear),
              validator: (v) {
                final year = InputParsing.parseInt(v ?? '');
                if (year == null || year < minYear || year > maxYear) {
                  return l10n.validationYear(minYear, maxYear);
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _engine,
              decoration: InputDecoration(labelText: l10n.fieldEngine),
              validator: required,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _engineCode,
              decoration: InputDecoration(labelText: l10n.fieldEngineCode),
            ),
            if (!_isEdit) ...[
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _mileage,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l10n.fieldMileage),
                validator: (v) => InputParsing.parseInt(v ?? '') == null
                    ? l10n.validationWholeNumber
                    : null,
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            FilledButton(onPressed: _save, child: Text(l10n.actionSave)),
          ],
        ),
      ),
    );
  }
}
