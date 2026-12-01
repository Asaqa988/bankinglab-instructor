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

## 8. Environments and flavors

BankingLab is built for two environments. Each one is a **flavor**: a
separate app on the phone (different application id), so testers can
install both side by side.

| | dev | staging |
|---|---|---|
| App name on the phone | BankingLab Dev | BankingLab Staging |
| Application id | `com.bankinglab.banking_lab.dev` | `com.bankinglab.banking_lab.staging` |
| 🐞 test-scenario menu | shown | hidden (behaves like production) |
| Simulated network delay | 600 ms | 900 ms |
| Corner banner | DEV | STAGING |

Where it is defined:

* `android/app/build.gradle.kts` → `productFlavors { create("dev") … create("staging") … }`
* `lib/core/config/app_config.dart` → `AppConfig.fromFlavor(appFlavor)`. Flutter gives the
  Dart code the flavor name in `appFlavor`; tests and Windows have no flavor and run as dev.

```bash
flutter run --flavor dev
flutter run --flavor staging
flutter build apk --flavor staging --release          # APK: install directly on a phone
flutter build appbundle --flavor staging --release    # AAB: what Google Play wants
```

Output files:

* `build/app/outputs/flutter-apk/app-staging-release.apk`
* `build/app/outputs/bundle/stagingRelease/app-staging-release.aab`

## 9. Android signing and GitHub Secrets

Every Android app is **signed**. The signature proves that an update comes
from the same developer. Lose the key, and you can never update the app again.
Leak it, and someone else can publish updates in your name.

### 9.1 Create an upload key (once, on your machine)

```bash
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

(`keytool` comes with Java; with Android Studio it is in
`C:\Program Files\Android\Android Studio\jbr\bin`.) Choose a strong password
and store the file and password in your password manager. **Never commit
them**: `android/.gitignore` already ignores `key.properties`, `*.jks` and `*.keystore`.

### 9.2 Use it locally

Create `android/key.properties`:

```properties
storeFile=../upload-keystore.jks
storePassword=<your password>
keyAlias=upload
keyPassword=<your password>
```

`storeFile` is relative to the `android/` folder. With this file present,
release builds are signed with your key. Without it they fall back to the
debug key (fine for training, rejected by Google Play).

### 9.3 Give it to CI as secrets

Repository → **Settings** → **Secrets and variables** → **Actions** →
**New repository secret**:

| Secret | Value |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | the keystore as base64 (PowerShell: `[Convert]::ToBase64String([IO.File]::ReadAllBytes("upload-keystore.jks"))`) |
| `ANDROID_KEYSTORE_PASSWORD` | keystore password |
| `ANDROID_KEY_ALIAS` | `upload` |
| `ANDROID_KEY_PASSWORD` | key password |

Secrets are encrypted, hidden in logs (`***`) and not available to pull
requests from forks.

## 10. The release workflow

`.github/workflows/release.yml` runs when you press **Actions → Release →
Run workflow** (choose `staging` or `dev`) or push a tag such as `v1.0.0`.

1. **Test**: calls the whole `ci.yml` (`uses: ./.github/workflows/ci.yml`). Nothing is built if a test fails.
2. **Build**: runs in the GitHub **Environment** named after the flavor.
   * It restores the keystore from the secrets (or warns and uses the debug key).
   * It builds the APK and the AAB with `--build-number` set to the run number, so every build has a higher version code.
   * It uploads both as workflow artifacts.
3. **Distribute**: uploads the APK to Firebase App Distribution (section 11). This is skipped with a notice when the Firebase secrets are missing.

### Release approval

Repository → **Settings** → **Environments** → `staging` (created on the
first run) → **Required reviewers** → add the release manager. From then on
the Build job pauses with **Review deployments** until a reviewer approves.
This is the "four-eyes" rule banks use for production changes.

## 11. Firebase App Distribution

App Distribution sends test builds to testers by email. They install them
through the App Tester app, with no Play Store needed.

One-time setup (Firebase console, https://console.firebase.google.com):

1. Create a project, e.g. `bankinglab-training`.
2. **Add app → Android**, package name `com.bankinglab.banking_lab.staging`
   (add a second app with `.dev` if you distribute dev builds too). Copy the
   **App ID** (`1:1234567890:android:abc…`).
3. **App Distribution → Testers & Groups**: create a group with the alias
   `testers` and add tester emails.
4. Google Cloud console → **IAM → Service accounts** → create one with the
   role **Firebase App Distribution Admin** → **Keys → Add key → JSON**.
5. GitHub secrets:
   * `FIREBASE_SERVICE_ACCOUNT`: the whole JSON file content (repository secret).
   * `FIREBASE_APP_ID`: the App ID, as an **environment secret** of `staging` (and `dev`), so each flavor uploads to its own app.

Run the Release workflow, approve it, and the testers get an email.

## 12. Beyond this course (overview)

**Fastlane** is a Ruby tool that scripts store releases: build, sign,
upload to Play / App Store, screenshots, release notes. Teams use it when
they publish often. A minimal `android/fastlane/Fastfile` looks like:

```ruby
default_platform(:android)
platform :android do
  lane :internal do
    sh("flutter", "build", "appbundle", "--flavor", "staging", "--release")
    upload_to_play_store(track: "internal",
      aab: "../build/app/outputs/bundle/stagingRelease/app-staging-release.aab")
  end
end
```

**iOS signing** needs an Apple Developer account, a signing certificate
and a provisioning profile, and a macOS machine (or a `macos-latest`
runner). Flavors map to Xcode *schemes*.

**TestFlight** is Apple's equivalent of App Distribution: upload a build
(`fastlane pilot` or Xcode Organizer) and invite testers. Builds go through
a short Apple review before external testers can install them.
