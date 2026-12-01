# Feature flags: Expo (React Native) client

## Module layout

```
src/config/
  flags.ts          # const keys + types (single source of key names)
  defaults.ts       # compiled-in defaults, typed as the full config shape
  schema.ts         # runtime validation of fetched values (e.g. a schema library)
  configStore.ts    # load cached → fetch → validate → publish; React context/hook
  updateGate.ts     # pure decideUpdate(current, min, latest, dismissedFor)
app/(update)/forced-update.tsx
```

Components read `useFlag('chat_enabled')` / `useConfig()`. Never call the remote
source from components.

## Firebase Remote Config (`@react-native-firebase/remote-config`)

1. `setDefaults(defaults)` before anything reads values.
2. Set a fetch timeout and a minimum fetch interval (short in dev only).
3. `activate()` the previously fetched values at startup, render, then
   `fetch()` / `fetchAndActivate()` in the background.
4. Real-time updates: check the React Native Firebase docs for the current
   config-update listener and use it for kill switches and the update gate.

Check the React Native Firebase Remote Config docs for the current
(modular) API names before writing the code.

## Supabase / custom endpoint

- Fetch with `supabase.from('app_config').select('key, value')` or `fetch()` with
  an `AbortController` timeout and `If-None-Match`.
- Cache the last good config in local storage (for example
  `@react-native-async-storage/async-storage` or `expo-secure-store` for small
  values; config isn't secret, so plain storage is fine).
- Startup: defaults → cached → render → fetch → validate → update context → persist.

## Update gate

- Build number: `expo-application` → `Application.nativeBuildVersion` (string → int).
- Store links: `Linking.openURL(...)`; on Android try `market://details?id=...` first.
- Gate in the root layout: if forced, render the forced-update screen instead of
  the navigator.

## OTA updates (EAS Update) vs flags

EAS Update ships new JS; flags change behaviour in what's already shipped. Keep
both: an OTA can't help users whose binary is below `min_supported_build`
for native reasons, and a flag can't fix a bug in code that isn't behind one.
Configure the update gate on binary build numbers, not OTA update IDs.

## Tests (Jest)

Defaults offline; schema rejects bad values; bucketing vectors; `decideUpdate`
table; component renders without the feature when its kill switch is off.
