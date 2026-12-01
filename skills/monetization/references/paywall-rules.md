# Paywall and store-review rules

Read the current **App Store Review Guidelines § 3.1** (especially 3.1.1 and
3.1.2 for subscriptions) and Google Play's **Payments** and **Subscriptions**
policies before you finalise the paywall, and record the date you checked them.
Reviewers reject paywalls for the items below more often than for anything else.

## Checklist

- [ ] Price shown is the store's localized price string, with the **billing
      period** next to it ("$X / month"), and is the most prominent price on screen.
- [ ] If showing a per-month equivalent for a yearly plan, the real charged
      amount ("$Y billed yearly") is equally clear.
- [ ] **Trial terms:** length, what it costs after, and when the first charge
      happens ("7 days free, then $X/year").
- [ ] Says it **auto-renews** until cancelled, and how to cancel (store
      subscription settings). Link to the platform's manage-subscriptions page
      if possible.
- [ ] Links to **Terms of Use (EULA)** and **Privacy Policy** on the paywall, and
      the same links in the store listing metadata where the store requires them.
- [ ] A visible **Restore purchases** control.
- [ ] A clear way to close the paywall (unless the app genuinely can't be used
      without a purchase, which reviewers scrutinise heavily).
- [ ] No misleading UI: no fake countdowns, no pre-selected expensive plan
      disguised as the only option, no "free" without the trial terms.
- [ ] Digital goods and features use store billing. Links to outside payment
      only where the current rules for that country explicitly allow it.
- [ ] What the user gets is listed, and matches what the app actually unlocks.
- [ ] The paywall works when the store is unavailable (shows an error, no crash, no
      infinite spinner).

## Before review

- Give Apple a review note explaining where the paywall is and, if needed, a demo
  account. Attach the paywall screenshot to each IAP.
- Make sure products are in "Ready to Submit" / active, and that the first IAP
  is submitted with the app version.
