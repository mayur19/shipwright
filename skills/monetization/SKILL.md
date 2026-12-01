---
name: monetization
description: Implements the app's revenue model end to end for iOS and Android. For in-app purchases and subscriptions it sets up store products, server-side purchase validation (App Store Server API, Google Play Developer API), server-stored entitlements, lifecycle webhooks (App Store Server Notifications V2, Google Play Real-time Developer Notifications), restore purchases, and sandbox and license-tester testing, or uses RevenueCat if the user prefers. For ads it sets up mediation, consent (Google UMP / IAB TCF, ATT), test ads, a remote kill switch, app-ads.txt, frequency caps and safe placements. Also checks paywalls against store review rules. Use when the user says "add in-app purchases", "add subscriptions", "paywall", "add ads", "AdMob", "receipt validation", "restore purchases", "monetize my app", "remove ads purchase", or at the monetize phase.
license: MIT
metadata:
  version: "0.1.0"
  phase: monetize
---

# Monetization

Money code fails in quiet, expensive ways. Paid users lose access after a
renewal, refunded users keep it, a "free" app gets banned from its ad network
for invalid clicks. This skill builds the model chosen in `validation.md` so
the server is the source of truth for who has paid, every store event updates
it, and ads can be switched off remotely in seconds.

## Reads / writes

- Reads: `profile.yaml` (`monetization.model`, `stack.*`, `environments`,
  `ids.*`, `product.markets`), `.product/validation.md` (model, price points,
  competitor prices), `.product/stack.md`, the `feature-flags` setup (for the
  kill switch), `.product/decisions/`.
- Writes: app and backend code in the user's repo, `docs/monetization.md` in the
  user's repo (product IDs, entitlement map, test plan from
  [templates/monetization-plan.md](templates/monetization-plan.md)),
  `app-ads.txt` for the website (ads only), ADRs via `decision-record`.
- Owns keys: `phases.monetize`, shared with `compliance`. Doesn't change
  `monetization.model`, which `validate-idea` owns. If the user wants a
  different model, route there first.

## Before you start

- If `.product/profile.yaml` is missing, tell the user to run the `start` skill.
- If `monetization.model` is `null`, route to `validate-idea`. If it is `free`,
  confirm that nothing needs to be built, record that, and go to `compliance`.
- If it is `paid`, only store pricing and the paid-app agreement are needed.
  Do step 2 and skip the rest. Tell the user that refunds are handled by the stores.
- **Business prerequisites the user must finish first** (the agent can't do
  these): the paid applications agreement in App Store Connect, the payments
  profile / merchant account in Play Console, and tax forms and bank details in
  both. For ads, the ad network account plus its payment and tax details.
  Without them, products don't load, and testing fails with confusing errors.
- The app must already be on TestFlight and Play internal testing (phase
  `release`). Store products can't be tested from a debug build that was never uploaded.
- Check and record with the date: current store commission and small-business
  program rules (Apple and Google official pages), and the current minimum
  Google Play Billing Library version requirement.

## Ask the user

Ask in one message, pre-filled from `validation.md`:

1. **Confirm the model and products:** e.g. "monthly + yearly subscription with a
   7-day trial" or "remove-ads one-time purchase + rewarded ads". List product
   types (consumable, non-consumable, auto-renewing subscription) and prices.
2. **IAP: build it or use RevenueCat (or a similar service)?** Recommended:
   **RevenueCat** if the team is small and has no backend engineer. It
   handles receipt validation, webhooks, entitlements and cross-platform restore,
   which removes most of the server work below. Pick **in-house** if the user
   wants zero revenue share and full control, or already runs a solid backend.
   Check RevenueCat's current pricing live and tell the user the date.
3. **Ads: which mediation?** Recommended: start with **one network's own
   mediation** (e.g. AdMob mediation) and keep a **second provider integrated or
   ready to switch on**. If an ad account is suspended, revenue goes to zero
   that day unless a fallback exists. Mention other mediation platforms only if
   the user asks or already has one, and check their current terms.
4. **Ad formats and caps:** Recommended: banner on non-gameplay screens and an
   interstitial at natural breaks, no more often than one per few minutes; rewarded
   ads only for optional bonuses. Ask for the cap. Too many ads cause churn
   and one-star reviews.
5. **Who handles a paid user's support** (refund questions, "I paid but don't
   have access")? It decides what the admin console needs.

## Steps

1. **Record the decisions.** Write ADRs with `decision-record`: the IAP approach
   (in-house vs RevenueCat) and the ad network + mediation choice. Write
   `docs/monetization.md` from the template, listing product IDs (e.g.
   `<slug>_pro_monthly`). **Product IDs can never be reused after deletion**, so
   choose them carefully.
2. **Create products in both consoles** following
   [references/store-setup.md](references/store-setup.md): subscription groups and
   levels, base plans and offers, prices per region, localized names, review
   screenshot for Apple. The agent prepares the exact list. The user clicks
   Create, unless they explicitly ask the agent to drive the console API for this task.
3. **Client purchase flow** per stack:
   [references/flutter.md](references/flutter.md),
   [references/expo.md](references/expo.md) or
   [references/native.md](references/native.md). Always: load products from
   the store (never hardcode prices; show the localized price string), link the
   purchase to the signed-in user (`appAccountToken` on iOS,
   `obfuscatedAccountId` on Android), send the transaction to the server, and
   unlock only after the server says yes.
4. **Server validation and entitlements** (skip if using RevenueCat; use its
   webhooks to mirror entitlements into your backend instead). Follow
   [references/iap-server.md](references/iap-server.md) and the backend
   notes inside it:
   - verify every purchase with the App Store Server API / Google Play Developer
     API, de-duplicate by transaction ID / purchase token, then grant;
   - acknowledge or consume Google purchases from the server after granting.
     Unacknowledged purchases are refunded automatically;
   - store entitlements server-side ([templates/entitlements-schema.md](templates/entitlements-schema.md)),
     writable only by server code.
5. **Lifecycle webhooks:** App Store Server Notifications V2 to an HTTPS
   endpoint, and Google RTDN through a Pub/Sub topic to a push endpoint. Handle
   renewals, failed billing and grace periods, expirations, refunds and
   revocations, and plan changes. The table is in `iap-server.md`. Make handlers
   idempotent, and verify every signed payload.
6. **Restore purchases:** a visible "Restore purchases" button (Apple requires
   one for non-consumables and subscriptions), plus re-sync on sign-in on a new device.
7. **Paywall and review rules:** check the paywall against
   [references/paywall-rules.md](references/paywall-rules.md). Clear price and
   period, trial terms, how to cancel, and links to terms and privacy policy.
8. **Ads** (if the model includes ads): follow [references/ads.md](references/ads.md):
   consent first (UMP / TCF in EEA and UK; ATT on iOS before any tracking),
   **test ads and registered test devices in every non-prod build**, a remote
   kill switch per placement, frequency caps, no ads near tap targets,
   `app-ads.txt` from [templates/app-ads.txt](templates/app-ads.txt) on the
   developer website. Tell the user plainly: **never tap your own live ads, and
   don't ask friends to.** Invalid-traffic suspensions are often permanent.
9. **Admin and support:** if `stack.admin` is `nextjs`, add the entitlement view
   and a "grant goodwill entitlement with expiry" action (see the
   `admin-dashboard` skill's users module).
10. **Test** with the matrix in [references/testing.md](references/testing.md):
    Apple sandbox testers and StoreKit testing, Google license testers, test
    cards, accelerated renewals, refunds, and webhook delivery to staging.
    Write the results into `docs/monetization.md`.
11. **Analytics:** log `paywall_view`, `purchase_start`, `purchase_success`,
    `purchase_fail` (with reason) and `restore`. Log revenue only from the server
    to avoid double counting. Wire these into the funnel that `launch-and-growth`
    reviews.

## Confirm before

- Creating, pricing or changing products in App Store Connect or Play Console,
  and submitting them for review.
- Creating the Pub/Sub topic, IAM bindings or webhook endpoints in a shared
  environment. Deploying webhook or validation code to staging and to prod.
- Enabling billing on any cloud project, or signing up for RevenueCat or an ad
  network (the user does this).
- Switching ads to live ad unit IDs in a production build.
- Uploading `app-ads.txt` to the public website, and any push of this work.
- Issuing a refund or revoking a purchase through an API.

## Done when

- A sandbox / license-tester purchase on each platform reaches the server, gets
  verified, creates an entitlement, and unlocks the feature. Restore works on a
  fresh install.
- Test notifications from both stores reach the staging webhook and update the
  entitlement (renewal, expiry, refund at minimum).
- Non-prod builds show only test ads (a "Test Ad" label is visible). The ads kill
  switch hides every placement without an app update. Consent appears for an
  EEA test device. ATT appears before any tracking on iOS.
- `app-ads.txt` validates in the ad network console (if ads).
- The paywall passes every item in `paywall-rules.md`.

## Record

- `profile.yaml`: `phases.monetize: in-progress`, or `done` only if
  `compliance` has also finished (check `status.md`).
- `status.md`: products and IDs, IAP approach, ad network, what was tested, and the
  dates commissions and pricing were checked.
- ADRs: IAP approach, ad network/mediation, any third-party service.

## Next

`compliance` (privacy labels and data safety must list the purchase and ad
SDKs added here), then `store-submission` (phase `distribution`).
