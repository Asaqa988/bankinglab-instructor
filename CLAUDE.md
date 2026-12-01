# CLAUDE.md — BankingLab

Guidance for AI coding assistants working in this repository.

## Purpose

BankingLab is a **training** app for Flutter testing and CI/CD. Keep the code
simple and readable for developers who are new to testing. Do not add
infrastructure (no Node.js, Docker, databases, microservices, new state
management libraries, or code generators beyond `flutter gen-l10n`).

## Commands

```bash
flutter pub get
flutter analyze                     # must report "No issues found!"
flutter test                        # all tests
flutter test test/unit/money_test.dart
flutter test --coverage             # writes coverage/lcov.info
dart run tool/coverage.dart         # 80% gate on the client logic
flutter test --update-goldens test/golden   # only after reviewing UI changes
flutter test integration_test/app_journey_test.dart -d windows  # one file at a time
flutter gen-l10n                    # after editing lib/l10n/*.arb
```

## Architecture rules

* Layers: UI → Cubit → Repository interface → `FakeBankingApi` → domain rules.
* Business rules live in `lib/domain/rules/` as pure Dart. The simulated
  backend must enforce them itself; never rely only on UI validation.
* Money: always `Money` (integer minor units). JOD = 3 decimals, USD = 2.
  Never use `double` for amounts.
* Dependency injection: constructor parameters only, wired in
  `lib/core/di/app_dependencies.dart`.
* Time: inject a `Clock`; never call `DateTime.now()` inside business logic.
* Every interactive widget used by tests gets a key from `lib/core/keys.dart`.
  Tests find widgets by key, not by translated text.
* All user-facing text goes through `AppLocalizations` (English + Arabic).
  Check RTL layout when adding UI.

## Testing conventions

* `test/unit/` pure Dart, `test/data/` repositories with mocks,
  `test/bloc/` cubits with `bloc_test`, `test/widget/` widget tests
  (use `pumpScreen` from `test/helpers/pump_app.dart`), `integration_test/`
  full journeys.
* Name tests after behaviour: `'rejects zero'`, not `'test1'`.
* Arrange / Act / Assert. One behaviour per test.
* Use `test/helpers/test_data.dart` (`jod('10')`, `testAccount(...)`,
  `testTransaction(...)`, `FakeClock`) and `ScenarioController.instant()`
  for zero-delay API calls. Mocks are in `test/helpers/mocks.dart`.
* Id generators in test doubles must return unique values, like production.
* Mock repositories with `mocktail`; test cubits with `bloc_test`.
* When fixing a bug, write the failing regression test FIRST.
* Never run `--update-goldens` to make a failing golden pass without
  reviewing the new image: a changed golden is a UI change.

## Data

All data is fictional. Never add real customer names, real account numbers,
real phone numbers, real bank branding, or credentials for real services.
