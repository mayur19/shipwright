# Expo (React Native): purchases and ads

Billing and ad SDKs contain native code, so they **don't work in Expo Go**. Use
a development build (`npx expo run:ios|android` or an EAS development build)
and config plugins. Check each package's README for its current config plugin
options and Expo SDK compatibility.

## Purchases

- **In-house:** a maintained StoreKit 2 + Play Billing library such as
  `expo-iap` or `react-native-iap` (check both for recent releases and Expo SDK
  support, and pick one). Flow: fetch products → show the localized price →
  request purchase with your user link (`appAccountToken` iOS,
  `obfuscatedAccountIdAndroid` or the library's equivalent) → send the
  transaction ID / purchase token to your verify endpoint → finish the
  transaction only after the server grants. Keep the purchase-update listener
  mounted from app start.
- **RevenueCat:** `react-native-purchases` (and `react-native-purchases-ui`).
  `Purchases.configure({ apiKey })`, `Purchases.logIn(userId)`, read
  `customerInfo.entitlements.active`.

## Ads

- `react-native-google-mobile-ads`: add its config plugin with the iOS and
  Android app IDs in `app.json` / `app.config.ts` (per environment via
  `app.config.ts` variables).
  - Consent: its `AdsConsent` API wraps UMP. Request a consent info update, then
    show the form if required, then initialise ads.
  - Test devices: `mobileAds().setRequestConfiguration({ testDeviceIdentifiers: [...] })`
    in non-prod only. Use `TestIds` for ad units outside prod.
- ATT: `expo-tracking-transparency` (`requestTrackingPermissionsAsync()`), and set
  the usage description through its config plugin.
