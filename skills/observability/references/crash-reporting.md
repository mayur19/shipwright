# Crash reporting: choosing and wiring

## Choice

| | Crashlytics | Sentry |
|---|---|---|
| Best fit | `stack.backend: firebase` | `supabase` or `custom`, or one tool for app + server |
| Cost | Free (check current terms) | Free tier with event quota, then paid (check current pricing) |
| Server errors | No (use Cloud Logging / Error Reporting) | Yes, same project, linked by release |
| Releases, source context, performance tracing | Basic (versions, breadcrumbs, custom keys) | Strong (releases, source context, tracing, session replay options) |
| Alerting | Console alerts (new, regressed, velocity) to email; integrations and Firebase alert triggers for chat | Flexible alert rules, many integrations |
| Data residency | Google infrastructure | Choose region at org creation (check current options) |

Recommend one. Running both doubles SDK weight and splits attention.

## What every setup must do

1. **Separate projects/DSNs per environment** (`environments`), selected at build
   time from the flavor/scheme/profile config, never by a runtime flag the user could flip.
2. **Catch everything:**
   - framework-level errors (Flutter `FlutterError.onError`, React error
     boundaries / global handler, Swift/Kotlin uncaught exceptions)
   - uncaught async errors (Dart `PlatformDispatcher.instance.onError`,
     unhandled promise rejections)
   - native crashes, including NDK if the app ships native libraries
3. **Context, not PII:** app version, build number, environment, a pseudonymous
   user ID, and a few custom keys (current screen, feature flag variant). Avoid
   breadcrumbs that capture text input or URLs with tokens.
4. **Symbols in release builds**, uploaded by CI:
   - iOS: dSYM upload (build phase or CLI) for every archive, including CI archives
   - Android: R8/ProGuard mapping upload; native symbol upload if NDK
   - Flutter with `--obfuscate --split-debug-info`: upload the Dart symbol files
   - Expo/React Native: JS source maps for every release bundle and every OTA update
   Without symbols, a crash report is a list of memory addresses.
5. **Non-fatal reporting** for caught errors that break a user flow (failed
   purchase verification, sync failures). Don't report expected conditions such
   as offline. That's noise.
6. **Release health:** crash-free users and sessions per version is the number the
   rollout decision and the incident runbook use.
7. **Opt-out:** respect the consent decision; both tools support turning
   collection on/off at runtime.

## Test procedure

1. Release-mode build for a non-prod environment (debug builds often don't send,
   and an attached debugger catches the crash first).
2. Trigger a test crash from a hidden debug action.
3. Relaunch the app (most SDKs send on next launch).
4. Confirm in the console: the crash appears, the stack trace shows your source
   files and line numbers, version/environment tags are right.
5. Repeat on the other platform. Record the date in `monitoring.md`.
