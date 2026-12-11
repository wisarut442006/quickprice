/// Number formatting helpers. Money is handled as integer satang
/// (1 บาท = 100 สตางค์) so totals never accumulate floating-point drift.
abstract final class Fmt {
  /// Formats satang as baht with thousands separators and exactly
  /// two decimals, e.g. `525050` -> `5,250.50`, `-150` -> `-1.50`.
  static String baht(int satang) {
    final negative = satang < 0;
    final abs = satang.abs();
    final whole = abs ~/ 100;
    final fraction = abs % 100;
    return '${negative ? '-' : ''}${_groupInt(whole.toString())}'
        '.${fraction.toString().padLeft(2, '0')}';
  }

  /// Formats a quantity with at most [maxDecimals] decimals, trailing zeros
  /// removed and thousands grouped, e.g. `1.50` -> `1.5`, `1234.567` -> `1,234.57`.
  /// Non-finite values (NaN / infinity) render as `0`.
  static String number(double value, {int maxDecimals = 2}) {
    if (!value.isFinite) return '0';
    final trimmed = trimTrailingZeros(value.abs().toStringAsFixed(maxDecimals));
    final negative = value < 0 && trimmed != '0';
    return '${negative ? '-' : ''}${_groupDecimalString(trimmed)}';
  }

  /// Formats a raw numpad buffer for display while preserving what the
  /// user typed (a trailing `.` or `0`), e.g. `1234.50` -> `1,234.50`.
  static String buffer(String raw) => raw.isEmpty ? '0' : _groupDecimalString(raw);

  /// Price label used on preset pills: whole prices get the Thai `.-`
  /// suffix (`35` -> `35.-`), fractional prices show decimals (`35.5`).
  static String priceTag(double price) =>
      price == price.roundToDouble() ? '${number(price)}.-' : number(price);

  /// Removes insignificant trailing zeros from a fixed-point string:
  /// `1.500` -> `1.5`, `2.000` -> `2`, `120` -> `120`.
  static String trimTrailingZeros(String fixed) {
    if (!fixed.contains('.')) return fixed;
    var s = fixed.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s.isEmpty ? '0' : s;
  }

  static String _groupDecimalString(String s) {
    final dot = s.indexOf('.');
    final intPart = dot < 0 ? s : s.substring(0, dot);
    final rest = dot < 0 ? '' : s.substring(dot);
    return '${_groupInt(intPart)}$rest';
  }

  static String _groupInt(String digits) {
    final out = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
      out.write(digits[i]);
    }
    return out.toString();
  }
}
