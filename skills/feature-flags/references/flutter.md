# Feature flags: Flutter client

## Module layout

```
lib/core/config/
  flag.dart              # enum of keys + types (single source of key names)
  config_defaults.dart   # compiled-in defaults for every key
  app_config.dart        # immutable snapshot (freezed or a final class) with typed getters
  config_repository.dart # loads cached/remote values, validates, exposes a stream
  update_gate.dart       # pure decideUpdate(current, min, latest, dismissedFor)
lib/features/update/forced_update_screen.dart
```

Expose the snapshot through the app's state management (a provider/notifier),
so widgets read `config.isEnabled(Flag.chat)` and rebuild when it changes.

## Firebase Remote Config (`firebase_remote_config`)

At startup, without awaiting the network before `runApp`:

1. `final rc = FirebaseRemoteConfig.instance;`
2. `await rc.setDefaults(configDefaults);` (the compiled map)
3. `await rc.setConfigSettings(RemoteConfigSettings(fetchTimeout: const Duration(seconds: 5), minimumFetchInterval: kReleaseMode ? const Duration(hours: 1) : Duration.zero));`
   Tune the interval within the documented quotas.
4. `await rc.activate();` (applies values fetched on a previous launch; local, fast)
5. Build the snapshot from `rc.getBool/getInt/getString`, validate, and start the app.
6. In the background: `rc.fetch()` (applied next launch) or `fetchAndActivate()`
   at a safe moment, then rebuild the snapshot.
7. Real-time: `rc.onConfigUpdated.listen((_) async { await rc.activate(); refreshSnapshot(); })`
   for kill switches and the update gate (supported in recent FlutterFire versions; check the docs).

JSON values (`live_ops_promos`): `jsonDecode(rc.getString(key))` inside a
try/catch, parsed into typed models; failure → default `[]`.

## Supabase / custom endpoint

- Fetch with the existing client (`supabase.from('app_config').select('key, value')`
  or an HTTP GET with `If-None-Match`), with a timeout.
- Cache the last good response with `shared_preferences` (small) and its fetch time.
- Startup order: compiled defaults → overlay cached values → start app → fetch → overlay → persist.

## Update gate

- Build number: `package_info_plus` → `PackageInfo.fromPlatform()` → `buildNumber`
  (parse to int).
- Store links: open with `url_launcher` (`launchUrl(..., mode: LaunchMode.externalApplication)`).
- Route guard: if forced, the router redirects every route to the forced screen
  (for `go_router`, a top-level `redirect` reading the config snapshot).
- Android in-app updates: a maintained plugin wraps the Play In-App Updates API;
  check pub.dev for its current status before adopting it.

## Tests

- `config_repository_test.dart`: offline → defaults; malformed JSON → default;
  wrong type → default; cached values applied before fetch.
- `update_gate_test.dart`: the table in update-gate.md.
- Bucketing: fixed test vectors for the hash function.
- Widget test: kill switch off → entry point hidden, no exception.
