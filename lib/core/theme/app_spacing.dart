/// Layout tokens from DESIGN.md §3 (8dp grid, card/control radii, control
/// heights). Use these instead of literal numbers in widgets.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Base horizontal margin on phones.
  static const double screenMargin = lg;
}

abstract final class AppRadii {
  static const double card = 14;
  static const double control = 10;
  static const double badge = 999;
}

abstract final class AppSizes {
  static const double buttonHeight = 48;
  static const double searchHeight = 46;
  static const double minTouchTarget = 48;
  static const double iconSm = 18;
  static const double iconMd = 24;
  static const double iconLg = 32;
  static const double borderWidth = 1;

  /// Soft shadow depth of glass cards.
  static const double glassElevation = 3;

  /// Backdrop blur of glass cards (Gaussian sigma, logical px).
  static const double glassBlur = 25;

  /// Vehicle brand logo: plate diameter and the area it is centred in.
  static const double brandLogoPlate = 80;
  static const double brandLogoArea = 104;

  /// Maximum width of phone-style content on tablets/desktop/web.
  static const double maxContentWidth = 720;

  /// Width at which business screens switch from bottom bar to side rail.
  static const double wideLayoutBreakpoint = 840;
}
