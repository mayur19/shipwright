# Observability: Expo (React Native)

Crash and analytics SDKs need native code, so use a development build (not Expo
Go). Check package versions against the Expo SDK with `npx expo install`.

## Sentry (`@sentry/react-native`), recommended for Expo

1. `npx expo install @sentry/react-native`, or run the wizard:
   `npx @sentry/wizard@latest -i reactNative`.
2. App config plugin: add `["@sentry/react-native/expo", { "organization": "...", "project": "...", "url": "https://sentry.io/" }]`
   to `plugins`.
3. Metro: replace `getDefaultConfig` with `getSentryExpoConfig(__dirname)` from
   `@sentry/react-native/metro` so bundles and source maps get Debug IDs.
4. `Sentry.init({ dsn, environment, release })` at the app entry; wrap the root
   component with `Sentry.wrap`. DSN and environment come from the app config's
   per-environment variants.
5. Source maps: native builds (including EAS Build) upload during the build when
   `SENTRY_AUTH_TOKEN` is set as an EAS environment variable (`eas env:create` or
   the EAS dashboard; check `eas env --help`). **EAS Update** bundles are uploaded
   from where you publish: follow the Sentry "Expo" guide for the
   `@sentry/expo-upload-sourcemaps` step after `eas update`.

## Crashlytics (`@react-native-firebase/crashlytics`), if `stack.backend` is `firebase`

1. Install `@react-native-firebase/app` and `@react-native-firebase/crashlytics`;
   add their config plugins in the app config (see the React Native Firebase
   "Expo" installation section) and provide `google-services.json` /
   `GoogleService-Info.plist` per environment.
2. Debug builds don't send unless `crashlytics_debug_enabled` is set in
   `firebase.json`; test with a release build: `crash(getCrashlytics())` from a
   hidden debug action.
3. `setUserId(getCrashlytics(), opaqueId)`; record caught errors with `recordError`.
4. JS stack traces: Crashlytics shows native frames best. If JS errors are the main
   risk, prefer Sentry for readable JS traces.

## Analytics

- Firebase: `@react-native-firebase/analytics`, `logEvent(name, params)`,
  `logScreenView` from the navigation container's state-change listener (Expo
  Router / React Navigation).
- Another product-analytics tool: use its React Native SDK; same wrapper rule.
- Put the wrapper in one module (e.g. `src/lib/analytics.ts`) with a typed function
  per event; unit-test it with Jest mocks.
- Consent: start with collection disabled where required; enable after consent.

## CI

EAS Build handles native source-map/dSYM upload when the token is present. If you
build locally or in GitHub Actions, run the Sentry or Crashlytics upload step
after the build with the token from Actions secrets.
