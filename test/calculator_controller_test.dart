import 'package:flutter_test/flutter_test.dart';
import 'package:quickprice/data/local_store.dart';
import 'package:quickprice/models/preset_item.dart';
import 'package:quickprice/models/weight_unit.dart';
import 'package:quickprice/state/calculator_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<CalculatorController> newController([Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final store = await LocalStore.open();
  return CalculatorController(store)..load();
}

void typeKeys(CalculatorController c, String keys) {
  for (final ch in keys.split('')) {
    c.inputKey(ch);
  }
}

void main() {
  test('first launch seeds default presets', () async {
    final c = await newController();
    expect(c.presets.length, PresetItem.defaults.length);
    expect(c.cart, isEmpty);
  });

  test('typing price then weight calculates instantly', () async {
    final c = await newController();
    typeKeys(c, '35');
    c.setActiveField(InputField.weight);
    typeKeys(c, '1.5');
    expect(c.lineTotalSatang, 5250);
    expect(c.formulaText, '1.5 กก. × 35 บาท = 52.50 บาท');
  });

  test('unit switch keeps the physical weight', () async {
    final c = await newController();
    c.setActiveField(InputField.weight);
    typeKeys(c, '1.5');
    c.setUnit(WeightUnit.gram);
    expect(c.weightBuffer, '1500');
    c.setUnit(WeightUnit.kheed);
    expect(c.weightBuffer, '15');
  });

  test('preset -> add to bill -> complete sale', () async {
    final c = await newController();
    c.applyPreset(c.presets.first); // แตงโม 35
    expect(c.activeField, InputField.weight);
    typeKeys(c, '2');
    final item = c.addToCart();
    expect(item, isNotNull);
    expect(item!.name, 'แตงโม');
    expect(c.cartTotalSatang, 7000);
    expect(c.weightBuffer, isEmpty, reason: 'weight resets for the next item');
    expect(c.priceBuffer, '35', reason: 'price stays for repeat items');

    c.increment(1); // +1 kg
    c.addToCart();
    expect(c.cart.length, 2);
    expect(c.amountDueSatang, 10500);

    c.completeSale();
    expect(c.cart, isEmpty);
    expect(c.priceBuffer, isEmpty);
  });

  test('incomplete line cannot be added', () async {
    final c = await newController();
    typeKeys(c, '35');
    expect(c.addToCart(), isNull);
  });

  test('budget mode with zero price is guarded', () async {
    final c = await newController();
    c.setMode(CalcMode.byBudget);
    c.setActiveField(InputField.budget);
    typeKeys(c, '50');
    expect(c.budgetWeight, isNull);
    expect(c.lineTotalSatang, 0);
    expect(c.addToCart(), isNull);

    c.setActiveField(InputField.price);
    typeKeys(c, '120');
    expect(c.budgetWeight, closeTo(0.41667, 1e-4));
    final item = c.addToCart();
    expect(item!.totalSatang, 5000);
    expect(item.weight, 0.417);
  });

  test('preset CRUD persists', () async {
    final c = await newController();
    c.savePreset(name: '  มะม่วง  ', pricePerKg: 45.5);
    expect(c.presets.last.name, 'มะม่วง');

    final id = c.presets.last.id;
    c.savePreset(id: id, name: 'มะม่วงน้ำดอกไม้', pricePerKg: 60);
    expect(c.presets.last.pricePerKg, 60);

    c.savePreset(name: '', pricePerKg: 10); // invalid, ignored
    c.savePreset(name: 'x', pricePerKg: -5); // invalid, ignored
    final count = c.presets.length;

    c.deletePreset(id);
    expect(c.presets.length, count - 1);

    // Reload from storage.
    final store = await LocalStore.open();
    expect(store.loadPresets().length, count - 1);
  });

  test('corrupt storage does not crash', () async {
    final c = await newController({'presets_v1': '{not json', 'cart_v1': '[{"id":1}]'});
    expect(c.presets, isEmpty);
    expect(c.cart, isEmpty);
  });
}
