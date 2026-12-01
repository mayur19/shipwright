# Accounts and memberships a mobile product needs

Fees, eligibility rules and review times change. **Check each official page at run
time** and tell the user the current fee and the date you checked. Never enrol or
pay on the user's behalf.

| Account | Needed by phase | Why it can be slow | Official source to check |
|---|---|---|---|
| GitHub | `source-control` | Instant | github.com/signup |
| Apple Developer Program | `release` (TestFlight), `distribution` | Identity verification. Organisations need a D-U-N-S number, which can take days or weeks to issue | developer.apple.com/programs/enroll |
| Google Play Console | `release`, `distribution` | Identity verification. New **personal** accounts have historically had to run a closed test with a minimum number of testers for a minimum number of days before production access. Check the current rule; it decides your launch date | support.google.com/googleplay/android-developer (search "testing requirements for new personal developer accounts") |
| Backend provider (Firebase or Supabase) | `foundation` | Instant; free tiers exist. Billing may be required for some features (e.g. server functions) | firebase.google.com/pricing, supabase.com/pricing |
| Domain name | `distribution` (privacy policy URL, support URL), `grow` | Instant, costs money | any registrar |
| Business entity / D-U-N-S | Optional, but changes how the developer name appears in stores and can't always be changed later | Weeks | your local registrar; dnb.com for D-U-N-S |

## Decisions to raise early

1. **Personal or organisation developer account?** The store shows the account name
   as the seller. Moving an app from a personal account to an organisation later
   is possible on both stores but is a manual transfer process. If the user plans to form
   a company, recommend doing that before enrolling.
2. **Who owns the accounts?** For teams, the accounts belong to the business, not
   to one engineer. Add teammates with roles; don't share passwords.
3. **Ad networks and payments** need tax and bank details before money flows.
   Raise this at the `monetize` phase, not now.

## What to tell the user

Give a short list of the accounts they don't have yet, ordered by how long each
takes, with the current fee you looked up and the date you checked it. Suggest
starting the slow ones (Apple organisation, D-U-N-S, Play closed testing) now,
in parallel with building.
