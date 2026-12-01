# Monetization test matrix

Run against **staging** backend and webhooks. Record results in `docs/monetization.md`.

## Setup

- **Apple:** sandbox tester accounts (App Store Connect → Users and Access →
  Sandbox). Sign in on the device under Settings → App Store → Sandbox Account
  (check the current location). Sandbox renewals are accelerated. Check the
  current renewal-rate table and that it is adjustable per tester. Use a StoreKit
  configuration file for fast local tests in Xcode.
- **Google:** add testers under Play Console → Settings → **License testing**,
  and install the app from the internal testing track. License testers get test
  payment methods ("always approves", "always declines", slow card) and shortened
  renewal periods (check the current table).
- Ads: register test devices; confirm the "Test Ad" label.

## Cases

| # | Case | iOS | Android |
|---|---|---|---|
| 1 | Buy each product; server verifies; entitlement appears; feature unlocks | | |
| 2 | Kill the app mid-purchase; relaunch; purchase completes and unlocks | | |
| 3 | Declined card / cancelled sheet: friendly message, no entitlement | | |
| 4 | Pending purchase (Ask to Buy / slow card): no entitlement until approved | | |
| 5 | Restore on a fresh install / second device | | |
| 6 | Subscription renews (accelerated): `expiresAt` moves via webhook | | |
| 7 | Auto-renew off → expires: access removed at expiry | | |
| 8 | Billing failure → grace period keeps access → recover | | |
| 9 | Refund / revoke: access removed via webhook | | |
| 10 | Upgrade / downgrade between plans | | |
| 11 | Replay the same webhook twice: no double grant | | |
| 12 | Forged transaction ID / token sent to verify endpoint: rejected | | |
| 13 | Sandbox purchase sent to **prod** backend: not granted | | |
| 14 | Ads: consent form on EEA test device; ATT prompt; kill switch hides ads; caps hold | | |
| 15 | Remove-ads purchase hides ads immediately and after reinstall | | |

Apple refunds in sandbox: check the current docs for how to simulate refunds
(StoreKit testing in Xcode supports it). Google: refund and revoke test
orders from Play Console → Order management.
