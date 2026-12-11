import 'package:flutter/services.dart';

import '../../logic/numeric_input.dart';

/// Restricts a [TextField] to a non-negative decimal number with at most
/// [maxIntegerDigits] integer digits and [maxDecimals] decimals.
/// A comma typed on some keyboards is converted to a dot.
class DecimalTextInputFormatter extends TextInputFormatter {
  DecimalTextInputFormatter({
    this.maxDecimals = 2,
    this.maxIntegerDigits = NumericInput.maxIntegerDigits,
  }) : _pattern = RegExp('^\\d{0,$maxIntegerDigits}(\\.\\d{0,$maxDecimals})?\$');

  final int maxDecimals;
  final int maxIntegerDigits;
  final RegExp _pattern;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text.replaceAll(',', '.');
    if (_pattern.hasMatch(text)) return newValue.copyWith(text: text);
    return oldValue;
  }
}
