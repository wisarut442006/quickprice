import 'package:flutter_test/flutter_test.dart';
import 'package:quickprice/core/utils/formatters.dart';
import 'package:quickprice/logic/numeric_input.dart';

String type(List<String> keys, {int maxDecimals = 2}) {
  var buffer = '';
  for (final k in keys) {
    buffer = NumericInput.append(buffer, k, maxDecimals: maxDecimals);
  }
  return buffer;
}

void main() {
  group('NumericInput.append', () {
    test('basic digits and decimal', () {
      expect(type(['1', '.', '5']), '1.5');
      expect(type(['.', '5']), '0.5');
    });

    test('no leading zeros', () {
      expect(type(['0', '0', '7']), '7');
      expect(type(['00']), '0');
      expect(type(['00', '5']), '5');
    });

    test('only one decimal point', () {
      expect(type(['1', '.', '.', '2']), '1.2');
    });

    test('decimal places are capped', () {
      expect(type(['1', '.', '2', '3', '4']), '1.23');
      expect(type(['1', '.', '2', '3', '4', '5'], maxDecimals: 3), '1.234');
    });

    test('dot ignored when no decimals allowed', () {
      expect(type(['5', '.'], maxDecimals: 0), '5');
    });

    test('integer digits are capped', () {
      expect(type(['9', '9', '9', '9', '9', '9', '9']), '999999');
    });

    test('rejects non-digit keys (no minus sign possible)', () {
      expect(NumericInput.append('12', '-', maxDecimals: 2), '12');
      expect(NumericInput.append('12', 'a', maxDecimals: 2), '12');
    });
  });

  test('backspace', () {
    expect(NumericInput.backspace('1.5'), '1.');
    expect(NumericInput.backspace(''), '');
  });

  test('parse', () {
    expect(NumericInput.parse(''), 0);
    expect(NumericInput.parse('1.'), 1);
    expect(NumericInput.parse('0.25'), 0.25);
    expect(NumericInput.parse('-3'), 0);
  });

  test('increment', () {
    expect(NumericInput.increment('', 0.5, maxDecimals: 3), '0.5');
    expect(NumericInput.increment('1.5', 1, maxDecimals: 3), '2.5');
    expect(NumericInput.increment('999999', 1, maxDecimals: 2), '999999');
  });

  test('fromValue', () {
    expect(NumericInput.fromValue(1500, maxDecimals: 1), '1500');
    expect(NumericInput.fromValue(0.41666, maxDecimals: 3), '0.417');
    expect(NumericInput.fromValue(-1, maxDecimals: 2), '');
    expect(NumericInput.fromValue(double.nan, maxDecimals: 2), '');
  });

  group('Fmt', () {
    test('baht', () {
      expect(Fmt.baht(5250), '52.50');
      expect(Fmt.baht(0), '0.00');
      expect(Fmt.baht(123456789), '1,234,567.89');
      expect(Fmt.baht(-150), '-1.50');
    });

    test('number', () {
      expect(Fmt.number(1.5), '1.5');
      expect(Fmt.number(35), '35');
      expect(Fmt.number(1234.5678), '1,234.57');
      expect(Fmt.number(double.infinity), '0');
    });

    test('priceTag', () {
      expect(Fmt.priceTag(35), '35.-');
      expect(Fmt.priceTag(35.5), '35.5');
    });

    test('buffer keeps what was typed', () {
      expect(Fmt.buffer('1234.50'), '1,234.50');
      expect(Fmt.buffer('1.'), '1.');
      expect(Fmt.buffer(''), '0');
    });
  });
}
