import '../logic/numeric_input.dart';

/// A quick preset good (สินค้าด่วน): a name and a price per kilogram.
class PresetItem {
  const PresetItem({required this.id, required this.name, required this.pricePerKg});

  final String id;
  final String name;
  final double pricePerKg;

  static const int maxNameLength = 24;

  PresetItem copyWith({String? name, double? pricePerKg}) =>
      PresetItem(id: id, name: name ?? this.name, pricePerKg: pricePerKg ?? this.pricePerKg);

  Map<String, Object> toJson() => {'id': id, 'name': name, 'price': pricePerKg};

  /// Defensive decoder: returns `null` for any malformed or invalid entry
  /// instead of throwing, so one corrupt record cannot break app start-up.
  static PresetItem? tryFromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final id = json['id'];
    final name = json['name'];
    final price = json['price'];
    if (id is! String || name is! String || price is! num) return null;
    if (validateName(name) != null || validatePrice(price.toDouble()) != null) return null;
    return PresetItem(id: id, name: name.trim(), pricePerKg: price.toDouble());
  }

  /// Returns a Thai error message, or `null` when [name] is valid.
  static String? validateName(String? name) {
    final n = name?.trim() ?? '';
    if (n.isEmpty) return 'กรุณาใส่ชื่อสินค้า';
    if (n.length > maxNameLength) return 'ชื่อยาวเกิน $maxNameLength ตัวอักษร';
    return null;
  }

  /// Returns a Thai error message, or `null` when [price] is valid.
  /// Rejects zero, negative, NaN/infinite and out-of-range prices.
  static String? validatePrice(double? price) {
    if (price == null || !price.isFinite || price <= 0) return 'ราคาต้องมากกว่า 0';
    if (price >= NumericInput.maxValue) return 'ราคาสูงเกินไป';
    return null;
  }

  /// Seed data shown on first launch. Editable and deletable by the user.
  static const List<PresetItem> defaults = [
    PresetItem(id: 'default-1', name: 'แตงโม', pricePerKg: 35),
    PresetItem(id: 'default-2', name: 'หมูบด', pricePerKg: 120),
    PresetItem(id: 'default-3', name: 'อกไก่', pricePerKg: 85),
    PresetItem(id: 'default-4', name: 'มะนาว', pricePerKg: 60),
    PresetItem(id: 'default-5', name: 'พริกขี้หนู', pricePerKg: 150),
    PresetItem(id: 'default-6', name: 'กุ้งขาว', pricePerKg: 280),
  ];
}
