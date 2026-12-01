# Flutter: purchases and ads

Check pub.dev for each package's current version, platform setup steps and
last-release date before adding it.

## Purchases

- **In-house:** the official `in_app_purchase` package (StoreKit on iOS, Play
  Billing on Android).
  - `InAppPurchase.instance.purchaseStream`: subscribe once at app start, before
    any purchase, so purchases that finish while the app was closed are not lost.
  - `queryProductDetails({...ids})`: show `ProductDetails.price` (localized).
  - `buyNonConsumable` / `buyConsumable` with a `PurchaseParam` whose
    `applicationUserName` carries your user link (check how it maps to
    `appAccountToken` / `obfuscatedAccountId` in the package docs; set the
    platform-specific params if needed).
  - On `PurchaseStatus.purchased` / `restored`: send
    `verificationData.serverVerificationData` + product ID to your verify
    endpoint, wait for the server's yes, then call `completePurchase` when
    `pendingCompletePurchase` is true. Skipping `completePurchase` leaves
    transactions stuck.
  - `restorePurchases()` behind the Restore button.
- **RevenueCat:** `purchases_flutter` (and `purchases_ui_flutter` for hosted paywalls).
  `Purchases.configure(...)` with the platform key, `Purchases.logIn(userId)`
  after sign-in, read `CustomerInfo.entitlements`.

## Ads

- `google_mobile_ads` (Google Mobile Ads + UMP consent APIs included):
  1. At launch, `ConsentInformation.instance.requestConsentInfoUpdate(...)`,
     then `ConsentForm.loadAndShowConsentFormIfRequired(...)`.
  2. Only after `canRequestAds()` is true, call `MobileAds.instance.initialize()`.
  3. Show a privacy-options entry point in settings when
     `getPrivacyOptionsRequirementStatus()` says it's required.
- Test devices: `MobileAds.instance.updateRequestConfiguration(RequestConfiguration(testDeviceIds: [...]))`
  in non-prod flavors only.
- Ad unit IDs and the app ID per flavor (dev/staging use Google's published
  test IDs; prod uses real ones), set through the flavor config created by the
  `environments` skill. The AdMob app ID also goes in `AndroidManifest.xml` and `Info.plist`.
- ATT: `app_tracking_transparency` (`TrackingTransparency.requestTrackingAuthorization()`),
  plus `NSUserTrackingUsageDescription` in `Info.plist`. Ask after the UMP flow
  and before loading ads, following the current Google guidance on ordering.
