# Observability: native (SwiftUI + Kotlin/Compose)

Follow the vendor's official iOS and Android guides for the current setup; this
is the checklist of what must end up in place.

## iOS (Swift)

- **Crashlytics:** add the Firebase Crashlytics package, configure Firebase at app
  start (one `GoogleService-Info.plist` per configuration/scheme), and add the
  Crashlytics run-script build phase from the Firebase iOS setup docs (the script
  path differs between Swift Package Manager and CocoaPods). Set **Debug
  Information Format = DWARF with dSYM File** for Release. For CI archives, upload
  dSYMs with the `upload-symbols` tool if the build phase can't run.
- **Sentry:** add `sentry-cocoa`, call `SentrySDK.start` with DSN and environment;
  upload dSYMs with `sentry-cli debug-files upload` (check `sentry-cli --help`) in CI.
- User ID: opaque backend ID only.
- Test: a hidden debug button that calls `fatalError()` in a Release build run
  without the debugger attached, then relaunch.

## Android (Kotlin)

- **Crashlytics:** apply the Crashlytics Gradle plugin; R8 mapping files upload
  automatically for minified release builds. If the app ships native (NDK)
  libraries, add the Crashlytics NDK dependency and enable native symbol upload
  in the `firebaseCrashlytics` Gradle block (check the docs for the current option name).
- **Sentry:** the Sentry Android Gradle plugin uploads mapping files and native
  symbols; set `SENTRY_AUTH_TOKEN` in CI.
- Test: throw a `RuntimeException` from a hidden debug action in a release build.

## Analytics

- Firebase Analytics on both platforms (`Analytics.logEvent` on iOS,
  `Firebase.analytics.logEvent` on Android), or the chosen tool's native SDKs.
- Keep event names in one shared spec: generate Swift and Kotlin constants from
  `docs/tracking-plan.md`, or keep a hand-written constants file per platform and
  check in code review that they match the plan.
- Screen views: from the navigation layer (SwiftUI `NavigationStack` path changes;
  Compose `NavController.addOnDestinationChangedListener`).

## CI

macOS job: archive → upload dSYMs. Linux job: `bundleRelease` → mapping upload
happens in Gradle when the plugin is configured. Tokens come from Actions secrets.
