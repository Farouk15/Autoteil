import 'money.dart';

/// Parsing for form input. Accepts Western and Arabic-Indic digits, and
/// ignores grouping separators, so Arabic keyboards work too.
abstract final class InputParsing {
  static const _arabicIndic = '٠١٢٣٤٥٦٧٨٩';
  static const _easternArabicIndic = '۰۱۲۳۴۵۶۷۸۹';

  static String normalizeDigits(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final char = String.fromCharCode(rune);
      var index = _arabicIndic.indexOf(char);
      if (index < 0) index = _easternArabicIndic.indexOf(char);
      if (index >= 0) {
        buffer.write(index);
      } else if (char == '٫') {
        buffer.write('.'); // Arabic decimal separator
      } else if (char == ',' || char == '٬' || char == ' ') {
        // Grouping separators are ignored.
      } else {
        buffer.write(char);
      }
    }
    return buffer.toString().trim();
  }

  /// Whole number (e.g. mileage, quantity); null when invalid.
  static int? parseInt(String input) {
    final normalized = normalizeDigits(input);
    if (!RegExp(r'^\d+$').hasMatch(normalized)) return null;
    return int.tryParse(normalized);
  }

  /// Plain editable text for an amount: "1250" or "1250.50".
  static String plainAmount(Money money) {
    final pounds = money.piastres ~/ 100;
    final piastres = money.piastres % 100;
    return piastres == 0
        ? '$pounds'
        : '$pounds.${piastres.toString().padLeft(2, '0')}';
  }

  /// EGP amount with up to two decimals; null when invalid or negative.
  static Money? parseMoney(String input) {
    final normalized = normalizeDigits(input);
    final match = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(normalized);
    if (match == null) return null;
    final pounds = int.parse(match.group(1)!);
    final fraction = (match.group(2) ?? '').padRight(2, '0');
    return Money.piastres(pounds * 100 + int.parse(fraction));
  }
}
