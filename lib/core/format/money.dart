import 'package:flutter/foundation.dart';

/// An EGP amount stored as integer piastres (1 EGP = 100 piastres).
///
/// Money is never stored as a floating-point value (DATABASE.md §1).
@immutable
class Money implements Comparable<Money> {
  const Money.piastres(this.piastres);

  /// Whole Egyptian pounds; convenient for seed data.
  const Money.egp(int pounds) : piastres = pounds * 100;

  static const zero = Money.piastres(0);

  final int piastres;

  bool get isNegative => piastres < 0;
  bool get isZero => piastres == 0;
  bool get hasFraction => piastres % 100 != 0;

  Money operator +(Money other) => Money.piastres(piastres + other.piastres);
  Money operator -(Money other) => Money.piastres(piastres - other.piastres);
  Money operator *(int quantity) => Money.piastres(piastres * quantity);

  bool operator <(Money other) => piastres < other.piastres;
  bool operator >(Money other) => piastres > other.piastres;

  static Money sum(Iterable<Money> values) =>
      values.fold(zero, (total, value) => total + value);

  @override
  int compareTo(Money other) => piastres.compareTo(other.piastres);

  @override
  bool operator ==(Object other) =>
      other is Money && other.piastres == piastres;

  @override
  int get hashCode => piastres.hashCode;

  @override
  String toString() => 'Money(${piastres / 100} EGP)';
}
