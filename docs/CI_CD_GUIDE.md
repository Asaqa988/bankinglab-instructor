# CI/CD Guide

## 1. What CI does for BankingLab

**Continuous Integration (CI)** means every change is built and tested
automatically, on a clean machine, before it can join `main`. For a bank that
is the difference between "a developer forgot to run the tests" and "a
broken transfer rule can never be merged".

The workflow lives in `.github/workflows/ci.yml` and runs on:

| Trigger | When |
|---|---|
| `pull_request` to `main` | every push to a pull-request branch |
| `push` to `main` | after a merge |
| `workflow_dispatch` | the **Run workflow** button in the Actions tab |

## 2. Vocabulary

| Term | In our workflow |
|---|---|
| **Workflow** | The whole file `ci.yml`, named `CI` |
| **Job** | A group of steps on one machine: `analyze-and-test` and `goldens`. Jobs run in parallel |
| **Runner** | The machine: `ubuntu-latest` for tests, `windows-latest` for goldens |
| **Step** | One command or action, e.g. `flutter analyze` |
| **Action** | A reusable step from GitHub, e.g. `actions/checkout@v4`, `subosito/flutter-action@v2` |
| **Artifact** | A file the run keeps for download, e.g. `coverage-lcov`, `golden-failures` |

## 3. The jobs

### `Analyze, test, coverage` (Linux)

1. **Check out the code**: `actions/checkout@v4`.
2. **Install Flutter 3.47.5**: the same version as the classroom machines, cached between runs.
3. **`flutter pub get`**: downloads packages and regenerates translations.
4. **`flutter analyze`**: fails on any error, warning or lint.
5. **`flutter test --coverage --exclude-tags golden`**: all unit, bloc and widget tests. Goldens are excluded because pixel output differs between operating systems.
6. **Coverage**: `dart run tool/coverage.dart --min=80` exits with code 1 below 80% of the client logic, which fails the job.
7. **Upload** `coverage/lcov.info` as an artifact.

### `Golden tests (Windows)`

Runs `flutter test test/golden` on Windows, the OS the reference images were
created on. On failure it uploads `test/golden/failures/` (expected, actual
and diff images) so you can see what changed.

## 4. Reading a run

GitHub → repository → **Actions** → click the run → click a job → expand
the red step. For a failing test, search the log for `[E]`, then read
`Expected:` and `Actual:` exactly as you do locally.

On a pull request the result appears at the bottom as **checks**: a green ✓
or a red ✗ per job.

## 5. Branch protection: block bad merges

Repository → **Settings** → **Branches** → **Add branch ruleset** (or
**Add rule**) for `main`:

- [x] **Require a pull request before merging**
- [x] **Require status checks to pass** → add `Analyze, test, coverage` and `Golden tests (Windows)` (they appear after the workflow has run once)
- [x] **Require branches to be up to date before merging**
- [x] **Do not allow bypassing the above settings** (optional, recommended)

From then on, the **Merge** button stays disabled until both checks are green.

## 6. Session 8 exercise: stop a regression

1. `git checkout -b break-daily-limit`
2. Break a rule on purpose, e.g. in `lib/domain/rules/transfer_rules.dart`
   change the daily-limit check so it ignores the new amount.
3. Run `flutter test` locally and see it fail.
4. `git commit -am "Refactor limit check"` and `git push -u origin break-daily-limit`
5. Open a pull request on GitHub. Watch **Analyze, test, coverage** turn red.
6. Confirm the **Merge** button is blocked.
7. Fix the code, push again, and watch it turn green.

## 7. Running the same checks locally

```bash
flutter analyze
flutter test --coverage --exclude-tags golden
dart run tool/coverage.dart
flutter test test/golden
```

If these pass locally, CI should pass too. If CI fails anyway, the
difference is usually the environment (OS, Flutter version, a file you
forgot to commit).

## 8. Continuous Delivery (Session 9)

Flavors, signing, building APK/AAB and distributing with Firebase App
Distribution are covered in the Session 9 materials.
