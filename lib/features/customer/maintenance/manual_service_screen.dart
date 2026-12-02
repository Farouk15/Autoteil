import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/format/input_parsing.dart';
import '../../../core/format/money.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/layout.dart';
import '../../../demo/logic/demo_inputs.dart';
import '../../../demo/models/localized_text.dart';
import '../../../demo/state/demo_controller.dart';

/// Manual historical service entry by the car owner (DEMO_SCOPE.md §4.3).
/// Saved locally; it appears in the history and updates the spending
/// summary and, if chosen, the related reminder.
class ManualServiceScreen extends StatefulWidget {
  const ManualServiceScreen({super.key, required this.vehicleId});

  final String vehicleId;

  @override
  State<ManualServiceScreen> createState() => _ManualServiceScreenState();
}

class _ManualServiceScreenState extends State<ManualServiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _mileage = TextEditingController();
  final _provider = TextEditingController();
  final _amount = TextEditingController();
  final _parts = TextEditingController();
  final _notes = TextEditingController();
  late DateTime _date = _today();
  String? _trackerItemId;

  DateTime _today() {
    final now = DemoScope.read(context).data.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    for (final c in [_title, _mileage, _provider, _amount, _parts, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = _today();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(DemoLimits.minVehicleYear),
      lastDate: today,
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final amountText = _amount.text.trim();
    DemoScope.read(context).addManualService(
      ManualServiceInput(
        vehicleId: widget.vehicleId,
        performedAt: _date,
        mileageKm: InputParsing.parseInt(_mileage.text)!,
        title: _title.text,
        providerName: _provider.text,
        amount: amountText.isEmpty ? null : InputParsing.parseMoney(amountText),
        partsReplaced: _parts.text,
        notes: _notes.text,
        trackerItemId: _trackerItemId,
      ),
    );
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(l10n.manualServiceSaved)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = AppFormat.of(context);
    final data = DemoScope.of(context).data;
    final tracker = data.trackerOf(widget.vehicleId);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.addPastService)),
      body: Form(
        key: _formKey,
        child: FormPageBody(
          children: [
            TextFormField(
              controller: _title,
              decoration: InputDecoration(labelText: l10n.fieldServiceTitle),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? l10n.validationRequired
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            InputDecorator(
              decoration: InputDecoration(labelText: l10n.fieldServiceDate),
              child: Row(
                children: [
                  Expanded(child: Text(format.date(_date))),
                  TextButton(
                    onPressed: _pickDate,
                    child: Text(l10n.changeDate),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _mileage,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l10n.fieldServiceMileage),
              validator: (v) => InputParsing.parseInt(v ?? '') == null
                  ? l10n.validationWholeNumber
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _provider,
              decoration: InputDecoration(
                labelText: l10n.fieldProviderOptional,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: l10n.fieldAmountOptional),
              validator: (v) {
                final t = v?.trim() ?? '';
                if (t.isEmpty) return null;
                final money = InputParsing.parseMoney(t);
                if (money == null) return l10n.validationAmount;
                if (!(money > Money.zero)) return l10n.validationPositiveAmount;
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _parts,
              decoration: InputDecoration(labelText: l10n.fieldPartsOptional),
            ),
            const SizedBox(height: AppSpacing.md),
            if (tracker.isNotEmpty) ...[
              DropdownButtonFormField<String?>(
                initialValue: _trackerItemId,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.fieldTrackerItem),
                items: [
                  DropdownMenuItem(value: null, child: Text(l10n.trackerNone)),
                  for (final t in tracker)
                    DropdownMenuItem(
                      value: t.id,
                      child: Text(t.name.of(context)),
                    ),
                ],
                onChanged: (v) => setState(() => _trackerItemId = v),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            TextFormField(
              controller: _notes,
              maxLines: 3,
              minLines: 1,
              decoration: InputDecoration(labelText: l10n.fieldNotesOptional),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(onPressed: _save, child: Text(l10n.actionSave)),
          ],
        ),
      ),
    );
  }
}
