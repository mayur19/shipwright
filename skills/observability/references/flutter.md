# Observability: Flutter

Check current package versions on pub.dev and follow the official setup guides;
the outline below is the shape, not a substitute for them.

## Crashlytics (`firebase_crashlytics`)

1. Add `firebase_core` and `firebase_crashlytics`, then run `flutterfire configure`
   for each environment's Firebase project (one options file per flavor). Recent
   FlutterFire CLI versions add the Android Crashlytics Gradle plugin and the iOS
   upload-symbols build phase. **Verify both exist** after it runs.
2. In `main()` after `Firebase.initializeApp`:
   - `FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;`
   - `PlatformDispatcher.instance.onError = (error, stack) { FirebaseCrashlytics.instance.recordError(error, stack, fatal: true); return true; };`
3. Set the user ID with `FirebaseCrashlytics.instance.setUserIdentifier(opaqueId)`
   and custom keys with `setCustomKey`.
4. **iOS dSYMs:** the Runner target needs the `[firebase_crashlytics] Crashlytics
   Upload Symbols` run-script phase as the last build phase (see the Firebase
   "Get readable crash reports" page for Flutter for the exact script and input files).
5. **Obfuscated builds** (`flutter build ... --obfuscate --split-debug-info=<dir>`):
   upload Dart symbols after each release build from CI:
   `firebase crashlytics:symbols:upload --app=<FIREBASE_ANDROID_APP_ID> <dir>`.
   The app ID is `mobilesdk_app_id` in `google-services.json`, not the package name.
   For Apple obfuscated builds follow the same Firebase page (the Flutter and plugin
   minimum versions are listed there).
6. Test: `FirebaseCrashlytics.instance.crash()` from a hidden debug action in a
   release build of a non-prod flavor.

## Sentry (`sentry_flutter`)

1. Add `sentry_flutter`; wrap startup with `SentryFlutter.init((o) { o.dsn = ...; o.environment = ...; }, appRunner: () => runApp(...))`.
   Pass the DSN per flavor via `--dart-define` or flavor config.
2. Symbols and source context: add `sentry_dart_plugin` as a dev dependency,
   configure the `sentry:` block in `pubspec.yaml` (`project`, `org`, and
   `dart_symbol_map_path` for obfuscated builds), build with
   `--obfuscate --split-debug-info=<dir> --extra-gen-snapshot-options=--save-obfuscation-map=build/app/obfuscation.map.json`,
   then run `flutter pub run sentry_dart_plugin` in CI with `SENTRY_AUTH_TOKEN`
   from secrets. Check the Sentry Flutter "Debug symbols" docs for the current command.
3. Wrap the router with Sentry's navigator observer for breadcrumbs.

## Analytics (`firebase_analytics`)

- Wrapper class in `lib/core/analytics/` with one method per event in the tracking plan,
  calling `FirebaseAnalytics.instance.logEvent(name: ..., parameters: {...})`.
- Screen views: add `FirebaseAnalyticsObserver` to the router's observers (for
  `go_router`, the `observers:` list), or call `logScreenView` from a route listener.
- User properties: `setUserProperty(name: ..., value: ...)` from the allow-list only.
- Consent: `setAnalyticsCollectionEnabled(false)` until consent, and
  `setConsent(...)` where consent mode applies.
- Unit-test the wrapper with a fake so event names and parameters are asserted.

## CI

In the release workflow, after the build step: upload symbols (Crashlytics CLI
or Sentry plugin) using a token from GitHub Actions secrets. Fail the job if the
upload fails. A release without symbols is hard to debug.
