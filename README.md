# BankingLab

A simulated mobile banking app used to learn **Flutter testing and CI/CD**.

> BankingLab is a fictional bank. All accounts, customers, phone numbers and
> transactions are simulated in memory. Nothing connects to a real banking
> system.

## Quick start

```bash
flutter pub get
flutter test                 # run all tests
flutter analyze              # static analysis
flutter run -d windows       # or: -d edge, or an Android emulator id
```

Requirements: Flutter 3.47 (stable) or newer. Full setup: [docs/STUDENT_GUIDE.md](docs/STUDENT_GUIDE.md).

## Test credentials (fictional)

| What | Value |
|---|---|
| Username / password | `demo` / `demo123` |
| OTP code | `123456` (valid 60 seconds) |
| CliQ recipients | `AHMAD`, `SARA22`, `0791234567`, `0777000111` |
| Session timeout | 5 minutes of inactivity |
| CliQ daily limit | JOD 5,000.000 (JOD 3,500.000 already used today in seed data) |

Seed accounts:

| Account | Currency | Current balance | Available |
|---|---|---|---|
| Current account `•••• 2001` | JOD | 2,500.000 | 2,450.000 (50.000 on hold) |
| Savings account `•••• 2002` | JOD | 10,000.000 | 10,000.000 |
| Current account `•••• 2003` | USD | 1,200.00 | 1,200.00 |

## Test scenarios (debug builds only)

Tap the 🐞 icon in the app bar to switch the simulated backend's behaviour:
Normal, Slow network, Network error, Timeout, Session expired (401),
No accounts, Pending CliQ transfers, Expired OTP, and **Reset test data**.

## Architecture

```
UI (screens, widgets with stable Keys)          lib/features/*/..._screen.dart
  │ calls
Cubits (state management)                       lib/features/*/..._cubit.dart
  │ depend on (constructor injection)
Repository interfaces                           lib/data/repositories/
  │ implemented with
MockBankingApi  (simulated async backend)       lib/data/api/
  │ enforces
TransferRules / CliqRecipientRules (pure Dart)  lib/domain/rules/
```

* **Money** is always an integer number of minor units (`lib/core/money/money.dart`).
  JOD has 3 decimals (fils), USD has 2 (cents). Never `double`.
* **Dependency injection** is manual: `AppDependencies.create()` in `lib/core/di/`.
* **Keys** for tests live in `lib/core/keys.dart`.
* **Translations** (English, Arabic) are in `lib/l10n/*.arb`.

## Project layout

```
lib/
  core/        money, theme, keys, DI, clock, error mapping
  data/        simulated API, repositories, session store
  domain/      models and business rules (pure Dart)
  features/    auth, accounts, transfers, settings, debug
  l10n/        ARB translation files (+ generated code)
  shared/      shared widgets and message helpers
test/
  helpers/     test data builders, fake clock
  unit/        pure Dart tests
  widget/      widget tests
docs/          requirements, training plan, guides
```

## Documentation

* [Business requirements](docs/BUSINESS_REQUIREMENTS.md)
* [Training plan](docs/TRAINING_PLAN.md)
* [Student guide](docs/STUDENT_GUIDE.md)
* [Testing guide](docs/TESTING_GUIDE.md)

<!-- @instructor begin -->
## Instructor edition

This repository is the **instructor edition**: correct implementation,
reference tests and instructor documentation in `instructor_docs/`.

Generate the student edition (defects applied, solutions removed):

```bash
dart run tool/make_student.dart          # writes ../student
```

See [instructor_docs/INSTRUCTOR_GUIDE.md](instructor_docs/INSTRUCTOR_GUIDE.md).
<!-- @instructor end -->
