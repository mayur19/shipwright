# Store product setup

Console layouts change. Follow the current official help pages: App Store
Connect Help ("Offer in-app purchases", "Offer auto-renewable subscriptions")
and Play Console Help ("Create and manage in-app products", "Create and manage
subscriptions").

## Prerequisites (user)

- App Store Connect → Business: Paid Apps agreement active, tax and banking complete.
- Play Console → payments profile linked, merchant account active.
- An app record exists in both consoles, and a build with the billing permission /
  StoreKit capability has been uploaded (Play needs an uploaded build that
  includes the Billing Library before it lets you create products).

## Naming

- Product IDs: `<slug>_<thing>_<period>`, e.g. `notes_pro_monthly`,
  `notes_pro_yearly`, `notes_remove_ads`. Lowercase, no spaces. **IDs are
  permanent and can't be reused after deletion.**
- One **entitlement** name per thing the user gets (`pro`, `no_ads`). Several
  products can grant the same entitlement.

## Apple

- Subscriptions live in a **subscription group**. A user can only have one active
  subscription per group. Rank levels (yearly and monthly of the same tier share a level).
- Each product needs a reference name, price (pick a base country; Apple
  generates other prices, which you can override), localized display name and
  description, and a **review screenshot** of the paywall.
- Introductory offers (free trial, pay-up-front, pay-as-you-go) are set per
  subscription. Promotional offers and offer codes are optional.
- The first IAP of an app must be submitted **with an app version**. Later
  ones can be reviewed on their own.

## Google

- Subscriptions have **base plans** (billing period, auto-renewing or prepaid,
  price per region) and **offers** (free trial, intro price, eligibility rules).
- One-time products: set them up as in-app products (consumable vs
  non-consumable is decided by whether your server consumes or only acknowledges).
- Configure **grace period** and **account hold** durations on the base plan, and
  match the server logic to them.
- Activate products after creating them. Inactive products don't load.

## Prices

Price from the competitor table in `validation.md`. Use the store's
price-tier tools rather than converting currencies by hand. Record the chosen
prices and the date in `docs/monetization.md`.
