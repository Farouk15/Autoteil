import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/format/formatters.dart';
import '../../../core/format/money.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/layout.dart';
import '../../../demo/logic/business_metrics.dart';
import '../../../demo/logic/period_comparison.dart';
import '../../../demo/models/demo_invoice.dart';

/// Dashboard headline: gross sales and gross profit on parts for the
/// selected period, compared with the previous equivalent period, plus a
/// six-month chart. Presentation only — every figure comes from
/// [PeriodComparison] / [MonthlyPerformance], which reuse [BusinessMetrics].
class PerformanceSection extends StatefulWidget {
  const PerformanceSection({
    super.key,
    required this.invoices,
    required this.period,
    required this.now,
  });

  final List<DemoInvoice> invoices;
  final SalesPeriod period;
  final DateTime now;

  @override
  State<PerformanceSection> createState() => _PerformanceSectionState();
}

class _PerformanceSectionState extends State<PerformanceSection> {
  /// Selected month in the chart; null means the latest month.
  int? _selected;
  bool _asTable = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final comparison = PeriodComparison.of(
      widget.invoices,
      widget.period,
      widget.now,
    );
    final months = MonthlyPerformance.lastMonths(widget.invoices, widget.now);
    final selected = (_selected ?? months.length - 1).clamp(
      0,
      months.length - 1,
    );
    final previousPeriod = switch (widget.period) {
      SalesPeriod.last30Days => l10n.perfPrev30,
      SalesPeriod.last90Days => l10n.perfPrev90,
      SalesPeriod.thisYear => l10n.perfPrevYear,
    };
    final colors = AutoTeilColors.of(context);

    final tiles = [
      _HeadlineTile(
        label: l10n.metricGrossSales,
        change: comparison.grossSales,
        previousPeriod: previousPeriod,
        seriesColor: colors.chartPrimary,
      ),
      _HeadlineTile(
        label: l10n.reportPartsGrossProfit,
        change: comparison.partsProfit,
        previousPeriod: previousPeriod,
        seriesColor: colors.chartSecondary,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.perfTitle),
        LayoutBuilder(
          builder: (context, constraints) => constraints.maxWidth < 300
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    tiles[0],
                    const SizedBox(height: AppSpacing.md),
                    tiles[1],
                  ],
                )
              : IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: tiles[0]),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: tiles[1]),
                    ],
                  ),
                ),
        ),
        const SizedBox(height: AppSpacing.md),
        _SummaryLine(change: comparison.grossSales, period: previousPeriod),
        const SizedBox(height: AppSpacing.md),
        GlassCard(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.perfChartTitle, style: text.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.lg,
                  runSpacing: AppSpacing.xs,
                  children: [
                    _LegendKey(
                      color: colors.chartPrimary,
                      label: l10n.metricGrossSales,
                    ),
                    _LegendKey(
                      color: colors.chartSecondary,
                      label: l10n.reportPartsGrossProfit,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                if (_asTable)
                  _MonthTable(months: months)
                else ...[
                  _MonthReadout(month: months[selected]),
                  const SizedBox(height: AppSpacing.md),
                  _ComparisonChart(
                    months: months,
                    selected: selected,
                    onSelect: (i) => setState(() => _selected = i),
                  ),
                ],
                const SizedBox(height: AppSpacing.xs),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    onPressed: () => setState(() => _asTable = !_asTable),
                    icon: Icon(
                      _asTable
                          ? Icons.bar_chart_rounded
                          : Icons.table_rows_outlined,
                    ),
                    label: Text(
                      _asTable ? l10n.perfShowChart : l10n.perfShowTable,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.grossSalesNote, style: text.bodySmall),
        const SizedBox(height: AppSpacing.xs),
        Text(l10n.reportGrossProfitExplanation, style: text.bodySmall),
      ],
    );
  }
}

String _percent(double value, Locale locale) =>
    NumberFormat.percentPattern(locale.toLanguageTag())
        .format(value.abs() / 100);

/// Screen-reader and caption text for a change.
String _changeText(AppLocalizations l10n, PeriodChange change, Locale locale) =>
    switch (change.direction) {
      ChangeDirection.up => l10n.perfUp(_percent(change.percent!, locale)),
      ChangeDirection.down => l10n.perfDown(_percent(change.percent!, locale)),
      ChangeDirection.flat => l10n.perfNoChange,
      ChangeDirection.noBaseline => l10n.perfNoBaseline,
    };

/// A large headline figure with its change against the previous period.
class _HeadlineTile extends StatelessWidget {
  const _HeadlineTile({
    required this.label,
    required this.change,
    required this.previousPeriod,
    required this.seriesColor,
  });

  final String label;
  final PeriodChange change;
  final String previousPeriod;

  /// Ties the tile to its chart series (a mark, never text colour).
  final Color seriesColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = AppFormat.of(context);
    final text = Theme.of(context).textTheme;
    final colors = AutoTeilColors.of(context);
    final value = format.money(change.current);

    return Semantics(
      label: '$label: $value',
      value:
          '${_changeText(l10n, change, format.locale)}, '
          '${l10n.perfVs(previousPeriod)}',
      excludeSemantics: true,
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 3, color: seriesColor),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  // Proportional figures read best at display size.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      value,
                      maxLines: 1,
                      style: text.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _ChangePill(change: change),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.perfVs(previousPeriod),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall,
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

/// Arrow + percentage on a faint tint of the status colour. Direction is
/// carried by the arrow and the word for screen readers, not colour alone.
class _ChangePill extends StatelessWidget {
  const _ChangePill({required this.change});

  final PeriodChange change;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AutoTeilColors.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context);
    final (
      IconData icon,
      Color color,
      String label,
    ) = switch (change.direction) {
      ChangeDirection.up => (
        Icons.arrow_upward_rounded,
        colors.success,
        _percent(change.percent!, locale),
      ),
      ChangeDirection.down => (
        Icons.arrow_downward_rounded,
        colors.error,
        _percent(change.percent!, locale),
      ),
      ChangeDirection.flat => (
        Icons.remove_rounded,
        colors.textSecondary,
        l10n.perfNoChange,
      ),
      ChangeDirection.noBaseline => (
        Icons.remove_rounded,
        colors.textSecondary,
        l10n.perfNoBaseline,
      ),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.lg),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: AppSpacing.xxs),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.tabular(
                  text.labelMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One sentence that states the comparison, so the chart is optional.
class _SummaryLine extends StatelessWidget {
  const _SummaryLine({required this.change, required this.period});

  final PeriodChange change;
  final String period;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AutoTeilColors.of(context);
    final locale = Localizations.localeOf(context);
    final (IconData icon, String sentence) = switch (change.direction) {
      ChangeDirection.up => (
        Icons.trending_up_rounded,
        l10n.perfSummaryUp(_percent(change.percent!, locale), period),
      ),
      ChangeDirection.down => (
        Icons.trending_down_rounded,
        l10n.perfSummaryDown(_percent(change.percent!, locale), period),
      ),
      ChangeDirection.flat => (
        Icons.trending_flat_rounded,
        l10n.perfSummaryFlat(period),
      ),
      ChangeDirection.noBaseline => (
        Icons.info_outline_rounded,
        l10n.perfSummaryNoBaseline(period),
      ),
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: AppSizes.iconSm, color: colors.textSecondary),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(sentence, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    );
  }
}

class _LegendKey extends StatelessWidget {
  const _LegendKey({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(label, style: Theme.of(context).textTheme.labelMedium),
        ),
      ],
    );
  }
}

/// Figures for the selected month, above the chart.
class _MonthReadout extends StatelessWidget {
  const _MonthReadout({required this.month});

  final MonthlyPerformance month;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = AppFormat.of(context);
    final text = Theme.of(context).textTheme;
    final colors = AutoTeilColors.of(context);
    final monthName = DateFormat.yMMMM(format.locale.toLanguageTag())
        .format(month.month);

    Widget value(Color swatch, Money amount) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: swatch, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          format.money(amount),
          style: AppTypography.tabular(text.titleSmall),
        ),
      ],
    );

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 160),
      child: Container(
        key: ValueKey(month.month),
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          border: Border.all(color: colors.border),
          borderRadius: BorderRadius.circular(AppSpacing.sm),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(monthName, style: text.labelLarge),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.lg,
              runSpacing: AppSpacing.xs,
              children: [
                value(colors.chartPrimary, month.grossSales.current),
                value(colors.chartSecondary, month.partsProfit),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            if (month.grossSales.direction == ChangeDirection.noBaseline)
              Text(l10n.perfNoSalesPrevMonth, style: text.bodySmall)
            else
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _ChangePill(change: month.grossSales),
                  Text(l10n.perfVs(l10n.perfPrevMonth), style: text.bodySmall),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Grouped columns per month: gross sales and gross profit on parts on one
/// shared EGP axis starting at zero. Tap, hover or focus selects a month.
class _ComparisonChart extends StatelessWidget {
  const _ComparisonChart({
    required this.months,
    required this.selected,
    required this.onSelect,
  });

  final List<MonthlyPerformance> months;
  final int selected;
  final ValueChanged<int> onSelect;

  static const _plotHeight = 132.0;
  static const _axisWidth = 40.0;
  static const _barMaxWidth = 14.0;

  /// Rounds up to 1, 2, 4, 6, 8 or 10 × 10ⁿ so the half-way tick is clean.
  static double niceCeil(double value) {
    if (value <= 0) return 0;
    final magnitude = math
        .pow(10, (math.log(value) / math.ln10).floor())
        .toDouble();
    final f = value / magnitude;
    final step = [1, 2, 4, 6, 8, 10].firstWhere((s) => f <= s);
    return step * magnitude;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = AppFormat.of(context);
    final text = Theme.of(context).textTheme;
    final colors = AutoTeilColors.of(context);
    final tag = format.locale.toLanguageTag();
    final monthFormat = DateFormat.MMM(tag);
    final compact = NumberFormat.compact(locale: tag);

    double egp(Money m) => math.max(0, m.piastres / 100);
    final top = niceCeil(
      months.fold<double>(
        0,
        (m, e) => math.max(
          m,
          math.max(egp(e.grossSales.current), egp(e.partsProfit)),
        ),
      ),
    );
    final ticks = top == 0 ? const [0.0] : [0.0, top / 2, top];

    final summary = [
      for (final m in months)
        '${monthFormat.format(m.month)}: '
            '${l10n.metricGrossSales} ${format.money(m.grossSales.current)}, '
            '${l10n.reportPartsGrossProfit} ${format.money(m.partsProfit)}',
    ].join('; ');

    Widget bar(double value, Color color) => SizedBox(
      width: _barMaxWidth,
      height: top == 0 ? 0 : _plotHeight * value / top,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          // Rounded data end, square at the baseline.
          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        ),
      ),
    );

    return Semantics(
      label: l10n.chartSemantics(summary),
      child: Column(
        children: [
          SizedBox(
            height: _plotHeight + AppSpacing.sm,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Y-axis ticks (start side; mirrors in RTL).
                SizedBox(
                  width: _axisWidth,
                  child: ExcludeSemantics(
                    child: Stack(
                      children: [
                        for (final t in ticks)
                          PositionedDirectional(
                            start: 0,
                            end: AppSpacing.xs,
                            top:
                                AppSpacing.sm +
                                _plotHeight * (1 - (top == 0 ? 0 : t / top)) -
                                7,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerEnd,
                              child: Text(
                                compact.format(t),
                                style: AppTypography.tabular(
                                  text.labelSmall?.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Stack(
                      children: [
                        // Hairline grid; the baseline is the solid border.
                        for (final t in ticks)
                          Positioned(
                            left: 0,
                            right: 0,
                            top:
                                _plotHeight * (1 - (top == 0 ? 0 : t / top)) -
                                0.5,
                            child: Container(
                              height: 1,
                              color: t == 0
                                  ? colors.border
                                  : colors.border.withValues(alpha: 0.5),
                            ),
                          ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final (i, m) in months.indexed)
                              Expanded(
                                child: _MonthGroup(
                                  selected: i == selected,
                                  label:
                                      '${DateFormat.yMMMM(tag).format(m.month)}: '
                                      '${l10n.metricGrossSales} ${format.money(m.grossSales.current)}, '
                                      '${l10n.reportPartsGrossProfit} ${format.money(m.partsProfit)}',
                                  onSelect: () => onSelect(i),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      bar(
                                        egp(m.grossSales.current),
                                        colors.chartPrimary,
                                      ),
                                      const SizedBox(width: 2),
                                      bar(
                                        egp(m.partsProfit),
                                        colors.chartSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          ExcludeSemantics(
            child: Row(
              children: [
                const SizedBox(width: _axisWidth),
                for (final (i, m) in months.indexed)
                  Expanded(
                    child: Text(
                      monthFormat.format(m.month),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelSmall?.copyWith(
                        color: i == selected
                            ? colors.textPrimary
                            : colors.textSecondary,
                        fontWeight: i == selected ? FontWeight.w700 : null,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Hit target for one month (the whole column, larger than the bars), with
/// a faint band behind the selected month.
class _MonthGroup extends StatelessWidget {
  const _MonthGroup({
    required this.selected,
    required this.label,
    required this.onSelect,
    required this.child,
  });

  final bool selected;
  final String label;
  final VoidCallback onSelect;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = AutoTeilColors.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onSelect,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => onSelect(),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onSelect,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: selected ? colors.activeIndicator : null,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppSpacing.sm),
              ),
            ),
            alignment: Alignment.bottomCenter,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// The same six months as a table (accessible alternative to the chart).
class _MonthTable extends StatelessWidget {
  const _MonthTable({required this.months});

  final List<MonthlyPerformance> months;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = AppFormat.of(context);
    final text = Theme.of(context).textTheme;
    final colors = AutoTeilColors.of(context);
    final monthFormat = DateFormat.yMMM(format.locale.toLanguageTag());
    final head = text.labelMedium?.copyWith(color: colors.textSecondary);
    final cell = AppTypography.tabular(text.bodyMedium);

    TableRow row(List<Widget> cells, {bool divider = true}) => TableRow(
      decoration: divider
          ? BoxDecoration(
              border: Border(top: BorderSide(color: colors.border)),
            )
          : null,
      children: [
        for (final c in cells)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: c,
          ),
      ],
    );

    return Table(
      columnWidths: const {0: FlexColumnWidth(1.1)},
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        row(divider: false, [
          Text(l10n.perfMonth, style: head),
          Text(l10n.metricGrossSales, style: head, textAlign: TextAlign.end),
          Text(
            l10n.reportPartsGrossProfit,
            style: head,
            textAlign: TextAlign.end,
          ),
        ]),
        for (final m in months)
          row([
            Text(monthFormat.format(m.month), style: text.bodyMedium),
            Text(
              format.money(m.grossSales.current),
              style: cell,
              textAlign: TextAlign.end,
            ),
            Text(
              format.money(m.partsProfit),
              style: cell,
              textAlign: TextAlign.end,
            ),
          ]),
      ],
    );
  }
}
