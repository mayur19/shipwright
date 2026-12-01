# Server-side purchase validation, entitlements and webhooks

Check the official API references at run time: Apple "App Store Server API" and
"App Store Server Notifications" (developer.apple.com/documentation), and Google
"Google Play Developer API" (`purchases.subscriptionsv2`, `purchases.products`)
and "Real-time developer notifications reference" (developer.android.com).
Apple's legacy `verifyReceipt` endpoint is deprecated, so don't build on it.

## Principles

1. **The server decides.** The client sends a transaction; the server asks the
   store whether it's real and active, then writes the entitlement. The client reads
   the entitlement and never writes it.
2. **Idempotent.** Key purchases by Apple `originalTransactionId` /
   `transactionId` and Google `purchaseToken`. Processing the same event twice
   changes nothing.
3. **Link to the user.** Set `appAccountToken` (a UUID you map to the user) on
   iOS and `obfuscatedAccountId` on Android at purchase time. Check it on the server.
4. **Store events, derive state.** Keep the raw verified events, and compute
   `entitlements` from them. When a bug happens, you can replay.

## Apple

- Credentials: an **In-App Purchase key** (`.p8`) from App Store Connect →
  Users and Access → Integrations, plus the key ID, issuer ID and bundle ID. The
  key goes in the backend's secret manager only.
- Use Apple's official **App Store Server Library** (Node, Python, Java and Swift
  versions exist; check the current list). It creates the JWT, calls the API
  and verifies signed payloads (JWS) against Apple's root certificates.
- Validate a purchase: the app sends the StoreKit 2 transaction ID → the server
  calls **Get Transaction Info** (and **Get All Subscription Statuses** for
  subscriptions) → check `bundleId`, `productId`, `appAccountToken`,
  `environment` (Sandbox vs Production), `revocationDate`, `expiresDate`.
- Use the sandbox base URL for TestFlight/sandbox, and production for live. A common
  pattern is to try production and fall back to sandbox when it reports the
  transaction isn't found. Never accept sandbox transactions as entitlements in prod
  for real users.
- **App Store Server Notifications V2:** set the production and sandbox URLs in
  App Store Connect (App Information). Each POST has a `signedPayload`. Verify it
  with the library before trusting anything. Use **Request a Test Notification**
  to prove the endpoint works.

## Google

- Credentials: a Google Cloud service account linked in Play Console (Users and
  permissions) with the financial/order permissions the API needs. Store its key
  in the secret manager, or better, use workload identity on Google Cloud so no
  key file exists.
- Validate: the app sends `purchaseToken` + product ID → the server calls
  `purchases.subscriptionsv2.get` (subscriptions) or `purchases.products.get`
  (one-time) → check state is purchased/active, `obfuscatedExternalAccountId`
  matches, the token is unseen → grant → **acknowledge** (`purchases.products.acknowledge`,
  `purchases.subscriptions.acknowledge`) or **consume** (`purchases.products.consume`).
  Unacknowledged purchases are refunded automatically after a few days.
- Never grant on `PENDING`. Handle `linkedPurchaseToken` on upgrades (revoke
  the old token's entitlement).
- **RTDN:** create a Pub/Sub topic, grant Google Play's notification service
  account publish rights on it (the exact account is in the RTDN setup docs),
  set the topic in Play Console → Monetization setup, and add a push
  subscription to your HTTPS endpoint (with authentication on the push). The
  message only says *something changed*. Always re-fetch the purchase from the
  API to learn the new state.
- Poll the **Voided Purchases API** on a schedule as a backstop for refunds and chargebacks.

## Lifecycle → entitlement

| Event (Apple V2 type / Google notification) | Entitlement action |
|---|---|
| New purchase / `SUBSCRIBED` / `SUBSCRIPTION_PURCHASED` | grant until `expiresAt` |
| Renewal / `DID_RENEW` / `SUBSCRIPTION_RENEWED` | extend `expiresAt` |
| Billing failed, in grace / `DID_FAIL_TO_RENEW` (subtype grace) / `SUBSCRIPTION_IN_GRACE_PERIOD` | **keep access** until grace ends; nudge the user to fix payment |
| Account hold / billing retry, no grace / `SUBSCRIPTION_ON_HOLD` | remove access; keep the record |
| Recovered / `SUBSCRIPTION_RECOVERED` | restore access |
| Auto-renew turned off / `DID_CHANGE_RENEWAL_STATUS` / `SUBSCRIPTION_CANCELED` | keep access until `expiresAt`; maybe a win-back offer |
| Expired / `EXPIRED` / `SUBSCRIPTION_EXPIRED` | remove access |
| Refund or revoke / `REFUND`, `REVOKE` / `SUBSCRIPTION_REVOKED`, voided purchase | remove access now; claw back consumables |
| Plan change / `DID_CHANGE_RENEWAL_PREF` / new token with `linkedPurchaseToken` | switch product at the right time |

Check the current notification type lists in the docs. New types get added.
Log unknown types and alert, rather than failing.

## Backend notes

- **firebase:** callable/HTTPS Cloud Functions for `verifyPurchase` and the two
  webhooks; entitlements in `users/{uid}/entitlements/{id}` with Security Rules
  `allow read: if request.auth.uid == uid; allow write: if false;`. Secrets in
  Secret Manager. Pub/Sub push can target the HTTPS function, or use a
  Pub/Sub-triggered function.
- **supabase:** Edge Functions for verify and webhooks; an `entitlements` table
  with RLS `select` for the owner only and no client insert/update; the service role
  key only inside the functions. Pub/Sub push to the Edge Function URL with an
  auth token you verify.
- **custom:** the same endpoints in your API. Writes happen in one transaction with
  the event log.

## RevenueCat path

If chosen: configure products and entitlements in its dashboard, use its SDK in
the app, set the app user ID to your user ID, and add its webhook to your backend so
entitlements are mirrored server-side for your own features and the admin console.
You still create products in both stores, and you still handle restore in the UI.
