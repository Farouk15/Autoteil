import 'package:flutter/material.dart';

import '../../../core/format/input_parsing.dart';
import '../../../core/format/money.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/inline_notice.dart';
import '../../../core/widgets/layout.dart';
import '../../../demo/logic/demo_inputs.dart';
import '../../../demo/models/demo_catalog.dart';
import '../../../demo/models/localized_text.dart';
import '../../../demo/state/demo_controller.dart';
import '../shared/business_labels.dart';

/// Add or edit a product. No SKU/part number is required. Quantity is set
/// only when adding; later changes use stock adjustments.
class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, required this.businessId, this.product});

  final String businessId;
  final DemoProduct? product;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final DemoProduct? _p = widget.product;
  late final _name = TextEditingController(text: _p?.name.of(context) ?? '');
  late final _brand = TextEditingController(text: _p?.brand ?? '');
  late final _cost = TextEditingController(
    text: _p == null ? '' : InputParsing.plainAmount(_p.purchaseCost),
  );
  late final _price = TextEditingController(
    text: _p == null ? '' : InputParsing.plainAmount(_p.sellingPrice),
  );
  late final _quantity = TextEditingController();
  late final _threshold = TextEditingController(
    text: '${_p?.lowStockThreshold ?? 3}',
  );
  late final _compatibility = TextEditingController(
    text: _p?.compatibleVehicles.join(', ') ?? '',
  );
  late LocalizedText? _category = _p?.category;
  late ProductCondition _condition = _p?.condition ?? ProductCondition.newPart;

  @override
  void dispose() {
    for (final c in [
      _name,
      _brand,
      _cost,
      _price,
      _quantity,
      _threshold,
      _compatibility,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _moneyValidator(String? v, {required bool positive}) {
    final l10n = AppLocalizations.of(context);
    final money = InputParsing.parseMoney(v ?? '');
    if (money == null) return l10n.validationAmount;
    if (positive && !(money > Money.zero)) return l10n.validationPositiveAmount;
    return null;
  }

  String? _intValidator(String? v) => InputParsing.parseInt(v ?? '') == null
      ? AppLocalizations.of(context).validationWholeNumber
      : null;

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final typed = _name.text.trim();
    final name = _p != null && _p.name.of(context) == typed
        ? _p.name
        : LocalizedText.same(typed);
    final input = ProductInput(
      name: name,
      brand: _brand.text,
      category: _category!,
      condition: _condition,
      purchaseCost: InputParsing.parseMoney(_cost.text)!,
      sellingPrice: InputParsing.parseMoney(_price.text)!,
      lowStockThreshold: InputParsing.parseInt(_threshold.text)!,
      initialQuantity: _p == null ? InputParsing.parseInt(_quantity.text)! : 0,
      compatibleVehicles: _compatibility.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList(),
    );
    final demo = DemoScope.read(context);
    if (_p == null) {
      demo.addProduct(widget.businessId, input);
    } else {
      demo.updateProduct(_p.id, input);
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.productSaved)));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categories = <LocalizedText>{
      for (final p in DemoScope.of(context).data.allProducts) p.category,
    }.toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(_p == null ? l10n.addProduct : l10n.editProduct),
      ),
      body: Form(
        key: _formKey,
        child: FormPageBody(
          children: [
            TextFormField(
              controller: _name,
              decoration: InputDecoration(labelText: l10n.fieldProductName),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? l10n.validationRequired
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _brand,
              decoration: InputDecoration(labelText: l10n.fieldBrand),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? l10n.validationRequired
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<LocalizedText>(
              initialValue: _category,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.fieldCategory),
              items: [
                for (final c in categories)
                  DropdownMenuItem(value: c, child: Text(c.of(context))),
              ],
              validator: (v) => v == null ? l10n.validationRequired : null,
              onChanged: (v) => setState(() => _category = v),
            ),
            SectionHeader(l10n.fieldCondition),
            SegmentedButton<ProductCondition>(
              showSelectedIcon: false,
              segments: [
                for (final c in ProductCondition.values)
                  ButtonSegment(value: c, label: Text(conditionLabel(l10n, c))),
              ],
              selected: {_condition},
              onSelectionChanged: (s) => setState(() => _condition = s.first),
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _cost,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: l10n.fieldPurchaseCost),
              validator: (v) => _moneyValidator(v, positive: false),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _price,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: l10n.fieldSellingPrice),
              validator: (v) => _moneyValidator(v, positive: true),
            ),
            // Allowed but never silent (owner decision after P1 review).
            ListenableBuilder(
              listenable: Listenable.merge([_cost, _price]),
              builder: (context, _) {
                final cost = InputParsing.parseMoney(_cost.text);
                final price = InputParsing.parseMoney(_price.text);
                if (cost == null || price == null || !(price < cost)) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: InlineNotice(message: l10n.sellingBelowCostWarning),
                );
              },
            ),
            const SizedBox(height: AppSpacing.md),
            if (_p == null) ...[
              TextFormField(
                controller: _quantity,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.fieldInitialQuantity,
                ),
                validator: _intValidator,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            TextFormField(
              controller: _threshold,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.fieldLowStockThreshold,
              ),
              validator: _intValidator,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _compatibility,
              decoration: InputDecoration(
                labelText: l10n.fieldCompatibility,
                helperText: l10n.compatibilityHelper,
                helperMaxLines: 2,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(onPressed: _save, child: Text(l10n.actionSave)),
          ],
        ),
      ),
    );
  }
}
