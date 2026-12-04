import 'package:flutter/widgets.dart';

/// Motion tokens (DESIGN.md §2.5). One set of durations and curves for the
/// whole app, so interactions feel like one system.
///
/// Curves follow the UI Moments gallery: a gentle overshoot "spring" for
/// things that move or scale, and a fast-out "ease" for fades and values
/// (numbers never overshoot, since an overshoot would show a wrong value).
abstract final class AppMotion {
  /// Press-down feedback (buttons, cards).
  static const press = Duration(milliseconds: 120);

  /// Small state changes: icons, badges, outlines, switching content.
  static const short = Duration(milliseconds: 240);

  /// Larger moves: tab switch, list entrance, progress fills.
  static const medium = Duration(milliseconds: 380);

  /// Value roll-ups (odometer) and progress bars.
  static const long = Duration(milliseconds: 600);

  /// Delay between items of a staggered list entrance.
  static const stagger = Duration(milliseconds: 40);

  /// Gentle overshoot (cubic-bezier(.3, 1.3, .5, 1)): settles with one
  /// subtle bounce, never a wobble.
  static const Curve spring = Cubic(0.3, 1.3, 0.5, 1);

  /// Fast-out, soft landing (cubic-bezier(.16, 1, .3, 1)).
  static const Curve ease = Cubic(0.16, 1, 0.3, 1);

  /// Scale of a pressed primary button.
  static const double pressScaleButton = 0.96;

  /// Scale of a pressed card (large surfaces move less).
  static const double pressScaleCard = 0.98;

  /// True when the platform asks to reduce motion: animations then jump
  /// straight to their end state.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [duration], or zero when motion is reduced.
  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;
}
