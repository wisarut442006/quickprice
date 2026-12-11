import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/preset_item.dart';
import '../models/weight_unit.dart';

/// Offline-first persistence on top of `shared_preferences`.
///
/// Everything is stored on the device only; nothing ever leaves it.
/// Keys are versioned (`_v1`) so a future schema change can migrate data.
class LocalStore {
  LocalStore(this._prefs);

  static Future<LocalStore> open() async => LocalStore(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;

  static const String _kPresets = 'presets_v1';
  static const String _kCart = 'cart_v1';
  static const String _kUnit = 'weight_unit_v1';

  /// Saved presets, or the built-in defaults on first launch.
  List<PresetItem> loadPresets() {
    final raw = _prefs.getString(_kPresets);
    if (raw == null) return List.of(PresetItem.defaults);
    return _decodeList(raw, PresetItem.tryFromJson);
  }

  Future<void> savePresets(List<PresetItem> presets) =>
      _prefs.setString(_kPresets, jsonEncode([for (final p in presets) p.toJson()]));

  /// The open bill survives the app being killed mid-sale.
  List<CartItem> loadCart() {
    final raw = _prefs.getString(_kCart);
    if (raw == null) return [];
    return _decodeList(raw, CartItem.tryFromJson);
  }

  Future<void> saveCart(List<CartItem> cart) =>
      _prefs.setString(_kCart, jsonEncode([for (final c in cart) c.toJson()]));

  WeightUnit loadUnit() => WeightUnit.fromName(_prefs.getString(_kUnit));

  Future<void> saveUnit(WeightUnit unit) => _prefs.setString(_kUnit, unit.name);

  /// Deletes everything this app has stored (used by "ล้างข้อมูล").
  Future<void> clearAll() async {
    await _prefs.remove(_kPresets);
    await _prefs.remove(_kCart);
    await _prefs.remove(_kUnit);
  }

  /// Decodes a JSON list, silently dropping invalid entries. A completely
  /// corrupt value yields an empty list rather than crashing the app.
  static List<T> _decodeList<T>(String raw, T? Function(Object?) parse) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded.map(parse).whereType<T>().toList();
    } on FormatException {
      return [];
    }
  }
}
