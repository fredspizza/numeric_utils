// Copyright 2025 Brian Erst
// SPDX-License-Identifier: MIT

/// Provides extension methods for numeric types including rounding,
/// formatting, parsing, and validation operations.
///
/// This library extends Dart's numeric types (int, double, BigInt, Rational)
/// with practical utilities for financial calculations, measurements,
/// and general numeric operations requiring precision.
///
/// Key features:
/// - Multiple rounding modes (floor, ceil, truncate, up, halfUp, halfDown, halfEven)
/// - Localized formatting for currency and percentages
/// - Rational parsing with support for fractions and mixed numbers
/// - Range checking and tolerance-based comparisons
/// - Percentage calculations
library;

import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:numeric_utils/constants/numeric_constants.dart';
import 'package:rational/rational.dart';

/// Defines standard rounding modes for numerical rounding
enum RoundingMode {
  /// Rounds towards negative infinity
  ///
  /// Example:
  /// ```dart
  /// Rational.parse("-2.7").rounded(RoundingMode.floor); // -3
  /// Rational.parse("2.7").rounded(RoundingMode.floor);  // 2
  /// ```
  floor,

  /// Rounds towards positive infinity
  ///
  /// Example:
  /// ```dart
  /// Rational.parse("-2.3").rounded(RoundingMode.ceil); // -2
  /// Rational.parse("2.3").rounded(RoundingMode.ceil);  // 3
  /// ```
  ceil,

  /// Rounds towards zero (truncates fractional part)
  ///
  /// Example:
  /// ```dart
  /// Rational.parse("-2.7").rounded(RoundingMode.truncate); // -2
  /// Rational.parse("2.7").rounded(RoundingMode.truncate);  // 2
  /// ```
  truncate,

  /// Rounds away from zero, increasing the magnitude of the number
  ///
  /// - Positive values round up (toward +∞)
  /// - Negative values round down (toward -∞)
  ///
  /// Example:
  /// ```dart
  /// Rational.parse("-2.3").rounded(RoundingMode.up); // -3
  /// Rational.parse("2.3").rounded(RoundingMode.up);  // 3
  /// Rational.parse("-2.9").rounded(RoundingMode.up); // -3
  /// Rational.parse("2.9").rounded(RoundingMode.up);  // 3
  /// ```
  up,

  /// Rounds to the nearest integer using half-up rounding
  ///
  /// - If the fractional part is `>= 0.5`, rounds up
  /// - Otherwise, rounds down
  ///
  /// Example:
  /// ```dart
  /// Rational.parse("2.5").rounded(RoundingMode.halfUp);  // 3
  /// Rational.parse("2.4").rounded(RoundingMode.halfUp);  // 2
  /// Rational.parse("-2.5").rounded(RoundingMode.halfUp); // -3
  /// ```
  halfUp,

  /// Rounds to the nearest integer using half-down rounding
  ///
  /// - If the fractional part is `> 0.5`, rounds up
  /// - Otherwise, rounds down
  ///
  /// Example:
  /// ```dart
  /// Rational.parse("2.5").rounded(RoundingMode.halfDown);  // 2
  /// Rational.parse("2.6").rounded(RoundingMode.halfDown);  // 3
  /// Rational.parse("-2.5").rounded(RoundingMode.halfDown); // -2
  /// ```
  halfDown,

  /// Rounds to the nearest even integer in case of a tie
  ///
  /// Example:
  /// ```dart
  /// Rational.parse("2.5").rounded(RoundingMode.halfEven);  // 2
  /// Rational.parse("3.5").rounded(RoundingMode.halfEven);  // 4
  /// Rational.parse("-2.5").rounded(RoundingMode.halfEven); // -2
  /// Rational.parse("-3.5").rounded(RoundingMode.halfEven); // -4
  /// ```
  halfEven,
}

/// An extension on `Rational` to provide rounding functionality
extension RationalRoundingExtension on Rational {
  /// Rounds the `Rational` value according to the specified [mode]
  ///
  /// Uses the specified [mode] for rounding (default is `halfUp`)
  ///
  /// The rounding behavior varies based on the mode:
  /// - `floor`:    Rounds down to the nearest lower integer
  /// - `ceil`:     Rounds up to the nearest higher integer
  /// - `truncate`: Rounds towards zero, removing the fractional part
  /// - `up`:       Rounds away from zero, increasing the magnitude of the number
  /// - `halfUp`:   Rounds to the nearest integer, rounding up if exactly halfway
  /// - `halfDown`: Rounds to the nearest integer, rounding down if exactly halfway
  /// - `halfEven`: Rounds to the nearest integer; if exactly halfway, rounds to the nearest even integer
  ///
  /// Example:
  /// ```dart
  /// print(Rational.parse("7.51").rounded(RoundingMode.floor));     // 7.51 --> 7
  /// print(Rational.parse("7.01").rounded(RoundingMode.ceil));      // 7.01 --> 8
  /// print(Rational.parse("7.99").rounded(RoundingMode.truncate));  // 7.99 --> 7
  /// print(Rational.parse("-7.99").rounded(RoundingMode.truncate)); // -7.99 --> -7
  /// print(Rational.parse("7.01").rounded(RoundingMode.up));        // 7.01 --> 8
  /// print(Rational.parse("-7.01").rounded(RoundingMode.up));       // -7.01 --> -8
  /// print(Rational.parse("7.5").rounded(RoundingMode.halfUp));     // 7.5  --> 8
  /// print(Rational.parse("7.5").rounded(RoundingMode.halfDown));   // 7.5  --> 7
  /// print(Rational.parse("7.5").rounded(RoundingMode.halfEven));   // 7.5  --> 8 (rounds up to even)
  /// print(Rational.parse("8.5").rounded(RoundingMode.halfEven));   // 8.5  --> 8 (rounds down to even)
  /// ```
  Rational rounded([RoundingMode mode = RoundingMode.halfUp]) {
    final BigInt wholeNumber = truncate(); // Extract integer part
    final Rational fraction =
        this - Rational(wholeNumber); // Extract fractional part

    // If it's already an integer, return as is
    if (fraction == Rational.zero) {
      return this;
    }

    switch (mode) {
      case RoundingMode.floor:
        return fraction < Rational.zero
            ? Rational(wholeNumber - BigInt.one)
            : Rational(wholeNumber);

      case RoundingMode.ceil:
        return fraction > Rational.zero
            ? Rational(wholeNumber + BigInt.one)
            : Rational(wholeNumber);

      case RoundingMode.truncate:
        return Rational(wholeNumber);

      case RoundingMode.up:
        // Round up for positive numbers, down for negative
        return fraction > Rational.zero
            ? Rational(wholeNumber + BigInt.one)
            : Rational(wholeNumber - BigInt.one);

      case RoundingMode.halfUp:
        return _roundedHalf(wholeNumber, fraction, roundUp: true);

      case RoundingMode.halfDown:
        return _roundedHalf(wholeNumber, fraction, roundUp: false);

      case RoundingMode.halfEven:
        return _roundedHalfEven(wholeNumber, fraction);
    }
  }

  /// Handles half-up and half-down rounding modes
  Rational _roundedHalf(BigInt wholeNumber, Rational fraction,
      {required bool roundUp}) {
    final BigInt doubleNumerator = fraction.numerator * BigInt.two;
    final BigInt denominator = fraction.denominator;

    // Only round up if fraction is strictly greater than 0.5 OR if using halfUp
    if (doubleNumerator.abs() > denominator ||
        (roundUp && doubleNumerator.abs() == denominator)) {
      return Rational(
          wholeNumber + (fraction > Rational.zero ? BigInt.one : -BigInt.one));
    } else {
      return Rational(wholeNumber);
    }
  }

  /// Handles half-even rounding mode
  Rational _roundedHalfEven(BigInt wholeNumber, Rational fraction) {
    final BigInt doubleNumerator = fraction.numerator * BigInt.two;
    final BigInt denominator = fraction.denominator;

    if (doubleNumerator.abs() < denominator) {
      return Rational(wholeNumber); // Round down
    }

    if (doubleNumerator.abs() > denominator) {
      return Rational(wholeNumber +
          (fraction > Rational.zero ? BigInt.one : -BigInt.one)); // Round up
    }

    // If exactly halfway, round to the nearest even number
    return (wholeNumber.isEven)
        ? Rational(wholeNumber)
        : Rational(wholeNumber +
            (fraction > Rational.zero ? BigInt.one : -BigInt.one));
  }

  /// Rounds the `Rational` value to the nearest multiple of [minIncrement]
  ///
  /// Uses the specified [mode] for rounding (default is `halfUp`)
  ///
  /// - `floor`:    Rounds down to the nearest multiple of `minIncrement`
  /// - `ceil`:     Rounds up to the nearest multiple of `minIncrement`
  /// - `truncate`: Rounds towards zero to the nearest multiple
  /// - `up`:       Rounds away from zero, increasing the magnitude of the number
  /// - `halfUp`:   Rounds to the nearest multiple, rounding up on ties
  /// - `halfDown`: Rounds to the nearest multiple, rounding down on ties
  /// - `halfEven`: Rounds to the nearest multiple, choosing the even multiple on ties (banker's rounding)
  ///
  /// If [minIncrement] is zero, an [ArgumentError] is thrown
  ///
  /// Example:
  /// ```dart
  /// Rational increment = Rational.fromInt(1, 4);
  ///
  /// print(Rational.parse("7.24").toNearest(increment, mode: RoundingMode.floor));     // 7.24 --> 7.0
  /// print(Rational.parse("7.26").toNearest(increment, mode: RoundingMode.ceil));      // 7.26 --> 7.5
  /// print(Rational.parse("7.76").toNearest(increment, mode: RoundingMode.truncate));  // 7.76 --> 7.75
  /// print(Rational.parse("-7.76").toNearest(increment, mode: RoundingMode.truncate)); // -7.76 --> -7.75
  /// print(Rational.parse("7.26").toNearest(increment, mode: RoundingMode.up));        // 7.26 --> 7.5
  /// print(Rational.parse("-7.26").toNearest(increment, mode: RoundingMode.up));       // -7.26 --> -7.5
  /// print(Rational.parse("7.375").toNearest(increment, mode: RoundingMode.halfUp));   // 7.375 --> 7.5
  /// print(Rational.parse("7.375").toNearest(increment, mode: RoundingMode.halfDown)); // 7.375 --> 7.25
  /// print(Rational.parse("7.50").toNearest(increment, mode: RoundingMode.halfEven));  // 7.50 --> 7.5 (even multiple)
  /// ```
  /// Throws:
  ///   - `ArgumentError`: If [minIncrement] is zero
  Rational toNearest(Rational minIncrement,
      {RoundingMode mode = RoundingMode.halfUp}) {
    if (minIncrement == Rational.zero) {
      throw ArgumentError('minIncrement cannot be zero');
    }

    final Rational scaled = this / minIncrement;
    final Rational rounded = scaled.rounded(mode);
    return rounded * minIncrement;
  }
}

/// An extension on `Rational` to provide some common rounding functionality
extension RationalCommonRoundingExtension on Rational {
  /// Rounds the rational number to the nearest decimal place
  ///
  /// Returns a Rational value rounded to the specified number of decimal places.
  /// For formatted string output, see [RationalFormattingExtension.toDecimalString].
  ///
  /// Parameters:
  ///   - `decimalPlaces`: The number of decimal places to round to
  ///   - `mode`: The rounding mode to apply. Defaults to [RoundingMode.halfUp]
  ///
  /// Returns:
  ///   The rational number rounded to the nearest decimal place (as a Rational)
  ///
  /// See also:
  /// - [toCents] for a common case of 2 decimal places
  /// - [toNearest] for rounding to arbitrary increments
  /// - [toNearestHalf], [toNearestThird], [toNearestQuarter] for common fractions
  Rational toNearestDecimal(int decimalPlaces,
      {RoundingMode mode = RoundingMode.halfUp}) {
    if (decimalPlaces < 0) {
      throw ArgumentError('The number of decimal places must be non-negative.');
    }
    final scale = Rational(BigInt.from(10).pow(decimalPlaces));
    return (this * scale).rounded(mode) / scale;
  }

  /// Rounds the rational number to the nearest cent (two decimal places)
  ///
  /// Parameters:
  ///   - `mode`: The rounding mode to apply. Defaults to [RoundingMode.halfUp]
  ///
  /// Returns:
  ///   The rational number rounded to the nearest cent
  Rational toCents([RoundingMode mode = RoundingMode.halfUp]) {
    return toNearestDecimal(2, mode: mode);
  }

  /// Rounds the rational number to the nearest half
  ///
  /// Parameters:
  ///   - `mode`: The rounding mode to apply. Defaults to [RoundingMode.halfUp]
  ///
  /// Returns:
  ///   The rational number rounded to the nearest half
  Rational toNearestHalf([RoundingMode mode = RoundingMode.halfUp]) {
    return toNearest(RationalConstants.half, mode: mode);
  }

  /// Rounds the rational number to the nearest third
  ///
  /// Parameters:
  ///   - `mode`: The rounding mode to apply. Defaults to [RoundingMode.halfUp]
  ///
  /// Returns:
  ///   The rational number rounded to the nearest third
  Rational toNearestThird([RoundingMode mode = RoundingMode.halfUp]) {
    return toNearest(RationalConstants.third, mode: mode);
  }

  /// Rounds the rational number to the nearest quarter
  ///
  /// Parameters:
  ///   - `mode`: The rounding mode to apply. Defaults to [RoundingMode.halfUp]
  ///
  /// Returns:
  ///   The rounded rational number
  Rational toNearestQuarter([RoundingMode mode = RoundingMode.halfUp]) {
    return toNearest(RationalConstants.quarter, mode: mode);
  }
}

/// Pattern settings needed to localize exact rational digits.
class _NumberPatternDetails {
  const _NumberPatternDetails({
    required this.primaryGroupingSize,
    required this.secondaryGroupingSize,
    required this.decimalSeparatorAlwaysShown,
    required this.scientific,
    required this.explicitExponentSign,
  });

  final int primaryGroupingSize;
  final int secondaryGroupingSize;
  final bool decimalSeparatorAlwaysShown;
  final bool scientific;
  final bool explicitExponentSign;
}

/// Extracts grouping and exponent settings from a number pattern.
_NumberPatternDetails _numberPatternDetails(String pattern) {
  var quoted = false;
  var inNumber = false;
  var inFraction = false;
  var sawDecimalSeparator = false;
  var integerDigitCount = 0;
  var fractionDigitCount = 0;
  var scientific = false;
  var explicitExponentSign = false;
  final groupingPositions = <int>[];

  for (var index = 0; index < pattern.length; index++) {
    final character = pattern[index];
    if (character == "'") {
      if (index + 1 < pattern.length && pattern[index + 1] == "'") {
        index++;
      } else {
        quoted = !quoted;
      }
      continue;
    }
    if (quoted) continue;
    if (character == ';') break;
    if (character == 'E') {
      if (inNumber) {
        scientific = true;
        explicitExponentSign =
            index + 1 < pattern.length && pattern[index + 1] == '+';
        break;
      }
      continue;
    }

    final isDigitPlaceholder =
        character == '#' || character == '0' || character == '@';
    if (!inNumber) {
      if (character == '.') {
        inNumber = true;
        inFraction = true;
        sawDecimalSeparator = true;
        continue;
      }
      if (!isDigitPlaceholder) continue;
      inNumber = true;
    }

    if (isDigitPlaceholder) {
      if (inFraction) {
        fractionDigitCount++;
      } else {
        integerDigitCount++;
      }
    } else if (character == ',' && !inFraction) {
      groupingPositions.add(integerDigitCount);
    } else if (character == '.' && !inFraction) {
      inFraction = true;
      sawDecimalSeparator = true;
    } else {
      break;
    }
  }

  final groupingDistances = groupingPositions
      .map((position) => integerDigitCount - position)
      .toList(growable: false);
  final primaryGroupingSize =
      groupingDistances.isEmpty ? 0 : groupingDistances.last;
  final secondaryGroupingSize = groupingDistances.length < 2
      ? primaryGroupingSize
      : groupingDistances[groupingDistances.length - 2] -
          groupingDistances.last;

  return _NumberPatternDetails(
    primaryGroupingSize: primaryGroupingSize,
    secondaryGroupingSize: secondaryGroupingSize,
    decimalSeparatorAlwaysShown: sawDecimalSeparator &&
        (fractionDigitCount == 0 || integerDigitCount == 0),
    scientific: scientific,
    explicitExponentSign: explicitExponentSign,
  );
}

/// Returns the base-10 exponent of a positive rational without floating point.
int _decimalExponent(Rational value) {
  if (value.numerator == BigInt.zero) return 0;

  final numerator = value.numerator.abs();
  final denominator = value.denominator;
  var exponent = numerator.toString().length - denominator.toString().length;
  if (exponent >= 0) {
    if (numerator < denominator * BigInt.from(10).pow(exponent)) {
      exponent--;
    }
  } else if (numerator * BigInt.from(10).pow(-exponent) < denominator) {
    exponent--;
  }
  return exponent;
}

/// Maps ASCII digits to the locale's contiguous digit sequence.
String _localizeDigits(String digits, NumberFormat numberFormat) {
  final zeroOffset = numberFormat.localeZero - 0x30;
  return String.fromCharCodes(digits.codeUnits.map((codeUnit) =>
      codeUnit >= 0x30 && codeUnit <= 0x39 ? codeUnit + zeroOffset : codeUnit));
}

/// Inserts the pattern's grouping separators into the integer digits.
String _groupIntegerDigits(
  String digits,
  NumberFormat numberFormat,
  _NumberPatternDetails patternDetails,
) {
  final primaryGroupingSize = patternDetails.primaryGroupingSize;
  if (primaryGroupingSize <= 0 || digits.length <= primaryGroupingSize) {
    return digits;
  }

  final groups = <String>[];
  var end = digits.length;
  var groupingSize = primaryGroupingSize;
  while (end > groupingSize) {
    groups.add(digits.substring(end - groupingSize, end));
    end -= groupingSize;
    groupingSize = patternDetails.secondaryGroupingSize;
  }
  groups.add(digits.substring(0, end));
  return groups.reversed.join(numberFormat.symbols.GROUP_SEP);
}

/// Rounds and formats a rational using exact digits and an intl number pattern.
String _formatRationalExactly(
  Rational value,
  NumberFormat numberFormat, {
  required String pattern,
  required int maximumFractionDigits,
  required int minimumFractionDigits,
  bool? negative,
}) {
  final isNegative = negative ?? value.numerator < BigInt.zero;
  final patternDetails = _numberPatternDetails(pattern);
  var magnitude = value.abs();
  var exponentSuffix = '';

  if (patternDetails.scientific) {
    var exponent = _decimalExponent(magnitude);
    if (magnitude.numerator != BigInt.zero) {
      if (numberFormat.maximumIntegerDigits > 1 &&
          numberFormat.maximumIntegerDigits >
              numberFormat.minimumIntegerDigits) {
        while (exponent % numberFormat.maximumIntegerDigits != 0) {
          exponent--;
        }
      } else if (numberFormat.minimumIntegerDigits < 1) {
        exponent++;
      } else {
        exponent -= numberFormat.minimumIntegerDigits - 1;
      }
    }

    final exponentScale = BigInt.from(10).pow(exponent.abs());
    magnitude = exponent >= 0
        ? magnitude / Rational(exponentScale)
        : magnitude * Rational(exponentScale);

    final exponentSign = exponent < 0
        ? numberFormat.symbols.MINUS_SIGN
        : patternDetails.explicitExponentSign
            ? numberFormat.symbols.PLUS_SIGN
            : '';
    final exponentDigits = _localizeDigits(
      exponent
          .abs()
          .toString()
          .padLeft(numberFormat.minimumExponentDigits, '0'),
      numberFormat,
    );
    exponentSuffix =
        '${numberFormat.symbols.EXP_SYMBOL}$exponentSign$exponentDigits';
  }

  final scale = BigInt.from(10).pow(maximumFractionDigits);
  // Caller-selected modes round the signed input first. This matches intl's
  // half-up rounding when a scaled scientific mantissa needs fewer digits.
  final scaled =
      (magnitude * Rational(BigInt.from(numberFormat.multiplier) * scale))
          .rounded(RoundingMode.halfUp)
          .numerator;
  var integerDigits = (scaled ~/ scale).toString();
  var fractionDigits = maximumFractionDigits == 0
      ? ''
      : (scaled % scale).toString().padLeft(maximumFractionDigits, '0');
  while (fractionDigits.length > minimumFractionDigits &&
      fractionDigits.endsWith('0')) {
    fractionDigits = fractionDigits.substring(0, fractionDigits.length - 1);
  }

  if (integerDigits.length < numberFormat.minimumIntegerDigits) {
    integerDigits =
        integerDigits.padLeft(numberFormat.minimumIntegerDigits, '0');
  }
  final fractionIsPresent = fractionDigits.isNotEmpty;
  if (integerDigits == '0' &&
      numberFormat.minimumIntegerDigits == 0 &&
      fractionIsPresent) {
    integerDigits = '';
  }
  if (integerDigits.isEmpty && !fractionIsPresent) integerDigits = '0';

  final groupedInteger = _groupIntegerDigits(
    integerDigits,
    numberFormat,
    patternDetails,
  );
  final localizedInteger = _localizeDigits(groupedInteger, numberFormat);
  final localizedFraction = _localizeDigits(fractionDigits, numberFormat);
  final numberText = StringBuffer(localizedInteger);
  if (fractionIsPresent || patternDetails.decimalSeparatorAlwaysShown) {
    numberText.write(numberFormat.symbols.DECIMAL_SEP);
    numberText.write(localizedFraction);
  }

  final prefix =
      isNegative ? numberFormat.negativePrefix : numberFormat.positivePrefix;
  final suffix =
      isNegative ? numberFormat.negativeSuffix : numberFormat.positiveSuffix;
  return '$prefix$numberText$exponentSuffix$suffix';
}

/// An extension on `Rational` to provide additional formatting functionality
extension RationalFormattingExtension on Rational {
  /// Formats the rational number as a localized decimal string with a specified number of decimal places,
  /// applying the given rounding mode
  ///
  /// Rounds and formats the displayed digits using exact rational arithmetic.
  ///
  /// Example:
  /// ```dart
  /// import 'package:numeric_utils/extensions/numeric_extensions.dart';
  /// import 'package:rational/rational.dart';
  ///
  /// final rational = Rational.fromInt(1, 3);                                   // i.e., Rational.parse('1/3');
  /// print(rational.toDecimalString(3, locale: 'en_US'));                             // Output: 0.333
  /// print(rational.toDecimalString(3, mode: RoundingMode.up, locale: 'fr_FR'));     // Output: 0,334
  ///
  /// final quarter = Rational.fromInt(1, 4);                                    // i.e., Rational.parse('1/4');
  /// print(quarter.toDecimalString(3, locale: 'de_DE'));                              // Output: 0,250
  /// print(quarter.toDecimalString(3, stripTrailingZeros: true, locale: 'de_DE'));   // Output: 0,25
  ///
  /// // Using a custom pattern to show percentage with 2 decimal places
  /// final percentage = Rational.fromInt(75, 100)                               // i.e., Rational.parse('75/100');
  /// print(percentage.toDecimalString(2, pattern: '#.00%', locale: 'en_US'));         // Output: 75.00%
  ///
  /// // Using a custom pattern to show currency
  /// final price = Rational.fromInt(1999, 100)                                  // i.e., Rational.parse('1999/100');
  /// print(price.toDecimalString(2, pattern: '¤#,##0.00', locale: 'en_US'));          // Output: USD19.99
  /// ```
  ///
  /// Parameters:
  ///   - `decimalPlaces`: The number of decimal places to include in the formatted string
  ///   - `mode`: The rounding mode to apply when truncating or rounding the number. Defaults to [RoundingMode.halfUp]
  ///   - `stripTrailingZeros`: If `true`, trailing zeros after the decimal point are removed. Defaults to `false`
  ///   - `locale`: The locale to use for formatting the number. Defaults to the system's default locale
  ///   - `pattern`: Optional custom number pattern to use for formatting. If not provided, uses the locale's decimal pattern
  ///
  /// Returns:
  ///   A localized string representation of the rational number with the specified decimal places and rounding
  ///
  /// Throws:
  ///   - `ArgumentError`: If `decimalPlaces` is negative
  ///   - `FormatException`: If the number cannot be parsed or formatted
  String toDecimalString(
    int decimalPlaces, {
    RoundingMode mode = RoundingMode.halfUp,
    bool stripTrailingZeros = false,
    String? locale,
    String? pattern,
  }) {
    if (decimalPlaces < 0) {
      throw ArgumentError('The number of decimal places must be non-negative.');
    }

    // Scale and round the number
    final scale = BigInt.from(10).pow(decimalPlaces);
    final scaled = (this * Rational(scale)).rounded(mode);
    final result = scaled / Rational(scale);

    try {
      // Create number format based on locale and/or pattern
      final numberFormat = pattern != null
          ? NumberFormat(pattern, locale)
          : NumberFormat.decimalPattern(locale);

      // Configure decimal places
      numberFormat.minimumFractionDigits =
          stripTrailingZeros ? 0 : decimalPlaces;
      numberFormat.maximumFractionDigits = decimalPlaces;

      return _formatRationalExactly(
        result,
        numberFormat,
        pattern: pattern ?? numberFormat.symbols.DECIMAL_PATTERN,
        maximumFractionDigits: decimalPlaces,
        minimumFractionDigits: numberFormat.minimumFractionDigits,
      );
    } on FormatException catch (e) {
      throw FormatException(
          'Failed to format number: ${e.message}', e.source, e.offset);
    }
  }

  /// Formats the rational number as a percentage string, with a specified number of decimal places,
  /// applying the given rounding mode.
  ///
  /// Rounds and formats the displayed digits using exact rational arithmetic.
  ///
  /// Allows formatting percentages where the input is either a ratio value (e.g., 0.33)
  /// or already a value between 0 and 100 (e.g., 33).
  ///
  /// Example (assuming `asRatio` is true - default):
  /// ```dart
  /// import 'package:numeric_utils/numeric_extensions.dart';
  /// import 'package:rational/rational.dart';
  ///
  /// final rationalUnit = Rational.fromInt(1, 3);
  /// print(rationalUnit.toPercentageString(2));                          // Output: 33.33%
  /// print(rationalUnit.toPercentageString(2, mode: RoundingMode.ceil)); // Output: 33.34%
  /// print(rationalUnit.toPercentageString(0));                          // Output: 33%
  /// print(rationalUnit.toPercentageString(2, locale: 'fr_FR'));         // Output: 33,33%
  /// ```
  ///
  /// Example (when `asRatio` is false):
  /// ```dart
  /// final rationalPercentage = Rational.fromInt(66, 2);                           // Represents 33
  /// print(rationalPercentage.toPercentageString(2, asRatio: false));                    // Output: 33%
  /// print(rationalPercentage.toPercentageString(2, asRatio: false, forcePlaces: true)); // Output: 33.00%
  /// ```
  ///
  /// Parameters:
  ///   - `maxDecimals`: The maximum number of decimal places to include in the formatted percentage string
  ///   - `minDecimals`: The minimum number of decimal places to include in the formatted percentage string. Defaults to `0`
  ///   - `mode`: The rounding mode to apply when truncating or rounding the number. Defaults to [RoundingMode.halfUp].
  ///   - `locale`: The locale to use for formatting the number. Defaults to the system's default locale.
  ///   - `asRatio`: A boolean indicating whether the rational number should be treated as a ratio (between 0 and 1) and multiplied by 100 before formatting. Defaults to `true`.
  ///
  /// Returns:
  ///   A localized percentage string representation of the rational number with the specified decimal places and rounding.
  ///
  /// Throws:
  ///   - `ArgumentError`: If `places` is negative.
  String toPercentageString(
    int maxDecimals, {
    int minDecimals = 0,
    RoundingMode mode = RoundingMode.halfUp,
    String? locale,
    bool asRatio = true,
  }) {
    if (maxDecimals < 0 || minDecimals < 0) {
      throw ArgumentError('The number of decimals must be non-negative.');
    }

    if (maxDecimals < minDecimals) {
      throw ArgumentError(
          'maxDecimals must be greater than or equal to minDecimals.');
    }

    Rational valueToFormat = this;
    if (asRatio) {
      valueToFormat *= Rational.fromInt(100);
    }

    final scale = Rational(BigInt.from(10).pow(maxDecimals));
    final scaled = (valueToFormat * scale).rounded(mode);
    final result = scaled / scale;

    final numberFormat = NumberFormat.decimalPattern(locale);
    numberFormat.minimumFractionDigits = minDecimals;
    numberFormat.maximumFractionDigits = maxDecimals;
    final formattedNumber = _formatRationalExactly(
      result,
      numberFormat,
      pattern: numberFormat.symbols.DECIMAL_PATTERN,
      maximumFractionDigits: maxDecimals,
      minimumFractionDigits: minDecimals,
    );
    return '$formattedNumber%';
  }

  /// Formats the rational number as a localized currency string
  ///
  /// Formats currency digits from the exact rational value using locale symbols.
  ///
  /// Example:
  /// ```dart
  /// import 'package:numeric_utils/extensions/numeric_extensions.dart';
  /// import 'package:rational/rational.dart';
  ///
  /// final price = Rational.fromInt(1999, 100);  // i.e., Rational.parse('1999/100');
  /// print(price.toCurrencyString(locale: 'en_US'));   // Output: $19.99
  /// print(price.toCurrencyString(locale: 'fr_FR'));   // Output: 19,99 €
  /// print(price.toCurrencyString(locale: 'ja_JP'));   // Output: ¥1,999
  /// print(price.toCurrencyString(locale: 'en_US', currencyName: 'USD')); // Output: $19.99
  /// ```
  ///
  /// Parameters:
  ///   - `locale`: The locale to use for formatting the currency. Defaults to the system's default locale.
  ///   - `currencyName`: Optional currency name (e.g., 'USD', 'EUR') to use. If not provided, uses the locale's default currency.
  ///   - `decimalDigits`: Optional number of decimal digits. If not provided, uses the locale's default.
  ///
  /// Returns:
  ///   A localized currency string representation of the rational number.
  ///
  /// Throws:
  ///   - `FormatException`: If the number cannot be formatted.
  ///   - `ArgumentError`: If locale is invalid.
  String toCurrencyString({
    String? locale,
    String? currencyName, // Changed from symbol to currencyName
    int? decimalDigits,
  }) {
    try {
      final numberFormat = NumberFormat.simpleCurrency(
        locale: locale,
        name: currencyName, // Using currencyName here
        decimalDigits: decimalDigits,
      );

      return _formatRationalExactly(
        this,
        numberFormat,
        pattern: numberFormat.symbols.CURRENCY_PATTERN,
        maximumFractionDigits: numberFormat.maximumFractionDigits,
        minimumFractionDigits: numberFormat.minimumFractionDigits,
        negative: numerator < BigInt.zero,
      );
    } on FormatException catch (e) {
      throw FormatException(
          'Failed to format currency: ${e.message}', e.source, e.offset);
    } catch (e) {
      throw ArgumentError('Invalid Locale');
    }
  }
}

/// A utility class for parsing strings into [Rational] objects with round-trip support.
/// Unlike [Rational.parse], which only handles integers, decimals, and scientific notation,
/// this class can parse fractions (e.g., "7/4") produced by [Rational.toString], ensuring
/// compatibility with its output format as well as mixed fractions (e.g., "1 3/4").
class RationalParsing {
  // Regex for mixed numbers and simple fractions with flexible whitespace
  // - \s*: Optional whitespace at the start
  // - (-)?\s*: Optional negative sign with optional whitespace after it
  // - (?:(\d+)\s+)?\s*: Optional whole part with optional whitespace around it
  // - (\d+)\s*/\s*(\d+): Fraction part with optional whitespace around the slash
  // - \s*: Optional whitespace at the end
  static final fractionRegex =
      RegExp(r'^\s*(-)?\s*(?:(\d+)\s+)?(\d+)\s*/\s*(\d+)\s*$');

  /// Parses a string into a [Rational] object, supporting fractions, mixed numbers,
  /// integers, decimals, and scientific notation.
  ///
  /// This method extends the functionality of [Rational.parse] by handling fraction
  /// formats produced by [Rational.toString] (e.g., "7/4") as well mixed fractions
  /// (e.g., "1 3/4"). It ignores whitespace and accepts positive and negative:
  /// - Mixed numbers (e.g., "1 3/4", " - 2 1/2 ") with optional whole parts and whitespace
  /// - Simple fractions (e.g., "3/4", " - 5/6 ") with optional whitespace
  /// - Integers, decimals, and scientific notation (e.g., "5", "0.75", "1e-3"), passed to [Rational.parse]
  ///
  /// Example:
  /// ```dart
  /// print(RationalParsing.fromString("1 3/4"));      // Outputs: 7/4
  /// print(RationalParsing.fromString("-2 1/2"));     // Outputs: -5/2
  /// print(RationalParsing.fromString(" 3/4 "));      // Outputs: 3/4
  /// print(RationalParsing.fromString(" - 5/6 "));    // Outputs: -5/6
  /// print(RationalParsing.fromString("5"));          // Outputs: 5
  /// print(RationalParsing.fromString("0.75"));       // Outputs: 3/4
  /// print(RationalParsing.fromString("1e-3"));       // Outputs: 1/1000
  /// ```
  ///
  /// - [value]: The string to parse into a [Rational]
  /// - Returns: A [Rational] object representing the parsed value
  /// - Throws: [FormatException] if the string is not a valid number or fraction format,
  ///          or if the denominator of a fraction is zero
  static Rational fromString(String value) {
    // Case 1: Mixed number or simple fraction (e.g., " 1 3/4 ", " - 3/4 ")
    if (fractionRegex.hasMatch(value)) {
      final match = fractionRegex.firstMatch(value)!;

      // Extract the negative sign (group 1)
      final isNegative = match.group(1) != null;

      // Whole part might be null if there's no whole number (e.g., "3/4")
      final whole = match.group(2);
      final numerator = BigInt.parse(match.group(3)!);
      final denominator = BigInt.parse(match.group(4)!);

      if (denominator == BigInt.zero) {
        throw FormatException('Denominator cannot be zero in fraction: $value');
      }

      // If there's a whole part, convert mixed number to improper fraction
      // Otherwise, use just the fraction part
      final wholePart = denominator * (whole != null ? BigInt.parse(whole) : BigInt.zero);
      final result = Rational(wholePart + numerator, denominator);
      return isNegative ? -result : result;
    }
    // Case 2: Decimal or Integer (e.g., " 0.75 ", " 5 ")
    else {
      try {
        // Rational.parse doesn't handle whitespace, but we do
        return Rational.parse(value.trim());
      } catch (e) {
        throw FormatException('Invalid number format: $value');
      }
    }
  }

  /// Attempts to parse a string into a [Rational] object.
  ///
  /// This method uses [fromString] to parse the input string. If parsing fails,
  /// or if the input string is `null`, it returns `null` instead of
  /// throwing an exception.
  ///
  /// Example:
  /// ```dart
  /// print(RationalParsing.tryFromString("1 3/4"));   // Outputs: 7/4
  /// print(RationalParsing.tryFromString("invalid")); // Outputs: null
  /// print(RationalParsing.tryFromString(null));      // Outputs: null
  /// ```
  ///
  /// - [value]: The string to attempt to parse into a [Rational]. Can be `null`.
  /// - Returns: A [Rational] object if parsing is successful, or `null` if
  ///            parsing fails or the input is `null`.
  static Rational? tryFromString(String? value) {
    if (value == null) {
      return null;
    }
    try {
      return fromString(value);
    } catch (e) {
      return null;
    }
  }
}

/// A codec for encoding and decoding [Rational] values to and from strings.
///
/// This class provides a single, canonical seam for [Rational] ↔ [String]
/// conversions at JSON/SQLite/persistence boundaries. It ensures consistent
/// formatting and centralizes parsing logic.
///
/// Example:
/// ```dart
/// final encoded = RationalCodec.encode(Rational.fromInt(3, 4));  // "3/4"
/// final decoded = RationalCodec.decode("3/4");                    // Rational(3, 4)
/// final safe = RationalCodec.tryDecode("invalid");                // null
/// ```
class RationalCodec {
  /// Encodes a [Rational] to its canonical string representation.
  ///
  /// Uses [Rational.toString] which produces fraction format (e.g., "3/4").
  /// This is the format that should be used for persistence (JSON, SQLite, etc.).
  static String encode(Rational value) => value.toString();

  /// Decodes a string to a [Rational].
  ///
  /// Supports fractions, mixed numbers, integers, decimals, and scientific notation.
  /// See [RationalParsing.fromString] for full format details.
  ///
  /// Throws [FormatException] if the string is not a valid format.
  static Rational decode(String value) => RationalParsing.fromString(value);

  /// Attempts to decode a string to a [Rational].
  ///
  /// Returns `null` if parsing fails or if the input is `null`.
  /// Use this for user input or untrusted data sources.
  static Rational? tryDecode(String? value) =>
      RationalParsing.tryFromString(value);
}

/// Extension on `BigInt` to support division with rounding
extension BigIntRoundedDivisionExtension on BigInt {
  /// Divides `this` by [denominator] and rounds the result using the specified [mode]
  ///
  /// The rounding behavior varies based on the mode:
  /// - `floor`:    Rounds down to the next lower integer
  /// - `ceil`:     Rounds up to the next higher integer
  /// - `truncate`: Rounds towards zero (removes the fractional part)
  /// - `up`:       Rounds away from zero, increasing the magnitude of the quotient
  /// - `halfUp`:   Rounds to the nearest integer, rounding up on ties
  /// - `halfDown`: Rounds to the nearest integer, rounding down on ties
  /// - `halfEven`: Rounds to the nearest integer; if exactly halfway, rounds to the nearest even integer
  ///
  /// Example:
  /// ```dart
  /// print(BigInt.from(11).roundedDiv(BigInt.from(3), RoundingMode.floor));     // 11 / 3  --> 3
  /// print(BigInt.from(10).roundedDiv(BigInt.from(3), RoundingMode.ceil));      // 10 / 3  --> 4
  /// print(BigInt.from(11).roundedDiv(BigInt.from(3), RoundingMode.truncate));  // 11 / 3  --> 3
  /// print(BigInt.from(-10).roundedDiv(BigInt.from(3), RoundingMode.truncate)); // -11 / 3 --> -3
  /// print(BigInt.from(10).roundedDiv(BigInt.from(3), RoundingMode.up));        // 10 / 3  --> 4
  /// print(BigInt.from(-10).roundedDiv(BigInt.from(2), RoundingMode.up));       // -10 / 3 --> -4
  /// print(BigInt.from(7).roundedDiv(BigInt.from(2), RoundingMode.halfUp));     // 7 / 2   --> 4
  /// print(BigInt.from(7).roundedDiv(BigInt.from(2), RoundingMode.halfDown));   // 7 / 2   --> 3
  /// print(BigInt.from(7).roundedDiv(BigInt.from(2), RoundingMode.halfEven));   // 7 / 2   --> 4
  /// print(BigInt.from(5).roundedDiv(BigInt.from(2), RoundingMode.halfEven));   // 5 / 2   --> 2
  /// print(BigInt.from(6).roundedDiv(BigInt.from(2), RoundingMode.halfEven));   // 6 / 2   --> 3
  /// ```
  ///
  /// - [denominator]: The divisor
  /// - [mode]: The rounding mode to apply
  /// - Returns: The rounded quotient as a `BigInt`
  BigInt roundedDiv(BigInt denominator, RoundingMode mode) {
    final Rational value = Rational(this, denominator);
    return value.rounded(mode).toBigInt();
  }
}

/// Extension on `Rational` to convert directly to an `int`
extension RationalToIntExtension on Rational {
  /// Converts this Rational to an `int`.
  ///
  /// By default, truncates toward zero (matching `toBigInt()` behavior).
  /// Optionally accepts a [RoundingMode] to round before converting.
  ///
  /// Example:
  /// ```dart
  /// print(Rational.parse('7.5').toInt());                          // 3
  /// print(Rational.parse('7.5').toInt(RoundingMode.halfUp));       // 8
  /// print(Rational.parse('-7.5').toInt(RoundingMode.floor));       // -8
  /// ```
  int toInt([RoundingMode mode = RoundingMode.truncate]) =>
      rounded(mode).toBigInt().toInt();
}

/// Extension on `Rational` to provide percentage calculation utilities
extension RationalPercentageExtension on Rational {
  /// Calculates what percentage this value represents of the [total]
  ///
  /// Returns the percentage as a ratio (between 0 and 1, or beyond for values exceeding total).
  ///
  /// Example:
  /// ```dart
  /// Rational.parse("25").percentageOf(Rational.parse("100"));  // 1/4 (0.25 or 25%)
  /// Rational.parse("30").percentageOf(Rational.parse("120"));  // 1/4 (0.25 or 25%)
  /// Rational.parse("150").percentageOf(Rational.parse("100")); // 3/2 (1.5 or 150%)
  /// Rational.parse("0").percentageOf(Rational.parse("100"));   // 0
  /// ```
  ///
  /// Parameters:
  /// - [total]: The total value to calculate the percentage against
  ///
  /// Returns:
  /// - A Rational representing the percentage as a ratio (e.g., 0.25 for 25%)
  ///
  /// Throws:
  /// - `ArgumentError`: If [total] is zero (division by zero)
  Rational percentageOf(Rational total) {
    if (total == Rational.zero) {
      throw ArgumentError('Cannot calculate percentage of zero');
    }
    return this / total;
  }

  /// Applies this value as a percentage change to [baseValue]
  ///
  /// Treats this value as a percentage (e.g., 10 for 10%) and applies it
  /// as an increase or decrease to [baseValue].
  ///
  /// Example:
  /// ```dart
  /// // 10% increase on 100 = 110
  /// Rational.parse("10").percentChangeOn(Rational.parse("100"));   // 110
  ///
  /// // 25% increase on 80 = 100
  /// Rational.parse("25").percentChangeOn(Rational.parse("80"));    // 100
  ///
  /// // -20% decrease on 100 = 80
  /// Rational.parse("-20").percentChangeOn(Rational.parse("100"));  // 80
  ///
  /// // 50% increase on 200 = 300
  /// Rational.parse("50").percentChangeOn(Rational.parse("200"));   // 300
  /// ```
  ///
  /// Parameters:
  /// - [baseValue]: The base value to apply the percentage change to
  ///
  /// Returns:
  /// - The result of applying the percentage change to baseValue
  Rational percentChangeOn(Rational baseValue) {
    final multiplier = Rational.one + (this / Rational.fromInt(100));
    return baseValue * multiplier;
  }

  /// Calculates the percentage difference between this value and [other]
  ///
  /// Returns the percentage difference as a ratio, calculated as:
  /// `(this - other) / other`
  ///
  /// Positive values indicate this is greater than other.
  /// Negative values indicate this is less than other.
  ///
  /// Example:
  /// ```dart
  /// // 110 is 10% more than 100
  /// Rational.parse("110").percentDifferenceFrom(Rational.parse("100"));  // 1/10 (0.1 or 10%)
  ///
  /// // 90 is -10% compared to 100
  /// Rational.parse("90").percentDifferenceFrom(Rational.parse("100"));   // -1/10 (-0.1 or -10%)
  ///
  /// // 150 is 50% more than 100
  /// Rational.parse("150").percentDifferenceFrom(Rational.parse("100"));  // 1/2 (0.5 or 50%)
  /// ```
  ///
  /// Parameters:
  /// - [other]: The reference value to compare against
  ///
  /// Returns:
  /// - A Rational representing the percentage difference as a ratio
  ///
  /// Throws:
  /// - `ArgumentError`: If [other] is zero (division by zero)
  Rational percentDifferenceFrom(Rational other) {
    if (other == Rational.zero) {
      throw ArgumentError('Cannot calculate percentage difference from zero');
    }
    return (this - other) / other;
  }
}

/// Extension on `int` to support isMultipleOf
extension IntMultipleOfExtension on int {
  /// Returns true if this int is a multiple of [other]
  ///
  /// Example:
  /// ```dart
  /// 10.isMultipleOf(5); // true
  /// 11.isMultipleOf(5); // false
  /// 0.isMultipleOf(5);  // true (0 is a multiple of any number)
  /// ```
  ///
  /// Throws:
  /// - `ArgumentError`: If [other] is zero
  bool isMultipleOf(int other) {
    if (other == 0) {
      throw ArgumentError('Cannot check if a number is a multiple of zero');
    }
    return this % other == 0;
  }
}

/// Extension on `BigInt` to support isMultipleOf, isInRange
extension BigIntMultipleOfExtension on BigInt {
  /// Returns true if this BigInt is a multiple of [other]
  ///
  /// Example:
  /// ```dart
  /// BigInt.from(10).isMultipleOf(BigInt.from(5)); // true
  /// BigInt.from(11).isMultipleOf(BigInt.from(5)); // false
  /// BigInt.zero.isMultipleOf(BigInt.from(5));     // true (0 is a multiple of any number)
  /// ```
  ///
  /// Throws:
  /// - `ArgumentError`: If [other] is zero
  bool isMultipleOf(BigInt other) {
    if (other == BigInt.zero) {
      throw ArgumentError('Cannot check if a number is a multiple of zero');
    }
    return this % other == BigInt.zero;
  }
}

/// Extension on `double` to support isMultipleOf
extension DoubleMultipleOfExtension on double {
  /// Returns true if this double is a multiple of [other]
  ///
  /// Note: Due to floating-point precision, this may not behave as expected
  /// for all values. Consider using [isCloseTo] for floating-point comparisons.
  ///
  /// Example:
  /// ```dart
  /// 10.0.isMultipleOf(5.0); // true
  /// 11.0.isMultipleOf(5.0); // false
  /// 0.0.isMultipleOf(5.0);  // true (0 is a multiple of any number)
  /// ```
  ///
  /// Throws:
  /// - `ArgumentError`: If [other] is zero
  bool isMultipleOf(double other) {
    if (other == 0) {
      throw ArgumentError('Cannot check if a number is a multiple of zero');
    }
    return (this % other) == 0;
  }
}

/// Extension on `Rational` to support isMultipleOf
extension RationalMultipleOfExtension on Rational {
  /// Returns true if this Rational is a multiple of [other]
  ///
  /// Example:
  /// ```dart
  /// Rational.parse("10").isMultipleOf(Rational.parse("5"));   // true
  /// Rational.parse("11").isMultipleOf(Rational.parse("5"));   // false
  /// Rational.zero.isMultipleOf(Rational.parse("5"));          // true (0 is a multiple of any number)
  /// Rational.parse("3/4").isMultipleOf(Rational.parse("1/4")); // true
  /// ```
  ///
  /// Throws:
  /// - `ArgumentError`: If [other] is zero
  bool isMultipleOf(Rational other) {
    if (other == Rational.zero) {
      throw ArgumentError('Cannot check if a number is a multiple of zero');
    }
    return (this % other) == Rational.zero;
  }
}

/// Extension on `int` to support isInRange
extension IntIsInRangeExtension on int {
  /// Checks if the int value is within the specified range.
  ///
  /// Determines if `this` int is between [min] and [max].
  ///
  /// - If [inclusive] is `true`, the range is inclusive,
  ///   meaning the method returns `true` if the value is equal to [min] or [max].
  /// - If [inclusive] is `false`, the range is exclusive,
  ///   meaning the method returns `true` only if the value is strictly between [min] and [max].
  ///
  /// Parameters:
  /// - [min]: The lower bound of the range.
  /// - [max]: The upper bound of the range.
  /// - [inclusive]: A boolean indicating whether the range is inclusive. Defaults to `true`.
  ///
  /// Returns:
  /// - `true` if the int is within the specified range, according to the [inclusive] flag.
  /// - `false` otherwise.
  bool isInRange(int min, int max, {bool inclusive = true}) {
    assert(min <= max);
    if (inclusive) {
      return this >= min && this <= max;
    } else {
      return this > min && this < max;
    }
  }
}

/// Extension on `BigInt` to support isInRange
extension BigIntIsInRangeExtension on BigInt {
  /// Checks if the BigInt value is within the specified range.
  ///
  /// Determines if `this` BigInt is between [min] and [max].
  ///
  /// - If [inclusive] is `true`, the range is inclusive,
  ///   meaning the method returns `true` if the value is equal to [min] or [max].
  /// - If [inclusive] is `false`, the range is exclusive,
  ///   meaning the method returns `true` only if the value is strictly between [min] and [max].
  ///
  /// Parameters:
  /// - [min]: The lower bound of the range.
  /// - [max]: The upper bound of the range.
  /// - [inclusive]: A boolean indicating whether the range is inclusive. Defaults to `true`.
  ///
  /// Returns:
  /// - `true` if the BigInt is within the specified range, according to the [inclusive] flag.
  /// - `false` otherwise.
  bool isInRange(BigInt min, BigInt max, {bool inclusive = true}) {
    assert(min <= max);
    if (inclusive) {
      return this >= min && this <= max;
    } else {
      return this > min && this < max;
    }
  }
}

/// Extension on `double` to support isInRange
extension DoubleIsInRangeExtension on double {
  /// Checks if the double value is within the specified range.
  ///
  /// Determines if `this` double is between [min] and [max].
  ///
  /// - If [inclusive] is `true`, the range is inclusive,
  ///   meaning the method returns `true` if the value is equal to [min] or [max].
  /// - If [inclusive] is `false`, the range is exclusive,
  ///   meaning the method returns `true` only if the value is strictly between [min] and [max].
  ///
  /// Parameters:
  /// - [min]: The lower bound of the range.
  /// - [max]: The upper bound of the range.
  /// - [inclusive]: A boolean indicating whether the range is inclusive. Defaults to `true`.
  ///
  /// Returns:
  /// - `true` if the double is within the specified range, according to the [inclusive] flag.
  /// - `false` otherwise.
  bool isInRange(double min, double max, {bool inclusive = true}) {
    assert(min <= max);
    if (inclusive) {
      return this >= min && this <= max;
    } else {
      return this > min && this < max;
    }
  }
}

/// Extension on `Rational` to support isInRange
extension RationalIsInRangeExtension on Rational {
  /// Checks if the Rational value is within the specified range.
  ///
  /// Determines if `this` Rational is between [min] and [max].
  ///
  /// - If [inclusive] is `true`, the range is inclusive,
  ///   meaning the method returns `true` if the value is equal to [min] or [max].
  /// - If [inclusive] is `false`, the range is exclusive,
  ///   meaning the method returns `true` only if the value is strictly between [min] and [max].
  ///
  /// Parameters:
  /// - [min]: The lower bound of the range.
  /// - [max]: The upper bound of the range.
  /// - [inclusive]: A boolean indicating whether the range is inclusive. Defaults to `true`.
  ///
  /// Returns:
  /// - `true` if the Rational is within the specified range, according to the [inclusive] flag.
  /// - `false` otherwise.
  bool isInRange(Rational min, Rational max, {bool inclusive = true}) {
    assert(min <= max);
    if (inclusive) {
      return this >= min && this <= max;
    } else {
      return this > min && this < max;
    }
  }
}

/// Extension on `int` to support isWithinTolerance
extension IntToleranceExtension on int {
  /// Checks if this integer is within a fixed [tolerance] of the [target] value.
  ///
  /// Formula: `(this - target).abs() <= tolerance`.
  /// Assumes [tolerance] is a non-negative integer.
  bool isWithinTolerance(int target, int tolerance) {
    assert(tolerance >= 0, 'Tolerance cannot be negative');
    return (this - target).abs() <= tolerance;
  }
}

/// Extension on `BigInt` to support isWithinTolerance
extension BigIntToleranceExtension on BigInt {
  /// Checks if this BigInt is within a fixed [tolerance] of the [target] value.
  ///
  /// Formula: `(this - target).abs() <= tolerance`.
  /// Assumes [tolerance] is a non-negative BigInt.
  bool isWithinTolerance(BigInt target, BigInt tolerance) {
    assert(!tolerance.isNegative, 'Tolerance cannot be negative');
    return (this - target).abs() <= tolerance;
  }
}

/// Extension on `double` to support isWithinTolerance and isCloseTo
extension DoubleToleranceExtension on double {
  /// Checks if this double is within a fixed [tolerance] of the [target] value.
  ///
  /// Formula: `(this - target).abs() <= tolerance`.
  /// Assumes [tolerance] is non-negative.
  bool isWithinTolerance(double target, double tolerance) {
    assert(tolerance >= 0, 'Tolerance cannot be negative');
    return (this - target).abs() <= tolerance;
  }

  /// Checks if this double is close to the [other] double, considering
  /// floating-point inaccuracies.
  ///
  /// Uses the formula recommended for robust floating-point comparison:
  /// `(this - other).abs() <= max(relativeTolerance * max(this.abs(), other.abs()), absoluteTolerance)`
  ///
  /// - [relativeTolerance]: Allowed difference relative to the magnitude of the numbers.
  /// - [absoluteTolerance]: Minimum allowed absolute difference, important for comparisons near zero.
  /// Assumes tolerances are non-negative.
  bool isCloseTo(
    double other, {
    double relativeTolerance = 1e-9, // Default from Python's math.isclose
    double absoluteTolerance =
        1e-12, // Differs from Python's math.isclose (which is 0.0)
  }) {
    assert(relativeTolerance >= 0, 'Relative tolerance cannot be negative');
    assert(absoluteTolerance >= 0, 'Absolute tolerance cannot be negative');
    if (this == other) {
      return true; // Shortcut for identical values, handles infinities
    }
    if ((this - other).isInfinite) {
      return false; // Opposite infinities are not close
    }
    return (this - other).abs() <=
        math.max(relativeTolerance * math.max(abs(), other.abs()),
            absoluteTolerance);
  }
}

/// Extension on `Rational` to support isWithinTolerance and isCloseTo
extension RationalToleranceExtension on Rational {
  /// Checks if this Rational is within a fixed [tolerance] of the [target] value.
  ///
  /// Formula: `(this - target).abs() <= tolerance`.
  /// Assumes [tolerance] is a non-negative Rational.
  bool isWithinTolerance(Rational target, Rational tolerance) {
    assert(tolerance >= Rational.zero, 'Tolerance cannot be negative');
    return (this - target).abs() <= tolerance;
  }

  /// Checks if this Rational is close to [other] within the specified tolerances.
  ///
  /// Uses the same formula as the double version for API consistency:
  /// `(this - other).abs() <= max(relativeTolerance * max(this.abs(), other.abs()), absoluteTolerance)`
  ///
  /// - [relativeTolerance]: Allowed difference relative to the magnitude of the numbers.
  ///   Defaults to [RationalConstants.billionth] (1e-9).
  /// - [absoluteTolerance]: Minimum allowed absolute difference.
  ///   Defaults to [RationalConstants.trillionth] (1e-12).
  /// Assumes tolerances are non-negative.
  ///
  /// Common tolerance values available in [RationalConstants]:
  /// - [RationalConstants.hundredth] (1e-2)
  /// - [RationalConstants.thousandth] (1e-3)
  /// - [RationalConstants.tenThousandth] (1e-4)
  /// - [RationalConstants.hundredThousandth] (1e-5)
  /// - [RationalConstants.millionth] (1e-6)
  /// - [RationalConstants.billionth] (1e-9)
  /// - [RationalConstants.trillionth] (1e-12)
  bool isCloseTo(
    Rational other, {
    Rational? relativeTolerance,
    Rational? absoluteTolerance,
  }) {
    final relTol = relativeTolerance ?? RationalConstants.billionth;
    final absTol = absoluteTolerance ?? RationalConstants.trillionth;
    assert(relTol >= Rational.zero, 'Relative tolerance cannot be negative');
    assert(absTol >= Rational.zero, 'Absolute tolerance cannot be negative');
    if (this == other) return true;
    final diff = (this - other).abs();
    final maxMagnitude = abs() > other.abs() ? abs() : other.abs();
    final relativeThreshold = relTol * maxMagnitude;
    final threshold = relativeThreshold > absTol ? relativeThreshold : absTol;
    return diff <= threshold;
  }
}
