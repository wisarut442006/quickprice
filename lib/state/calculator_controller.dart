import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/local_store.dart';
import '../logic/formula.dart';
import '../logic/numeric_input.dart';
import '../logic/price_calculator.dart';
import '../models/cart_item.dart';
import '../models/preset_item.dart';
import '../models/weight_unit.dart';

/// How the line is calculated.
enum CalcMode {
  /// Weight × price per kg = amount (default).
  byWeight,

  /// Amount ÷ price per kg = weight to scoop ("ขอหมู 50 บาท").
  byBudget,
}

/// Which display field the numpad is currently typing into.
enum InputField { price, weight, budget }

/// Single source of truth for the calculator screen.
///
/// A plain [ChangeNotifier]: widgets rebuild through `ListenableBuilder`,
/// so the app needs no state-management package. Every mutation that
/// should survive a restart (presets, open bill, unit) is written to
/// [LocalStore] immediately (fire-and-forget; reads are synchronous).
class CalculatorController extends ChangeNotifier {
  CalculatorController(this._store);

  final LocalStore _store;

  CalcMode _mode = CalcMode.byWeight;
  InputField _activeField = InputField.price;
  WeightUnit _unit = WeightUnit.kilogram;

  String _priceBuffer = '';
  String _weightBuffer = '';
  String _budgetBuffer = '';

  String? _selectedPresetId;
  String _itemName = '';

  List<PresetItem> _presets = const [];
  List<CartItem> _cart = const [];
  int _idSeq = 0;

  /// Loads persisted data. Call once before the first frame.
  void load() {
    _presets = List.unmodifiable(_store.loadPresets());
    _cart = List.unmodifiable(_store.loadCart());
    _unit = _store.loadUnit();
  }

  // ---------------------------------------------------------------------------
  // Read-only state
  // ---------------------------------------------------------------------------

  CalcMode get mode => _mode;
  InputField get activeField => _activeField;
  WeightUnit get unit => _unit;
  String get priceBuffer => _priceBuffer;
  String get weightBuffer => _weightBuffer;
  String get budgetBuffer => _budgetBuffer;
  String? get selectedPresetId => _selectedPresetId;
  String get itemName => _itemName;
  List<PresetItem> get presets => _presets;
  List<CartItem> get cart => _cart;

  double get priceValue => NumericInput.parse(_priceBuffer);
  double get weightValue => NumericInput.parse(_weightBuffer);
  double get budgetValue => NumericInput.parse(_budgetBuffer);

  /// Weight the customer gets in budget mode, in the selected unit,
  /// or `null` while the price is zero (division guard).
  double? get budgetWeight => PriceCalculator.weightForBudget(
        budgetBaht: budgetValue,
        pricePerKg: priceValue,
        unit: _unit,
      );

  /// Total of the line currently on the display, in satang.
  int get lineTotalSatang => switch (_mode) {
        CalcMode.byWeight => PriceCalculator.lineTotalSatang(
            pricePerKg: priceValue,
            weight: weightValue,
            unit: _unit,
          ),
        CalcMode.byBudget => budgetWeight == null ? 0 : PriceCalculator.toSatang(budgetValue),
      };

  String get formulaText => switch (_mode) {
        CalcMode.byWeight => Formula.byWeight(
            pricePerKg: priceValue,
            weight: weightValue,
            unit: _unit,
            totalSatang: lineTotalSatang,
          ),
        CalcMode.byBudget => Formula.byBudget(
            pricePerKg: priceValue,
            budget: budgetValue,
            unit: _unit,
            weight: budgetWeight,
          ),
      };

  int get cartTotalSatang => _cart.fold(0, (sum, item) => sum + item.totalSatang);

  /// What the customer must pay: the open bill when it has items,
  /// otherwise the single line on the display.
  int get amountDueSatang => _cart.isNotEmpty ? cartTotalSatang : lineTotalSatang;

  /// Values for the two "+N" numpad keys, depending on the active field.
  List<double> get incrementsForActive => switch (_activeField) {
        InputField.price => const <double>[5, 10],
        InputField.weight => _unit.increments,
        InputField.budget => const <double>[10, 20],
      };

  InputField get _secondaryField =>
      _mode == CalcMode.byWeight ? InputField.weight : InputField.budget;

  // ---------------------------------------------------------------------------
  // Numpad input
  // ---------------------------------------------------------------------------

  /// Digit, `00` or `.` key.
  void inputKey(String key) =>
      _editActive((buffer, decimals) => NumericInput.append(buffer, key, maxDecimals: decimals));

  void backspace() => _editActive((buffer, _) => NumericInput.backspace(buffer));

  void clearActive() => _editActive((buffer, _) => '');

  void increment(double step) =>
      _editActive((buffer, decimals) => NumericInput.increment(buffer, step, maxDecimals: decimals));

  /// Clears every field and the selected preset (long-press on C).
  void clearAll() {
    _priceBuffer = '';
    _weightBuffer = '';
    _budgetBuffer = '';
    _detachPreset();
    _activeField = InputField.price;
    notifyListeners();
  }

  void setActiveField(InputField field) {
    if (field != InputField.price && field != _secondaryField) return;
    if (field == _activeField) return;
    _activeField = field;
    notifyListeners();
  }

  void setMode(CalcMode mode) {
    if (mode == _mode) return;
    _mode = mode;
    if (_activeField != InputField.price) _activeField = _secondaryField;
    notifyListeners();
  }

  /// Switches unit and converts any typed weight so the physical
  /// quantity stays the same (1.5 กก. -> 1500 กรัม -> 15 ขีด).
  void setUnit(WeightUnit unit) {
    if (unit == _unit) return;
    if (_weightBuffer.isNotEmpty) {
      final kilograms = _unit.toKilograms(weightValue);
      _weightBuffer = NumericInput.fromValue(unit.fromKilograms(kilograms), maxDecimals: unit.maxDecimals);
    }
    _unit = unit;
    unawaited(_store.saveUnit(unit));
    notifyListeners();
  }

  int _decimalsFor(InputField field) => switch (field) {
        InputField.price => 2,
        InputField.weight => _unit.maxDecimals,
        InputField.budget => 2,
      };

  String _bufferOf(InputField field) => switch (field) {
        InputField.price => _priceBuffer,
        InputField.weight => _weightBuffer,
        InputField.budget => _budgetBuffer,
      };

  void _setBuffer(InputField field, String value) {
    switch (field) {
      case InputField.price:
        _priceBuffer = value;
      case InputField.weight:
        _weightBuffer = value;
      case InputField.budget:
        _budgetBuffer = value;
    }
  }

  void _editActive(String Function(String buffer, int maxDecimals) edit) {
    final field = _activeField;
    final before = _bufferOf(field);
    final after = edit(before, _decimalsFor(field));
    if (after == before) return;
    _setBuffer(field, after);
    // A hand-edited price no longer belongs to the selected preset.
    if (field == InputField.price) _detachPreset();
    notifyListeners();
  }

  void _detachPreset() {
    _selectedPresetId = null;
    _itemName = '';
  }

  // ---------------------------------------------------------------------------
  // Bill (cart)
  // ---------------------------------------------------------------------------

  /// Adds the displayed line to the bill. Returns the new item, or `null`
  /// if the line is incomplete (missing price / weight / amount).
  /// The price and preset stay selected so the same good can be weighed again.
  CartItem? addToCart() {
    final price = priceValue;
    final total = lineTotalSatang;
    if (price <= 0 || total <= 0) return null;

    final double weight;
    if (_mode == CalcMode.byWeight) {
      weight = weightValue;
    } else {
      final w = budgetWeight;
      if (w == null) return null;
      weight = NumericInput.parse(NumericInput.fromValue(w, maxDecimals: _unit.maxDecimals));
    }
    if (weight <= 0) return null;

    final item = CartItem(
      id: _newId('c'),
      name: _itemName,
      pricePerKg: price,
      weight: weight,
      unit: _unit,
      totalSatang: total,
    );
    _cart = List.unmodifiable([..._cart, item]);
    unawaited(_store.saveCart(_cart));

    _weightBuffer = '';
    _budgetBuffer = '';
    _activeField = _secondaryField;
    notifyListeners();
    return item;
  }

  void removeCartItem(String id) {
    final next = _cart.where((item) => item.id != id).toList();
    if (next.length == _cart.length) return;
    _cart = List.unmodifiable(next);
    unawaited(_store.saveCart(_cart));
    notifyListeners();
  }

  void clearCart() {
    if (_cart.isEmpty) return;
    _cart = const [];
    unawaited(_store.saveCart(_cart));
    notifyListeners();
  }

  /// Payment finished: empty the bill and the display for the next customer.
  void completeSale() {
    _cart = const [];
    unawaited(_store.saveCart(_cart));
    clearAll(); // notifies
  }

  // ---------------------------------------------------------------------------
  // Quick preset goods
  // ---------------------------------------------------------------------------

  /// Loads a preset's price and moves the cursor to weight / amount.
  void applyPreset(PresetItem preset) {
    _priceBuffer = NumericInput.fromValue(preset.pricePerKg, maxDecimals: 2);
    _selectedPresetId = preset.id;
    _itemName = preset.name;
    _activeField = _secondaryField;
    notifyListeners();
  }

  /// Creates a preset when [id] is null, otherwise updates it.
  /// Input must already be validated with [PresetItem.validateName] /
  /// [PresetItem.validatePrice]; invalid input is ignored defensively.
  void savePreset({String? id, required String name, required double pricePerKg}) {
    if (PresetItem.validateName(name) != null || PresetItem.validatePrice(pricePerKg) != null) return;
    final cleanName = name.trim();

    if (id == null) {
      _presets = List.unmodifiable([
        ..._presets,
        PresetItem(id: _newId('p'), name: cleanName, pricePerKg: pricePerKg),
      ]);
    } else {
      _presets = List.unmodifiable([
        for (final p in _presets) p.id == id ? p.copyWith(name: cleanName, pricePerKg: pricePerKg) : p,
      ]);
      // Keep the display in sync if the edited preset is the active one.
      if (_selectedPresetId == id) {
        _itemName = cleanName;
        _priceBuffer = NumericInput.fromValue(pricePerKg, maxDecimals: 2);
      }
    }
    unawaited(_store.savePresets(_presets));
    notifyListeners();
  }

  void deletePreset(String id) {
    _presets = List.unmodifiable(_presets.where((p) => p.id != id));
    if (_selectedPresetId == id) _detachPreset();
    unawaited(_store.savePresets(_presets));
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Data reset
  // ---------------------------------------------------------------------------

  /// Erases all locally stored data and restores factory defaults.
  Future<void> resetAllData() async {
    await _store.clearAll();
    _presets = List.unmodifiable(PresetItem.defaults);
    _cart = const [];
    _unit = WeightUnit.kilogram;
    _mode = CalcMode.byWeight;
    clearAll(); // notifies
  }

  String _newId(String prefix) => '$prefix${DateTime.now().microsecondsSinceEpoch}_${_idSeq++}';
}
