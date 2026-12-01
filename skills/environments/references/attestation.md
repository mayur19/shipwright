# App attestation per environment

Attestation proves a request came from your genuine app on a real device, not a
script using your public config. It is the second half of "public config is safe":
rules decide *what* a user may do, attestation cuts off traffic that isn't from
your app at all.

| Platform | Provider |
|---|---|
| iOS | App Attest (fallback: DeviceCheck for older OS versions) |
| Android | Play Integrity API |
| Simulators, emulators, CI, local dev | debug provider + registered debug tokens |

## Firebase: App Check

1. Register each app in each project for App Check (console → App Check), choosing
   App Attest / DeviceCheck for iOS and Play Integrity for Android. iOS App Attest
   needs the App Attest capability/entitlement in the app; Play Integrity needs the
   app's signing certificate fingerprints registered in the Firebase project,
   including the Play App Signing key once the app is on Google Play.
2. In the app, initialise App Check **before** other Firebase calls. Use the debug
   provider for the dev flavor and debug builds, and the real providers for staging
   and prod release builds. Check the current SDK docs for your stack (the
   provider class names change between SDK versions).
3. Debug tokens: run the dev build, copy the debug token it logs, and add it in the
   console (App Check → Apps → Manage debug tokens). Give CI its own token, stored
   as a CI secret. Debug tokens are credentials: never commit them.
4. **Monitor before enforcing.** App Check metrics show verified vs unverified
   requests per product. Turn on enforcement per product (Firestore, Storage,
   Functions, Auth...) only when unverified traffic is explained. Older app
   versions without App Check will be rejected once you enforce.
5. Server code: callable functions can require App Check; custom endpoints can
   verify the token with the Admin SDK.

Recommended order: dev = debug provider, enforcement optional; staging = enforce
first and test; prod = enforce after staging has passed and metrics are clean.

## Supabase or custom backend

There's no built-in equivalent. Options, from simplest:

- Rely on RLS / server authorization and rate limits, and add CAPTCHA protection
  on auth endpoints where the platform supports it.
- For sensitive actions (purchases, rewards, anti-abuse), have the app request
  a Play Integrity token or App Attest assertion and verify it server-side (an
  Edge Function or your API) using Google's and Apple's official verification flows.

Record which option is chosen per environment in the Environments section of `workflow.md`.
