import '../core/utils/formatters.dart';

/// Pure helpers that turn custom-numpad key presses into a validated
/// numeric string buffer.
///
/// Working on a string (not a double) preserves exactly what the merchant
/// typed, e.g. `1.` or `1.50`, while the rules below guarantee the buffer
/// is always a valid, non-negative number:
/// * no leading zeros (`0` then `5` -> `5`)
/// * at most one decimal point and at most `maxDecimals` decimals
/// * at most [maxIntegerDigits] integer digits (prevents display overflow)
/// * no minus sign can ever be entered
abstract final class NumericInput {
  static const int maxIntegerDigits = 6;

  /// Exclusive upper bound of any value the numpad can produce.
  static const double maxValue = 1000000;

  /// Appends a key (`0`-`9`, `00` or `.`) to [buffer].
  /// Returns [buffer] unchanged when the key would make it invalid.
  static String append(String buffer, String key, {required int maxDecimals}) {
    if (key == '.') return _appendDot(buffer, maxDecimals);
    var result = buffer;
    for (final unit in key.codeUnits) {
      if (unit < 0x30 || unit > 0x39) return buffer; // not 0-9
      result = _appendDigit(result, String.fromCharCode(unit), maxDecimals);
    }
    return result;
  }

  static String _appendDot(String buffer, int maxDecimals) {
    if (maxDecimals <= 0 || buffer.contains('.')) return buffer;
    return buffer.isEmpty ? '0.' : '$buffer.';
  }

  static String _appendDigit(String buffer, String digit, int maxDecimals) {
    if (buffer == '0') return digit; // replace lone leading zero ("0" + "0" stays "0")
    final dot = buffer.indexOf('.');
    if (dot >= 0) {
      if (buffer.length - dot - 1 >= maxDecimals) return buffer;
    } else if (buffer.length >= maxIntegerDigits) {
      return buffer;
    }
    return '$buffer$digit';
  }

  /// Removes the last typed character.
  static String backspace(String buffer) =>
      buffer.isEmpty ? buffer : buffer.substring(0, buffer.length - 1);

  /// Parses a buffer to a finite, non-negative double (`''`/invalid -> 0).
  static double parse(String buffer) {
    if (buffer.isEmpty) return 0;
    final clean = buffer.endsWith('.') ? buffer.substring(0, buffer.length - 1) : buffer;
    final value = double.tryParse(clean);
    if (value == null || !value.isFinite || value < 0) return 0;
    return value;
  }

  /// Converts a value back into a buffer string rounded to [maxDecimals].
  /// Non-positive / non-finite values give an empty buffer; values at or
  /// above [maxValue] are clamped to the largest allowed integer.
  static String fromValue(double value, {required int maxDecimals}) {
    if (!value.isFinite || value <= 0) return '';
    if (value >= maxValue) return '${maxValue.toInt() - 1}';
    return Fmt.trimTrailingZeros(value.toStringAsFixed(maxDecimals));
  }

  /// Adds [step] (e.g. +0.5 kg) to the buffer. Ignored if the result would
  /// overflow [maxValue].
  static String increment(String buffer, double step, {required int maxDecimals}) {
    final next = parse(buffer) + step;
    if (!next.isFinite || next >= maxValue) return buffer;
    return fromValue(next, maxDecimals: maxDecimals);
  }
}
