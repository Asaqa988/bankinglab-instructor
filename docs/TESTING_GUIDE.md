# Testing Guide

## The testing pyramid in BankingLab

```
            ▲  integration_test/   few, slow, whole app on a device
           ▲▲▲ test/widget/        some, fast, one screen/widget in a test harness
         ▲▲▲▲▲ test/unit/          many, very fast, pure Dart logic
```

| Type | Tests what | Example in BankingLab | Speed |
|---|---|---|---|
| Unit | One function/class, no UI | `TransferRules.validateAmount` | milliseconds |
| Widget | One widget tree, simulated rendering | Login screen shows an error | ~100 ms |
| Integration | The real app on a device/desktop | Login → transfer → receipt | seconds |

## Running tests

```bash
flutter test                                   # everything under test/
flutter test test/unit                         # a folder
flutter test test/unit/money_test.dart         # one file
flutter test --name "rejects zero"             # tests whose name matches
flutter test --coverage                        # + coverage/lcov.info
```

## Anatomy of a test

```dart
import 'package:banking_lab/core/money/currency.dart';
import 'package:banking_lab/core/money/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Money.tryParse', () {                 // groups related tests
    test('parses 12.5 JOD as 12,500 fils', () { // describes behaviour
      // Arrange - prepare inputs
      const input = '12.5';

      // Act - call the code under test
      final money = Money.tryParse(input, Currency.jod);

      // Assert - check the outcome
      expect(money?.minor, 12500);
    });
  });
}
```

## Common matchers

| Matcher | Example |
|---|---|
| equality | `expect(result, 12500)` |
| `isNull` / `isNotNull` | `expect(rules.validateAmount(amount), isNull)` |
| `isTrue` / `isFalse` | `expect(a > b, isTrue)` |
| `throwsA(isA<T>())` | `expect(() => Money.parse('x', Currency.jod), throwsA(isA<FormatException>()))` |
| `throwsArgumentError` | mixing currencies |
| async | `expect(api.login('x', 'y'), throwsA(isA<InvalidCredentialsException>()))` |

## Test helpers

`test/helpers/test_data.dart`:

```dart
jod('10.500')                                   // Money(10500, JOD)
usd('3.25')                                     // Money(325, USD)
testAccount(balance: '2500', available: '2450') // Account with a hold
FakeClock(DateTime(2026, 12, 1))..advance(const Duration(seconds: 61))
```

`ScenarioController.instant()` makes the simulated API respond with no delay.

## Good test names

| ❌ | ✅ |
|---|---|
| `test1` | `rejects zero` |
| `balance test` | `accepts an amount equal to the available balance` |
| `limit` | `rejects when today's total exceeds the limit by 0.001` |

## Boundary value analysis (preview of Session 2)

For a limit **L**, test **L − smallest unit**, **L**, and **L + smallest unit**.
For JOD the smallest unit is 0.001.
