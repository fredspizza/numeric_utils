// Copyright 2025 Brian Erst
// SPDX-License-Identifier: MIT

import 'package:numeric_utils/constants/numeric_constants.dart';
import 'package:test/test.dart';
import 'package:rational/rational.dart';
import 'package:numeric_utils/extensions/numeric_extensions.dart';

void main() {
  group('Rational.rounded()', () {
    test('Floor rounding', () {
      expect(Rational.parse('7.51').rounded(RoundingMode.floor),
          Rational.fromInt(7));
      expect(Rational.parse('-7.51').rounded(RoundingMode.floor),
          Rational.fromInt(-8));
    });

    test('Ceil rounding', () {
      expect(Rational.parse('7.01').rounded(RoundingMode.ceil),
          Rational.fromInt(8));
      expect(Rational.parse('-7.99').rounded(RoundingMode.ceil),
          Rational.fromInt(-7));
    });

    test('Truncate rounding', () {
      expect(Rational.parse('7.99').rounded(RoundingMode.truncate),
          Rational.fromInt(7));
      expect(Rational.parse('-7.99').rounded(RoundingMode.truncate),
          Rational.fromInt(-7));
    });

    test('Up rounding (away from zero)', () {
      expect(
          Rational.parse('7.01').rounded(RoundingMode.up), Rational.fromInt(8));
      expect(Rational.parse('-7.01').rounded(RoundingMode.up),
          Rational.fromInt(-8));
    });

    test('Half-up rounding', () {
      expect(Rational.parse('7.5').rounded(RoundingMode.halfUp),
          Rational.fromInt(8));
      expect(Rational.parse('-7.5').rounded(RoundingMode.halfUp),
          Rational.fromInt(-8));
    });

    test('Half-down rounding', () {
      expect(Rational.parse('7.5').rounded(RoundingMode.halfDown),
          Rational.fromInt(7));
      expect(Rational.parse('-7.5').rounded(RoundingMode.halfDown),
          Rational.fromInt(-7));
    });

    test('Half-even rounding', () {
      expect(Rational.parse('7.5').rounded(RoundingMode.halfEven),
          Rational.fromInt(8));
      expect(Rational.parse('8.5').rounded(RoundingMode.halfEven),
          Rational.fromInt(8));
      expect(Rational.parse('9.5').rounded(RoundingMode.halfEven),
          Rational.fromInt(10));
      expect(Rational.parse('-7.5').rounded(RoundingMode.halfEven),
          Rational.fromInt(-8));
    });

    test('Values just below and above rounding thresholds', () {
      expect(Rational.parse('7.4999999999').rounded(RoundingMode.halfUp),
          Rational.fromInt(7));
      expect(Rational.parse('7.5000000001').rounded(RoundingMode.halfUp),
          Rational.fromInt(8));
      expect(Rational.parse('7.4999999999').rounded(RoundingMode.halfDown),
          Rational.fromInt(7));
      expect(Rational.parse('7.5000000001').rounded(RoundingMode.halfDown),
          Rational.fromInt(8));
    });

    test('Large numbers rounding', () {
      expect(Rational.parse('99999999999.5').rounded(RoundingMode.halfUp),
          Rational.parse('100000000000'));
      expect(Rational.parse('99999999999.5').rounded(RoundingMode.halfDown),
          Rational.parse('99999999999'));
    });

    test('Very small over/under rounding', () {
      expect(Rational.parse('0.499999999999999').rounded(RoundingMode.halfUp),
          Rational.fromInt(0));
      expect(Rational.parse('0.500000000000001').rounded(RoundingMode.halfUp),
          Rational.fromInt(1));
    });

    test('Negative half rounding', () {
      expect(Rational.parse('-0.5').rounded(RoundingMode.halfUp),
          Rational.fromInt(-1));
      expect(Rational.parse('-0.5').rounded(RoundingMode.halfDown),
          Rational.fromInt(0));
      expect(Rational.parse('-1.5').rounded(RoundingMode.halfEven),
          Rational.fromInt(-2));
    });

    test('Rational rounding is immutable', () {
      final original = Rational.parse('7.5');
      final rounded = original.rounded(RoundingMode.halfUp);
      expect(original, Rational.parse('7.5')); // Original should be unchanged
      expect(rounded, Rational.fromInt(8));
    });

    test('Zero rounding', () {
      expect(Rational.zero.rounded(RoundingMode.floor), Rational.zero);
      expect(Rational.zero.rounded(RoundingMode.ceil), Rational.zero);
      expect(Rational.zero.rounded(RoundingMode.truncate), Rational.zero);
      expect(Rational.zero.rounded(RoundingMode.up), Rational.zero);
      expect(Rational.zero.rounded(RoundingMode.halfUp), Rational.zero);
      expect(Rational.zero.rounded(RoundingMode.halfDown), Rational.zero);
      expect(Rational.zero.rounded(RoundingMode.halfEven), Rational.zero);
    });

    test('Near zero rounding', () {
      expect(Rational.parse('0.0000000001').rounded(RoundingMode.halfUp),
          Rational.zero);
      expect(Rational.parse('-0.0000000001').rounded(RoundingMode.halfUp),
          Rational.zero);
    });

    test('Integer values remain unchanged', () {
      expect(Rational.fromInt(5).rounded(RoundingMode.halfUp),
          Rational.fromInt(5));
      expect(Rational.fromInt(-5).rounded(RoundingMode.halfUp),
          Rational.fromInt(-5));
    });

    test('Very large negative numbers rounding', () {
      expect(Rational.parse('-99999999999.5').rounded(RoundingMode.halfUp),
          Rational.parse('-100000000000'));
      expect(Rational.parse('-99999999999.5').rounded(RoundingMode.halfDown),
          Rational.parse('-99999999999'));
    });
  });

  group('Rational.toNearest()', () {
    final Rational increment = Rational.fromInt(1, 4);

    test('Floor rounding', () {
      expect(
          Rational.parse('7.24').toNearest(increment, mode: RoundingMode.floor),
          Rational.parse('7.00'));
    });

    test('Ceil rounding', () {
      expect(
          Rational.parse('7.26').toNearest(increment, mode: RoundingMode.ceil),
          Rational.parse('7.5'));
    });

    test('Truncate rounding', () {
      expect(
          Rational.parse('7.76')
              .toNearest(increment, mode: RoundingMode.truncate),
          Rational.parse('7.75'));
      expect(
          Rational.parse('-7.76')
              .toNearest(increment, mode: RoundingMode.truncate),
          Rational.parse('-7.75'));
    });

    test('Up rounding (away from zero)', () {
      expect(Rational.parse('7.26').toNearest(increment, mode: RoundingMode.up),
          Rational.parse('7.5'));
      expect(
          Rational.parse('-7.26').toNearest(increment, mode: RoundingMode.up),
          Rational.parse('-7.5'));
    });

    test('Half-up rounding', () {
      expect(
          Rational.parse('7.375')
              .toNearest(increment, mode: RoundingMode.halfUp),
          Rational.parse('7.5'));
      expect(
          Rational.parse('-7.375')
              .toNearest(increment, mode: RoundingMode.halfUp),
          Rational.parse('-7.5'));
    });

    test('Half-down rounding', () {
      expect(
          Rational.parse('7.375')
              .toNearest(increment, mode: RoundingMode.halfDown),
          Rational.parse('7.25'));
      expect(
          Rational.parse('-7.375')
              .toNearest(increment, mode: RoundingMode.halfDown),
          Rational.parse('-7.25'));
    });

    test('halfEven rounding', () {
      // Half-even rounds to the nearest even multiple when exactly halfway
      // 7.5 and 8.5 are already exact multiples of 0.5, so they stay unchanged
      expect(
          Rational.parse('7.50')
              .toNearest(Rational.fromInt(1, 2), mode: RoundingMode.halfEven),
          Rational.parse('7.5'));
      expect(
          Rational.parse('8.50')
              .toNearest(Rational.fromInt(1, 2), mode: RoundingMode.halfEven),
          Rational.parse('8.5'));
      // 7.25 / 0.5 = 14.5, rounds to 14 (even), so 14 * 0.5 = 7.0
      expect(
          Rational.parse('7.25')
              .toNearest(Rational.fromInt(1, 2), mode: RoundingMode.halfEven),
          Rational.parse('7.0'));
      // 7.75 / 0.5 = 15.5, rounds to 16 (even), so 16 * 0.5 = 8.0
      expect(
          Rational.parse('7.75')
              .toNearest(Rational.fromInt(1, 2), mode: RoundingMode.halfEven),
          Rational.parse('8.0'));
    });

    test('Exact multiples of minIncrement remain unchanged', () {
      expect(
          Rational.parse('7.25').toNearest(increment, mode: RoundingMode.floor),
          Rational.parse('7.25'));
      expect(
          Rational.parse('7.25').toNearest(increment, mode: RoundingMode.ceil),
          Rational.parse('7.25'));
      expect(
          Rational.parse('7.25')
              .toNearest(increment, mode: RoundingMode.truncate),
          Rational.parse('7.25'));
    });

    test('Values just below and above rounding thresholds', () {
      expect(
          Rational.parse('7.4999999999')
              .toNearest(increment, mode: RoundingMode.halfUp),
          Rational.parse('7.5'));
      expect(
          Rational.parse('7.5000000001')
              .toNearest(increment, mode: RoundingMode.halfUp),
          Rational.parse('7.5'));
    });

    test('Large numbers rounding', () {
      expect(
          Rational.parse('9999999.49')
              .toNearest(increment, mode: RoundingMode.floor),
          Rational.parse('9999999.25'));
      expect(
          Rational.parse('9999999.51')
              .toNearest(increment, mode: RoundingMode.ceil),
          Rational.parse('9999999.75'));
    });

    test('Very small numbers rounding to nearest fraction', () {
      expect(
          Rational.parse('0.00000001')
              .toNearest(increment, mode: RoundingMode.floor),
          Rational.parse('0.00'));
      expect(
          Rational.parse('0.00000001')
              .toNearest(increment, mode: RoundingMode.ceil),
          Rational.parse('0.25'));
    });

    test('toNearest - Zero and small increments', () {
      final Rational tinyIncrement = Rational.parse('0.0000000001');
      expect(Rational.zero.toNearest(tinyIncrement, mode: RoundingMode.halfUp),
          Rational.zero);
      expect(
          Rational.parse('0.00000000005')
              .toNearest(tinyIncrement, mode: RoundingMode.halfUp),
          tinyIncrement); // Or zero, depending on desired rounding
      expect(
          Rational.parse('-0.00000000005')
              .toNearest(tinyIncrement, mode: RoundingMode.halfUp),
          -tinyIncrement); // Or zero
    });

    test('Zero increment throws ArgumentError', () {
      expect(() => Rational.fromInt(5).toNearest(Rational.zero),
          throwsA(isA<ArgumentError>()));
    });

    test('Zero value toNearest', () {
      expect(Rational.zero.toNearest(increment, mode: RoundingMode.halfUp),
          Rational.zero);
    });

    test('Negative increments rounding', () {
      expect(
          Rational.parse('-7.24')
              .toNearest(-increment, mode: RoundingMode.floor),
          Rational.parse('-7.00'));
      expect(
          Rational.parse('-7.26')
              .toNearest(-increment, mode: RoundingMode.ceil),
          Rational.parse('-7.5'));
    });

    test('Large increments rounding', () {
      final Rational largeIncrement = Rational.fromInt(10);
      expect(
          Rational.parse('12')
              .toNearest(largeIncrement, mode: RoundingMode.floor),
          Rational.fromInt(10));
      expect(
          Rational.parse('12')
              .toNearest(largeIncrement, mode: RoundingMode.ceil),
          Rational.fromInt(20));
    });

    test('Exact zero', () {
      expect(Rational.zero.toNearest(increment, mode: RoundingMode.halfUp),
          Rational.zero);
    });
  });

  group('BigInt.roundedDiv()', () {
    test('Floor rounding', () {
      expect(BigInt.from(7).roundedDiv(BigInt.from(2), RoundingMode.floor),
          BigInt.from(3));
      expect(BigInt.from(-7).roundedDiv(BigInt.from(2), RoundingMode.floor),
          BigInt.from(-4));
    });

    test('Ceil rounding', () {
      expect(BigInt.from(7).roundedDiv(BigInt.from(2), RoundingMode.ceil),
          BigInt.from(4));
      expect(BigInt.from(-7).roundedDiv(BigInt.from(2), RoundingMode.ceil),
          BigInt.from(-3));
    });

    test('Truncate rounding', () {
      expect(BigInt.from(7).roundedDiv(BigInt.from(2), RoundingMode.truncate),
          BigInt.from(3));
      expect(BigInt.from(-7).roundedDiv(BigInt.from(2), RoundingMode.truncate),
          BigInt.from(-3));
    });

    test('Up rounding (away from zero)', () {
      expect(BigInt.from(7).roundedDiv(BigInt.from(2), RoundingMode.up),
          BigInt.from(4));
      expect(BigInt.from(-7).roundedDiv(BigInt.from(2), RoundingMode.up),
          BigInt.from(-4));
    });

    test('Half-up rounding', () {
      expect(BigInt.from(7).roundedDiv(BigInt.from(2), RoundingMode.halfUp),
          BigInt.from(4));
      expect(BigInt.from(-7).roundedDiv(BigInt.from(2), RoundingMode.halfUp),
          BigInt.from(-4));
    });

    test('Half-down rounding', () {
      expect(BigInt.from(7).roundedDiv(BigInt.from(2), RoundingMode.halfDown),
          BigInt.from(3));
      expect(BigInt.from(-7).roundedDiv(BigInt.from(2), RoundingMode.halfDown),
          BigInt.from(-3));
    });

    test('Half-even rounding', () {
      expect(BigInt.from(7).roundedDiv(BigInt.from(2), RoundingMode.halfEven),
          BigInt.from(4));
      expect(BigInt.from(5).roundedDiv(BigInt.from(2), RoundingMode.halfEven),
          BigInt.from(2));
      expect(BigInt.from(6).roundedDiv(BigInt.from(2), RoundingMode.halfEven),
          BigInt.from(3));
    });

    test('Large BigInt division rounding', () {
      expect(
          BigInt.parse('1000000000000000000')
              .roundedDiv(BigInt.from(3), RoundingMode.halfUp),
          BigInt.parse('333333333333333333'));
    });

    test('Zero denominator throws exception', () {
      expect(() => BigInt.from(10).roundedDiv(BigInt.zero, RoundingMode.halfUp),
          throwsA(isA<ArgumentError>()));
    });

    test('Zero numerator returns zero', () {
      expect(BigInt.zero.roundedDiv(BigInt.from(5), RoundingMode.halfUp),
          BigInt.zero);
    });

    test('Negative division', () {
      expect(BigInt.from(-7).roundedDiv(BigInt.from(2), RoundingMode.halfUp),
          BigInt.from(-4));
      expect(BigInt.from(7).roundedDiv(BigInt.from(-2), RoundingMode.halfUp),
          BigInt.from(-4));
    });

    test('Exact division remains unchanged', () {
      expect(BigInt.from(10).roundedDiv(BigInt.from(2), RoundingMode.halfUp),
          BigInt.from(5));
      expect(BigInt.from(-10).roundedDiv(BigInt.from(2), RoundingMode.halfUp),
          BigInt.from(-5));
    });
  });

  group('Rational.toInt()', () {
    test('Default truncation toward zero', () {
      expect(Rational.parse('7.9').toInt(), 7);
      expect(Rational.parse('-7.9').toInt(), -7);
      expect(Rational.parse('3.5').toInt(), 3);
      expect(Rational.parse('-3.5').toInt(), -3);
    });

    test('Exact integers', () {
      expect(Rational.fromInt(4).toInt(), 4);
      expect(Rational.fromInt(-4).toInt(), -4);
    });

    test('Zero', () {
      expect(Rational.fromInt(0).toInt(), 0);
    });

    test('Floor rounding', () {
      expect(Rational.parse('3.5').toInt(RoundingMode.floor), 3);
      expect(Rational.parse('-3.5').toInt(RoundingMode.floor), -4);
    });

    test('Ceil rounding', () {
      expect(Rational.parse('3.1').toInt(RoundingMode.ceil), 4);
      expect(Rational.parse('-3.1').toInt(RoundingMode.ceil), -3);
    });

    test('Half-up rounding', () {
      expect(Rational.parse('3.5').toInt(RoundingMode.halfUp), 4);
      expect(Rational.parse('-3.5').toInt(RoundingMode.halfUp), -4);
      expect(Rational.parse('3.4').toInt(RoundingMode.halfUp), 3);
    });

    test('Half-down rounding', () {
      expect(Rational.parse('3.5').toInt(RoundingMode.halfDown), 3);
      expect(Rational.parse('-3.5').toInt(RoundingMode.halfDown), -3);
      expect(Rational.parse('3.6').toInt(RoundingMode.halfDown), 4);
    });

    test('Half-even rounding', () {
      expect(Rational.parse('3.5').toInt(RoundingMode.halfEven), 4);
      expect(Rational.parse('4.5').toInt(RoundingMode.halfEven), 4);
      expect(Rational.parse('5.5').toInt(RoundingMode.halfEven), 6);
    });

    test('Up rounding (away from zero)', () {
      expect(Rational.parse('3.1').toInt(RoundingMode.up), 4);
      expect(Rational.parse('-3.1').toInt(RoundingMode.up), -4);
    });
  });

  group('RationalCommonRoundingExtension', () {
    test('toNearestDecimal', () {
      expect(
          Rational.parse('1.2345').toNearestDecimal(2), Rational.parse('1.23'));
      expect(Rational.parse('1.2345').toNearestDecimal(3),
          Rational.parse('1.235'));
      expect(Rational.parse('1.2345').toNearestDecimal(0), Rational.parse('1'));
      expect(
          Rational.parse('1.2345').toNearestDecimal(2, mode: RoundingMode.ceil),
          Rational.parse('1.24'));
      expect(() => Rational.parse('1.2345').toNearestDecimal(-1),
          throwsA(isA<ArgumentError>()));
    });

    test('toCents', () {
      expect(Rational.parse('1.2345').toCents(), Rational.parse('1.23'));
      expect(Rational.parse('1.235').toCents(), Rational.parse('1.24'));
      expect(Rational.parse('1.2345').toCents(RoundingMode.floor),
          Rational.parse('1.23'));
    });

    test('toNearestHalf', () {
      expect(Rational.parse('1.24').toNearestHalf(), Rational.fromInt(1));
      expect(Rational.parse('1.25').toNearestHalf(), Rational.fromInt(3, 2));
      expect(Rational.parse('1.26').toNearestHalf(), Rational.fromInt(3, 2));
      expect(Rational.parse('1.74').toNearestHalf(), Rational.fromInt(3, 2));
      expect(Rational.parse('1.75').toNearestHalf(), Rational.fromInt(2));
      expect(Rational.parse('1.76').toNearestHalf(), Rational.fromInt(2));
    });

    test('toNearestThird', () {
      expect(Rational.parse('1.32').toNearestThird(), Rational.fromInt(4, 3));
      expect(Rational.parse('1.34').toNearestThird(), Rational.fromInt(4, 3));
      expect(Rational.parse('1.65').toNearestThird(), Rational.fromInt(5, 3));
      expect(Rational.parse('1.67').toNearestThird(), Rational.fromInt(5, 3));
    });

    test('toNearestQuarter', () {
      expect(Rational.parse('1.24').toNearestQuarter(), Rational.fromInt(5, 4));
      expect(Rational.parse('1.26').toNearestQuarter(), Rational.fromInt(5, 4));
      expect(Rational.parse('1.37').toNearestQuarter(), Rational.fromInt(5, 4));
      expect(Rational.parse('1.38').toNearestQuarter(), Rational.fromInt(3, 2));
    });
  });

  group('Rational Parsing', () {
    test('fromString reads fractions longer than an int holds', () {
      // 1/3 written as 40 threes over 10^40, and the same with a whole part.
      final threes = '3' * 40;
      final tenTo40 = '1${'0' * 40}';
      final expected = Rational.parse('0.$threes');
      expect(RationalParsing.fromString('$threes/$tenTo40'), expected);
      expect(RationalParsing.fromString('-2 $threes/$tenTo40'), -(Rational.fromInt(2) + expected));
      // Each part fits an int; the whole times the denominator does not.
      expect(
        RationalParsing.fromString('9000000000 1/9000000000000000000'),
        Rational.parse('9000000000') + Rational.parse('9000000000000000000').inverse,
      );
      for (final value in [expected, -expected, Rational.fromInt(25, 3)]) {
        expect(RationalParsing.fromString(value.toString()), value);
      }
      expect(() => RationalParsing.fromString('$threes/0'), throwsFormatException);
    });

    test('fromString', () {
      expect(RationalParsing.fromString('.123'), Rational.parse('.123'));
      expect(RationalParsing.fromString('0.123'), Rational.parse('0.123'));
      expect(RationalParsing.fromString('12.34'), Rational.parse('12.34'));
      expect(RationalParsing.fromString('12.3e4'), Rational.parse('12.3e4'));
      expect(RationalParsing.fromString('12e+3'), Rational.parse('12e+3'));
      expect(RationalParsing.fromString('12.3e-4'), Rational.parse('12.3e-4'));
      expect(RationalParsing.fromString('2.0'), Rational.fromInt(2));
      expect(RationalParsing.fromString('2'), Rational.fromInt(2));
      expect(RationalParsing.fromString('3/4'), Rational.fromInt(3, 4));
      expect(RationalParsing.fromString(' 3 / 4 '), Rational.fromInt(3, 4));
      expect(RationalParsing.fromString('-3/4'), Rational.fromInt(-3, 4));
      expect(RationalParsing.fromString('7/4'), Rational.fromInt(7, 4));
      expect(RationalParsing.fromString('7/4'), Rational.parse('1.75'));
      expect(RationalParsing.fromString('1 3/4'), Rational.fromInt(7, 4));
      expect(RationalParsing.fromString('-1 3/4'), Rational.fromInt(-7, 4));
      expect(RationalParsing.fromString('- 1 3 / 4 '), Rational.fromInt(-7, 4));
    });

    test('tryFromString - success cases', () {
      // Valid decimal formats
      expect(RationalParsing.tryFromString('.123'), Rational.parse('.123'));
      expect(RationalParsing.tryFromString('0.123'), Rational.parse('0.123'));
      expect(RationalParsing.tryFromString('12.34'), Rational.parse('12.34'));
      expect(RationalParsing.tryFromString('12.3e4'), Rational.parse('12.3e4'));

      // Valid fraction formats
      expect(RationalParsing.tryFromString('3/4'), Rational.fromInt(3, 4));
      expect(RationalParsing.tryFromString(' 3 / 4 '), Rational.fromInt(3, 4));
      expect(RationalParsing.tryFromString('1 3/4'), Rational.fromInt(7, 4));
      expect(RationalParsing.tryFromString('-1 3/4'), Rational.fromInt(-7, 4));
    });

    test('tryFromString - failure cases', () {
      // Invalid formats should return null instead of throwing
      expect(RationalParsing.tryFromString('invalid'), isNull);
      expect(RationalParsing.tryFromString('1/0'), isNull);
      expect(RationalParsing.tryFromString('abc/def'), isNull);
      expect(
          RationalParsing.tryFromString('1 2 3/4'), isNull); // Too many parts
      expect(RationalParsing.tryFromString(''), isNull);
    });

    test('tryFromString - null input', () {
      // Null input should return null
      expect(RationalParsing.tryFromString(null), isNull);
    });
  });

  group('RationalCodec', () {
    test('encode produces canonical format', () {
      expect(RationalCodec.encode(Rational.fromInt(3, 4)), '3/4');
      expect(RationalCodec.encode(Rational.fromInt(7, 4)), '7/4');
      expect(RationalCodec.encode(Rational.fromInt(-5, 2)), '-5/2');
      expect(RationalCodec.encode(Rational.fromInt(2)), '2');
    });

    test('decode parses valid strings', () {
      expect(RationalCodec.decode('3/4'), Rational.fromInt(3, 4));
      expect(RationalCodec.decode('7/4'), Rational.fromInt(7, 4));
      expect(RationalCodec.decode('1 3/4'), Rational.fromInt(7, 4));
      expect(RationalCodec.decode('0.75'), Rational.fromInt(3, 4));
    });

    test('decode throws on invalid input', () {
      expect(() => RationalCodec.decode('invalid'), throwsFormatException);
      expect(() => RationalCodec.decode('1/0'), throwsFormatException);
    });

    test('tryDecode returns null on invalid input', () {
      expect(RationalCodec.tryDecode('invalid'), isNull);
      expect(RationalCodec.tryDecode('1/0'), isNull);
      expect(RationalCodec.tryDecode(null), isNull);
    });

    test('round-trip encode/decode', () {
      final values = [
        Rational.fromInt(3, 4),
        Rational.fromInt(7, 4),
        Rational.fromInt(-5, 2),
        Rational.fromInt(42),
        Rational.parse('0.125'),
      ];
      for (final value in values) {
        expect(RationalCodec.decode(RationalCodec.encode(value)), value);
      }
    });
  });

  group('Rational Formatting Extensions', () {
    test('toDecimalString preserves high precision', () {
      final value = Rational.parse('99.9999999999999999');

      expect(value.toDecimalString(16, locale: 'en'), '99.9999999999999999');
    });

    test('toDecimalString preserves high precision when stripping zeroes', () {
      final value = Rational.parse('99.9999999999999999');

      expect(value.toDecimalString(16, locale: 'en', stripTrailingZeros: true),
          '99.9999999999999999');
    });

    test('toPercentageString preserves high precision', () {
      final ratio = Rational.parse('0.999999999999999999');

      expect(
          ratio.toPercentageString(16, locale: 'en'), '99.9999999999999999%');
    });

    test('toCurrencyString preserves high precision', () {
      final value = Rational.parse('99.9999999999999999');

      expect(
          value.toCurrencyString(
              locale: 'en_US', currencyName: 'USD', decimalDigits: 16),
          '\$99.9999999999999999');
    });

    test('formatting keeps locale grouping and decimal separators', () {
      final value = Rational.parse('1234567.89');

      expect(value.toDecimalString(2, locale: 'en'), '1,234,567.89');
      expect(value.toDecimalString(2, locale: 'de'), '1.234.567,89');
      expect(value.toDecimalString(2, locale: 'fr'), '1\u202F234\u202F567,89');
    });

    test('toDecimalString retains custom number pattern behavior', () {
      expect(
          Rational.parse('0.75')
              .toDecimalString(2, pattern: '#.00%', locale: 'en_US'),
          '75.00%');
      expect(
          Rational.parse('19.99')
              .toDecimalString(2, pattern: '¤#,##0.00', locale: 'en_US'),
          'USD19.99');
      expect(
          Rational.parse('1234567890123456')
              .toDecimalString(2, pattern: '0.00E+00', locale: 'en_US'),
          '1.23E+15');
      expect(
          Rational.parse('12345678')
              .toDecimalString(0, pattern: '#,##,##0', locale: 'en'),
          '1,23,45,678');
      expect(
          Rational.parse('0.000000123').toDecimalString(8,
              pattern: '0.00E0', locale: 'en_US', stripTrailingZeros: true),
          '1.2E-7');
    });

    test('toDecimalString preserves signed rounding in scientific patterns',
        () {
      final value = Rational.parse('-1234.567');

      expect([
        value.toDecimalString(2,
            mode: RoundingMode.floor, pattern: '0.00E0', locale: 'en_US'),
        value.toDecimalString(2,
            mode: RoundingMode.ceil, pattern: '0.00E0', locale: 'en_US'),
      ], [
        '-1.23E3',
        '-1.23E3'
      ]);
    });

    test('toDecimalString detects exponents only in numeric patterns', () {
      final value = Rational.parse('1234.56');

      expect([
        value.toDecimalString(2, pattern: 'EUR #,##0.00', locale: 'en_US'),
        value.toDecimalString(2, pattern: '0.00e', locale: 'en_US'),
      ], [
        'EUR 1,234.56',
        '1234.56e'
      ]);
    });

    test('toDecimalString keeps zero scientific exponent at zero', () {
      expect([
        for (final pattern in ['0.00E0', '00.00E0', '000.00E0'])
          Rational.zero.toDecimalString(2, pattern: pattern, locale: 'en_US'),
      ], [
        '0.00E0',
        '00.00E0',
        '000.00E0'
      ]);
    });

    test('toDecimalString keeps leading decimal separator when stripping zeros',
        () {
      expect(
          Rational.fromInt(2).toDecimalString(3,
              pattern: '.###', locale: 'en_US', stripTrailingZeros: true),
          '2.');
    });

    test('toCurrency', () {
      // Test currencies with decimal coins
      expect(
          Rational.parse('19.99').toCurrencyString(locale: 'en_US'), '\$19.99');
      expect(Rational.parse('19.994').toCurrencyString(locale: 'en_US'),
          '\$19.99');
      expect(Rational.parse('19.99').toCurrencyString(locale: 'fr_FR'),
          '19,99\u00A0€');

      // Yen don't have "cents", so this should round to ¥20
      expect(Rational.parse('19.99').toCurrencyString(locale: 'ja_JP'), '¥20');

      // Test with currencyName (we're explicitly overriding the locale)
      expect(
          Rational.parse('19.99')
              .toCurrencyString(locale: 'ja_JP', currencyName: 'USD'),
          '\$19.99');

      // Test with Kuwaiti Dinar (KWD) - 3 decimal places and right-to-left
      expect(
          Rational.parse('19.999')
              .toCurrencyString(locale: 'ar_KW', decimalDigits: 3),
          '\u200F19.999\u00A0E£');

      // Test with zero value
      expect(Rational.zero.toCurrencyString(locale: 'en_US'), '\$0.00');

      // Test with negative value
      expect(Rational.parse('-19.99').toCurrencyString(locale: 'en_US'),
          '-\$19.99');
      expect(
          () => Rational.parse('19.99').toCurrencyString(locale: 'bad_locale'),
          throwsA(isA<ArgumentError>()));
    });

    test('toPercentage', () {
      expect(Rational.fromInt(1, 3).toPercentageString(2), '33.33%');
      expect(Rational.fromInt(1, 3).toPercentageString(0), '33%');
      expect(
          Rational.fromInt(1, 3).toPercentageString(2, mode: RoundingMode.ceil),
          '33.34%');
      expect(Rational.fromInt(1, 3).toPercentageString(2, locale: 'fr_FR'),
          '33,33%');
      expect(Rational.fromInt(3, 10).toPercentageString(2), '30%');
      expect(Rational.fromInt(3, 10).toPercentageString(2, minDecimals: 2),
          '30.00%');
    });
  });

  group('BigInt MultipleOf Extension', () {
    test('isMultipleOf', () {
      expect(BigInt.from(10).isMultipleOf(BigInt.from(5)), true);
      expect(BigInt.from(11).isMultipleOf(BigInt.from(5)), false);
      expect(BigInt.zero.isMultipleOf(BigInt.from(5)), true);
    });
  });

  group('Int MultipleOf Extension', () {
    test('isMultipleOf', () {
      expect(10.isMultipleOf(5), true);
      expect(11.isMultipleOf(5), false);
      expect(0.isMultipleOf(5), true);
    });
  });

  group('Double MultipleOf Extension', () {
    test('isMultipleOf', () {
      expect(10.0.isMultipleOf(5.0), true);
      expect(11.0.isMultipleOf(5.0), false);
      expect(0.0.isMultipleOf(5.0), true);
    });
  });

  group('Rational MultipleOf Extension', () {
    test('isMultipleOf', () {
      expect(RationalConstants.ten.isMultipleOf(RationalConstants.five), true);
      expect(
          RationalConstants.eleven.isMultipleOf(RationalConstants.five), false);
      expect(Rational.zero.isMultipleOf(RationalConstants.five), true);
      expect(RationalConstants.quarter.isMultipleOf(RationalConstants.quarter),
          true);
      expect(RationalConstants.quarter.isMultipleOf(RationalConstants.eighth),
          true);
      expect(RationalConstants.eighth.isMultipleOf(RationalConstants.quarter),
          false);
      expect(
          Rational.fromInt(4, 8).isMultipleOf(RationalConstants.quarter), true);
      expect(
          Rational.fromInt(3, 8).isMultipleOf(RationalConstants.eighth), true);
      expect(Rational.fromInt(3, 8).isMultipleOf(RationalConstants.sixteenth),
          true);
    });
  });

  group('InRange Extensions', () {
    test('BigInt isInRange', () {
      expect(BigInt.from(5).isInRange(BigInt.from(1), BigInt.from(10)), true);
      expect(
          BigInt.from(5)
              .isInRange(BigInt.from(1), BigInt.from(10), inclusive: false),
          true);
      expect(
          BigInt.from(10)
              .isInRange(BigInt.from(1), BigInt.from(10), inclusive: false),
          false);
      expect(
          BigInt.from(1)
              .isInRange(BigInt.from(1), BigInt.from(10), inclusive: true),
          true);
      expect(
          BigInt.from(10)
              .isInRange(BigInt.from(1), BigInt.from(10), inclusive: true),
          true);
      expect(BigInt.from(0).isInRange(BigInt.from(1), BigInt.from(10)), false);
      expect(BigInt.from(11).isInRange(BigInt.from(1), BigInt.from(10)), false);
    });

    test('Int isInRange', () {
      expect(5.isInRange(1, 10), true);
      expect(5.isInRange(1, 10, inclusive: false), true);
      expect(10.isInRange(1, 10, inclusive: false), false);
      expect(1.isInRange(1, 10, inclusive: true), true);
      expect(10.isInRange(1, 10, inclusive: true), true);
      expect(0.isInRange(1, 10), false);
      expect(11.isInRange(1, 10), false);
    });

    test('Double isInRange', () {
      expect(5.0.isInRange(1.0, 10.0), true);
      expect(5.0.isInRange(1.0, 10.0, inclusive: false), true);
      expect(10.0.isInRange(1.0, 10.0, inclusive: false), false);
      expect(1.0.isInRange(1.0, 10.0, inclusive: true), true);
      expect(10.0.isInRange(1.0, 10.0, inclusive: true), true);
      expect(0.0.isInRange(1.0, 10.0), false);
      expect(11.0.isInRange(1.0, 10.0), false);
    });

    test('Rational isInRange', () {
      expect(
          Rational.fromInt(5)
              .isInRange(Rational.fromInt(1), Rational.fromInt(10)),
          true);
      expect(
          Rational.fromInt(5).isInRange(
              Rational.fromInt(1), Rational.fromInt(10),
              inclusive: false),
          true);
      expect(
          Rational.fromInt(10).isInRange(
              Rational.fromInt(1), Rational.fromInt(10),
              inclusive: false),
          false);
      expect(
          Rational.fromInt(1).isInRange(
              Rational.fromInt(1), Rational.fromInt(10),
              inclusive: true),
          true);
      expect(
          Rational.fromInt(10).isInRange(
              Rational.fromInt(1), Rational.fromInt(10),
              inclusive: true),
          true);
      expect(
          Rational.fromInt(0)
              .isInRange(Rational.fromInt(1), Rational.fromInt(10)),
          false);
      expect(
          Rational.fromInt(11)
              .isInRange(Rational.fromInt(1), Rational.fromInt(10)),
          false);
    });
  });

  group('Tolerance Extensions', () {
    test('BigIntToleranceExtension', () {
      expect(BigInt.from(5).isWithinTolerance(BigInt.from(5), BigInt.from(0)),
          true);
      expect(BigInt.from(5).isWithinTolerance(BigInt.from(5), BigInt.from(1)),
          true);
      expect(BigInt.from(5).isWithinTolerance(BigInt.from(6), BigInt.from(0)),
          false);
      expect(BigInt.from(5).isWithinTolerance(BigInt.from(6), BigInt.from(1)),
          true);
      expect(BigInt.from(5).isWithinTolerance(BigInt.from(10), BigInt.from(5)),
          true);
      expect(BigInt.from(5).isWithinTolerance(BigInt.from(10), BigInt.from(4)),
          false);
      expect(
          () =>
              BigInt.from(5).isWithinTolerance(BigInt.from(6), BigInt.from(-1)),
          throwsA(isA<AssertionError>()));
    });

    test('IntToleranceExtension', () {
      expect(5.isWithinTolerance(5, 0), true);
      expect(5.isWithinTolerance(5, 1), true);
      expect(5.isWithinTolerance(6, 0), false);
      expect(5.isWithinTolerance(6, 1), true);
      expect(5.isWithinTolerance(10, 5), true);
      expect(5.isWithinTolerance(10, 4), false);
      expect(() => 5.isWithinTolerance(6, -1), throwsA(isA<AssertionError>()));
    });

    test('RationalToleranceExtension', () {
      expect(
          Rational.fromInt(5)
              .isWithinTolerance(Rational.fromInt(5), Rational.fromInt(0)),
          true);
      expect(
          Rational.fromInt(5)
              .isWithinTolerance(Rational.fromInt(5), Rational.fromInt(1)),
          true);
      expect(
          Rational.fromInt(5)
              .isWithinTolerance(Rational.fromInt(6), Rational.fromInt(0)),
          false);
      expect(
          Rational.fromInt(5)
              .isWithinTolerance(Rational.fromInt(6), Rational.fromInt(1)),
          true);
      expect(
          Rational.fromInt(5)
              .isWithinTolerance(Rational.fromInt(10), Rational.fromInt(5)),
          true);
      expect(
          Rational.fromInt(5)
              .isWithinTolerance(Rational.fromInt(10), Rational.fromInt(4)),
          false);
      expect(
          () => Rational.fromInt(5)
              .isWithinTolerance(Rational.fromInt(6), Rational.fromInt(-1)),
          throwsA(isA<AssertionError>()));
    });

    test('Rational isCloseTo', () {
      // Identical values
      expect(Rational.fromInt(5).isCloseTo(Rational.fromInt(5)), true);

      // Values within absolute tolerance
      expect(
          Rational.fromInt(5).isCloseTo(Rational.fromInt(10),
              absoluteTolerance: Rational.fromInt(5)),
          true);
      expect(
          Rational.fromInt(5).isCloseTo(Rational.fromInt(10),
              absoluteTolerance: Rational.fromInt(4)),
          false);

      // Values within relative tolerance
      expect(
          Rational.fromInt(100).isCloseTo(Rational.fromInt(101),
              relativeTolerance: RationalConstants.hundredth),
          true);
      expect(
          Rational.fromInt(100).isCloseTo(Rational.fromInt(102),
              relativeTolerance: RationalConstants.hundredth),
          false);

      // Custom tolerance values
      expect(
          Rational.parse('1.001').isCloseTo(Rational.one,
              relativeTolerance: RationalConstants.thousandth),
          true);
      expect(
          Rational.parse('1.01').isCloseTo(Rational.one,
              relativeTolerance: RationalConstants.thousandth),
          false);

      // Near zero (absolute tolerance dominates)
      expect(RationalConstants.trillionth.isCloseTo(Rational.zero), true);
      expect(RationalConstants.billionth.isCloseTo(Rational.zero), false);

      // Negative tolerance assertions
      expect(
          () => Rational.fromInt(5).isCloseTo(Rational.fromInt(6),
              relativeTolerance: Rational.fromInt(-1)),
          throwsA(isA<AssertionError>()));
      expect(
          () => Rational.fromInt(5).isCloseTo(Rational.fromInt(6),
              absoluteTolerance: Rational.fromInt(-1)),
          throwsA(isA<AssertionError>()));
    });
  });

  group('DoubleToleranceExtension', () {
    test('isWithinTolerance', () {
      expect(5.0.isWithinTolerance(5.0, 0), true);
      expect(5.0.isWithinTolerance(5.0, 1), true);
      expect(5.0.isWithinTolerance(6.0, 0), false);
      expect(5.0.isWithinTolerance(6.0, 1), true);
      expect(5.0.isWithinTolerance(10.0, 5), true);
      expect(5.0.isWithinTolerance(10.0, 4), false);
      expect(
          () => 5.0.isWithinTolerance(6.0, -1), throwsA(isA<AssertionError>()));
    });

    test('isCloseTo', () {
      expect(5.0.isCloseTo(5.0), true);
      expect(
          5.0.isCloseTo(5.0, relativeTolerance: 1e-9, absoluteTolerance: 1e-12),
          true);
      expect(5.0.isCloseTo(6.0), false);
      expect(5.0.isCloseTo(6.0, relativeTolerance: 1e-1), false);
      expect(5.0.isCloseTo(10.0), false);
      expect(5.0.isCloseTo(10.0, absoluteTolerance: 5), true);
      expect(() => 5.0.isCloseTo(6.0, relativeTolerance: -1),
          throwsA(isA<AssertionError>()));
      expect(() => 5.0.isCloseTo(6.0, absoluteTolerance: -1),
          throwsA(isA<AssertionError>()));
    });

    test('isCloseTo edge cases', () {
      expect(double.infinity.isCloseTo(double.infinity), true);
      expect(double.infinity.isCloseTo(-double.infinity), false);
      expect(double.nan.isCloseTo(double.nan), false);
    });

    test('isCloseTo default tolerances', () {
      expect((1.0 + 1e-10).isCloseTo(1.0), true);
      expect((1.0 + 1e-8).isCloseTo(1.0), false);
    });
  });

  group('Percentage Extensions', () {
    test('percentageOf', () {
      expect(Rational.parse('25').percentageOf(Rational.parse('100')),
          Rational.fromInt(1, 4));
      expect(Rational.parse('30').percentageOf(Rational.parse('120')),
          Rational.fromInt(1, 4));
      expect(Rational.parse('150').percentageOf(Rational.parse('100')),
          Rational.parse('1.5'));
      expect(Rational.zero.percentageOf(Rational.parse('100')), Rational.zero);
    });

    test('percentageOf throws on zero', () {
      expect(() => Rational.parse('25').percentageOf(Rational.zero),
          throwsArgumentError);
    });

    test('percentChangeOn', () {
      expect(Rational.parse('10').percentChangeOn(Rational.parse('100')),
          Rational.parse('110'));
      expect(Rational.parse('25').percentChangeOn(Rational.parse('80')),
          Rational.parse('100'));
      expect(Rational.parse('-20').percentChangeOn(Rational.parse('100')),
          Rational.parse('80'));
      expect(Rational.parse('50').percentChangeOn(Rational.parse('200')),
          Rational.parse('300'));
    });

    test('percentDifferenceFrom', () {
      expect(Rational.parse('110').percentDifferenceFrom(Rational.parse('100')),
          Rational.fromInt(1, 10));
      expect(Rational.parse('90').percentDifferenceFrom(Rational.parse('100')),
          Rational.fromInt(-1, 10));
      expect(Rational.parse('150').percentDifferenceFrom(Rational.parse('100')),
          Rational.fromInt(1, 2));
      expect(Rational.parse('100').percentDifferenceFrom(Rational.parse('100')),
          Rational.zero);
    });

    test('percentDifferenceFrom throws on zero', () {
      expect(() => Rational.parse('110').percentDifferenceFrom(Rational.zero),
          throwsArgumentError);
    });
  });

  group('isMultipleOf with zero', () {
    test('int.isMultipleOf throws on zero', () {
      expect(() => 5.isMultipleOf(0), throwsArgumentError);
      expect(() => 0.isMultipleOf(0), throwsArgumentError);
    });

    test('BigInt.isMultipleOf throws on zero', () {
      expect(
          () => BigInt.from(5).isMultipleOf(BigInt.zero), throwsArgumentError);
      expect(() => BigInt.zero.isMultipleOf(BigInt.zero), throwsArgumentError);
    });

    test('double.isMultipleOf throws on zero', () {
      expect(() => 5.0.isMultipleOf(0.0), throwsArgumentError);
      expect(() => 0.0.isMultipleOf(0.0), throwsArgumentError);
    });

    test('Rational.isMultipleOf throws on zero', () {
      expect(() => Rational.parse('5').isMultipleOf(Rational.zero),
          throwsArgumentError);
      expect(
          () => Rational.zero.isMultipleOf(Rational.zero), throwsArgumentError);
    });
  });

  group('New Constants', () {
    test('Additional fifths', () {
      expect(RationalConstants.twoFifths, Rational.fromInt(2, 5));
      expect(RationalConstants.threeFifths, Rational.fromInt(3, 5));
      expect(RationalConstants.fourFifths, Rational.fromInt(4, 5));
    });

    test('Percentage constants', () {
      expect(RationalConstants.onePercent, Rational.fromInt(1, 100));
      expect(RationalConstants.fivePercent, Rational.fromInt(1, 20));
      expect(RationalConstants.tenPercent, Rational.fromInt(1, 10));
      expect(RationalConstants.twentyFivePercent, RationalConstants.quarter);
      expect(RationalConstants.fiftyPercent, RationalConstants.half);
    });
  });
}
