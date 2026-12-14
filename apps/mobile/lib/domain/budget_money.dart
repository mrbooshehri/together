import 'package:intl/intl.dart';

import 'currency_catalog.dart';
import 'planning_budget.dart';

/// Parses a locale-formatted decimal string directly into exact minor units.
/// No floating-point number is used in the monetary path.
int parseMinorUnits(String input, CurrencyMetadata currency, String locale) {
  final symbols = NumberFormat.decimalPattern(locale).symbols;
  var normalized = input.trim().replaceAll(symbols.GROUP_SEP, '');
  normalized = normalized
      .replaceAll('\u00a0', '')
      .replaceAll('\u202f', '')
      .replaceAll(' ', '')
      .replaceAll("'", '');
  if (symbols.DECIMAL_SEP != '.') {
    normalized = normalized.replaceAll(symbols.DECIMAL_SEP, '.');
  }
  final zero = symbols.ZERO_DIGIT.runes.first;
  normalized = String.fromCharCodes(
    normalized.runes.map((rune) {
      if (rune >= zero && rune <= zero + 9) return rune - zero + 48;
      if (rune >= 0x0660 && rune <= 0x0669) return rune - 0x0660 + 48;
      if (rune >= 0x06f0 && rune <= 0x06f9) return rune - 0x06f0 + 48;
      return rune;
    }),
  );
  if (!RegExp(r'^\d+(?:\.\d*)?$').hasMatch(normalized)) {
    throw const FormatException('Enter a valid non-negative amount.');
  }
  final parts = normalized.split('.');
  final fraction = parts.length == 1 ? '' : parts[1];
  if (fraction.length > currency.minorUnits) {
    throw FormatException(
      'This currency allows at most ${currency.minorUnits} decimal places.',
    );
  }
  final scale = BigInt.from(10).pow(currency.minorUnits);
  final whole = BigInt.parse(parts.first);
  final fractional = fraction.isEmpty
      ? BigInt.zero
      : BigInt.parse(fraction.padRight(currency.minorUnits, '0'));
  final minor = whole * scale + fractional;
  if (minor > BigInt.from(maxMinorAmount)) {
    throw const FormatException('Amount is too large.');
  }
  return minor.toInt();
}

/// Formats exact minor units with locale grouping and native locale digits.
String formatMinorUnits(
  int minorUnits,
  CurrencyMetadata currency,
  String locale,
) {
  final format = NumberFormat.decimalPattern(locale);
  final symbols = format.symbols;
  final negative = minorUnits < 0;
  final absolute = BigInt.from(minorUnits).abs();
  final scale = BigInt.from(10).pow(currency.minorUnits);
  final whole = (absolute ~/ scale).toString();
  final remainder = (absolute % scale).toString().padLeft(
    currency.minorUnits,
    '0',
  );
  final primarySize = _primaryGroupSize(symbols.DECIMAL_PATTERN);
  final secondarySize = _secondaryGroupSize(
    symbols.DECIMAL_PATTERN,
    primarySize,
  );
  final grouped = _groupDigits(
    whole,
    primarySize,
    secondarySize,
    symbols.GROUP_SEP,
  );
  final localizedWhole = _localizeDigits(grouped, symbols.ZERO_DIGIT);
  final localizedFraction = _localizeDigits(remainder, symbols.ZERO_DIGIT);
  final number = currency.minorUnits == 0
      ? localizedWhole
      : '$localizedWhole${symbols.DECIMAL_SEP}$localizedFraction';
  final sign = negative ? symbols.MINUS_SIGN : '';
  return '\u2068${currency.symbol}\u00a0$sign$number\u2069';
}

int _primaryGroupSize(String pattern) {
  final integerPattern = pattern.split('.').first;
  final lastSeparator = integerPattern.lastIndexOf(',');
  if (lastSeparator < 0) return 3;
  return integerPattern.substring(lastSeparator + 1).replaceAll(',', '').length;
}

int _secondaryGroupSize(String pattern, int primary) {
  final integerPattern = pattern.split('.').first;
  final last = integerPattern.lastIndexOf(',');
  if (last <= 0) return primary;
  final previous = integerPattern.lastIndexOf(',', last - 1);
  if (previous < 0) return primary;
  return integerPattern.substring(previous + 1, last).length;
}

String _groupDigits(
  String digits,
  int primary,
  int secondary,
  String separator,
) {
  if (digits.length <= primary) return digits;
  final groups = <String>[];
  var end = digits.length;
  var size = primary;
  while (end > 0) {
    final start = (end - size).clamp(0, end);
    groups.add(digits.substring(start, end));
    end = start;
    size = secondary;
  }
  return groups.reversed.join(separator);
}

String _localizeDigits(String input, String zeroDigit) {
  final zero = zeroDigit.runes.first;
  if (zero == 48) return input;
  return String.fromCharCodes(
    input.runes.map(
      (rune) => rune >= 48 && rune <= 57 ? zero + rune - 48 : rune,
    ),
  );
}
