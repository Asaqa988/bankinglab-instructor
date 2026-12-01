# Instructor Guide (INSTRUCTOR ONLY)

## 0. Repositories and editions

| Edition | Location | Contents |
|---|---|---|
| Instructor | `bankinglab/instructor` (private) | Correct code, `// @defect` markers, reference tests, `instructor_docs/`, `student_overlay/`, `tool/make_student.dart` |
| Student | `bankinglab/student` (generated) | Defective code (D1–D8), starter tests, shared `docs/` only |

Regenerate the student edition after any change:

```bash
cd instructor
flutter analyze && flutter test          # instructor must be green
dart run tool/make_student.dart          # writes ../student, fails on any leaked marker
cd ../student
flutter pub get && flutter analyze && flutter test   # student must also be green (exercise tests are skipped)
git add -A && git commit -m "Release: Session N materials"
```

The student repo has its own `.git` (kept by the generator), so its history
never contains solutions. **Never** add the instructor repo as a remote of the
student repo, or push instructor branches to it.

### Pre-session checklist (every session)

- [ ] `flutter test` green in both editions
- [ ] Student repo pushed; participants can clone
- [ ] App runs on your demo target (Windows desktop recommended for projector)
- [ ] Scenario selector set to **Normal** and data **Reset**
- [ ] Font size in IDE ≥ 18 pt; terminal ≥ 16 pt

---

## Session 1 — Testing Fundamentals (180 min)

### Learning objectives

By the end of the session participants can:

1. Explain why automated tests matter for a banking app (cost of a defect in production).
2. Describe the testing pyramid and choose between unit, widget and integration tests.
3. Run tests with `flutter test` and read the output.
4. Write a unit test using `test`, `group`, `expect` and Arrange–Act–Assert.
5. Derive test cases from a business requirement and recognise an application defect.

### Agenda

| Time | Min | Block | Format |
|---|---|---|---|
| 0:00 | 15 | Welcome, objectives, environment check | Talk + everyone runs `flutter test` |
| 0:15 | 20 | Developer skill assessment | Quiz + show of hands |
| 0:35 | 30 | Why test? Testing pyramid; unit vs widget vs integration | Talk + app examples |
| 1:05 | 10 | Break | |
| 1:15 | 20 | BankingLab tour + Flutter test setup | Live demo |
| 1:35 | 30 | Live coding: first banking unit test (`Money`) | Live coding, participants follow |
| 2:05 | 10 | Break | |
| 2:15 | 35 | Exercise: transfer amount validation | Pairs |
| 2:50 | 10 | Debrief, defect discussion, wrap-up | Group |

### 0:00 — Welcome and environment check (15 min)

Say:
> "This course is about *testing* and *delivery*, not building apps. The app
> is ready. It is a fictional bank, and it contains bugs, some of them on purpose.
> Your job for ten sessions is to find them with tests and stop them from
> ever coming back."

Everyone runs:

```bash
git clone <student-repo-url> banking_lab && cd banking_lab
flutter pub get
flutter test
```

Expected output ends with `All tests passed!` with some tests reported as
skipped (the exercise TODOs). Anyone failing: pair them with a neighbour and
fix during the assessment (common fixes are in STUDENT_GUIDE §1.6).

### 0:15 — Skill assessment (20 min)

Purpose: calibrate pace and pairing. Not graded. Ask participants to answer
on paper (A/B/C/D), then reveal answers and do a quick show of hands.

1. What does `flutter test` run by default? **A** files in `test/` ending `_test.dart` B all Dart files C integration tests D only widget tests
2. Which is the cheapest test to run? **A** unit B widget C integration D manual
3. `expect(x, isNull)` passes when… **B** x is `null`
4. What does a mock replace? **C** a dependency of the code under test
5. `pumpAndSettle()` is used in… **B** widget tests
6. Which is the best type for money in Dart? A `double` B `num` **C** `int` minor units D `String`
7. What is a regression test? **A** a test that proves a fixed bug stays fixed
8. In Bloc, `bloc_test` checks… **C** the sequence of emitted states
9. CI means… **B** every change is automatically built and tested
10. Have you written tests professionally? (none / a few / regularly)

Scoring: 0–4 beginner, 5–7 intermediate, 8–9 advanced. **Pair a beginner
with an intermediate/advanced participant** for the exercises.

### 0:35 — Why test? The testing pyramid (30 min)

Key messages (use the BankingLab examples):

| Level | BankingLab example | What it catches | Cost |
|---|---|---|---|
| Unit | `TransferRules.validateDailyLimit` | Wrong calculation, wrong boundary | ms, no device |
| Widget | Login screen shows error for bad password | Wrong UI state, missing message, broken key | ~100 ms, no device |
| Integration | Login → transfer → receipt on Windows/Android | Wiring, navigation, real rendering | seconds–minutes, needs device |

Draw the pyramid. Ask: *"Where would you test 'the daily CliQ limit is
5,000 JOD including today's pending transfers'?"* (Unit: it is pure logic.
Then one integration test proves it is wired.)

Banking framing: a bug in a transfer rule is a financial loss, a
regulatory issue and a reputational issue. Tests are cheaper than incidents.

Also cover: tests are **executable requirements**. Show
`docs/BUSINESS_REQUIREMENTS.md`, rule BR-TR-01, and point out that a test name
can cite the rule ID.

### 1:15 — BankingLab tour and test setup (20 min)

Live demo (Windows desktop, `flutter run -d windows`):

1. Sign in `demo` / `demo123`, OTP `123456`. Show the dashboard; note the
   Current JOD account shows *available 2,450.000* and *current 2,500.000* (a hold).
2. Make a CliQ transfer of 25 JOD to `AHMAD` → review → receipt.
3. Open 🐞 → **Network error**, pull to refresh → error state with *Try again*.
   Switch back to **Normal** → Try again. Explain: "We can simulate any backend
   behaviour, which is how we test failure paths."
4. Switch to Arabic. Show RTL. Switch to dark theme.
5. 🐞 → **Reset test data**.

Code tour (5 min max): `lib/domain/rules/transfer_rules.dart`,
`lib/core/money/money.dart`, `test/` folder, `pubspec.yaml` dev_dependencies
(`flutter_test`, `mocktail`, `bloc_test`, `integration_test`).

Run tests three ways: all (`flutter test`), one file, one name
(`--name "formats USD"`). Show the IDE's ▶ gutter icon.

### 1:35 — Live coding: first banking unit test (30 min)

Create `test/unit/my_first_money_test.dart` live. Type it; do not paste.

```dart
import 'package:banking_lab/core/money/currency.dart';
import 'package:banking_lab/core/money/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses 12.5 JOD as 12,500 fils', () {
    // Arrange
    const input = '12.5';

    // Act
    final money = Money.tryParse(input, Currency.jod);

    // Assert
    expect(money?.minor, 12500);
  });
}
```

Steps and talking points:

1. **Run it**: green. Then **break it on purpose** (`12501`) and read the
   failure message together: *Expected / Actual / file:line*. Revert.
2. Explain why money is not `double`:
   ```dart
   test('doubles cannot represent money', () {
     expect(0.1 + 0.2 == 0.3, isFalse);          // surprise!
     expect(Money.parse('0.1', Currency.jod) + Money.parse('0.2', Currency.jod),
         Money.parse('0.3', Currency.jod));
   });
   ```
3. Add a `group('Money.tryParse', …)` and a negative case:
   ```dart
   test('rejects 4 decimal places for JOD', () {
     expect(Money.tryParse('1.0001', Currency.jod), isNull);
   });
   ```
4. Introduce matchers: `isNull`, `isTrue`, `throwsArgumentError`
   (mixing currencies).
5. Show `test/unit/money_test.dart` (already in the repo) as the "finished"
   version: naming, groups, AAA comments.

Checkpoint question: *"What makes a good test name?"* It describes behaviour,
so a failing test name reads like a bug report.

### 2:15 — Exercise: transfer amount validation (35 min)

Participants open `test/unit/transfer_amount_validation_test.dart` and follow
STUDENT_GUIDE §4. Pairs.

Circulate. At ~15 min, if most pairs haven't reached "rejects zero", give the hint:
`rules.validateAmount(const Money(0, Currency.jod))`.

**Expected results:** in the student edition, *rejects zero* and *rejects a
negative amount* **fail** with `Expected: TransferFailure:<TransferFailure.invalidAmount>  Actual: <null>`.
All other tests pass. Full solution: `instructor_docs/EXERCISE_SOLUTIONS.md`.

Watch for participants changing the expected value to `isNull` to "make it
green". Use it as the debrief's main lesson.

### 2:50 — Debrief and wrap-up (10 min)

1. Ask a pair to show their failing test. Ask the room: *test bug or app bug?*
   Answer: app bug, because BR-TR-01 says "greater than zero".
2. Reproduce it in the app: own transfer Current JOD → Savings JOD, amount
   `0` → review screen shows `JOD 0.000` → confirm → receipt "Successful".
   *"Our unit test found a production bug in 5 seconds; manual testing might never try 0."*
3. Do **not** fix it today. It is our regression subject for Session 7 (TDD).
   Tell participants to leave the test failing… or mark it
   `skip: 'Known defect BL-D2'` and discuss the trade-off.
4. Recap the five objectives. Preview Session 2: boundary values, async tests,
   and "there are more bugs in the transfer rules".

### Optional advanced exercises (fast finishers)

1. Test `Money.format()` for 0, 0.001, 1,000,000 JOD and 0.05 USD.
2. Test `CliqRecipientRules.classify` for `+962791234567`, `0761234567`, `22SARA`.
3. Write a test proving that `Money(1, Currency.jod) + Money(1, Currency.usd)` throws.
4. Explore: `flutter test --coverage`, then open `coverage/lcov.info`. What does it show?

### Instructor solutions

See `instructor_docs/EXERCISE_SOLUTIONS.md` → Session 1, and the reference
file `test/unit/transfer_amount_validation_test.dart` in the instructor repo.

---

## Session 2 — Unit Testing (180 min)

### Learning objectives

By the end of the session participants can:

1. Structure a suite with `group`, `setUp` and `tearDown`, and keep tests independent.
2. Use common matchers (`equals`, `isNull`, `isTrue`, `throwsA(isA<T>())`, `having`).
3. Derive positive, negative and **boundary** cases from a business rule.
4. Test money calculations with integer minor units.
5. Write asynchronous tests (`async`/`await`, `expect` on a `Future`) and control time with a fake clock.

### Agenda

| Time | Min | Block | Format |
|---|---|---|---|
| 0:00 | 10 | Recap of Session 1, the D2 failing test, today's goals | Group |
| 0:10 | 25 | Suite structure, matchers, positive/negative cases | Talk + short demos |
| 0:35 | 30 | Live coding: boundary value analysis on the daily CliQ limit | Live coding |
| 1:05 | 10 | Break | |
| 1:15 | 20 | Async tests and controlling time (`FakeClock`) | Talk + live coding |
| 1:35 | 40 | Exercise A: transfer rules (balance, daily limit) | Pairs |
| 2:15 | 10 | Break | |
| 2:25 | 25 | Exercise B: async tests on the simulated backend (OTP, session) | Pairs |
| 2:50 | 10 | Debrief: reproduce D1, D3, D5 in the app | Group |

### 0:10 — Suite structure and matchers (25 min)

Key messages:

* **One behaviour per test.** If a test name needs "and", split it.
* `setUp` runs before **each** test, so every test starts from fresh state. Show
  what goes wrong if you build the object once at the top of `main()` and a test mutates it.
* `tearDown` is for cleanup (closing streams, resetting globals). We rarely need it, because the app has no global state.
* Positive vs negative: for every "accepts X" there is usually a "rejects Y".
* Matchers make failures readable. Compare
  `expect(result == TransferFailure.insufficientFunds, isTrue)` (failure:
  *Expected true, Actual false*) with `expect(result, TransferFailure.insufficientFunds)`
  (failure names both values).

Ask: *"BR-TR-04 says 'not exceed the available balance'. List the test
cases."* Collect answers on the board: below, **equal**, 0.001 above, an
account with a hold (ledger ≠ available).

### 0:35 — Live coding: boundary value analysis (30 min)

Create `test/unit/daily_limit_boundaries_test.dart` live:

```dart
import 'package:banking_lab/domain/rules/transfer_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_data.dart';

void main() {
  const rules = TransferRules(); // limit JOD 5,000.000

  group('daily CliQ limit boundaries (BR-TR-07)', () {
    test('just below the limit: 3,500 + 1,499.999 is allowed', () {
      expect(rules.validateDailyLimit(usedToday: jod('3500'), amount: jod('1499.999')), isNull);
    });

    test('exactly at the limit: 3,500 + 1,500 is allowed', () {
      expect(rules.validateDailyLimit(usedToday: jod('3500'), amount: jod('1500')), isNull);
    });

    test('just above the limit: 3,500 + 1,500.001 is rejected', () {
      expect(
        rules.validateDailyLimit(usedToday: jod('3500'), amount: jod('1500.001')),
        TransferFailure.dailyLimitExceeded,
      );
    });
  });
}
```

Steps and talking points:

1. Explain the three points: **L − 1 unit, L, L + 1 unit**. For JOD, 1 unit = 0.001.
2. Run the file against the **student** edition (or ask a participant to run it).
   The first two tests pass and the third **fails** (D3). Read the failure message
   together: `Expected: TransferFailure.dailyLimitExceeded, Actual: <null>`.
3. Ask: *"If we only had the 'exactly at the limit' test, would we have found
   this bug?"* No. That is why the cases above the limit are mandatory.
4. Do not fix it. D3 is the TDD subject in Session 7.
5. Show `test/helpers/test_data.dart`: `jod('...')`, `usd('...')`,
   `testAccount(balance:, available:)`. Helpers keep tests readable.

### 1:15 — Async tests and fake time (20 min)

Key messages:

* Mark the body `async` and `await` the call; otherwise the test finishes before the Future completes.
* `expect(future, throwsA(...))` works for a Future that fails later.
  `await expectLater(...)` waits for it, which you need when more assertions follow.
* Never `sleep` in tests. Inject a clock and move it.

Live code (in `test/unit/otp_timing_test.dart`):

```dart
import 'package:banking_lab/data/api/api_exceptions.dart';
import 'package:banking_lab/data/api/fake_banking_api.dart';
import 'package:banking_lab/data/api/scenario_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_data.dart';

void main() {
  late FakeClock clock;
  late FakeBankingApi api;

  setUp(() {
    clock = FakeClock(DateTime(2026, 12, 1, 10));
    api = FakeBankingApi(scenario: ScenarioController.instant(), clock: clock.call);
  });

  test('an incorrect OTP is rejected', () async {
    final challenge = await api.login('demo', 'demo123');
    expect(api.verifyOtp(challenge.id, '000000'), throwsA(isA<InvalidOtpException>()));
  });

  test('a correct OTP at 59 seconds is accepted', () async {
    final challenge = await api.login('demo', 'demo123');
    clock.advance(const Duration(seconds: 59));
    final session = await api.verifyOtp(challenge.id, '123456');
    expect(session.customerName, isNotEmpty);
  });
}
```

Point out `ScenarioController.instant()`: the simulated network has no delay, so the whole file runs in milliseconds.
Leave the "60 seconds" case for the exercise. It reveals D5.

### 1:35 — Exercise A: transfer rules (40 min)

Participants open `test/unit/transfer_rules_test.dart` (starter) and follow
STUDENT_GUIDE → **Session 2**, part A. They implement the TODOs for
`validateBalance` (including an account with a hold) and `validateDailyLimit`
(three boundary points).

### 2:25 — Exercise B: async tests on the simulated backend (25 min)

`test/unit/fake_banking_api_test.dart` (starter), STUDENT_GUIDE → **Session 2**, part B.

### Expected results in the student edition

| Test | Result | Defect |
|---|---|---|
| balance: equal to available | ✅ pass | |
| balance: hold account, amount between available and ledger (e.g. 2,480 with ledger 2,500 / available 2,450) | ❌ fail, `Actual: <null>` | **D1** (uses `source.balance`) |
| balance: 0.001 above available on a hold account | ❌ fail | **D1** |
| daily limit: below / exactly at | ✅ pass | |
| daily limit: 0.001 above, or 4,000 + 2,000 | ❌ fail | **D3** (ignores the new amount) |
| OTP: correct at 59 s / incorrect code / session expiry | ✅ pass | |
| OTP: **correct code at 60 s** | ❌ fail, no exception thrown | **D5** (expiry only checked for wrong codes) |

A pair whose balance tests use `testAccount(balance: '1000')` only, without a hold,
will **not** find D1. Use this in the debrief: the test data must contain the risky condition.

### Instructor solutions

Reference files: `test/unit/transfer_rules_test.dart`,
`test/unit/fake_banking_api_test.dart`, `test/unit/sub_account_rules_test.dart`.
Walk-through: `instructor_docs/EXERCISE_SOLUTIONS.md` → Session 2.

### 2:50 — Debrief: reproduce in the app (10 min)

1. **D1**: own transfer from Current JOD (available 2,450.000, current 2,500.000)
   to Savings JOD, amount `2480`. It is accepted, and available becomes −30.000.
2. **D3**: CliQ from Savings JOD to `AHMAD`, amount `2000`. It is accepted,
   although 3,500 had already been used today (total 5,500 > 5,000).
3. **D5**: sign out → 🐞 **Expired OTP** → sign in with `demo` / `demo123`, OTP `123456`.
   The user gets in with an expired code.
4. 🐞 **Reset test data** and set the scenario back to **Normal**.

Message: *"Three bugs, all found by tests derived from requirements, none of
them visible on the happy path."*

### Optional advanced exercises

1. Turn the three boundary tests into a table-driven loop
   (`for (final (used, amount, expected) in cases) test(...)`).
2. Test `SubAccountRules.isEligible` (BR-SA-04), including an account whose
   hold makes available exactly zero.
3. Use `isA<TransferRejectedException>().having((e) => e.failure, 'failure', ...)`
   to assert the backend rejects an unknown CliQ recipient (`'NOBODY'`).
4. Write a test proving the session stays alive when there is activity every 4 minutes.

---

## Session 3 — Mocking and Dependency Injection (180 min)

### Learning objectives

1. Explain the difference between a **fake**, a **mock** and a **stub**, and when to use each.
2. Explain constructor-based dependency injection and why it makes code testable.
3. Create mocks with Mocktail, and stub them with `when(...).thenAnswer/thenThrow`.
4. Verify interactions with `verify`, `verifyNever` and `captureAny`.
5. Test repositories for success and failure (authentication and transfers).

### Agenda

| Time | Min | Block | Format |
|---|---|---|---|
| 0:00 | 10 | Recap; check that Session 2 exercises are committed | Group |
| 0:10 | 30 | Test doubles: fake vs mock vs stub; DI in BankingLab | Talk + code tour |
| 0:40 | 25 | Live coding: first Mocktail test (ApiAuthRepository) | Live coding |
| 1:05 | 10 | Break | |
| 1:15 | 25 | Live coding: verify, verifyNever, failures, the `thenThrow` gotcha | Live coding |
| 1:40 | 35 | Exercise: auth and transfer repositories | Pairs |
| 2:15 | 10 | Break | |
| 2:25 | 25 | Exercise continued + review of solutions | Pairs → group |
| 2:50 | 10 | Debrief and preview of Session 4 | Group |

### 0:10 — Test doubles and DI (30 min)

| Double | What it is | BankingLab example |
|---|---|---|
| **Fake** | A real, simplified working implementation | `FakeBankingApi`: in-memory accounts, real rules |
| **Stub** | Returns canned answers, no logic | `when(() => repo.fetchAccounts()).thenAnswer((_) async => accounts)` |
| **Mock** | Records calls so you can verify them | `verify(() => api.logout('token-1')).called(1)` |

Mocktail objects are both stubs and mocks: you stub what you need and verify what matters.

Code tour (show on screen):

* `lib/core/di/app_dependencies.dart`: every object is created once and
  passed through **constructors**. No `getIt`, no globals.
* `ApiAuthRepository(this._api, this._sessionStore)`: a test can pass a mock API.
* `AuthCubit(this._repository)`: depends on the **interface** `AuthRepository`, so
  a test can pass `MockAuthRepository`.
* `test/helpers/mocks.dart`: `MockApi`, `MockAuthRepository`,
  `MockAccountRepository`, `MockTransferRepository`, `MockTransactionRepository`,
  and `registerFallbacks()`.

Ask: *"Why does `FakeBankingApi` have a `clock` parameter?"* So tests control time without waiting (Session 2).
*"What would be hard to test if `ApiAuthRepository` created its own API inside the constructor?"* You could not replace the API.

### 0:40 — Live coding: first Mocktail test (25 min)

In `test/data/my_auth_repository_test.dart`:

```dart
import 'package:banking_lab/data/repositories/auth_repository.dart';
import 'package:banking_lab/data/session_store.dart';
import 'package:banking_lab/domain/models/auth_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mocks.dart';

void main() {
  late MockApi api;
  late SessionStore store;
  late ApiAuthRepository repository;

  const session = Session(token: 'token-1', customerName: 'Test');

  setUp(() {
    api = MockApi();
    store = SessionStore();
    repository = ApiAuthRepository(api, store);
  });

  test('verifyOtp stores the session', () async {
    // Arrange (stub)
    when(() => api.verifyOtp('otp-1', '123456')).thenAnswer((_) async => session);

    // Act
    await repository.verifyOtp(challengeId: 'otp-1', code: '123456');

    // Assert (state + interaction)
    expect(store.session, session);
    verify(() => api.verifyOtp('otp-1', '123456')).called(1);
  });
}
```

Talking points:

* Unstubbed calls on a Mocktail mock return `null`. For a method that returns
  a `Future`, the test then fails with a confusing type error. *"Stub everything your code calls."*
* `thenAnswer((_) async => value)` for Futures. Never use `thenReturn` with a Future.

### 1:15 — verify, verifyNever, failures (25 min)

Continue in the same file:

```dart
  test('logout clears the session and tells the server', () async {
    store.session = session;
    when(() => api.logout(any())).thenAnswer((_) async {});

    await repository.logout();

    expect(store.session, isNull);
    verify(() => api.logout('token-1')).called(1);
  });
```

Then demonstrate the **gotcha**. Write it wrong first:

```dart
  test('login propagates InvalidCredentialsException', () {
    when(() => api.login(any(), any())).thenThrow(const InvalidCredentialsException());

    expect(
      repository.login(username: 'demo', password: 'bad'),   // ❌ throws right here
      throwsA(isA<InvalidCredentialsException>()),
    );
  });
```

Run it. It errors instead of passing. Explain: `thenThrow` throws **synchronously**
when the method is called, so the exception escapes before `expect` gets a Future.
Fix by passing a closure:

```dart
    expect(
      () => repository.login(username: 'demo', password: 'bad'),
      throwsA(isA<InvalidCredentialsException>()),
    );
```

(Imports needed: `package:banking_lab/data/api/api_exceptions.dart`.)

Finally, `verifyNever`: with no session stored,
`ApiTransferRepository.submitTransfer` must throw `UnauthorizedException` and
never call `api.transfer`. Show `setUpAll(registerFallbacks)`: `any()` needs
a fallback value for custom types such as `TransferRequest`.

### 1:40 — Exercise (35 + 25 min)

Starter: `test/data/repositories_test.dart`. Instructions: STUDENT_GUIDE → **Session 3**.
Participants complete the auth tests (invalid credentials, OTP stores session,
failed OTP stores nothing, logout) and the transfer repository tests (token is
sent, no session → `verifyNever`, rejection propagates).

### Expected results in the student edition

All exercise tests **pass**: the repositories contain no training defect.
That is deliberate. Mocks test **the unit in isolation**, so a bug in
`FakeBankingApi` (D5) is invisible here. Ask: *"Our mocked test of
`verifyOtp` passes, yet in Session 2 we found expired OTPs are accepted. Why?"*
Because the mock replaced the code that has the bug. **Mocks verify
collaboration, not the collaborator.**

Typical mistakes:

* Forgetting `setUpAll(registerFallbacks)`. Error: *"A test tried to use `any` or `captureAny` on a parameter of type `TransferRequest`…"*
* `thenThrow` without a closure (see above).
* Verifying the wrong argument (`verify(() => api.logout(any()))` passes even if the token is wrong). Prefer the exact value.

### Instructor solutions

`test/data/repositories_test.dart` and `test/bloc/auth_cubit_test.dart` (a
preview of Session 4 using `MockAuthRepository`). Walk-through:
`instructor_docs/EXERCISE_SOLUTIONS.md` → Session 3.

### 2:50 — Debrief (10 min)

1. Pick one pair to show their `verifyNever` test and explain what it protects
   (no request without a session = no anonymous transfers).
2. Link to D5: run the app, 🐞 **Expired OTP**, sign in. The repository tests
   are green and the bug is still there. Only the Session 2 test against the fake catches it.
   Test pyramid lesson: mocks are fast but narrow, so you need several layers of tests.
3. 🐞 **Normal**, **Reset test data**.

### Optional advanced exercises

1. Test `ApiAccountRepository.openAccount` forwards `type` and `currency` with
   the token (`any(named: 'type')`, then verify exact values).
2. Use `captureAny()` to capture the `TransferRequest` passed to `api.transfer`
   and assert its `idempotencyKey`.
3. Write a hand-made **fake** `AuthRepository` (a class implementing the
   interface with an in-memory list). Compare it with the Mocktail version. Which is easier to read?
4. Write the AuthCubit test for invalid credentials with `MockAuthRepository` (preview of Session 4).

---

## Session 4 — State Management Testing (180 min)

### Learning objectives

1. Explain how a Cubit turns method calls into a sequence of states.
2. Write `blocTest` tests with `build`, `setUp`, `seed`, `act`, `expect`, `verify`.
3. Assert initial, loading, success and error states, including async transitions.
4. Use `isA<T>().having(...)` to assert only the fields that matter.
5. Test concurrency and retries (double tap, idempotency) at the state-management level.

### Agenda

| Time | Min | Block | Format |
|---|---|---|---|
| 0:00 | 10 | Recap: mocks; today: the cubit layer | Group |
| 0:10 | 25 | Cubits in BankingLab; states as a timeline; anatomy of `blocTest` | Talk |
| 0:35 | 30 | Live coding: `AccountsCubit` (loading → success / empty / failure) | Live coding |
| 1:05 | 10 | Break | |
| 1:15 | 20 | Live coding: `seed`, `having`, concurrency (`confirm()` twice) | Live coding |
| 1:35 | 40 | Exercise A: transfer workflow states | Pairs |
| 2:15 | 10 | Break | |
| 2:25 | 25 | Exercise B: history states and filters | Pairs |
| 2:50 | 10 | Debrief: reproduce D7, D8, D4 in the app | Group |

### 0:10 — Cubits and state timelines (25 min)

Draw the transfer timeline on the board:

```
form → (lookingUp) → review → submitting → success
                                         → failure   (rejected / network)
                                         → unknown   (timeout: BR-TR-11)
```

Key messages:

* A UI bug is often a **state** bug: a spinner that never stops is a state where `isLoading` stayed `true`.
* `blocTest` records every emitted state and compares the **whole list**. Missing
  or extra states fail the test.
* `seed` starts the cubit in a given state, so you don't replay the whole form to test `confirm()`.
* Use `expect: () => [...]` for the timeline, and `verify:` for the final state and mock interactions.

Ask: *"A transfer request timed out. Did the money move?"* Nobody knows. In
the timeout scenario our simulated server **executes** the transfer and loses
the response, so "failed" would be a lie. That is why `TransferStep.unknown` exists.

### 0:35 — Live coding: AccountsCubit (30 min)

Open `test/bloc/accounts_cubit_test.dart`, which is shipped to students as the worked example.
Delete the body and rebuild it live:

```dart
import 'package:banking_lab/core/errors/error_kind.dart';
import 'package:banking_lab/data/api/api_exceptions.dart';
import 'package:banking_lab/features/accounts/accounts_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mocks.dart';
import '../helpers/test_data.dart';

void main() {
  late MockAccountRepository repository;
  final accounts = [testAccount(id: 'a'), testAccount(id: 'b')];

  setUp(() => repository = MockAccountRepository());

  blocTest<AccountsCubit, AccountsState>(
    'emits [loading, success] when accounts load',
    setUp: () => when(() => repository.fetchAccounts()).thenAnswer((_) async => accounts),
    build: () => AccountsCubit(repository),
    act: (cubit) => cubit.load(),
    expect: () => [
      const AccountsState(status: AccountsStatus.loading),
      AccountsState(status: AccountsStatus.success, accounts: accounts),
    ],
  );

  blocTest<AccountsCubit, AccountsState>(
    'emits [loading, failure(network)] when the network fails',
    setUp: () => when(() => repository.fetchAccounts()).thenThrow(const NetworkException()),
    build: () => AccountsCubit(repository),
    act: (cubit) => cubit.load(),
    expect: () => const [
      AccountsState(status: AccountsStatus.loading),
      AccountsState(status: AccountsStatus.failure, error: ErrorKind.network),
    ],
  );
}
```

Steps:

1. Run; green. Remove the loading state from `expect` and run again: the diff output shows the exact sequence. Restore it.
2. Note that `thenThrow` is fine **here**, because the cubit calls the repository inside `try`.
3. Add the empty-state test (`thenAnswer((_) async => [])` → `AccountsStatus.empty`).

### 1:15 — seed, having, concurrency (20 min)

Show how to test `TransferCubit.confirm()` without filling the form:

```dart
  blocTest<TransferCubit, TransferState>(
    'success: [submitting, success]',
    setUp: () => when(() => repository.submitTransfer(any())).thenAnswer((_) async => receipt),
    build: buildCubit,
    seed: reviewed,                 // a state already at TransferStep.review
    act: (cubit) => cubit.confirm(),
    expect: () => [
      isA<TransferState>().having((s) => s.step, 'step', TransferStep.submitting),
      isA<TransferState>().having((s) => s.step, 'step', TransferStep.success),
    ],
  );
```

(`buildCubit`, `reviewed` and `receipt` are already in the starter
`test/bloc/transfer_cubit_test.dart`. Show them.)

Then show concurrency without solving the exercise:

```dart
act: (cubit) async {
  final first = cubit.confirm();
  final second = cubit.confirm();   // arrives while the first is in flight
  await Future.wait([first, second]);
},
verify: (_) => verify(() => repository.submitTransfer(any())).called(1),
```

**Teaching point (important):** in the starter, `buildCubit()` uses an id
generator that returns **unique** ids (`key-1`, `key-2`, …), like the real
app. If a test's generator always returned `'key-1'`, a retry test could never
detect a cubit that wrongly creates a new key on each attempt. *Test doubles
must be realistic in the property you are testing.*

### 1:35 — Exercise A: transfer workflow (40 min)

Starter: `test/bloc/transfer_cubit_test.dart`. STUDENT_GUIDE → **Session 4**, part A.
TODOs: business rejection, network error, **timeout** (derive the expected step
from BR-TR-11, not from the code), **double tap**, **retry keeps the same idempotency key** (`captureAny`).

### 2:25 — Exercise B: history (25 min)

Starter: `test/bloc/history_cubit_test.dart`. STUDENT_GUIDE → **Session 4**, part B.
TODOs: load failure (what happens to `isLoading`? BR-TH-05), status filter, clearing the filter.

### Expected results in the student edition

| Test | Result | Defect |
|---|---|---|
| success / rejection / network error | ✅ pass | |
| timeout → `TransferStep.unknown` | ❌ fail: second state is `failure` | **D8** |
| double `confirm()` → `submitTransfer` called once | ❌ fail: called 2 times | **D4** (no in-flight guard) |
| retry reuses the same key | ❌ fail: keys `key-2`, `key-3` | **D4** (new key per call) |
| history load success / filters | ✅ pass | |
| history load failure → `isLoading: false` | ❌ fail: `isLoading` stays `true` | **D7** |

If a pair's D4 retry test passes, check their id generator. They probably
replaced it with `() => 'key-1'`. Use that as the teaching point above.

### Instructor solutions

`test/bloc/transfer_cubit_test.dart`, `test/bloc/history_cubit_test.dart`,
`test/bloc/open_account_cubit_test.dart` (also D6 at cubit level). Walk-through:
`instructor_docs/EXERCISE_SOLUTIONS.md` → Session 4.

### 2:50 — Debrief: reproduce in the app (10 min)

1. **D7**: 🐞 **Network error** → dashboard → **History**. The spinner never stops,
   and there is no error and no *Try again*. Back, 🐞 **Normal**.
2. **D8**: 🐞 **Timeout** → CliQ transfer of `10` to `AHMAD` from Savings JOD → Confirm.
   The app shows "Transfer not completed". Switch to 🐞 **Normal**, go back, pull to refresh:
   the balance **dropped by 10**. The customer was told it failed, but the money moved.
3. **D4**: repeat step 2, but after "Transfer not completed" switch to **Normal** and press
   **Try again**. Open History: **two** transfers of 10. The retry used a new
   idempotency key, so the server could not detect the duplicate.
4. 🐞 **Reset test data**.

Message: *"D4 and D8 together are the classic double-debit incident. Both
are caught by state tests that run in milliseconds."*

### Optional advanced exercises

1. Test `TransferCubit.review()` for CliQ: the repository's `lookupRecipient`
   is called with the input, and a malformed recipient never calls it (`verifyNever`).
2. Test `OpenAccountCubit`: Current + JOD (already owned) must give
   `OpenAccountFailure.duplicateAccount` without reaching review. *(Preview of D6.)*
3. Write a `blocTest` with `wait:` and a delayed `thenAnswer` to observe the loading state.
4. Test `AuthCubit.sessionExpired()` emits the `unauthorized` error and calls `logout()` once.

---

## Session 5 — Widget Testing (180 min)

### Learning objectives

1. Pump a single screen with its dependencies and mock repositories.
2. Find widgets by **key**, text and type; explain why keys are preferred.
3. Use `pump` vs `pumpAndSettle` correctly.
4. Simulate input (`enterText`, `tap`), dropdowns, scrolling (`ensureVisible`) and dialogs.
5. Test asynchronous UI with a `Completer` (e.g. a double tap while a request is in flight).

### Agenda

| Time | Min | Block | Format |
|---|---|---|---|
| 0:00 | 10 | Recap; where widget tests sit in the pyramid | Group |
| 0:10 | 25 | WidgetTester, finders, keys, pump vs pumpAndSettle | Talk + demos |
| 0:35 | 30 | Live coding: Open Account screen (selection error, dialog) | Live coding |
| 1:05 | 10 | Break | |
| 1:15 | 20 | Live coding: transfer form (dropdown `.last`, `enterText`, Completer) | Live coding |
| 1:35 | 40 | Exercise A: Open Sub-Account screen | Pairs |
| 2:15 | 10 | Break | |
| 2:25 | 25 | Exercise B: transfer screen | Pairs |
| 2:50 | 10 | Debrief: reproduce D6 in the app | Group |

### 0:10 — Concepts (25 min)

Key messages:

* A widget test renders a widget tree **without a device**. It is fast and deterministic.
* **Finders**: `find.byKey(AppKeys.openAccountContinueButton)` (preferred: works in
  Arabic and English and survives copy changes), `find.text(...)` (use for asserting messages),
  `find.byType(...)`.
* `lib/core/keys.dart` is the contract between the app and the tests. Show it.
* `pump()` = one frame. `pumpAndSettle()` = frames until nothing is animating
  (dialogs, page transitions). `pumpAndSettle` **times out** if something animates
  forever, such as a spinner that never stops (that is how D7 shows up in widget tests).
* `test/helpers/pump_app.dart` → `pumpScreen(tester, screen, accounts: mockRepo)`
  wraps the screen with translations, theme, `AppDependencies` and cubits, so you can
  replace any repository with a mock.

### 0:35 — Live coding: Open Account screen (30 min)

```dart
import 'package:banking_lab/core/keys.dart';
import 'package:banking_lab/core/money/currency.dart';
import 'package:banking_lab/data/api/seed_data.dart';
import 'package:banking_lab/domain/models/account.dart';
import 'package:banking_lab/features/open_account/open_account_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mocks.dart';
import '../helpers/pump_app.dart';
import '../helpers/test_data.dart';

void main() {
  late MockAccountRepository repository;

  setUpAll(registerFallbacks);
  setUp(() => repository = MockAccountRepository());

  testWidgets('Savings USD: confirm dialog -> account opened', (tester) async {
    final created = testAccount(
      id: 'acc-new', type: AccountType.savings, currency: Currency.usd, balance: '0');
    when(() => repository.openAccount(type: AccountType.savings, currency: Currency.usd))
        .thenAnswer((_) async => created);
    await pumpScreen(tester, OpenAccountScreen(existing: SeedData.accounts()),
        accounts: repository);

    await tester.tap(find.byKey(AppKeys.openAccountType('savings')));
    await tester.tap(find.byKey(AppKeys.openAccountCurrency('usd')));
    await tester.pump();
    await tester.tap(find.byKey(AppKeys.openAccountContinueButton));
    await tester.pumpAndSettle();                         // dialog animation

    expect(find.byKey(AppKeys.openAccountConfirmDialog), findsOneWidget);

    await tester.tap(find.byKey(AppKeys.openAccountConfirmButton));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.openAccountSuccess), findsOneWidget);
    verify(() => repository.openAccount(type: AccountType.savings, currency: Currency.usd))
        .called(1);
  });
}
```

Talking points:

1. Replace `pumpAndSettle` after Continue with `pump()`: the dialog may not be
   found yet. Discuss why.
2. The dialog lives in a new route, but its widgets are still found by key.
3. Ask: *"How would you prove that **Cancel** does not open an account?"* With `verifyNever`.

### 1:15 — Live coding: transfer form helpers (20 min)

Show the `fillOwnTransfer` helper already in the starter
`test/widget/transfer_screen_test.dart`:

* Tapping a `DropdownButton` opens a menu where each item exists **twice**
  (the button's copy and the menu's copy), so tap `find.byKey(...).last`.
* `enterText` on `AppKeys.transferAmountField`.
* The history filter chips scroll horizontally. A chip off-screen must be brought in
  with `await tester.ensureVisible(finder)` before tapping, otherwise you get a "tap missed" warning.

Then the double-tap technique (do not complete the exercise for them):

```dart
final pending = Completer<BankTransaction>();          // import 'dart:async'
when(() => repository.submitTransfer(any())).thenAnswer((_) => pending.future);
// ... fill the form, reach review ...
await tester.tap(find.byKey(AppKeys.transferConfirmButton));
await tester.tap(find.byKey(AppKeys.transferConfirmButton), warnIfMissed: false);
pending.complete(testTransaction(type: TransactionType.ownTransfer));
await tester.pumpAndSettle();
```

Explain: the Completer keeps the request "in flight". Both taps happen before a
rebuild. `warnIfMissed: false` silences the warning if the button is already disabled.

### 1:35 — Exercise A: Open Sub-Account screen (40 min)

Starter: `test/widget/open_account_screen_test.dart`. STUDENT_GUIDE → **Session 5**, part A.
TODOs: Savings + USD opens the dialog; Confirm shows success; Cancel calls
nothing; **Current + JOD** (already owned) must be rejected (BR-SA-03).

### 2:25 — Exercise B: transfer screen (25 min)

Starter: `test/widget/transfer_screen_test.dart`. STUDENT_GUIDE → **Session 5**, part B.
TODOs: amount 0, malformed CliQ recipient, double tap, timeout message.

### Expected results in the student edition

| Test | Result | Defect |
|---|---|---|
| no selection → validation message; Savings USD dialog/confirm/cancel | ✅ pass | |
| **Current + JOD** shows an error and no dialog | ❌ fail: the dialog appears | **D6** (`currency.code` 'JOD' compared with `currency.name` 'jod') |
| amount 0 stays on the form | ❌ fail: the review step is shown | **D2** |
| malformed CliQ recipient `12` | ✅ pass | |
| double tap submits once | ❌ fail: called 2 times | **D4** |
| timeout does not show "Transfer not completed" | ❌ fail | **D8** |

Note for the room: D2, D4 and D8 were already found at lower levels. Seeing them
again at widget level shows how the **same requirement** can be tested at several
pyramid levels, and why the lower, cheaper level should catch it first.

### Instructor solutions

`test/widget/open_account_screen_test.dart`, `test/widget/transfer_screen_test.dart`,
`test/widget/history_screen_test.dart` (D7 at UI level, filters, details,
`ensureVisible`). Walk-through: `instructor_docs/EXERCISE_SOLUTIONS.md` → Session 5.

### 2:50 — Debrief: reproduce D6 in the app (10 min)

1. Dashboard → **Open account** → **Current account** + **JOD** → Continue.
   Expected: "You already have an account of this type in this currency."
   Actual: the confirmation dialog appears.
2. Confirm → back on the dashboard there are **two** Current JOD accounts.
3. Show the root cause briefly (`a.currency.code == currency.name`): a
   case-sensitivity bug that type-safe enum comparison avoids. Leave the fix for Session 7.
4. 🐞 **Reset test data**.

### Optional advanced exercises

1. History screen: tap the **Pending** filter chip and assert only pending items remain;
   tap a transaction and assert the details status text.
2. Pump the Open Account screen in Arabic (`locale: const Locale('ar')`) and assert
   `Directionality.of(...)` is RTL. Your key-based finders should work unchanged.
3. Pump the transfer screen with `themeMode: ThemeMode.dark` and check nothing overflows
   (`tester.takeException()` is `null`).
4. Write a widget test proving the history screen shows an error with *Try again*
   (not a spinner) when the repository throws (D7 at UI level).

---

## Session 6 — Golden and Integration Testing (180 min)

### Learning objectives

By the end of the session participants can:

1. Explain what a golden test protects (pixels) and when it is worth the maintenance cost.
2. Write a golden test for a component in four variants: English/Arabic × light/dark.
3. Create, review and update golden images (`--update-goldens`) and read a golden failure.
4. Write an `integration_test` journey that drives the real app on Windows (or an emulator).
5. Recognise the limits of each level (machine-sensitive pixels, slow device runs).

### Agenda

| Time | Min | Block | Format |
|---|---|---|---|
| 0:00 | 10 | Recap; the top of the pyramid | Group |
| 0:10 | 20 | Golden tests: what, why, risks | Talk + image review |
| 0:30 | 30 | Live coding: AccountCard golden in 4 variants | Live coding |
| 1:00 | 10 | Break | |
| 1:10 | 35 | Exercise A + B: ReceiptCard and TransactionTile goldens | Pairs |
| 1:45 | 25 | Integration tests: live run of the full journey | Live demo + code reading |
| 2:10 | 10 | Break | |
| 2:20 | 30 | Exercise C: pending CliQ journey | Pairs |
| 2:50 | 10 | Debrief: the RTL bug and the double-debit journey | Group |

### 0:10 — Golden tests: what, why, risks (20 min)

Key messages:

* A golden test renders a widget and compares it **pixel by pixel** with a
  reference PNG committed to the repo. It catches visual regressions no
  `expect(find.text(...))` would: wrong colours in dark mode, mirrored icons in
  Arabic, overflow, a missing hold line on a balance card.
* It does **not** prove behaviour. Keep goldens for a few stable, high-value
  components. BankingLab has three: balance card, receipt, history row.
* **Variants matter in a Jordanian banking app.** Every component is captured in
  English and Arabic (RTL), light and dark: 4 images per component.
* **Goldens are machine-sensitive.** Font rasterisation differs slightly between
  Windows, macOS and Linux. Two defences in this repo:
  * `test/golden/flutter_test_config.dart` loads **Roboto and Material Icons from
    the Flutter SDK** (`$FLUTTER_ROOT/bin/cache/artifacts/material_fonts`), so text
    and icons are real instead of the default box font. Arabic glyphs are **not**
    in Roboto and still render as boxes. The golden still verifies the RTL
    **layout** (mirroring, alignment).
  * A tolerant comparator accepts up to **0.5%** different pixels
    (`goldenTolerance = 0.005`).
* Rule: generate goldens on **the same OS that CI uses**. Session 8 decides that;
  until then we generate on the training PCs (Windows).

Show three committed images from `test/golden/goldens/`: `account_card_en_dark.png`,
`receipt_card_en_light.png`, `transaction_tile_ar_dark.png`. Ask: *"What would you
check by eye on each one?"*

### 0:30 — Live coding: AccountCard golden (30 min)

Walk through the harness first (`test/golden/golden_harness.dart`, already in the repo):

```dart
enum GoldenVariant {
  enLight(Locale('en'), ThemeMode.light),
  enDark(Locale('en'), ThemeMode.dark),
  arLight(Locale('ar'), ThemeMode.light),
  arDark(Locale('ar'), ThemeMode.dark);
  // ...
  String get suffix => '${locale.languageCode}_${themeMode.name}';
}

// pumpGolden(tester, child, variant: ..., surface: Size(400, 300))
// wraps `child` in MaterialApp + theme + translations, centred inside
// RepaintBoundary(key: goldenKey, ...), with devicePixelRatio 1.0.
```

Then type the test (this is `test/golden/account_card_golden_test.dart`, shipped to students):

```dart
@Tags(['golden'])
library;

import 'package:banking_lab/core/money/currency.dart';
import 'package:banking_lab/core/money/money.dart';
import 'package:banking_lab/domain/models/account.dart';
import 'package:banking_lab/features/accounts/widgets/account_card.dart';
import 'package:flutter_test/flutter_test.dart';

import 'golden_harness.dart';

void main() {
  // A card WITH a hold, so the "Current balance" line is also captured.
  const account = Account(
    id: 'acc-golden',
    number: 'JO71BLAB0000000010012001',
    type: AccountType.current,
    currency: Currency.jod,
    balance: Money(2500000, Currency.jod),
    availableBalance: Money(2450000, Currency.jod),
  );

  for (final variant in GoldenVariant.values) {
    testWidgets('AccountCard ${variant.suffix}', (tester) async {
      await pumpGolden(tester, const AccountCard(account: account), variant: variant);

      await expectLater(
        find.byKey(goldenKey),
        matchesGoldenFile('goldens/account_card_${variant.suffix}.png'),
      );
    });
  }
}
```

Steps and talking points:

1. Run `flutter test test/golden/account_card_golden_test.dart`: **green**, because the
   images already exist.
2. **Break it on purpose.** In `lib/features/accounts/widgets/account_card.dart`
   change `const SizedBox(height: 20)` to `30` and run again. Four failures. Open the
   `test/golden/failures/` folder: `*_masterImage.png`, `*_testImage.png`,
   `*_isolatedDiff.png`, `*_maskedDiff.png`. Read the diff together. **Revert.**
3. Show regeneration: `flutter test --update-goldens test/golden`. Stress: **never**
   run `--update-goldens` to make a red test green without reviewing the image
   diff in the pull request. That would be the visual version of changing the
   expected value to match a bug (Session 1).
4. Tags: `@Tags(['golden'])` lets CI run or skip goldens separately
   (`flutter test --exclude-tags golden`). Preview of Session 8.
5. Deterministic data: fixed amounts, fixed account number, no `DateTime.now()`.

### 1:10 — Exercises A + B: ReceiptCard and TransactionTile goldens (35 min)

Starters: `test/golden/receipt_card_golden_test.dart` and
`test/golden/transaction_tile_golden_test.dart`. STUDENT_GUIDE → **Session 6**, parts A and B.

The reference PNGs are already in `test/golden/goldens/` in the student repo, so a
correctly written test passes **without** `--update-goldens`. If a pair's test fails,
ask them to open the diff before regenerating. Usually their data differs, for
example a different date or reference.

### 1:45 — Integration tests (25 min)

Key messages:

* `integration_test` runs the **real app** on a real target (Windows desktop here,
  an emulator from Session 9). Real rendering, real navigation, real async
  timing. Slowest and most expensive level, so **few** tests and only for
  critical journeys.
* Same `WidgetTester` API as widget tests, plus
  `IntegrationTestWidgetsFlutterBinding.ensureInitialized()`.
* We still use the simulated backend, with a **short real latency** (150 ms) so loading
  states actually happen (`integration_test/helpers.dart` → `launchApp`).

Read `integration_test/helpers.dart` together:

* `launchApp`, `signIn`, `availableBalanceOf`, `selectDropdownItem`.
* `tapVisible` uses `scrollUntilVisible`. On a small desktop window `ListView` only
  **builds** the visible children. `ensureVisible` needs the widget to exist, so
  the first version of this helper failed with `Bad state: No element`. Show that
  error. It is a classic integration-test surprise.

Run the shipped journey live (`integration_test/app_journey_test.dart`):

```bash
flutter test integration_test/app_journey_test.dart -d windows
```

The journey: login → open Savings USD → transfer 100 JOD Current → Savings →
balances `JOD 2,350.000` / `JOD 10,100.000` → History newest row `-JOD 100.000` →
details "Successful". It takes about 8 seconds after the build and passes in both editions.

**Windows limitation:** run integration files **one at a time** on desktop. Running
the folder (`flutter test integration_test -d windows`) makes the second app
launch fail with *"Unable to start the app on the device"*. On an Android
emulator the folder runs fine.

### 2:20 — Exercise C: pending CliQ journey (30 min)

Starter: `integration_test/cliq_journey_test.dart`. STUDENT_GUIDE → **Session 6**, part C.

Students automate: sign in → `deps.scenario.scenario = ApiScenario.pendingTransfers` →
CliQ JOD 20.000 to `SARA22` → receipt status **Pending** → Current JOD available
`JOD 2,430.000` → History → **Pending** filter shows the transfer.

Hint for stuck pairs: `final deps = await launchApp(tester);` gives access to the
scenario controller, and `find.byKey(AppKeys.historyFilter('pending'))`.

### Expected results in the student edition

| Test | Result | Why |
|---|---|---|
| `account_card_golden_test.dart` (4 variants) | ✅ pass | Shipped example |
| ReceiptCard / TransactionTile goldens (student-written) | ✅ pass if data matches the reference images | No defect in these widgets |
| `app_journey_test.dart` | ✅ pass | Journey avoids every defect |
| `cliq_journey_test.dart` (student-written) | ✅ pass | Pending flow is correct |
| Instructor demo `timeout_journey_test.dart` (copied in) | ❌ fails: `Found 0 widgets with key [<'transfer.unknown'>]` | **D8** (and D4 behind it) |

### Instructor solutions

* Goldens: `test/golden/receipt_card_golden_test.dart` (4 variants + a pending
  variant) and `test/golden/transaction_tile_golden_test.dart` in the instructor repo.
* Journey: `integration_test/cliq_journey_test.dart` in the instructor repo.
* Walk-through: `instructor_docs/EXERCISE_SOLUTIONS.md` → Session 6.

### 2:50 — Debrief: the RTL bug and the double-debit journey (10 min)

1. **A real bug found by a golden.** Open `test/golden/goldens/transaction_tile_ar_dark.png`.
   The pending row reads `…Ahmad Saleh (AHM`: the Latin CliQ name is truncated
   **at the wrong end** and the parentheses are reordered by the bidi algorithm.
   This was not planted. The golden found it while the course was being built.
   No `find.text` assertion would have noticed. Ask: *"Is this a test bug or an app bug?"*
   (App bug: Latin identifiers inside RTL text need explicit direction.)
2. **Double debit, end to end.** In the student repo, copy the instructor's
   `integration_test/timeout_journey_test.dart` in and run it on Windows. It fails at
   `transfer.unknown`. Then reproduce it by hand: 🐞 **Timeout** → CliQ 10 JOD to `AHMAD` →
   "Transfer not completed" → 🐞 **Normal** → Try again → History shows **two** debits.
   *"This is what an integration test is for: one test, two defects, a real customer impact."*
3. 🐞 **Reset test data**. Next session we fix defects test-first.

### Optional advanced exercises

1. **Fix the RTL bug.** In `TransactionTile` (`lib/features/history/history_screen.dart`)
   render the CliQ counterparty with an explicit direction, e.g.
   `Text(label, textDirection: TextDirection.ltr, ...)`, or wrap the identifier in
   Unicode directional isolates (`'⁦$name⁩'`). Run `flutter test test/golden`
   (expect the Arabic tile goldens to fail), review the diff, then `--update-goldens`
   and commit the new images **with** the code change.
2. Add a golden for `StatusBadge` (`lib/shared/widgets/status_badge.dart`) for all
   three statuses in one image.
3. Add a fifth variant to `GoldenVariant` with a larger text scale
   (`MediaQuery(data: ...copyWith(textScaler: TextScaler.linear(1.3)))`) and look for overflow.
4. Write an integration test for session expiry: sign in, switch 🐞 to **Session expired (401)**,
   pull to refresh, assert the login screen and its error message.

---

## Session 7 — TDD and Code Quality (180 min)

### Learning objectives

By the end of the session participants can:

1. Apply Red → Green → Refactor to fix a defect, starting from a failing test.
2. Explain why a regression test is kept forever and named after the defect.
3. Measure line coverage, read the report, and close real gaps (not just raise the number).
4. Use `flutter analyze` and coverage thresholds as **quality gates**.
5. Explain what coverage does **not** prove.

### Agenda

| Time | Min | Block | Format |
|---|---|---|---|
| 0:00 | 10 | Recap: the failing tests we have collected since Session 1 | Group |
| 0:10 | 20 | TDD: Red, Green, Refactor; regression tests | Talk |
| 0:30 | 30 | Live coding: fix D3 test-first | Live coding |
| 1:00 | 10 | Break | |
| 1:10 | 35 | Exercise A: fix D8 test-first (then D2 / D1 if time) | Pairs |
| 1:45 | 20 | Coverage: measure, read, define scope; quality gates | Talk + demo |
| 2:05 | 10 | Break | |
| 2:15 | 30 | Exercise B: reach the 80% gate; `flutter analyze` clean | Pairs |
| 2:45 | 15 | Debrief: what coverage does not prove; preview of CI | Group |

### 0:10 — TDD and regression tests (20 min)

Key messages:

* **Red**: write (or run) a test that fails *for the right reason*: it encodes the
  business requirement and the app breaks it.
* **Green**: make the **smallest** change that passes. No extra features.
* **Refactor**: improve the code with the tests green, then run *all* tests.
* A **regression test** proves a fixed bug stays fixed. Name it after the defect or
  requirement (`'daily limit includes the new amount (BR-TR-07)'`), keep it forever,
  and never delete it to make a build green.
* Participants already have red tests from Sessions 1, 2, 4 and 5 (D2, D1, D3, D5, D4,
  D7, D8, D6). Today they turn red into green.

Ask: *"Which of your failing tests from earlier sessions would you fix first in a
real bank, and why?"* (Usually D3, D4/D8: direct financial loss.)

### 0:30 — Live coding: fix D3 test-first (30 min)

Work in the **student repo** (it contains the defect).

1. **Red.** Run the boundary test the class wrote in Session 2 (or type it now):

   ```dart
   test('rejects 0.001 above the daily limit (BR-TR-07)', () {
     expect(
       rules.validateDailyLimit(usedToday: jod('3500'), amount: jod('1500.001')),
       TransferFailure.dailyLimitExceeded,
     );
   });
   ```

   ```bash
   flutter test test/unit/transfer_rules_test.dart --name "daily limit"
   ```

   It fails with `Expected: TransferFailure:<TransferFailure.dailyLimitExceeded>  Actual: <null>`.
   Read the message aloud: this is the requirement talking.

2. **Green.** Open `lib/domain/rules/transfer_rules.dart`:

   ```dart
   // before
   if (usedToday > cliqDailyLimit) return TransferFailure.dailyLimitExceeded;
   // after: the smallest change that satisfies BR-TR-07
   if (usedToday + amount > cliqDailyLimit) return TransferFailure.dailyLimitExceeded;
   ```

   Re-run, and it's green. Then run the **exactly at the limit** test (3,500 + 1,500 =
   5,000 → allowed) to show the fix did not over-correct (`>=` would break it).

3. **Refactor.** Optional and small. For example, extract the total so the intent is
   obvious:

   ```dart
   final totalToday = usedToday + amount;
   if (totalToday > cliqDailyLimit) return TransferFailure.dailyLimitExceeded;
   ```

   Run **everything**: `flutter test`. Nothing else may turn red.

4. Prove it in the app: CliQ JOD 2,000.000 from Savings JOD to `AHMAD` (3,500 already
   used today) → "This transfer exceeds your daily CliQ limit."

5. Commit with the test and the fix together:
   `git commit -am "Fix daily CliQ limit to include the new amount (BR-TR-07)"`.

### 1:10 — Exercise A: fix D8 test-first (35 min)

STUDENT_GUIDE → **Session 7**, part A.

1. **Red.** Use the timeout test from Session 4 (`test/bloc/transfer_cubit_test.dart`,
   "ApiTimeoutException → unknown"). It fails: the second state is `failure`.
2. **Green.** In `lib/features/transfers/transfer_cubit.dart`, `confirm()`. The
   `TransferStep.unknown` step and the "Transfer status unknown" screen
   (`_UnknownView` in `transfer_screen.dart`) **already exist** in the student app.
   Only the handling is missing. Add a specific clause **before** the generic `catch`:

   ```dart
   } on ApiTimeoutException {
     emit(state.copyWith(step: TransferStep.unknown, error: () => ErrorKind.timeout));
   } catch (e) {
     emit(state.copyWith(step: TransferStep.failure, error: () => errorKindOf(e)));
   }
   ```

3. Run all tests, then the widget test from Session 5 ("a timeout does not show
   'Transfer not completed'").
4. Discussion: D8 is fixed, but **Check status** still re-sends with a *new*
   idempotency key (D4). Fast pairs continue with D4 (reuse `state.idempotencyKey`,
   add the `submitting` guard). Then D2 and D1 if time allows.

Circulate and watch for:

* Pairs that "fix" the test instead of the code: send them back to BR-TR-11.
* Fixes larger than needed (rewriting the cubit). Green means *minimal*.
* Forgetting to run the whole suite after the fix.

### 1:45 — Coverage and quality gates (20 min)

```bash
flutter test --coverage          # writes coverage/lcov.info
dart run tool/coverage.dart      # report + gate (default 80%)
```

Explain the tool (`tool/coverage.dart`):

* **Scope "logic" (default, used by the gate):** `lib/core/money`, `lib/core/errors`,
  `lib/domain`, `lib/data/repositories`, `lib/data/session_store.dart` and every
  `*_cubit.dart`. This is the **client business logic**, where banking defects live.
* The simulated server `lib/data/api` is **excluded**: in a real bank it is a separate
  system with its own tests. UI files are excluded from the gate because smoke tests
  inflate their numbers without asserting much.
* `--scope=app` reports all of `lib/` (minus generated translations, `main.dart` and the
  debug selector). `--files` lists every file. `--min=85` changes the threshold.
* Exit code **1** below the threshold. That is what makes it a *gate*. CI (Session 8)
  will block a merge on it.

Verified numbers to show:

| Edition | Logic scope | App scope |
|---|---|---|
| Student baseline (before any exercise) | **61.2% → FAILS** | 56.1% |
| Instructor (complete reference tests) | **93.0% → PASSES** | ~93% |

Files below 80% in the student baseline include `settings_cubit.dart` (20%),
`transfer_cubit.dart`, `auth_cubit.dart`, the models in `lib/domain/models/` and
`error_kind.dart`. Students who completed Sessions 2–5 will already be higher. Ask
them to run the tool and compare with a neighbour.

Second gate: `flutter analyze` must report **No issues found!**. `analysis_options.yaml`
enables `strict-casts` and `strict-raw-types`. Show one finding: add
`final int x = jsonDecode('1');` (with `import 'dart:convert';`) anywhere in `lib/`,
run `flutter analyze` and read the implicit-downcast error, then remove it.

### 2:15 — Exercise B: reach the gate (30 min)

STUDENT_GUIDE → **Session 7**, part B. Starter: `test/bloc/settings_cubit_test.dart`
(skipped TODOs for `SettingsCubit`).

1. Run the coverage report and pick the **riskiest** uncovered file first, not the easiest.
2. Write tests that assert **behaviour** (state sequences, error mapping), not tests
   that only execute lines.
3. Target: `dart run tool/coverage.dart` prints `PASSED: minimum 80%`, and
   `flutter analyze` is clean.

### Expected results in the student edition

| Step | Result |
|---|---|
| D3 regression before the fix | ❌ `Actual: <null>` |
| D3 after the fix | ✅ and "exactly at the limit" still ✅ |
| D8 regression before / after | ❌ second state `failure` → ✅ `unknown` |
| `dart run tool/coverage.dart` at the start (no exercises done) | `61.2%`, `FAILED`, exit code 1 |
| After SettingsCubit tests + Sessions 2–5 exercises | ≥ 80%, `PASSED` |
| `flutter analyze` | `No issues found!` |

### Instructor solutions

* D3 / D8 fixes: the instructor repo's `lib/domain/rules/transfer_rules.dart` and
  `lib/features/transfers/transfer_cubit.dart` (the correct code), and
  `instructor_docs/BUG_CATALOG.md` → D3, D8 (and D4, D2, D1 for fast pairs).
* Coverage: `test/bloc/settings_cubit_test.dart` in the instructor repo, plus all
  reference tests (instructor logic coverage 93.0%).
* Walk-through: `instructor_docs/EXERCISE_SOLUTIONS.md` → Session 7.

### 2:45 — Debrief: what coverage does not prove (15 min)

1. Show that D3 lived in a file with high coverage in Session 2 (the rule ran;
   nobody asserted the boundary). **Coverage measures execution, not verification.**
2. Show a "coverage-only" test (`test('runs', () { rules.validateAmount(jod('1')); });`).
   It raises the number and catches nothing. Ask the room why it is worse than no test.
3. Gates are only useful when automated. Next session: GitHub Actions runs
   `flutter analyze`, `flutter test` and `dart run tool/coverage.dart` on every pull
   request, and branch protection blocks the merge when any of them fails.

### Optional advanced exercises

1. Fix D6 test-first using the Session 5 widget test as the red test. Then add a unit
   test in `test/unit/` that would have caught it without a UI.
2. Raise the gate to `--min=90` locally and see which files block it.
3. Run `dart run tool/coverage.dart --scope=app --files` and explain why some screens
   are low and whether that matters.
4. TDD a **new** rule from scratch: "a single CliQ transfer may not exceed JOD 2,000.000"
   (BR-TR-13, invented for the exercise). Write the failing test first, then the code in
   `TransferRules.validateCliqTransfer`, then a widget test for the message.

---

## Session 9 — Continuous Delivery (180 min)

### Learning objectives

1. Explain environments and why dev and staging are separate apps.
2. Configure and run Flutter flavors, and read the flavor in Dart (`appFlavor`).
3. Build release APK and AAB files and know when each is used.
4. Sign an Android app safely: keystore, `key.properties`, `.gitignore`, GitHub Secrets.
5. Run a release pipeline: tests → approval → signed build → Firebase App Distribution.
6. Describe Fastlane, iOS signing and TestFlight at an overview level.

### Before class

- [ ] Android SDK command-line tools installed and licences accepted on your machine (`flutter doctor` shows no Android ✗).
- [ ] A Firebase project with Android apps `com.bankinglab.banking_lab.staging` (and `.dev`), a `testers` group, and a service account with **Firebase App Distribution Admin** (CI/CD guide §11).
- [ ] On the course repository: secrets `FIREBASE_SERVICE_ACCOUNT`, and `FIREBASE_APP_ID` as an environment secret of `staging`; `staging` environment with you as a required reviewer.
- [ ] Your own upload keystore ready to demo (never show the password on the projector).
- [ ] App Tester installed on a demo phone, signed in with a tester email.

### Agenda

| Time | Min | Block |
|---|---|---|
| 0:00 | 15 | Recap Session 8; why "it works on my machine" is not a release |
| 0:15 | 25 | Environments and flavors: Gradle `productFlavors`, `appFlavor`, `AppConfig` |
| 0:40 | 20 | Live: `flutter run --flavor dev` and `--flavor staging` side by side |
| 1:00 | 10 | Break |
| 1:10 | 30 | APK vs AAB; signing; keystore; `key.properties`; GitHub Secrets |
| 1:40 | 25 | Live: the Release workflow, from approval to the tester's phone |
| 2:05 | 10 | Break |
| 2:15 | 35 | Exercise parts A–D (pairs) |
| 2:50 | 10 | Fastlane / iOS / TestFlight overview, wrap-up |

### Explanations

**Environments (0:15).** A bank never tests on production. Show the table
in CI/CD guide §8. Ask why staging hides the 🐞 menu. *Answer: testers must
see what customers will see.*

**Flavors in code.** Walk through `android/app/build.gradle.kts`:
`flavorDimensions`, each `create(...)` with `applicationIdSuffix`,
`versionNameSuffix` and `resValue("string", "app_name", ...)`, plus the
manifest's `android:label="@string/app_name"`. Then
`lib/core/config/app_config.dart`: `appFlavor` → `AppConfig.fromFlavor` →
`AppDependencies.create(config:)` → `AppBarActions` and the `Banner` in
`app.dart`. Show `test/unit/app_config_test.dart`: configuration is code, so
it is tested.

**Signing (1:10).** The analogy: the keystore is the bank's official stamp.
Lose it and you can never issue another update; leak it and anyone can
forge one. Show `build.gradle.kts` reading `key.properties` and the
debug-key fallback. Show `android/.gitignore`. Generate a keystore live
(`keytool`, CI/CD guide §9.1). Convert it to base64 and add the secrets.

**Release workflow (1:40).** Open `.github/workflows/release.yml` and point out:
- `uses: ./.github/workflows/ci.yml`: nothing is built unless every test passes;
- `environment:`: where the approval happens;
- the step that restores the secrets into files at runtime;
- `--build-number ${{ github.run_number }}`: version codes must increase;
- the Firebase step guarded by `HAS_FIREBASE`.

Run it, approve it, show the email and the App Tester install.

### Expected results / solutions

See `instructor_docs/EXERCISE_SOLUTIONS.md` → Session 9.

### Optional advanced exercises

1. Add a third flavor `prod` with no banner and hide the 🐞 menu. Which tests need to change?
2. Make the release workflow also publish the AAB to Google Play's internal track with Fastlane (CI/CD guide §12).
3. Add `--obfuscate --split-debug-info=build/symbols` to the release build and upload the symbols as an artifact. Why does a bank care?

### Fastlane, iOS and TestFlight (overview only)

Use CI/CD guide §12. Key messages: the iOS equivalents of keystore and
flavor are certificate + provisioning profile and scheme; iOS builds need
macOS; TestFlight builds go through a short Apple review. No hands-on
exercise.

---

## Sessions 8 and 10

Session 8 uses docs/CI_CD_GUIDE.md sections 1-7 (CI, branch protection, the regression pull request). Session 10 materials arrive next.
