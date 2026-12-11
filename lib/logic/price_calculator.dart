import '../models/weight_unit.dart';

/// Pure pricing maths. All money results are integer satang.
///
/// Edge cases handled here (and covered by unit tests):
/// * zero / negative / NaN / infinite inputs yield `0` (or `null`), never
///   a negative or garbage total;
/// * division by a zero unit price is guarded in [weightForBudget];
/// * rounding is half-up to 2 decimals of baht, with a tiny epsilon so
///   binary floating-point artefacts (11.655 -> 11.654999…) round correctly.
abstract final class PriceCalculator {
  static const double _epsilon = 1e-7;

  static bool _isPositive(double v) => v.isFinite && v > 0;

  /// Converts baht to satang, rounding half away from zero.
  static int toSatang(double baht) {
    if (!baht.isFinite) return 0;
    final scaled = baht * 100;
    return (scaled + (scaled >= 0 ? _epsilon : -_epsilon)).round();
  }

  /// Weight × unit price, e.g. 1.5 kg × 35 ฿/kg = 5250 satang (52.50 ฿).
  static int lineTotalSatang({
    required double pricePerKg,
    required double weight,
    required WeightUnit unit,
  }) {
    if (!_isPositive(pricePerKg) || !_isPositive(weight)) return 0;
    return toSatang(pricePerKg * unit.toKilograms(weight));
  }

  /// "Buy by amount" (ซื้อตามงบ): how much weight, in [unit], the customer
  /// gets for [budgetBaht]. Returns `null` when the price is zero or
  /// invalid, i.e. when the division would be undefined.
  static double? weightForBudget({
    required double budgetBaht,
    required double pricePerKg,
    required WeightUnit unit,
  }) {
    if (!_isPositive(pricePerKg) || !_isPositive(budgetBaht)) return null;
    final kilograms = budgetBaht / pricePerKg;
    final weight = unit.fromKilograms(kilograms);
    return weight.isFinite ? weight : null;
  }

  /// Change due. Negative means the customer has not paid enough yet.
  static int changeSatang({required int dueSatang, required int receivedSatang}) =>
      receivedSatang - dueSatang;
}
