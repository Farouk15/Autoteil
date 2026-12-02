import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../l10n/generated/app_localizations.dart';
import 'money.dart';

/// Locale-aware number, money, mileage and date formatting (DESIGN.md §2.4).
///
/// The pure functions take an explicit locale so they can be unit-tested;
/// [AppFormat.of] binds them to the current [BuildContext].
class AppFormat {
  AppFormat(this.locale, this._l10n);

  factory AppFormat.of(BuildContext context) =>
      AppFormat(Localizations.localeOf(context), AppLocalizations.of(context));

  final Locale locale;
  final AppLocalizations _l10n;

  String money(Money value) => _l10n.moneyValue(amountOf(value, locale));

  String mileage(int km) => _l10n.mileageValue(integer(km, locale));

  String date(DateTime value) => dateOf(value, locale);

  /// "1,250" / "1,250.50" — piastres shown only when non-zero.
  static String amountOf(Money value, Locale locale) {
    final digits = value.hasFraction ? 2 : 0;
    final format = NumberFormat.decimalPatternDigits(
      locale: locale.toLanguageTag(),
      decimalDigits: digits,
    );
    return format.format(value.piastres / 100);
  }

  static String integer(int value, Locale locale) =>
      NumberFormat.decimalPattern(locale.toLanguageTag()).format(value);

  static String dateOf(DateTime value, Locale locale) =>
      DateFormat.yMMMd(locale.toLanguageTag()).format(value);
}
