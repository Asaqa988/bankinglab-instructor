# Instructor Guide (INSTRUCTOR ONLY)

## 0. Repositories and editions

| Edition | Location | Contents |
|---|---|---|
| Instructor | `bankinglab/instructor` (private) | Correct code, `// @defect` markers, reference tests, `instructor_docs/`, `student_overlay/`, `tool/make_student.dart` |
| Student | `bankinglab/student` (generated) | Defective code (D1–D3 now), starter tests, shared `docs/` only |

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

## Sessions 2–10

Per-session guides (objectives, 180-minute agendas, live coding, exercises,
solutions and advanced exercises) are added in Phases B–D. Session titles and
scope are in `docs/TRAINING_PLAN.md`.
