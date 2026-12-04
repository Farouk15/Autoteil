import 'package:flutter/material.dart';

import '../motion/motion_widgets.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'glass_backdrop.dart';
import 'glass_card.dart';

/// Scrollable page body with the standard mobile margin. On wide screens the
/// content is centered and constrained instead of stretched (DESIGN.md §3).
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children, this.maxWidth});

  final List<Widget> children;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    return GlassBackdrop(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: maxWidth ?? AppSizes.maxContentWidth,
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenMargin,
              AppSpacing.sm,
              AppSpacing.screenMargin,
              AppSpacing.xl,
            ),
            children: children,
          ),
        ),
      ),
    );
  }
}

/// Like [PageBody] but builds every child eagerly. Use it for forms: a lazy
/// list disposes off-screen fields, and a disposed field is skipped by
/// `Form.validate()`, letting invalid input through.
class FormPageBody extends StatelessWidget {
  const FormPageBody({super.key, required this.children, this.maxWidth});

  final List<Widget> children;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    return GlassBackdrop(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: maxWidth ?? AppSizes.maxContentWidth,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenMargin,
              AppSpacing.sm,
              AppSpacing.screenMargin,
              AppSpacing.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

/// Section title with optional trailing widget.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl, bottom: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Card with standard padding. Tappable cards give tactile press feedback
/// (a slight spring scale); [selected] fades in the Hot Pink selection
/// outline.
class SurfaceCard extends StatefulWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.onTap,
    this.selected = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool selected;

  @override
  State<SurfaceCard> createState() => _SurfaceCardState();
}

class _SurfaceCardState extends State<SurfaceCard> {
  bool _pressed = false;

  void _onHighlight(bool value) {
    if (value != _pressed) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return PressScale(
      pressed: _pressed && widget.onTap != null,
      child: SelectionOutline(
        selected: widget.selected,
        child: GlassCard(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: _onHighlight,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Label above a value; used in summary cards.
class LabeledValue extends StatelessWidget {
  const LabeledValue({
    super.key,
    required this.label,
    required this.value,
    this.tabular = false,
  }) : count = null,
       formatCount = null;

  /// An integer that rolls like an odometer when it changes (mileage).
  const LabeledValue.count({
    super.key,
    required this.label,
    required int this.count,
    required String Function(int) this.formatCount,
  }) : value = '',
       tabular = true;

  final String label;
  final String value;
  final bool tabular;
  final int? count;
  final String Function(int)? formatCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: theme.bodySmall),
        const SizedBox(height: AppSpacing.xxs),
        if (count case final count?)
          AnimatedCount(
            value: count,
            format: formatCount!,
            style: AppTypography.tabular(theme.titleSmall),
          )
        else
          Text(
            value,
            style: tabular
                ? AppTypography.tabular(theme.titleSmall)
                : theme.titleSmall,
          ),
      ],
    );
  }
}
