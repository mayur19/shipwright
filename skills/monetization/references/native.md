# Native (SwiftUI + Kotlin/Compose): purchases and ads

Check Apple's StoreKit docs and Google's Play Billing Library release notes
for current APIs and the minimum Billing Library version Play requires.

## iOS: StoreKit 2

- `Product.products(for: ids)` → show `product.displayPrice`.
- `try await product.purchase(options: [.appAccountToken(userUUID)])`.
- On `.success(let verification)`: send `transaction.id` (and the JWS
  `verification.jwsRepresentation` if useful) to the server, wait for the grant,
  then `await transaction.finish()`.
- Start a `Task` at launch that iterates `Transaction.updates`, so renewals,
  refunds and Ask-to-Buy approvals arriving later are handled.
- Restore: `try await AppStore.sync()`, then re-read `Transaction.currentEntitlements`
  and re-sync with the server.
- SwiftUI's `SubscriptionStoreView` / `StoreView` can render a compliant paywall
  quickly. Check that it meets the paywall rules for your offer.
- Local testing: a StoreKit configuration file (`.storekit`) in the scheme.

## Android: Play Billing Library

- `BillingClient.newBuilder(context).setListener(purchasesUpdatedListener)`
  with pending purchases enabled (check the current builder method names).
- `queryProductDetailsAsync` → show the formatted price from the offer details.
- `launchBillingFlow` with `BillingFlowParams` including
  `setObfuscatedAccountId(hashOfUserId)`.
- On a purchase: send `purchaseToken` to the server. The server verifies and
  acknowledges/consumes it. Re-check with `queryPurchasesAsync` in `onResume`.
- Reconnect logic: the client can disconnect, so retry `startConnection` with backoff.

## Ads

- Google Mobile Ads SDK + User Messaging Platform SDK on both platforms:
  `ConsentInformation.requestConsentInfoUpdate` → `loadAndShowConsentFormIfRequired`
  → if `canRequestAds`, initialise Mobile Ads.
- Test devices: `RequestConfiguration` with test device IDs in debug/staging builds only.
- iOS: `NSUserTrackingUsageDescription`, `ATTrackingManager.requestTrackingAuthorization`,
  and the ad network's `SKAdNetworkItems` list in `Info.plist` (copy the
  current list from the network's docs).
- Android: the AdMob app ID `<meta-data>` in `AndroidManifest.xml`, and the
  `AD_ID` permission if you use the advertising ID (check the current Play rule).
