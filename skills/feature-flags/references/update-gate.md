# Forced and soft update

## Keys (per platform, because build numbers differ)

| Key | Type | Compiled default | Meaning |
|---|---|---|---|
| `ios_min_supported_build` / `android_min_supported_build` | int | `0` | Builds below this must update. |
| `ios_latest_build` / `android_latest_build` | int | `0` | Builds below this see a soft prompt. |
| `update_message_key` (optional) | string | `""` | Localization key for a custom reason. |

Compare **build numbers** (iOS `CFBundleVersion`, Android `versionCode`), not
marketing versions. Integers compare reliably; "1.10" vs "1.9" strings don't.

## Logic

```
current = running build number
if current < min_supported_build:   show ForcedUpdateScreen (blocking, no dismiss)
elif current < latest_build:        show SoftUpdatePrompt (once per latest_build value)
else:                               nothing
```

- Check at startup (using the last activated config, so it's instant) and again
  after a background fetch completes or when the app resumes.
- The forced screen keeps a "retry" for when the store hasn't propagated yet,
  and still allows things that must stay available: support contact and, if the
  app has accounts, account deletion or data export links. Don't trap users.
- Remember soft-prompt dismissal per `latest_build` value in local storage.
- Never raise `latest_build` before the new build is live in that store
  (phased/staged rollouts mean "live" can be partial; the store page shows
  the update only to users in the rollout).

## Store links

- iOS: `https://apps.apple.com/app/id<APPLE_APP_ID>` (numeric ID from App Store Connect).
- Android: `https://play.google.com/store/apps/details?id=<android_package>`; on
  device, the `market://details?id=<android_package>` intent opens the Play Store
  app directly, with the https URL as fallback.
- Android alternative: the Play In-App Updates API (immediate or flexible
  updates) can replace the custom screen. Check the current Android docs and the
  stack's maintained plugin. Keep the config-driven gate anyway: it's the same
  lever on both platforms.

## When to raise the minimum (the user decides each time)

- A security or data-corruption bug in old builds.
- A backend change old builds can't handle (better: keep the API backward-compatible).
- A store-policy problem in old builds.

Before raising it: check how many active users are below the new minimum
(analytics, by build), and that the fixed build is fully rolled out on that
platform. Raising it in production is a Confirm-before action.

## Tests

Unit-test the pure function `decideUpdate(current, min, latest, dismissedFor)`
for: below min, equal to min, between min and latest, at latest, missing config
(0/0), and dismissed soft prompt.
