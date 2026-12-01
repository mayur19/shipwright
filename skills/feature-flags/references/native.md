# Feature flags: native clients (SwiftUI + Kotlin/Compose)

Keep the key list identical on both platforms: generate `Flags.swift` and
`Flags.kt` constants from `docs/flags.md` (or a small JSON spec), or keep them by
hand and check they match in code review.

## iOS (Swift)

- Defaults: a `RemoteConfigDefaults.plist` (Firebase supports
  `setDefaults(fromPlist:)`) or a Swift dictionary in `ConfigDefaults.swift`.
- Firebase: `RemoteConfig.remoteConfig()`, set defaults, set `configSettings`
  (`minimumFetchInterval`, `fetchTimeout`), `activate()` at launch, then `fetch`
  in a background `Task`; `addOnConfigUpdateListener` for real-time updates.
  Check the Firebase iOS docs for current signatures.
- Supabase/custom: `URLSession` with a timeout and ETag; cache the JSON in the
  app's caches or `UserDefaults` (small payloads).
- Expose an `@Observable` `ConfigStore` to SwiftUI views.
- Update gate: build number from `Bundle.main.infoDictionary?["CFBundleVersion"]`;
  open `https://apps.apple.com/app/id<id>` with `openURL`. Show the forced screen
  from the root `WindowGroup` content.

## Android (Kotlin)

- Defaults: `res/xml/remote_config_defaults.xml` (`setDefaultsAsync(R.xml...)`)
  or a Kotlin map.
- Firebase: `Firebase.remoteConfig`, `setConfigSettingsAsync(remoteConfigSettings { minimumFetchIntervalInSeconds = ...; fetchTimeoutInSeconds = ... })`,
  `activate()` at launch, `fetch()` in the background, `addOnConfigUpdateListener`
  for real-time updates.
- Supabase/custom: OkHttp/Ktor with a timeout and ETag; cache in DataStore.
- Expose a `StateFlow<AppConfig>` from a repository; Compose collects it.
- Update gate: `PackageInfoCompat.getLongVersionCode(...)`; open
  `market://details?id=<package>` with a fallback to the https URL. The Play
  In-App Updates library (`AppUpdateManager`) can add an immediate or flexible
  update flow; keep the config gate as the cross-platform lever.

## Tests

XCTest / JUnit for defaults offline, validation fallback, bucketing vectors
(same vectors on both platforms) and `decideUpdate`.
