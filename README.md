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

flutter test --coverage && dart run tool/coverage.dart      # coverage gate (80%)
flutter test --update-goldens test/golden                   # refresh golden images
flutter test integration_test/app_journey_test.dart -d windows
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

In the **Timeout** scenario a transfer is executed by the server but the
response is lost, the way a real timeout looks to a mobile app.

## Features

| Module | Screens |
|---|---|
| Authentication | Login, OTP, session expiry |
| Accounts dashboard | Account cards, loading / empty / error states |
| Open sub-account | Type + currency, confirmation dialog, eligibility, duplicate check |
| Money transfers | Own accounts, CliQ (mobile / alias), review, receipt, status unknown on timeout |
| Transaction history | Status filter (All / Successful / Pending / Failed), details |

## Architecture

```
UI (screens, widgets with stable Keys)          lib/features/*/..._screen.dart
  │ calls
Cubits (state management)                       lib/features/*/..._cubit.dart
  │ depend on (constructor injection)
Repository interfaces                           lib/data/repositories/
  │ implemented with
FakeBankingApi  (simulated async backend)       lib/data/api/
  │ enforces
TransferRules / SubAccountRules / CliqRecipientRules  lib/domain/rules/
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
  features/    auth, accounts, open_account, transfers, history, settings, debug
  l10n/        ARB translation files (+ generated code)
  shared/      shared widgets and message helpers
test/
  helpers/     test data builders, FakeClock, Mocktail mocks, pumpScreen
  unit/        pure Dart tests (rules, money, fake API)
  data/        repository tests with mocks
  bloc/        cubit tests with bloc_test
  widget/      widget tests
  golden/      golden (screenshot) tests + reference images
integration_test/  full user journeys on a device / desktop
tool/coverage.dart  coverage report and quality gate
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
