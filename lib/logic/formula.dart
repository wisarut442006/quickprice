import '../core/utils/formatters.dart';
import '../models/weight_unit.dart';

/// Builds the human-readable formula breakdown shown above the result,
/// e.g. `1.5 กก. × 35 บาท = 52.50 บาท`.
abstract final class Formula {
  static String byWeight({
    required double pricePerKg,
    required double weight,
    required WeightUnit unit,
    required int totalSatang,
  }) {
    if (pricePerKg <= 0 && weight <= 0) return 'ใส่ราคาต่อกิโลกรัม และน้ำหนัก';
    if (pricePerKg <= 0) return 'ใส่ราคาต่อกิโลกรัม';
    if (weight <= 0) return 'ใส่น้ำหนักสินค้า';

    final w = '${Fmt.number(weight, maxDecimals: unit.maxDecimals)} ${unit.label}';
    final inKg = unit == WeightUnit.kilogram
        ? ''
        : ' (${Fmt.number(unit.toKilograms(weight), maxDecimals: 4)} กก.)';
    return '$w$inKg × ${Fmt.number(pricePerKg)} บาท = ${Fmt.baht(totalSatang)} บาท';
  }

  static String byBudget({
    required double pricePerKg,
    required double budget,
    required WeightUnit unit,
    required double? weight,
  }) {
    // A zero price would mean dividing by zero: ask for the price instead.
    if (pricePerKg <= 0) return 'ใส่ราคาต่อกิโลกรัมก่อน';
    if (budget <= 0 || weight == null) return 'ใส่จำนวนเงินที่ลูกค้าต้องการซื้อ';
    return '${Fmt.number(budget)} บาท ÷ ${Fmt.number(pricePerKg)} บาท/กก. = '
        '${Fmt.number(weight, maxDecimals: unit.maxDecimals)} ${unit.label}';
  }
}
