import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/inline_notice.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/search_field.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../demo/logic/invoice_logic.dart';
import '../../../demo/models/demo_invoice.dart';
import '../../../demo/state/demo_controller.dart';
import 'create_invoice_screen.dart';
import 'invoice_preview.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/icons/app_icon.dart';

void openInvoice(BuildContext context, DemoInvoice invoice) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => InvoiceDetailScreen(invoiceId: invoice.id),
    ),
  );
}

void openCreateInvoice(
  BuildContext context, {
  required String businessId,
  String? customerId,
}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => CreateInvoiceScreen(
        businessId: businessId,
        initialCustomerId: customerId,
      ),
    ),
  );
}

/// Root "Invoices" tab: searchable list plus the create action.
class InvoicesScreen extends StatefulWidget {
  const InvoicesScreen({super.key, required this.businessId});

  final String businessId;

  @override
  State<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends State<InvoicesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final all = DemoScope.of(context).data.invoicesOf(widget.businessId);
    final q = _query.trim().toLowerCase();
    final invoices = q.isEmpty
        ? all
        : all
              .where(
                (i) =>
                    i.number.toLowerCase().contains(q) ||
                    i.customerName.matches(q),
              )
              .toList();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l10n.navInvoices),
      ),
      floatingActionButton: FloatingActionButton.extended(
        // Several tabs keep a FAB alive in the IndexedStack; avoid hero clashes.
        heroTag: null,
        onPressed: () =>
            openCreateInvoice(context, businessId: widget.businessId),
        icon: const AppIconView.mono(AppIcon.add),
        label: Text(l10n.newDemoInvoice),
      ),
      body: all.isEmpty
          ? EmptyState(
              icon: AppIcon.invoice,
              title: l10n.noInvoicesTitle,
              message: l10n.noInvoicesBody,
            )
          : PageBody(
              children: [
                AppSearchField(
                  hintText: l10n.invoicesSearchHint,
                  onChanged: (v) => setState(() => _query = v),
                ),
                const SizedBox(height: AppSpacing.md),
                if (invoices.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xl),
                    child: EmptyState(
                      icon: AppIcon.noResults,
                      title: l10n.noResultsTitle,
                      message: l10n.noResultsBody,
                    ),
                  )
                else
                  GlassCard(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (var i = 0; i < invoices.length; i++) ...[
                          if (i > 0) const Divider(),
                          InvoiceListTile(
                            invoice: invoices[i],
                            onTap: () => openInvoice(context, invoices[i]),
                          ),
                        ],
                      ],
                    ),
                  ),
                // Room for the floating button.
                const SizedBox(height: 72),
              ],
            ),
    );
  }
}

class InvoiceDetailScreen extends StatelessWidget {
  const InvoiceDetailScreen({super.key, required this.invoiceId});

  final String invoiceId;

  @override
  Widget build(BuildContext context) {
    final invoice = DemoScope.of(context).data.invoiceById(invoiceId);
    return Scaffold(
      appBar: AppBar(title: Text(invoice?.number ?? '')),
      body: invoice == null
          ? EmptyState(
              icon: AppIcon.invoice,
              title: AppLocalizations.of(context).noResultsTitle,
              message: AppLocalizations.of(context).noResultsBody,
            )
          : PageBody(children: [InvoicePreview(invoice: invoice)]),
    );
  }
}

/// Shown after a demo invoice is confirmed.
class InvoiceSuccessScreen extends StatelessWidget {
  const InvoiceSuccessScreen({super.key, required this.result});

  final InvoiceResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AutoTeilColors.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l10n.invoiceCreatedTitle),
      ),
      body: PageBody(
        children: [
          SurfaceCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppIconView(AppIcon.success, color: colors.success, size: 32),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.invoiceCreatedTitle, style: text.titleMedium),
                      const SizedBox(height: AppSpacing.xs),
                      Text(l10n.invoiceCreatedBody, style: text.bodyMedium),
                      ...switch (result.history) {
                        HistoryOutcome.added => [
                          const SizedBox(height: AppSpacing.sm),
                          Text(l10n.historyEntryAdded, style: text.bodyMedium),
                        ],
                        HistoryOutcome.withheldNoConsent => [
                          const SizedBox(height: AppSpacing.sm),
                          InlineNotice(
                            message: l10n.historyWithheldNoConsent,
                            tone: StatusTone.info,
                          ),
                        ],
                        HistoryOutcome.notApplicable => const <Widget>[],
                      },
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          InvoicePreview(invoice: result.invoice),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.actionDone),
          ),
        ),
      ),
    );
  }
}
