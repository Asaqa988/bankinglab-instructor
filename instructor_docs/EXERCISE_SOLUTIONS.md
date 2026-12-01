# Exercise Solutions (INSTRUCTOR ONLY)

## Session 1 — Transfer amount validation

Student starter: `test/unit/transfer_amount_validation_test.dart` (from `student_overlay/`).
Reference solution: `test/unit/transfer_amount_validation_test.dart` in this repository.

```dart
test('accepts the smallest JOD amount: 0.001 (1 fils)', () {
  expect(rules.validateAmount(const Money(1, Currency.jod)), isNull);
});

test('accepts the smallest USD amount: 0.01 (1 cent)', () {
  expect(rules.validateAmount(const Money(1, Currency.usd)), isNull);
});

test('rejects zero', () {
  expect(rules.validateAmount(const Money(0, Currency.jod)), TransferFailure.invalidAmount);
});

test('rejects a negative amount', () {
  expect(rules.validateAmount(const Money(-1, Currency.jod)), TransferFailure.invalidAmount);
});

test('"0.0001" JOD is not a valid amount (too many decimals)', () {
  expect(Money.tryParse('0.0001', Currency.jod), isNull);
});

test('"10.50" USD is valid', () {
  expect(Money.tryParse('10.50', Currency.usd), const Money(1050, Currency.usd));
});
```

### Expected results in the student edition

| Test | Result | Why |
|---|---|---|
| accepts a normal amount | ✅ pass | |
| accepts smallest JOD / USD | ✅ pass | |
| rejects zero | ❌ **fail**: `Expected: TransferFailure.invalidAmount, Actual: <null>` | Defect D2 |
| rejects a negative amount | ❌ **fail** (same message) | Defect D2 |
| parsing tests | ✅ pass | |

### Expected student conclusion

> "The test matches BR-TR-01 ('greater than zero'). The application returns
> `null` (valid) for 0 and −0.001 JOD. This is an **application bug**, not a test bug."

Bonus solution:

```dart
test('rejects more decimals than the currency allows', () {
  expect(Money.tryParse('1.0001', Currency.jod), isNull);
  expect(Money.tryParse('1.001', Currency.usd), isNull);
});
```

### Common mistakes to watch for

* Using `Money.parse('0.001', Currency.usd)`, which throws `FormatException`
  (USD has 2 decimals). Good discussion: that is a *test-data* bug.
* Asserting `expect(result, false)`: `validateAmount` returns
  `TransferFailure?`, not `bool`.
* "Fixing" the test to expect `null` so it goes green. Stop and discuss:
  never change the expected result to match a bug.
* Forgetting to remove `skip: 'TODO'`: the test shows as *skipped*, not passing.

## Session 2 starter (`test/unit/transfer_rules_test.dart`)

The full reference is `test/unit/transfer_rules_test.dart` in this repository.
In the student edition, the D1, D2 and D3 tests fail (see BUG_CATALOG.md for the verified list).
