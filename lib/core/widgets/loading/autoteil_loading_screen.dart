import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../autoteil_wordmark.dart';
import '../glass_backdrop.dart';
import 'spinning_wheel.dart';

/// Full-screen branded loading state (DESIGN.md §2.2): the AutoTeil
/// wordmark, a turning alloy wheel and "Getting your ride ready…".
///
/// Show it only while real work is pending (for example as the `waiting`
/// branch of a FutureBuilder); it adds no delay of its own.
class AutoTeilLoadingScreen extends StatelessWidget {
  const AutoTeilLoadingScreen({super.key});

  static const double wordmarkSize = 34;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AutoTeilColors.of(context);
    return Scaffold(
      backgroundColor: colors.canvas,
      body: GlassBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AutoTeilWordmark(fontSize: wordmarkSize),
                  const SizedBox(height: AppSpacing.lg),
                  const SpinningWheel(),
                  const SizedBox(height: AppSpacing.lg),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      l10n.loadingRideReady,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(color: colors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
