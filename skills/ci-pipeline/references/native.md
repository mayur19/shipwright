# CI for native apps (SwiftUI + Kotlin/Compose)

Template: [../templates/ci-native.yml](../templates/ci-native.yml).

## What runs

| Job | Runner | Commands | Runs when |
|---|---|---|---|
| `android` | `ubuntu-latest` | `./gradlew lintDebug testDebugUnitTest` (+ `ktlintCheck`/`detekt` if configured) | Android code changed, pushes, manual |
| `ios` | `macos-latest` | `xcodebuild test ... -enableCodeCoverage YES CODE_SIGNING_ALLOWED=NO` (+ `swiftlint --strict` if used) | iOS code changed, or manual |

## Fit to the repo

- **Gradle tasks:** variant names come from the flavors `environments` created
  (e.g. `testDevDebugUnitTest`). List them with `./gradlew tasks --all`.
- **JDK:** match what the Android Gradle Plugin version requires; check the AGP
  release notes and update `java-version`.
- **Gradle caching:** `gradle/actions/setup-gradle` caches dependencies and the
  build cache. Check its README for the current options.
- **Xcode version:** `maxim-lobanov/setup-xcode` with `latest-stable` follows the
  runner image. Pin a specific version if the project needs one; check the runner
  image's installed software list on GitHub for what's available.
- **Scheme and project:** set `XCODE_PROJECT` (or switch to `-workspace` if you use
  one) and `SCHEME` to a shared test scheme (`xcodebuild -list` shows them; the
  scheme must be marked *Shared* in Xcode so CI can see it).
- **Simulator:** the template picks the first available iPhone simulator at run
  time, so it doesn't break when the runner image changes device names.
- **SwiftLint:** check the runner image's software list; if it's not preinstalled,
  install it in the job or run it via a Swift package plugin.

## Why iOS runs only on iOS changes

macOS runners are billed at a large multiple of Linux minutes (see
[cost.md](cost.md)). The iOS job is path-filtered and never runs for Android-only,
backend-only or docs-only changes. If the user wants extra safety, add a nightly
`schedule:` run of the iOS job instead of running it on every PR.

## Kotlin Multiplatform

If shared logic lives in a KMP module, run its JVM tests (`./gradlew :shared:jvmTest`
or the project's equivalent) in the Linux job; run iOS-target tests only in the
path-filtered macOS job.
