import 'package:autoteil/core/format/input_parsing.dart';
import 'package:autoteil/core/format/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseInt', () {
    test('accepts Western and Arabic-Indic digits and grouping', () {
      expect(InputParsing.parseInt('68450'), 68450);
      expect(InputParsing.parseInt('68,450'), 68450);
      expect(InputParsing.parseInt('٦٨٤٥٠'), 68450);
      expect(InputParsing.parseInt(' 12 '), 12);
    });

    test('rejects decimals, negatives and text', () {
      expect(InputParsing.parseInt('1.5'), isNull);
      expect(InputParsing.parseInt('-3'), isNull);
      expect(InputParsing.parseInt('abc'), isNull);
      expect(InputParsing.parseInt(''), isNull);
    });
  });

  group('parseMoney', () {
    test('parses whole and fractional amounts into piastres', () {
      expect(InputParsing.parseMoney('1250'), const Money.egp(1250));
      expect(InputParsing.parseMoney('1250.5'), const Money.piastres(125050));
      expect(InputParsing.parseMoney('1,250.75'), const Money.piastres(125075));
      expect(InputParsing.parseMoney('١٢٥٠٫٥٠'), const Money.piastres(125050));
    });

    test('rejects more than two decimals and negatives', () {
      expect(InputParsing.parseMoney('1.234'), isNull);
      expect(InputParsing.parseMoney('-5'), isNull);
      expect(InputParsing.parseMoney('x'), isNull);
    });
  });

  test('plainAmount round-trips', () {
    for (final m in const [Money.egp(1250), Money.piastres(125005)]) {
      expect(InputParsing.parseMoney(InputParsing.plainAmount(m)), m);
    }
  });
}
