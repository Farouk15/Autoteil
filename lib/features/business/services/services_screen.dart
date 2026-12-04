import 'package:flutter/material.dart';

import '../../../core/format/input_parsing.dart';
import '../../../core/format/money.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../demo/logic/demo_inputs.dart';
import '../../../demo/models/demo_catalog.dart';
import '../../../demo/models/localized_text.dart';
import '../../../demo/state/demo_controller.dart';
import '../shared/business_labels.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/icons/app_icon.dart';

/// Service catalog with fixed and variable prices. No booking.
class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key, required this.businessId});

  final String businessId;

  void _openForm(BuildContext context, [DemoService? service]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ServiceFormScreen(businessId: businessId, service: service),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final services = DemoScope.of(context).data.servicesOf(businessId);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navServices)),
      floatingActionButton: FloatingActionButton.extended(
        // Several tabs keep a FAB alive in the IndexedStack; avoid hero clashes.
        heroTag: null,
        onPressed: () => _openForm(context),
        icon: const AppIconView.mono(AppIcon.add),
        label: Text(l10n.addService),
      ),
      body: services.isEmpty
          ? EmptyState(
              icon: AppIcon.service,
              title: l10n.noServicesTitle,
              message: l10n.noServicesBody,
            )
          : PageBody(
              children: [
                Text(l10n.noBookingNote, style: text.bodySmall),
                const SizedBox(height: AppSpacing.md),
                GlassCard(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (var i = 0; i < services.length; i++) ...[
                        if (i > 0) const Divider(),
                        ListTile(
                          title: Text(services[i].name.of(context)),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.xs),
                            child: Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.xs,
                              children: [
                                StatusBadge(
                                  label: pricingLabel(
                                    l10n,
                                    services[i].pricingType,
                                  ),
                                  tone:
                                      services[i].pricingType ==
                                          PricingType.fixed
                                      ? StatusTone.info
                                      : StatusTone.neutral,
                                ),
                                Text(
                                  l10n.indicativeDemoPrice,
                                  style: text.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          trailing: Text(
                            servicePriceText(context, services[i]),
                            style: text.titleSmall,
                          ),
                          onTap: () => _openForm(context, services[i]),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 72),
              ],
            ),
    );
  }
}

class ServiceFormScreen extends StatefulWidget {
  const ServiceFormScreen({super.key, required this.businessId, this.service});

  final String businessId;
  final DemoService? service;

  @override
  State<ServiceFormScreen> createState() => _ServiceFormScreenState();
}

class _ServiceFormScreenState extends State<ServiceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: widget.service?.name.of(context) ?? '',
  );
  late final _price = TextEditingController(
    text: widget.service == null
        ? ''
        : InputParsing.plainAmount(widget.service!.indicativePrice),
  );
  late PricingType _pricingType =
      widget.service?.pricingType ?? PricingType.fixed;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final existing = widget.service;
    // Keep the other language's text when only one is edited.
    final typed = _name.text.trim();
    final name = existing != null && existing.name.of(context) == typed
        ? existing.name
        : LocalizedText.same(typed);
    final input = ServiceInput(
      name: name,
      pricingType: _pricingType,
      indicativePrice: InputParsing.parseMoney(_price.text)!,
    );
    final demo = DemoScope.read(context);
    if (existing == null) {
      demo.addService(widget.businessId, input);
    } else {
      demo.updateService(existing.id, input);
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.serviceSaved)));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.service == null ? l10n.addService : l10n.editService,
        ),
      ),
      body: Form(
        key: _formKey,
        child: FormPageBody(
          children: [
            TextFormField(
              controller: _name,
              decoration: InputDecoration(labelText: l10n.fieldServiceName),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? l10n.validationRequired
                  : null,
            ),
            SectionHeader(l10n.fieldPricingType),
            SegmentedButton<PricingType>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: PricingType.fixed,
                  label: Text(l10n.pricingFixed),
                ),
                ButtonSegment(
                  value: PricingType.variable,
                  label: Text(l10n.pricingVariable),
                ),
              ],
              selected: {_pricingType},
              onSelectionChanged: (s) => setState(() => _pricingType = s.first),
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _price,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: _pricingType == PricingType.fixed
                    ? l10n.fieldPrice
                    : l10n.fieldStartingPrice,
                helperText: l10n.indicativeDemoPrice,
              ),
              validator: (v) {
                final money = InputParsing.parseMoney(v ?? '');
                if (money == null) return l10n.validationAmount;
                if (!(money > Money.zero)) return l10n.validationPositiveAmount;
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(onPressed: _save, child: Text(l10n.actionSave)),
          ],
        ),
      ),
    );
  }
}
