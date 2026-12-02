import 'package:autoteil/core/format/formatters.dart';
import 'package:autoteil/core/format/money.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Money', () {
    test('stores whole pounds as integer piastres', () {
      expect(const Money.egp(1250).piastres, 125000);
    });

    test('adds, subtracts and multiplies without floating point', () {
      const price = Money.piastres(1999); // 19.99 EGP
      expect(price * 3, const Money.piastres(5997));
      expect(price + const Money.egp(1), const Money.piastres(2099));
      expect(price - const Money.egp(20), const Money.piastres(-1));
      expect((price - const Money.egp(20)).isNegative, isTrue);
    });

    test('sums a list and compares values', () {
      final total = Money.sum(const [Money.egp(10), Money.egp(5)]);
      expect(total, const Money.egp(15));
      expect(Money.sum(const []), Money.zero);
      expect(const Money.egp(2) > const Money.egp(1), isTrue);
    });
  });

  group('AppFormat (English)', () {
    const en = Locale('en');

    test('formats whole amounts without decimals', () {
      expect(AppFormat.amountOf(const Money.egp(1250), en), '1,250');
    });

    test('shows piastres only when present', () {
      expect(AppFormat.amountOf(const Money.piastres(125050), en), '1,250.50');
    });

    test('formats integers with grouping', () {
      expect(AppFormat.integer(68450, en), '68,450');
    });
  });
}
