/// Weight units a merchant can type in.
///
/// Unit price is always quoted **per kilogram**; the entered weight is
/// converted to kilograms before multiplying. 1 ขีด = 100 g.
enum WeightUnit {
  kilogram(label: 'กก.', fullLabel: 'กิโลกรัม', gramsPerUnit: 1000, maxDecimals: 3, increments: [0.5, 1]),
  gram(label: 'กรัม', fullLabel: 'กรัม', gramsPerUnit: 1, maxDecimals: 1, increments: [50, 100]),
  kheed(label: 'ขีด', fullLabel: 'ขีด (100 กรัม)', gramsPerUnit: 100, maxDecimals: 2, increments: [0.5, 1]);

  const WeightUnit({
    required this.label,
    required this.fullLabel,
    required this.gramsPerUnit,
    required this.maxDecimals,
    required this.increments,
  });

  /// Short label used in formulas and the unit toggle.
  final String label;

  /// Long label for accessibility / tooltips.
  final String fullLabel;

  /// Grams in one of this unit. Always a non-zero constant, so the
  /// conversions below can never divide by zero.
  final double gramsPerUnit;

  /// Decimal places the numpad accepts for this unit.
  final int maxDecimals;

  /// Values for the two quick "+N" numpad keys when typing a weight.
  final List<double> increments;

  double toKilograms(double value) => value * gramsPerUnit / 1000;

  double fromKilograms(double kilograms) => kilograms * 1000 / gramsPerUnit;

  /// Parses a persisted enum name, falling back to kilograms.
  static WeightUnit fromName(String? name) =>
      WeightUnit.values.firstWhere((u) => u.name == name, orElse: () => WeightUnit.kilogram);
}
