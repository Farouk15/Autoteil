import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/format/input_parsing.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../demo/logic/demo_inputs.dart';
import '../../../demo/models/demo_catalog.dart';
import '../../../demo/models/localized_text.dart';
import '../../../demo/state/demo_controller.dart';
import '../../../core/icons/app_icon.dart';

/// Manual stock adjustment with a required reason; stock never goes below
/// zero (PRD §7.4).
Future<void> showStockAdjustmentSheet(
  BuildContext context,
  DemoProduct product,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _StockAdjustmentForm(product: product),
  );
}

class _StockAdjustmentForm extends StatefulWidget {
  const _StockAdjustmentForm({required this.product});

  final DemoProduct product;

  @override
  State<_StockAdjustmentForm> createState() => _StockAdjustmentFormState();
}

class _StockAdjustmentFormState extends State<_StockAdjustmentForm> {
  final _formKey = GlobalKey<FormState>();
  final _quantity = TextEditingController();
  final _reason = TextEditingController();
  bool _add = true;

  @override
  void dispose() {
    _quantity.dispose();
    _reason.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final quantity = InputParsing.parseInt(_quantity.text)!;
    try {
      DemoScope.read(context).adjustStock(
        productId: widget.product.id,
        quantityDelta: _add ? quantity : -quantity,
        reason: _reason.text,
      );
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.stockAdjusted)));
      Navigator.of(context).pop();
    } on StockAdjustmentRejected {
      _formKey.currentState!.validate();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final available =
        DemoScope.of(context).data.productById(widget.product.id)?.quantity ??
        0;
    final reasons = [
      l10n.reasonCountCorrection,
      l10n.reasonDamaged,
      l10n.reasonSoldOutside,
      l10n.reasonReceived,
    ];

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.adjustStock,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                '${widget.product.name.of(context)} · '
                '${l10n.quantityInStock(AppFormat.integer(available, locale))}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.lg),
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: true,
                    icon: const AppIconView(AppIcon.add),
                    label: Text(l10n.adjustAdd),
                  ),
                  ButtonSegment(
                    value: false,
                    icon: const AppIconView(AppIcon.remove),
                    label: Text(l10n.adjustRemove),
                  ),
                ],
                selected: {_add},
                onSelectionChanged: (s) => setState(() => _add = s.first),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _quantity,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.fieldAdjustQuantity,
                ),
                validator: (v) {
                  final q = InputParsing.parseInt(v ?? '');
                  if (q == null || q < 1) {
                    return l10n.validationPositiveWholeNumber;
                  }
                  if (!_add && q > available) {
                    return l10n.stockWouldBeNegative(
                      AppFormat.integer(available, locale),
                    );
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final r in reasons)
                    ActionChip(
                      label: Text(r),
                      onPressed: () => setState(() => _reason.text = r),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _reason,
                decoration: InputDecoration(labelText: l10n.fieldReason),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? l10n.validationRequired
                    : null,
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(onPressed: _save, child: Text(l10n.actionSave)),
            ],
          ),
        ),
      ),
    );
  }
}
