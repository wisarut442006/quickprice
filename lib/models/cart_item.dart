import 'weight_unit.dart';

/// One line on the current bill (บิล).
class CartItem {
  const CartItem({
    required this.id,
    required this.name,
    required this.pricePerKg,
    required this.weight,
    required this.unit,
    required this.totalSatang,
  });

  final String id;

  /// Preset name, or empty for a manually typed price.
  final String name;
  final double pricePerKg;

  /// Weight expressed in [unit].
  final double weight;
  final WeightUnit unit;

  /// Line total in satang (already rounded to 2 decimals of baht).
  final int totalSatang;

  String get displayName => name.isEmpty ? 'สินค้าทั่วไป' : name;

  Map<String, Object> toJson() => {
        'id': id,
        'name': name,
        'price': pricePerKg,
        'weight': weight,
        'unit': unit.name,
        'total': totalSatang,
      };

  /// Defensive decoder: returns `null` for malformed or nonsensical data.
  static CartItem? tryFromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final id = json['id'];
    final name = json['name'];
    final price = json['price'];
    final weight = json['weight'];
    final unit = json['unit'];
    final total = json['total'];
    if (id is! String || name is! String || price is! num || weight is! num || unit is! String || total is! int) {
      return null;
    }
    if (!price.isFinite || price <= 0 || !weight.isFinite || weight <= 0 || total <= 0) return null;
    return CartItem(
      id: id,
      name: name,
      pricePerKg: price.toDouble(),
      weight: weight.toDouble(),
      unit: WeightUnit.fromName(unit),
      totalSatang: total,
    );
  }
}
