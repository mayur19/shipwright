# Testing native apps (SwiftUI + Kotlin/Compose)

Two apps means two test suites. Keep the shape identical on both sides so the
same rule is tested the same way. Check each library's latest release (Swift
Package Index, Maven Central) before adding it and record versions and the date.

## The pyramid

| Level | iOS (Swift) | Android (Kotlin) |
|---|---|---|
| Unit | Swift Testing (`@Test`, `#expect`) or XCTest, in a test target for the logic package | JUnit + `kotlinx-coroutines-test` (`runTest`) |
| Property | `swift-property-based` (Swift Testing; `propertyCheck(input: Gen...)`) | `kotest-property` (`checkAll`, `forAll`) inside JUnit tests |
| UI component | SwiftUI view tests via XCTest UI or snapshot tests (optional) | Compose UI tests (`createComposeRule`) in `androidTest`, or Robolectric for JVM speed |
| Integration | XCTest against the local emulator / local stack | instrumented tests against the local emulator / local stack |
| E2E | Maestro, shared flows for both apps (see [e2e.md](e2e.md)) | same flows |

Put business rules in a Swift package (iOS) and a pure Kotlin module (Android)
with no UI imports so their tests run fast without a simulator.

## Deterministic tests

- **Swift:** inject a `Clock`/`Date` provider and a `RandomNumberGenerator`; tests
  pass a seeded generator (write a small `SeededGenerator` struct conforming to
  `RandomNumberGenerator`). `swift-property-based` supports fixed seeds for replay.
- **Kotlin:** inject `java.time.Clock` (`Clock.fixed(...)` in tests) and
  `kotlin.random.Random(seed)`. Use `runTest` with a `StandardTestDispatcher` so
  coroutine delays run on virtual time. Kotest property tests accept a seed through
  `PropTestConfig`; check the docs of the installed version.
- Never `Thread.sleep` / `Task.sleep` to wait; use expectations, `advanceUntilIdle()`
  or Compose's `waitUntil`.

## Commands

```bash
# iOS: list simulators, then pick one that exists on this machine
xcrun simctl list devices available
xcodebuild test -scheme <AppScheme> \
  -destination 'platform=iOS Simulator,name=<device from the list>' \
  -enableCodeCoverage YES
swift test                                  # for a standalone Swift package

# Android
./gradlew testDebugUnitTest                 # JVM unit tests
./gradlew connectedDebugAndroidTest         # instrumented, needs an emulator/device
```

Task and scheme names depend on the project's flavors (from `environments`); run
`./gradlew tasks --all` and `xcodebuild -list` to get the real names.

## Coverage

- **iOS:** `-enableCodeCoverage YES` writes coverage into the result bundle; read
  it with `xcrun xccov view --report <path>.xcresult`. Enforce the threshold with a
  small script that parses the JSON output (`--json`) for the logic target.
- **Android:** the Kover Gradle plugin (`org.jetbrains.kotlinx.kover`) or JaCoCo.
  Kover supports verification rules with a minimum bound per module; check the
  current Kover docs for the DSL and the verify task name.

## UI test checklist

- Give interactive elements stable identifiers (`accessibilityIdentifier` on iOS,
  `Modifier.testTag` on Android); Maestro uses the same IDs.
- Cover loading, empty, error and content states with fake view-model state.
- Assert on identifiers, not on visible text: strings come from localized
  resources and change with the device language.
