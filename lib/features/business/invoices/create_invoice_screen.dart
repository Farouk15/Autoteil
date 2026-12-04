import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/format/input_parsing.dart';
import '../../../core/format/money.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/inline_notice.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../demo/logic/invoice_logic.dart';
import '../../../demo/models/demo_business.dart';
import '../../../demo/models/demo_invoice.dart';
import '../../../demo/models/localized_text.dart';
import '../../../demo/state/demo_controller.dart';
import '../../../demo/state/invoice_draft_controller.dart';
import '../shared/business_labels.dart';
import 'invoice_screens.dart';
import 'item_picker_sheet.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/icons/app_icon.dart';

/// Key demo flow: build a mixed service/part invoice and confirm it once.
/// Leaving before confirmation changes nothing.
class CreateInvoiceScreen extends StatefulWidget {
  const CreateInvoiceScreen({
    super.key,
    required this.businessId,
    this.initialCustomerId,
  });

  final String businessId;
  final String? initialCustomerId;

  @override
  State<CreateInvoiceScreen> createState() => _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends State<CreateInvoiceScreen> {
  late final InvoiceDraftController _draft = InvoiceDraftController(
    demo: DemoScope.read(context),
    businessId: widget.businessId,
    draftId: 'draft-${DateTime.now().microsecondsSinceEpoch}-$hashCode',
    initialCustomerId: widget.initialCustomerId,
  );
  bool _showIssues = false;
  bool _finished = false;

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _confirmDiscard() async {
    final l10n = AppLocalizations.of(context);
    final discard = await showConfirmDialog(
      context,
      title: l10n.discardInvoiceTitle,
      message: l10n.discardInvoiceBody,
      confirmLabel: l10n.actionDiscard,
      destructive: true,
    );
    if (discard && mounted) {
      setState(() => _finished = true);
      Navigator.of(context).pop();
    }
  }

  Future<void> _addService() async {
    final data = DemoScope.read(context).data;
    final service = await pickService(
      context,
      data.servicesOf(widget.businessId),
    );
    if (service != null) _draft.addService(service);
  }

  Future<void> _addPart() async {
    final data = DemoScope.read(context).data;
    final product = await pickProduct(
      context,
      data.productsOf(widget.businessId),
      reserved: InvoiceCalculator.productQuantities(_draft.lines),
    );
    if (product == null || !mounted) return;
    if (!_draft.addProduct(product)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).noMoreStock)),
      );
    }
  }

  void _submit() {
    if (_draft.validate().isNotEmpty) {
      setState(() => _showIssues = true);
      return;
    }
    try {
      final result = _draft.submit();
      if (result == null) return;
      setState(() => _finished = true);
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => InvoiceSuccessScreen(result: result),
        ),
      );
    } on InvoiceRejected {
      setState(() => _showIssues = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Rebuild when demo data (e.g. stock) changes as well as the draft.
    final business = DemoScope.of(context).data.businessById(widget.businessId);
    // Parts stores create product-only sales: no services, no vehicle.
    final productsOnly = business?.type == BusinessType.partsStore;

    return ListenableBuilder(
      listenable: _draft,
      builder: (context, _) => PopScope<Object?>(
        canPop: _finished || !_draft.hasChanges,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _confirmDiscard();
        },
        child: Scaffold(
          appBar: AppBar(title: Text(l10n.createInvoiceTitle)),
          body: PageBody(
            children: [
              _CustomerSection(draft: _draft),
              _VehicleSection(draft: _draft),
              SectionHeader(l10n.invoiceItemsSection),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  if (!productsOnly)
                    OutlinedButton.icon(
                      onPressed: _addService,
                      icon: const AppIconView(AppIcon.service),
                      label: Text(l10n.addServiceLine),
                    ),
                  OutlinedButton.icon(
                    onPressed: _addPart,
                    icon: const AppIconView(AppIcon.addBox),
                    label: Text(l10n.addPartLine),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (_draft.lines.isEmpty)
                Text(
                  l10n.noLinesYet,
                  style: Theme.of(context).textTheme.bodySmall,
                )
              else
                for (var i = 0; i < _draft.lines.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _LineCard(
                      key: ValueKey(
                        '${_draft.lines[i].type.name}-${_draft.lines[i].itemId}',
                      ),
                      draft: _draft,
                      index: i,
                    ),
                  ),
              if (_showIssues) _IssuesCard(draft: _draft),
              SectionHeader(l10n.invoiceSummary),
              _SummaryCard(draft: _draft),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: FilledButton.icon(
                onPressed: _draft.isSaving || _finished ? null : _submit,
                icon: const AppIconView.mono(AppIcon.check),
                label: Text(
                  _draft.isSaving
                      ? l10n.creatingInvoice
                      : l10n.createDemoInvoice,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CustomerSection extends StatelessWidget {
  const _CustomerSection({required this.draft});

  final InvoiceDraftController draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final customers = DemoScope.of(context).data.customersOf(draft.businessId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.labelCustomer),
        // Businesses without customer records (parts stores) enter a name.
        if (customers.isNotEmpty)
          DropdownButtonFormField<String?>(
            initialValue: draft.customerId,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.fieldSelectCustomer),
            items: [
              for (final c in customers)
                DropdownMenuItem(value: c.id, child: Text(c.name.of(context))),
              DropdownMenuItem(value: null, child: Text(l10n.invoiceWalkIn)),
            ],
            onChanged: draft.selectCustomer,
          ),
        if (draft.customerId == null) ...[
          if (customers.isNotEmpty) const SizedBox(height: AppSpacing.md),
          TextFormField(
            initialValue: draft.walkInName,
            decoration: InputDecoration(labelText: l10n.fieldCustomerName),
            textCapitalization: TextCapitalization.words,
            onChanged: draft.setWalkInName,
          ),
        ],
      ],
    );
  }
}

class _VehicleSection extends StatelessWidget {
  const _VehicleSection({required this.draft});

  final InvoiceDraftController draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = DemoScope.of(context).data;
    final customer = draft.customer;
    if (customer == null || customer.vehicleIds.isEmpty) {
      return const SizedBox.shrink();
    }
    final vehicles = [
      for (final id in customer.vehicleIds) ?data.vehicleById(id),
    ];
    final selected = draft.vehicleId == null
        ? null
        : data.vehicleById(draft.vehicleId!);
    final format = AppFormat.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.labelVehicle),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final v in vehicles)
              ChoiceChip(
                label: Text('${v.displayName} · ${v.plate}'),
                selected: draft.vehicleId == v.id,
                onSelected: (_) => draft.selectVehicle(v.id),
              ),
            ChoiceChip(
              label: Text(l10n.invoiceNoVehicle),
              selected: draft.vehicleId == null,
              onSelected: (_) => draft.selectVehicle(null),
            ),
          ],
        ),
        if (selected != null) ...[
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            key: ValueKey('mileage-${selected.id}'),
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.fieldCurrentMileage,
              helperText: l10n.lastRecordedMileage(
                format.mileage(selected.mileageKm),
              ),
            ),
            onChanged: (v) => draft.setMileage(InputParsing.parseInt(v)),
          ),
        ],
      ],
    );
  }
}

class _LineCard extends StatelessWidget {
  const _LineCard({super.key, required this.draft, required this.index});

  final InvoiceDraftController draft;
  final int index;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = AppFormat.of(context);
    final text = Theme.of(context).textTheme;
    final line = draft.lines[index];
    final limit = draft.stockLimit(line);
    final isService = line.type == InvoiceLineType.service;

    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        line.description.of(context),
                        style: text.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      StatusBadge(
                        label: isService
                            ? l10n.lineTypeService
                            : l10n.lineTypePart,
                        tone: isService ? StatusTone.info : StatusTone.neutral,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l10n.actionRemove,
                  icon: const AppIconView(AppIcon.delete),
                  onPressed: () => draft.removeLine(index),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                IconButton(
                  tooltip: l10n.decreaseQuantity,
                  icon: const AppIconView(AppIcon.remove),
                  onPressed: line.quantity > 1
                      ? () => draft.setQuantity(index, line.quantity - 1)
                      : null,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: Text(
                    AppFormat.integer(line.quantity, format.locale),
                    semanticsLabel: l10n.quantityLabel(
                      AppFormat.integer(line.quantity, format.locale),
                    ),
                    style: AppTypography.tabular(text.titleMedium),
                  ),
                ),
                IconButton(
                  tooltip: l10n.increaseQuantity,
                  icon: const AppIconView(AppIcon.add),
                  onPressed: limit == null || line.quantity < limit
                      ? () => draft.setQuantity(index, line.quantity + 1)
                      : null,
                ),
                const Spacer(),
                Text(
                  format.money(line.total),
                  style: AppTypography.tabular(text.titleMedium),
                ),
              ],
            ),
            if (limit != null)
              Text(
                l10n.availableCount(AppFormat.integer(limit, format.locale)),
                style: text.bodySmall,
              ),
            // Allowed, but never silent (owner decision after P1 review).
            if (line.isBelowCost) ...[
              const SizedBox(height: AppSpacing.xs),
              InlineNotice(
                message: l10n.lineBelowCostWarning(
                  format.money(line.unitCost!),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            if (line.priceEditable)
              TextFormField(
                initialValue: InputParsing.plainAmount(line.unitPrice),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                autovalidateMode: AutovalidateMode.onUserInteraction,
                decoration: InputDecoration(
                  labelText: l10n.fieldUnitPrice,
                  helperText: l10n.pricingVariable,
                ),
                validator: (v) {
                  final money = InputParsing.parseMoney(v ?? '');
                  if (money == null) return l10n.validationAmount;
                  if (!(money > Money.zero)) {
                    return l10n.validationPositiveAmount;
                  }
                  return null;
                },
                onChanged: (v) {
                  final money = InputParsing.parseMoney(v);
                  if (money != null && money > Money.zero) {
                    draft.setUnitPrice(index, money);
                  }
                },
              )
            else
              Text(
                '${isService ? l10n.pricingFixed : l10n.labelSellingPrice}: '
                '${format.money(line.unitPrice)}',
                style: AppTypography.tabular(text.bodySmall),
              ),
          ],
        ),
      ),
    );
  }
}

class _IssuesCard extends StatelessWidget {
  const _IssuesCard({required this.draft});

  final InvoiceDraftController draft;

  @override
  Widget build(BuildContext context) {
    final issues = draft.validate();
    if (issues.isEmpty) return const SizedBox.shrink();
    final colors = AutoTeilColors.of(context);
    final data = DemoScope.of(context).data;
    final recorded = draft.vehicleId == null
        ? 0
        : data.vehicleById(draft.vehicleId!)?.mileageKm ?? 0;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: colors.error.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppRadii.control),
          border: Border.all(color: colors.error.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final issue in issues)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppIconView(
                      AppIcon.error,
                      size: AppSizes.iconSm,
                      color: colors.error,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        invoiceIssueText(
                          context,
                          issue,
                          recordedMileageKm: recorded,
                        ),
                        style: TextStyle(color: colors.error),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.draft});

  final InvoiceDraftController draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = AppFormat.of(context);
    final text = Theme.of(context).textTheme;
    final customerName =
        draft.customer?.name.of(context) ??
        (draft.walkInName.trim().isEmpty ? '—' : draft.walkInName.trim());

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(customerName, style: text.titleSmall),
          Text(l10n.itemsCount(draft.itemCount), style: text.bodySmall),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(child: Text(l10n.invoiceTotal, style: text.titleMedium)),
              Text(
                format.money(draft.total),
                style: AppTypography.tabular(text.headlineSmall),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.demoInvoiceBanner, style: text.bodySmall),
        ],
      ),
    );
  }
}
