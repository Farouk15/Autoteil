import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../demo/data/demo_seed_data.dart';
import '../../../demo/logic/invoice_logic.dart';
import '../../../demo/models/demo_catalog.dart';
import '../../../demo/models/localized_text.dart';
import '../../../demo/state/demo_controller.dart';
import '../../../core/icons/app_icon.dart';

/// The business used by the Service Center demo role.
const serviceCenterId = DemoIds.demoServiceCenter;

/// The business used by the Spare Parts Store demo role.
const partsStoreId = DemoIds.demoPartsStore;

String conditionLabel(AppLocalizations l10n, ProductCondition condition) =>
    switch (condition) {
      ProductCondition.newPart => l10n.conditionNew,
      ProductCondition.imported => l10n.conditionImported,
      ProductCondition.used => l10n.conditionUsed,
    };

String pricingLabel(AppLocalizations l10n, PricingType type) => switch (type) {
  PricingType.fixed => l10n.pricingFixed,
  PricingType.variable => l10n.pricingVariable,
};

/// "EGP 350" for fixed prices, "From EGP 600" for variable prices.
String servicePriceText(BuildContext context, DemoService service) {
  final price = AppFormat.of(context).money(service.indicativePrice);
  return service.pricingType == PricingType.variable
      ? AppLocalizations.of(context).priceFrom(price)
      : price;
}

/// [recordedMileageKm] is the selected vehicle's last recorded mileage, used
/// in the "mileage below recorded" message.
String invoiceIssueText(
  BuildContext context,
  InvoiceIssue issue, {
  int recordedMileageKm = 0,
}) {
  final l10n = AppLocalizations.of(context);
  final format = AppFormat.of(context);
  final data = DemoScope.read(context).data;
  return switch (issue.type) {
    InvoiceIssueType.missingCustomer => l10n.issueMissingCustomer,
    InvoiceIssueType.noLines => l10n.issueNoLines,
    InvoiceIssueType.invalidQuantity => l10n.issueInvalidQuantity,
    InvoiceIssueType.invalidPrice => l10n.issueInvalidPrice,
    InvoiceIssueType.missingMileage => l10n.issueMissingMileage,
    InvoiceIssueType.mileageBelowRecorded => l10n.issueMileageBelow(
      format.mileage(recordedMileageKm),
    ),
    InvoiceIssueType.insufficientStock => l10n.issueInsufficientStock(
      data.productById(issue.itemId ?? '')?.name.of(context) ?? '',
    ),
    InvoiceIssueType.unknownItem => l10n.issueUnknownItem,
  };
}

/// Stock status shown with icon + text (never colour alone).
class StockBadge extends StatelessWidget {
  const StockBadge({super.key, required this.product});

  final DemoProduct product;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (product.isOutOfStock) {
      return StatusBadge(
        label: l10n.stockBadgeOut,
        tone: StatusTone.error,
        icon: AppIcon.outOfStock,
      );
    }
    if (product.isLowStock) {
      return StatusBadge(
        label: l10n.stockBadgeLow,
        tone: StatusTone.warning,
        icon: AppIcon.warning,
      );
    }
    return StatusBadge(
      label: l10n.stockBadgeOk,
      tone: StatusTone.success,
      icon: AppIcon.success,
    );
  }
}
