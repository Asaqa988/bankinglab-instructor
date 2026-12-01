# Student Guide

## 1. Setup (do this before Session 1 if you can — 15 minutes)

### 1.1 Required

| Tool | Check | Expected |
|---|---|---|
| Flutter SDK 3.47+ (stable) | `flutter --version` | `Flutter 3.47.x • channel stable` |
| Git | `git --version` | any recent version |
| IDE | VS Code with *Flutter* extension, or Android Studio with *Flutter* plugin | — |

### 1.2 Get the project

```bash
git clone <course-repository-url> banking_lab
cd banking_lab
flutter pub get
```

### 1.3 Verify

```bash
flutter analyze
flutter test
```

Expected: `No issues found!` and a summary line `All tests passed!` (some
exercise tests are marked *skipped* — that is normal).

### 1.4 Run the app

Pick one target:

```bash
flutter devices                 # list targets
flutter run -d windows          # Windows desktop (needs Visual Studio C++ workload)
flutter run -d edge             # or -d chrome
flutter run -d emulator-5554    # Android emulator
```

### 1.5 Android setup (needed from Session 9; optional before)

```bash
flutter doctor
```

If you see `cmdline-tools component is missing`:
Android Studio → *Settings* → *Languages & Frameworks* → *Android SDK* →
*SDK Tools* tab → tick **Android SDK Command-line Tools (latest)** → Apply.

Then accept licences:

```bash
flutter doctor --android-licenses
```

Create an emulator: Android Studio → *Device Manager* → *Create Virtual Device* → Pixel → latest system image.

### 1.6 Troubleshooting

| Symptom | Fix |
|---|---|
| `Target of URI doesn't exist: .../app_localizations.dart` | Run `flutter pub get` (it regenerates translations). |
| Tests time out on first run | First run compiles everything; run again. |
| Windows build fails with "Unable to find suitable Visual Studio toolchain" | Use `-d edge`/`-d chrome`, or install the *Desktop development with C++* workload. |

## 2. Using the app

* Sign in with `demo` / `demo123`, OTP `123456`.
* The 🐞 icon (debug builds) opens **Test scenarios**: network errors,
  timeouts, expired session, empty accounts, pending transfers, expired OTP,
  and **Reset test data**.
* The language button switches English ⇄ العربية; the moon/sun switches theme.
* CliQ test recipients: `AHMAD`, `SARA22`, `0791234567`, `0777000111`.

## 3. Rules of the course

1. **Requirements first.** Tests are derived from
   [BUSINESS_REQUIREMENTS.md](BUSINESS_REQUIREMENTS.md), not from reading the code.
2. **A failing test is information.** Decide whether the test or the app is wrong, and write it down.
3. **Do not change application code** unless the exercise tells you to.
4. Commit after each exercise: `git commit -am "Session 1: amount validation tests"`.

## 4. Session 1 exercise — Transfer amount validation

**File:** `test/unit/transfer_amount_validation_test.dart`
**Requirement:** BR-TR-01

1. Run the file: `flutter test test/unit/transfer_amount_validation_test.dart`
2. Implement each `TODO` test and remove its `skip: 'TODO'`.
3. Run again. For each failure, write in a comment above the test:
   * Expected result
   * Actual result
   * Is it a test bug or an app bug? Which requirement?

**Expected outcome:** all tests are implemented; you can explain every
failure in terms of the business requirement.

**Bonus:** add a test proving that `"1.0001"` JOD cannot be parsed, and that
`"1.001"` USD cannot be parsed.

## 5. Session 2 exercise — Transfer rules and async tests

**Files:** `test/unit/transfer_rules_test.dart` (part A) and
`test/unit/fake_banking_api_test.dart` (part B).
**Requirements:** BR-TR-04, BR-TR-07 (part A); BR-AU-02, BR-AU-04, BR-AU-05, BR-AU-06 (part B).

Part A — boundary value analysis. For every limit, write three tests:
just below, exactly at, just above. The smallest JOD step is `0.001`.
Use test data that contains the edge condition (hint: an account with funds on hold).

Part B — async tests. Mark tests `async`, `await` the API, and move time with
`clock.advance(...)` instead of waiting.

**Expected outcome:** every TODO implemented; for each failing test you can
name the requirement it proves is broken.

## 6. Session 3 exercise — Mocking repositories

**File:** `test/data/repositories_test.dart`

The repositories are tested with a **mock** API (`MockApi` from
`test/helpers/mocks.dart`). Use `when(...)` to stub, and `verify(...)` /
`verifyNever(...)` to check calls. Remember `setUpAll(registerFallbacks)`
when you use `any()` with custom types.

**Expected outcome:** all repository behaviours covered, including "no
session means the API is never called".

## 7. Session 4 exercise — Testing cubits with bloc_test

**Files:** `test/bloc/transfer_cubit_test.dart`, `test/bloc/history_cubit_test.dart`
**Worked example:** `test/bloc/accounts_cubit_test.dart`
**Requirements:** BR-TR-08 … BR-TR-11, BR-TH-01 … BR-TH-05

Write each expected state sequence **from the requirement**, then run it.
If the app disagrees, the test is right and the app is wrong.

## 8. Session 5 exercise — Widget tests

**Files:** `test/widget/open_account_screen_test.dart`, `test/widget/transfer_screen_test.dart`
**Helper:** `pumpScreen(tester, screen, accounts: mockRepository)` from `test/helpers/pump_app.dart`
**Requirements:** BR-SA-01 … BR-SA-05, BR-TR-01, BR-TR-05, BR-TR-10, BR-TR-11

Find widgets by key (`lib/core/keys.dart`). Use `pumpAndSettle()` after
anything animated (dialogs, dropdowns, navigation). Remove `skip: true` from
each test you implement.

## 9. Session 6 exercise — Golden and integration tests

**Part A/B — goldens.** Files: `test/golden/receipt_card_golden_test.dart`,
`test/golden/transaction_tile_golden_test.dart`. Model:
`test/golden/account_card_golden_test.dart`.

```bash
flutter test --update-goldens test/golden   # create / update the images
flutter test test/golden                     # compare against them
```

Open the PNGs in `test/golden/goldens/` and **review them** before
committing. A golden is only as good as the image you approved. Look carefully
at the Arabic variants.

**Part C — your own journey.** File: `integration_test/cliq_journey_test.dart`.
Model: `integration_test/app_journey_test.dart`.

```bash
flutter test integration_test/app_journey_test.dart -d windows
flutter test integration_test/cliq_journey_test.dart -d windows
```

On Windows desktop run integration files **one at a time**. Running the whole
folder makes the second app launch fail. On an Android emulator you can run
the folder (`flutter test integration_test -d <emulator-id>`).

## 10. Session 7 exercise — TDD, regression tests and coverage

**Part A — fix two defects with TDD.** In Sessions 2 and 4 you wrote tests that
fail because the app breaks BR-TR-07 and BR-TR-11. For each one:

1. **Red** — run the failing test and read the message.
2. **Green** — make the *smallest* change in `lib/` that makes it pass.
3. **Refactor** — tidy the code; tests stay green.
4. Run **all** tests. Nothing else may break.
5. Keep the test forever: it is now a **regression test**.

Commit each fix separately:
`git commit -am "fix: daily CliQ limit includes the new amount (BR-TR-07)"`.

**Part B — coverage gate.**

```bash
flutter test --coverage
dart run tool/coverage.dart            # gate: 80% of the client logic
dart run tool/coverage.dart --files    # every file in scope
dart run tool/coverage.dart --scope=app
```

The default scope is the client business logic: `lib/core/money`,
`lib/core/errors`, `lib/domain`, `lib/data/repositories`,
`lib/data/session_store.dart` and every `*_cubit.dart`. The simulated server
(`lib/data/api`) is excluded, because in a real bank it is a separate system.

Write tests for the files listed under 80% (start with
`test/bloc/settings_cubit_test.dart`) until the command prints `PASSED`.

**Part C — static analysis.** `flutter analyze` must print `No issues found!`.

## 11. Session 9 exercise — Build and distribute a tested Android app

Read `docs/CI_CD_GUIDE.md` sections 8–11 first.

**Part A — flavors.** Run both environments and find three differences:

```bash
flutter run --flavor dev
flutter run --flavor staging
```

Then read `test/unit/app_config_test.dart` and add one test of your own,
for example "an unknown flavor name falls back to dev".

**Part B — build locally.**

```bash
flutter build apk --flavor staging --release
flutter build appbundle --flavor staging --release
```

Find both files under `build/app/outputs/`. Which one would you send to a
tester, and which one to Google Play?

**Part C — sign.** Create an upload keystore with `keytool` (guide §9.1),
create `android/key.properties` (§9.2), rebuild, and confirm with
`git status` that neither file is about to be committed.

**Part D — release from CI.** In your fork: add the four `ANDROID_*`
secrets (§9.3), run **Actions → Release → Run workflow → staging**, add
yourself as a required reviewer of the `staging` environment, approve the
run, and download the APK artifact. If the instructor gives you the
Firebase secrets, the build also arrives in the App Tester app.

**Expected outcome:** a signed staging APK produced by CI only after all
tests passed and a reviewer approved it.
