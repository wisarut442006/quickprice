import 'package:flutter_test/flutter_test.dart';
import 'package:quickprice/logic/formula.dart';
import 'package:quickprice/logic/price_calculator.dart';
import 'package:quickprice/models/weight_unit.dart';

void main() {
  group('lineTotalSatang', () {
    test('kg × price', () {
      expect(PriceCalculator.lineTotalSatang(pricePerKg: 35, weight: 1.5, unit: WeightUnit.kilogram), 5250);
    });

    test('grams are converted to kg', () {
      expect(PriceCalculator.lineTotalSatang(pricePerKg: 35, weight: 500, unit: WeightUnit.gram), 1750);
    });

    test('1 ขีด = 100 g', () {
      expect(PriceCalculator.lineTotalSatang(pricePerKg: 120, weight: 3, unit: WeightUnit.kheed), 3600);
    });

    test('rounds half-up to 2 decimals despite float artefacts', () {
      // 0.333 × 35 = 11.655 -> 11.66
      expect(PriceCalculator.lineTotalSatang(pricePerKg: 35, weight: 0.333, unit: WeightUnit.kilogram), 1166);
      // 0.1 × 0.3 style artefact: 0.7 kg × 0.1 = 0.07
      expect(PriceCalculator.lineTotalSatang(pricePerKg: 0.1, weight: 0.7, unit: WeightUnit.kilogram), 7);
    });

    test('zero, negative and non-finite inputs give 0', () {
      expect(PriceCalculator.lineTotalSatang(pricePerKg: 0, weight: 2, unit: WeightUnit.kilogram), 0);
      expect(PriceCalculator.lineTotalSatang(pricePerKg: 35, weight: 0, unit: WeightUnit.kilogram), 0);
      expect(PriceCalculator.lineTotalSatang(pricePerKg: -35, weight: 2, unit: WeightUnit.kilogram), 0);
      expect(PriceCalculator.lineTotalSatang(pricePerKg: 35, weight: -2, unit: WeightUnit.kilogram), 0);
      expect(PriceCalculator.lineTotalSatang(pricePerKg: double.nan, weight: 2, unit: WeightUnit.kilogram), 0);
      expect(PriceCalculator.lineTotalSatang(pricePerKg: double.infinity, weight: 2, unit: WeightUnit.kilogram), 0);
    });
  });

  group('weightForBudget (division guard)', () {
    test('budget ÷ price', () {
      final w = PriceCalculator.weightForBudget(budgetBaht: 60, pricePerKg: 120, unit: WeightUnit.kilogram);
      expect(w, closeTo(0.5, 1e-9));
      final g = PriceCalculator.weightForBudget(budgetBaht: 60, pricePerKg: 120, unit: WeightUnit.gram);
      expect(g, closeTo(500, 1e-9));
    });

    test('zero price returns null instead of dividing by zero', () {
      expect(PriceCalculator.weightForBudget(budgetBaht: 50, pricePerKg: 0, unit: WeightUnit.kilogram), isNull);
      expect(PriceCalculator.weightForBudget(budgetBaht: 50, pricePerKg: -1, unit: WeightUnit.kilogram), isNull);
      expect(PriceCalculator.weightForBudget(budgetBaht: 0, pricePerKg: 35, unit: WeightUnit.kilogram), isNull);
    });
  });

  test('changeSatang', () {
    expect(PriceCalculator.changeSatang(dueSatang: 5250, receivedSatang: 10000), 4750);
    expect(PriceCalculator.changeSatang(dueSatang: 5250, receivedSatang: 2000), -3250);
  });

  test('toSatang', () {
    expect(PriceCalculator.toSatang(1.005), 101);
    expect(PriceCalculator.toSatang(double.nan), 0);
  });

  group('Formula', () {
    test('matches the spec example', () {
      expect(
        Formula.byWeight(pricePerKg: 35, weight: 1.5, unit: WeightUnit.kilogram, totalSatang: 5250),
        '1.5 กก. × 35 บาท = 52.50 บาท',
      );
    });

    test('shows kg conversion for grams', () {
      expect(
        Formula.byWeight(pricePerKg: 35, weight: 500, unit: WeightUnit.gram, totalSatang: 1750),
        '500 กรัม (0.5 กก.) × 35 บาท = 17.50 บาท',
      );
    });

    test('budget mode asks for price instead of dividing by zero', () {
      expect(
        Formula.byBudget(pricePerKg: 0, budget: 50, unit: WeightUnit.kilogram, weight: null),
        'ใส่ราคาต่อกิโลกรัมก่อน',
      );
    });
  });
}
