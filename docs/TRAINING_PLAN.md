# Training Plan — Flutter Testing & CI/CD

**Format:** 10 sessions × 3 hours = 30 hours, hands-on, using the BankingLab app.
**Audience:** Flutter developers; testing experience varies.
**Outcome:** participants can write unit, widget, bloc, golden and integration
tests, practise TDD, and build a CI/CD pipeline that blocks regressions and
distributes a tested Android build.

Each session: ~30% concepts, ~30% live coding, ~40% hands-on exercises,
with two short breaks.

| # | Session | Key topics | Practical exercise |
|---|---|---|---|
| 1 | Testing Fundamentals | Skill assessment, testing pyramid, unit vs widget vs integration, `flutter test`, test anatomy | First banking unit test; transfer amount validation |
| 2 | Unit Testing | `test`, `group`, `setUp`/`tearDown`, matchers, positive/negative cases, boundary values, money calculations, async tests | Test transfer rules (balance, daily limit) |
| 3 | Mocking & DI | Mocks vs fakes vs stubs, Mocktail, `when`/`verify`, repository testing, simulated API responses | Test successful/failed authentication and transfer requests |
| 4 | State Management Testing | Cubit, `bloc_test`, initial/loading/success/error states, async state transitions | Test the transfer workflow states |
| 5 | Widget Testing | `WidgetTester`, finders, keys, `pump` vs `pumpAndSettle`, text input, taps, forms, navigation, dialogs | Test the open sub-account and transfer screens |
| 6 | Golden & Integration Testing | Golden files, Arabic/RTL, light/dark, `integration_test`, user journeys | Login → open account → transfer → verify history; goldens for 3 components |
| 7 | TDD & Code Quality | Red–Green–Refactor, regression tests, coverage, `flutter analyze`, quality gates | Find a defect, write a failing test, fix, verify; reach 80% coverage on the defined scope |
| 8 | Continuous Integration | CI/CD basics, GitHub Actions (workflows, jobs, steps, runners), PR triggers, analysis, tests, coverage, branch protection | Block a PR that contains a banking regression |
| 9 | Continuous Delivery | Environments, flavors, config, APK/AAB, signing, GitHub Secrets, Firebase App Distribution, approvals; Fastlane/iOS/TestFlight overview | Build and distribute a tested Android app |
| 10 | AI-Assisted Testing & Capstone | Tests from requirements, Claude Code for unit/widget tests, failing-test analysis, coverage gaps, CI debugging, reviewing AI tests | Capstone: defect → reproduce → regression test → fix → CI → verified build |

## Coverage scope (Session 7)

The 80% line-coverage target applies to the **client business logic**:

* `lib/core/money/`, `lib/core/errors/`, `lib/domain/`
* `lib/data/repositories/`, `lib/data/session_store.dart`
* every `*_cubit.dart`

Not in scope: UI widgets (covered by widget and golden tests, but not
measured by the gate), the simulated server `lib/data/api/` (a separate
system in a real bank), generated translations, `lib/main.dart` and the
debug scenario selector.

Check it with `flutter test --coverage && dart run tool/coverage.dart`.
`--scope=app` reports the whole app for information.

## Prerequisites per session

* Sessions 1–7: Flutter SDK, an IDE, this repository. Android emulator optional (Windows desktop or Chrome/Edge works for running the app).
* Session 8: a GitHub account with access to the course repository.
* Session 9: Android SDK command-line tools, a JDK 17+, and a Firebase tester invite.

Detailed per-session guides are released at the start of each session.
