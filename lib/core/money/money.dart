import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

import 'currency.dart';

/// An amount of money stored as an integer number of minor units.
///
/// Never use `double` for money: 0.1 + 0.2 != 0.3 in floating point.
/// `Money(1500, Currency.jod)` is 1.500 JOD.
class Money extends Equatable implements Comparable<Money> {
  const Money(this.minor, this.currency);

  const Money.zero(this.currency) : minor = 0;

  /// Minor units (fils for JOD, cents for USD). May be negative.
  final int minor;
  final Currency currency;

  static final RegExp _pattern = RegExp(r'^(-)?(\d{1,12})(?:\.(\d*))?$');
  static final NumberFormat _grouping = NumberFormat('#,##0', 'en');

  /// Parses user input such as `"12.5"` or `"1,250.750"`.
  ///
  /// Returns `null` when the text is not a number or has more decimal
  /// places than the currency allows.
  static Money? tryParse(String input, Currency currency) {
    final text = input.trim().replaceAll(',', '');
    final match = _pattern.firstMatch(text);
    if (match == null) return null;

    final fraction = match.group(3) ?? '';
    if (fraction.length > currency.decimals) return null;

    final whole = int.parse(match.group(2)!);
    final fractionMinor =
        fraction.isEmpty ? 0 : int.parse(fraction.padRight(currency.decimals, '0'));
    final value = whole * currency.minorPerUnit + fractionMinor;
    return Money(match.group(1) == null ? value : -value, currency);
  }

  /// Like [tryParse] but throws a [FormatException] on invalid input.
  /// Handy in tests: `Money.parse('10.000', Currency.jod)`.
  static Money parse(String input, Currency currency) {
    final money = tryParse(input, currency);
    if (money == null) {
      throw FormatException('Invalid ${currency.code} amount', input);
    }
    return money;
  }

  bool get isZero => minor == 0;
  bool get isNegative => minor < 0;
  bool get isPositive => minor > 0;

  Money operator +(Money other) {
    _checkSameCurrency(other);
    return Money(minor + other.minor, currency);
  }

  Money operator -(Money other) {
    _checkSameCurrency(other);
    return Money(minor - other.minor, currency);
  }

  bool operator >(Money other) => compareTo(other) > 0;
  bool operator >=(Money other) => compareTo(other) >= 0;
  bool operator <(Money other) => compareTo(other) < 0;
  bool operator <=(Money other) => compareTo(other) <= 0;

  @override
  int compareTo(Money other) {
    _checkSameCurrency(other);
    return minor.compareTo(other.minor);
  }

  /// The amount without the currency code, e.g. `1,250.750`.
  String get amountText {
    final factor = currency.minorPerUnit;
    final absolute = minor.abs();
    final whole = _grouping.format(absolute ~/ factor);
    final fraction = (absolute % factor).toString().padLeft(currency.decimals, '0');
    return '${isNegative ? '-' : ''}$whole.$fraction';
  }

  /// The amount with its currency code, e.g. `JOD 1,250.750`.
  String format() => '${currency.code} $amountText';

  void _checkSameCurrency(Money other) {
    if (other.currency != currency) {
      throw ArgumentError(
        'Currency mismatch: ${currency.code} vs ${other.currency.code}',
      );
    }
  }

  @override
  List<Object?> get props => [minor, currency];

  @override
  String toString() => format();
}
