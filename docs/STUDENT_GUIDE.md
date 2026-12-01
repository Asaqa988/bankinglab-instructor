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
