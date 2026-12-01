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

## Async tests

```dart
test('rejects an expired OTP', () async {
  final challenge = await api.login('demo', 'demo123');
  clock.advance(const Duration(seconds: 60));          // no real waiting
  expect(api.verifyOtp(challenge.id, '123456'), throwsA(isA<OtpExpiredException>()));
});
```

Use `await expectLater(...)` when the test must continue after the check.

## Fakes, mocks and stubs

| Double | What it is | In BankingLab |
|---|---|---|
| **Fake** | A working, simplified implementation | `FakeBankingApi` (in-memory bank), `FakeClock` |
| **Stub** | Returns canned answers | `when(() => repo.fetchAccounts()).thenAnswer((_) async => accounts)` |
| **Mock** | Records calls so you can verify them | `verify(() => api.logout('token-1')).called(1)` |

Mocktail mocks live in `test/helpers/mocks.dart`:

```dart
final repository = MockTransferRepository();
when(() => repository.submitTransfer(any())).thenAnswer((_) async => receipt);
// ... act ...
verify(() => repository.submitTransfer(any())).called(1);
verifyNever(() => repository.lookupRecipient(any()));
final captured = verify(() => repository.submitTransfer(captureAny())).captured;
```

* Call `setUpAll(registerFallbacks)` before using `any()` with custom types.
* `thenThrow` throws as soon as the method is called. Wrap the call in a
  closure: `expect(() => repo.login(...), throwsA(...))`.

## Testing cubits with bloc_test

```dart
blocTest<AccountsCubit, AccountsState>(
  'emits [loading, failure] when the network fails',
  setUp: () => when(() => repository.fetchAccounts()).thenThrow(const NetworkException()),
  build: () => AccountsCubit(repository),
  act: (cubit) => cubit.load(),
  expect: () => const [
    AccountsState(status: AccountsStatus.loading),
    AccountsState(status: AccountsStatus.failure, error: ErrorKind.network),
  ],
);
```

* `seed:` starts the cubit from a given state.
* `expect:` checks the **whole** sequence. To check only some fields use
  `isA<State>().having((s) => s.step, 'step', TransferStep.success)`.
* `verify:` runs after `act` for extra assertions (`verify(...)`, `cubit.state`).

## Widget tests

```dart
testWidgets('a valid amount shows the review step', (tester) async {
  await pumpScreen(tester, TransferScreen(accounts: SeedData.accounts()),
      transfers: MockTransferRepository());
  // ... choose a destination, then:
  await tester.enterText(find.byKey(AppKeys.transferAmountField), '100');
  await tester.tap(find.byKey(AppKeys.transferContinueButton));
  await tester.pumpAndSettle();

  expect(find.byKey(AppKeys.transferReview), findsOneWidget);
});
```

| Need | Use |
|---|---|
| Find by key / text / type | `find.byKey(AppKeys.x)`, `find.text('…')`, `find.byType(Card)` |
| One frame | `await tester.pump()` |
| Until animations finish | `await tester.pumpAndSettle()` |
| Type / tap | `tester.enterText(finder, 'x')`, `tester.tap(finder)` |
| Off-screen widget | `await tester.ensureVisible(finder)` before tapping |
| Open dropdown items | they appear twice while open: `find.byKey(k).last` |
| Keep a call "in flight" | return a `Completer().future` from the mock |

## Golden tests

A golden test renders a widget and compares it pixel by pixel with an
approved reference image.

```dart
@Tags(['golden'])
library;

// ...
for (final variant in GoldenVariant.values) {          // en/ar x light/dark
  testWidgets('AccountCard ${variant.suffix}', (tester) async {
    await pumpGolden(tester, const AccountCard(account: account), variant: variant);
    await expectLater(find.byKey(goldenKey),
        matchesGoldenFile('goldens/account_card_${variant.suffix}.png'));
  });
}
```

* `flutter test --update-goldens test/golden` writes the images; review them, then commit.
* `test/golden/flutter_test_config.dart` loads Roboto and Material Icons from the
  Flutter SDK, so text and icons are real. Arabic letters still appear as
  boxes (no Arabic font is bundled), but the right-to-left **layout** is checked.
* Goldens depend on the machine (fonts, anti-aliasing). A 0.5% tolerance is
  configured. Generate and check them on the same OS.
* Fixed data only: never `DateTime.now()` or random ids in a golden.

## Integration tests

Integration tests run the **real app** on a device or desktop.

```dart
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('login, open account, transfer, verify history', (tester) async {
    await launchApp(tester);            // integration_test/helpers.dart
    await signIn(tester);
    await tapVisible(tester, find.byKey(AppKeys.dashboardTransferButton));
    // ...
  });
}
```

```bash
flutter test integration_test/app_journey_test.dart -d windows
```

* A real window is small: `ListView` builds only visible items. Use
  `tapVisible` (it calls `scrollUntilVisible`) instead of tapping directly.
* On Windows desktop run one file at a time.

## Coverage and quality gates

```bash
flutter test --coverage                # writes coverage/lcov.info
dart run tool/coverage.dart            # fails (exit code 1) below 80%
flutter analyze                        # must report "No issues found!"
```

Coverage shows which lines **ran**, not whether they were **checked**. A
test without `expect` raises coverage but proves nothing.

## TDD: Red, Green, Refactor

1. **Red** — write a test for the requirement; run it; see it fail for the right reason.
2. **Green** — write the minimum code to pass.
3. **Refactor** — improve the code with the tests as a safety net.

When fixing a bug, the failing test comes first and stays forever as a
**regression test**.
