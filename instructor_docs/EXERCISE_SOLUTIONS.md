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

## Session 2 — Unit testing: transfer rules and async API tests

Starters: `test/unit/transfer_rules_test.dart`, `test/unit/fake_banking_api_test.dart`.
Full references: the same paths in this repository, plus `test/unit/sub_account_rules_test.dart`.

### Part A — TransferRules (boundary value analysis)

```dart
group('validateBalance (BR-TR-04)', () {
  test('accepts an amount equal to the available balance', () {
    final source = testAccount(balance: '1000');
    expect(rules.validateBalance(source: source, amount: jod('1000')), isNull);
  });

  test('rejects 0.001 above the available balance', () {
    final source = testAccount(balance: '1000');
    expect(rules.validateBalance(source: source, amount: jod('1000.001')),
        TransferFailure.insufficientFunds);
  });

  test('with a hold, the AVAILABLE balance counts', () {
    final source = testAccount(balance: '2500', available: '2450');
    expect(rules.validateBalance(source: source, amount: jod('2480')),
        TransferFailure.insufficientFunds);
  });
});

group('validateDailyLimit (BR-TR-07)', () {
  test('below the limit', () {
    expect(rules.validateDailyLimit(usedToday: jod('3500'), amount: jod('1499.999')), isNull);
  });
  test('exactly at the limit', () {
    expect(rules.validateDailyLimit(usedToday: jod('3500'), amount: jod('1500')), isNull);
  });
  test('0.001 above the limit', () {
    expect(rules.validateDailyLimit(usedToday: jod('3500'), amount: jod('1500.001')),
        TransferFailure.dailyLimitExceeded);
  });
});
```

| Test | Student edition | Why |
|---|---|---|
| equal to available | ✅ | |
| 0.001 above available | ✅ passes | With `testAccount(balance: '1000')` ledger = available, so D1 is invisible here. |
| with a hold | ❌ **fails** | **D1** |
| below / exactly at limit | ✅ | |
| 0.001 above the limit | ❌ **fails** | **D3** |

Discussion: the "exactly at" test passes in both editions, so only the
"above" side of the boundary exposes D3. D1 needs test data that contains a
hold. Ask: *"What would we have missed with only one test per rule?"*

### Part B — async tests with FakeClock

```dart
test('returns an OTP challenge for valid credentials', () async {
  final challenge = await api.login('demo', 'demo123');
  expect(challenge.id, isNotEmpty);
});

test('accepts the correct code immediately', () async {
  final challenge = await api.login('demo', 'demo123');
  final session = await api.verifyOtp(challenge.id, '123456');
  expect(session.token, isNotEmpty);
});

test('rejects an incorrect code with InvalidOtpException', () async {
  final challenge = await api.login('demo', 'demo123');
  expect(api.verifyOtp(challenge.id, '000000'), throwsA(isA<InvalidOtpException>()));
});

test('accepts the correct code at 59 seconds', () async {
  final challenge = await api.login('demo', 'demo123');
  clock.advance(const Duration(seconds: 59));
  expect((await api.verifyOtp(challenge.id, '123456')).token, isNotEmpty);
});

test('rejects the correct code at 60 seconds (expired)', () async {
  final challenge = await api.login('demo', 'demo123');
  clock.advance(const Duration(seconds: 60));
  expect(api.verifyOtp(challenge.id, '123456'), throwsA(isA<OtpExpiredException>()));
});

test('expires after 5 minutes without activity', () async {
  final challenge = await api.login('demo', 'demo123');
  final token = (await api.verifyOtp(challenge.id, '123456')).token;
  clock.advance(const Duration(minutes: 5));
  expect(api.getAccounts(token), throwsA(isA<UnauthorizedException>()));
});
```

Expected in the student edition: **"rejects the correct code at 60 seconds" fails (D5)**; everything else passes.

Common mistakes: forgetting `async`/`await` (the test ends before the
future completes); `await expect(...)` instead of `expectLater`; real
`Future.delayed(Duration(seconds: 60))` instead of the fake clock.

---

## Session 3 — Mocking: repositories

Starter: `test/data/repositories_test.dart`. Reference: same path in this repo,
plus `test/bloc/auth_cubit_test.dart`.

```dart
test('login propagates InvalidCredentialsException', () {
  when(() => api.login(any(), any())).thenThrow(const InvalidCredentialsException());
  expect(() => repository.login(username: 'demo', password: 'bad'),
      throwsA(isA<InvalidCredentialsException>()));
});

test('verifyOtp stores the session in the SessionStore', () async {
  when(() => api.verifyOtp('otp-1', '123456')).thenAnswer((_) async => session);
  await repository.verifyOtp(challengeId: 'otp-1', code: '123456');
  expect(store.session, session);
});

test('a failed OTP does NOT store a session', () async {
  when(() => api.verifyOtp(any(), any())).thenThrow(const OtpExpiredException());
  await expectLater(() => repository.verifyOtp(challengeId: 'otp-1', code: '123456'),
      throwsA(isA<OtpExpiredException>()));
  expect(store.session, isNull);
});

test('logout clears the session and calls api.logout with the token', () async {
  store.session = session;
  when(() => api.logout(any())).thenAnswer((_) async {});
  await repository.logout();
  expect(store.session, isNull);
  verify(() => api.logout('token-1')).called(1);
});

test('sends the session token with the transfer', () async {
  store.session = session;
  when(() => api.transfer(any(), any())).thenAnswer((_) async => testTransaction());
  await repository.submitTransfer(request);
  verify(() => api.transfer('token-1', request)).called(1);
});

test('without a session: throws UnauthorizedException and never calls the API', () {
  expect(() => repository.submitTransfer(request), throwsA(isA<UnauthorizedException>()));
  verifyNever(() => api.transfer(any(), any()));
});

test('propagates a TransferRejectedException from the API', () {
  store.session = session;
  when(() => api.transfer(any(), any()))
      .thenThrow(const TransferRejectedException(TransferFailure.insufficientFunds));
  expect(() => repository.submitTransfer(request), throwsA(isA<TransferRejectedException>()));
});
```

Expected: all pass in both editions (no defect lives in the repositories).
This session is about the technique.

Common mistakes:
* `expect(repository.login(...), throwsA(...))` with `thenThrow` causes the test to
  **error** instead of failing cleanly: the mock throws synchronously. Use a closure,
  or stub with `thenAnswer((_) async => throw ...)`.
* `any()` for `TransferRequest` without `registerFallbacks()` gives "no fallback value" error.
* Stubbing `api.login('demo', 'demo123')` but calling with other args: Mocktail
  returns `null` → type error. Use `any()` when the exact value doesn't matter.

---

## Session 4 — bloc_test

Starters: `test/bloc/transfer_cubit_test.dart`, `test/bloc/history_cubit_test.dart`.
References: same paths in this repo, plus `test/bloc/open_account_cubit_test.dart`
and `test/bloc/auth_cubit_test.dart`.

### TransferCubit

```dart
blocTest<TransferCubit, TransferState>(
  'business rejection: [submitting, failure(rejection)]',
  setUp: () => when(() => repository.submitTransfer(any()))
      .thenThrow(const TransferRejectedException(TransferFailure.dailyLimitExceeded)),
  build: buildCubit, seed: reviewed,
  act: (cubit) => cubit.confirm(),
  expect: () => [
    isA<TransferState>().having((s) => s.step, 'step', TransferStep.submitting),
    isA<TransferState>()
        .having((s) => s.step, 'step', TransferStep.failure)
        .having((s) => s.rejection, 'rejection', TransferFailure.dailyLimitExceeded),
  ],
);

blocTest<TransferCubit, TransferState>(
  'timeout -> unknown (BR-TR-11)',
  setUp: () => when(() => repository.submitTransfer(any())).thenThrow(const ApiTimeoutException()),
  build: buildCubit, seed: reviewed,
  act: (cubit) => cubit.confirm(),
  expect: () => [
    isA<TransferState>().having((s) => s.step, 'step', TransferStep.submitting),
    isA<TransferState>().having((s) => s.step, 'step', TransferStep.unknown),
  ],
);

blocTest<TransferCubit, TransferState>(
  'double tap submits once (BR-TR-10)',
  setUp: () => when(() => repository.submitTransfer(any())).thenAnswer((_) async => receipt),
  build: buildCubit, seed: reviewed,
  act: (cubit) => Future.wait([cubit.confirm(), cubit.confirm()]),
  verify: (_) => verify(() => repository.submitTransfer(any())).called(1),
);
```

The retry/idempotency test is in BUG_CATALOG.md → D4.

| TODO | Student edition | Defect |
|---|---|---|
| 1 rejection | ✅ | |
| 2 network error | ✅ | |
| 3 timeout → unknown | ❌ second state is `failure` | **D8** |
| 4 double tap | ❌ `called(1)` but was called 2 times | **D4** |
| 5 retry same key | ❌ keys `key-2`, `key-3` | **D4** |

Watch for students who write TODO 3 as "timeout → failure" because that is
what the code does. Send them back to BR-TR-11: *write the test from the
requirement, not from the implementation.*

### HistoryCubit

```dart
blocTest<HistoryCubit, HistoryState>(
  'failure: [loading, error] with loading cleared (BR-TH-05)',
  setUp: () => when(() => repository.fetchTransactions()).thenThrow(const NetworkException()),
  build: () => HistoryCubit(repository),
  act: (cubit) => cubit.load(),
  expect: () => const [
    HistoryState(isLoading: true),
    HistoryState(isLoading: false, error: ErrorKind.network),
  ],
);

blocTest<HistoryCubit, HistoryState>(
  'pending filter',
  build: () => HistoryCubit(repository),
  seed: () => HistoryState(transactions: all),
  act: (cubit) => cubit.setFilter(TransactionStatus.pending),
  verify: (cubit) => expect(cubit.state.visible.map((t) => t.id), ['p']),
);
```

Expected: the failure test **fails (D7)**. The diff shows `isLoading: true`
in the actual second state. The filter tests pass.

---

## Session 5 — Widget testing

Starters: `test/widget/open_account_screen_test.dart`, `test/widget/transfer_screen_test.dart`.
References: same paths in this repo, plus `test/widget/history_screen_test.dart`.

### Open sub-account

```dart
testWidgets('Savings + USD opens the confirmation dialog', (tester) async {
  await pump(tester);
  await tester.tap(find.byKey(AppKeys.openAccountType('savings')));
  await tester.tap(find.byKey(AppKeys.openAccountCurrency('usd')));
  await tester.pump();
  await tester.tap(find.byKey(AppKeys.openAccountContinueButton));
  await tester.pumpAndSettle();
  expect(find.byKey(AppKeys.openAccountConfirmDialog), findsOneWidget);
});

testWidgets('Confirm in the dialog opens the account', (tester) async {
  when(() => repository.openAccount(type: AccountType.savings, currency: Currency.usd))
      .thenAnswer((_) async => testAccount(id: 'acc-new', type: AccountType.savings,
          currency: Currency.usd, balance: '0'));
  await pump(tester);
  // ... select Savings + USD, Continue, pumpAndSettle ...
  await tester.tap(find.byKey(AppKeys.openAccountConfirmButton));
  await tester.pumpAndSettle();
  expect(find.byKey(AppKeys.openAccountSuccess), findsOneWidget);
});

testWidgets('Current + JOD (already owned) is rejected', (tester) async {
  await pump(tester);
  // ... select Current + JOD, Continue, pumpAndSettle ...
  expect(find.byKey(AppKeys.openAccountError), findsOneWidget);
  expect(find.byKey(AppKeys.openAccountConfirmDialog), findsNothing);
});
```

Expected: the duplicate test **fails (D6)**: the dialog is found.

### Transfer screen

```dart
testWidgets('amount 0 shows an error', (tester) async {
  await pump(tester);
  await fillOwnTransfer(tester, '0');
  expect(find.text('Enter an amount greater than zero.'), findsOneWidget);
  expect(find.byKey(AppKeys.transferReview), findsNothing);
});

testWidgets('double tap submits once', (tester) async {
  final pending = Completer<BankTransaction>();
  when(() => repository.submitTransfer(any())).thenAnswer((_) => pending.future);
  await pump(tester);
  await fillOwnTransfer(tester, '100');
  await tester.tap(find.byKey(AppKeys.transferConfirmButton));
  await tester.tap(find.byKey(AppKeys.transferConfirmButton), warnIfMissed: false);
  pending.complete(testTransaction(type: TransactionType.ownTransfer));
  await tester.pumpAndSettle();
  verify(() => repository.submitTransfer(any())).called(1);
});

testWidgets('a timeout does not show "Transfer not completed"', (tester) async {
  when(() => repository.submitTransfer(any())).thenThrow(const ApiTimeoutException());
  await pump(tester);
  await fillOwnTransfer(tester, '100');
  await tester.tap(find.byKey(AppKeys.transferConfirmButton));
  await tester.pumpAndSettle();
  expect(find.byKey(AppKeys.transferFailure), findsNothing);
  expect(find.byKey(AppKeys.transferUnknown), findsOneWidget);
});
```

| Test | Student edition | Defect |
|---|---|---|
| amount 0 | ❌ | **D2** (rediscovered at UI level) |
| malformed recipient | ✅ | |
| double tap | ❌ called 2 times | **D4** |
| timeout | ❌ failure view shown | **D8** |

Common mistakes: `pump()` instead of `pumpAndSettle()` after opening a
dialog or dropdown (the animation hasn't finished, so the finder fails); finding
dropdown items without `.last` ("found 2 widgets"); tapping a chip that is
scrolled off-screen (use `ensureVisible`); asserting on English text in a test
that switches to Arabic (use keys).
