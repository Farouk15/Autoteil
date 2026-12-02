import 'package:flutter/material.dart';

import '../../../core/format/input_parsing.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/layout.dart';
import '../../../demo/logic/demo_inputs.dart';
import '../../../demo/models/localized_text.dart';
import '../../../demo/state/demo_controller.dart';
import 'customer_detail_screen.dart';

/// Quick intake: customer (existing or new), vehicle and mileage.
class VehicleIntakeScreen extends StatefulWidget {
  const VehicleIntakeScreen({super.key, required this.businessId});

  final String businessId;

  @override
  State<VehicleIntakeScreen> createState() => _VehicleIntakeScreenState();
}

class _VehicleIntakeScreenState extends State<VehicleIntakeScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _newCustomer = false;
  String? _customerId;
  final _name = TextEditingController();
  final _make = TextEditingController();
  final _model = TextEditingController();
  final _year = TextEditingController();
  final _engine = TextEditingController();
  final _mileage = TextEditingController();

  @override
  void dispose() {
    for (final c in [_name, _make, _model, _year, _engine, _mileage]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? v) => (v == null || v.trim().isEmpty)
      ? AppLocalizations.of(context).validationRequired
      : null;

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final demo = DemoScope.read(context);
    final customer = demo.recordIntake(
      IntakeInput(
        businessId: widget.businessId,
        existingCustomerId: _newCustomer ? null : _customerId,
        newCustomerName: _newCustomer ? _name.text : null,
        make: _make.text,
        model: _model.text,
        year: InputParsing.parseInt(_year.text)!,
        engineDisplacement: _engine.text,
        mileageKm: InputParsing.parseInt(_mileage.text)!,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).intakeSaved)),
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => CustomerDetailScreen(customerId: customer.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = DemoScope.of(context).data;
    final customers = data.customersOf(widget.businessId);
    final maxYear = data.now().year + 1;
    const minYear = DemoLimits.minVehicleYear;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.vehicleIntake)),
      body: Form(
        key: _formKey,
        child: FormPageBody(
          children: [
            SectionHeader(l10n.intakeCustomerSection),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(l10n.intakeExistingCustomer),
                ),
                ButtonSegment(value: true, label: Text(l10n.intakeNewCustomer)),
              ],
              selected: {_newCustomer},
              onSelectionChanged: (s) => setState(() => _newCustomer = s.first),
            ),
            const SizedBox(height: AppSpacing.md),
            if (_newCustomer)
              TextFormField(
                controller: _name,
                decoration: InputDecoration(labelText: l10n.fieldCustomerName),
                textCapitalization: TextCapitalization.words,
                validator: _required,
              )
            else
              DropdownButtonFormField<String>(
                initialValue: _customerId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.fieldSelectCustomer,
                ),
                items: [
                  for (final c in customers)
                    DropdownMenuItem(
                      value: c.id,
                      child: Text(c.name.of(context)),
                    ),
                ],
                validator: (v) => v == null ? l10n.validationRequired : null,
                onChanged: (v) => setState(() => _customerId = v),
              ),
            SectionHeader(l10n.intakeVehicleSection),
            TextFormField(
              controller: _make,
              decoration: InputDecoration(labelText: l10n.fieldMake),
              validator: _required,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _model,
              decoration: InputDecoration(labelText: l10n.fieldModel),
              validator: _required,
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
              validator: _required,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _mileage,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l10n.fieldMileage),
              validator: (v) => InputParsing.parseInt(v ?? '') == null
                  ? l10n.validationWholeNumber
                  : null,
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(onPressed: _save, child: Text(l10n.intakeSave)),
          ],
        ),
      ),
    );
  }
}
