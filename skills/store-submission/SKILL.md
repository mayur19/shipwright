---
name: store-submission
description: Prepares and submits an iOS and Android app to App Store Connect and Google Play. Writes the store listings as versioned files in the repo, inventories every SDK to fill in Apple App Privacy and the Play Data safety form truthfully, checks privacy manifests, account deletion, ATT, age and content ratings, target API level, export compliance and in-app purchase readiness, writes review notes with a demo account, then submits with a phased release or staged rollout and handles rejections. Use when the user says "submit to the App Store", "publish on Google Play", "store listing", "app review", "Data safety form", "privacy nutrition label", "privacy manifest", "my app got rejected", "phased release", "staged rollout", "screenshots for the store", or at the distribution phase.
license: MIT
metadata:
  version: "0.1.0"
  phase: distribution
---

# Store submission

Getting an app approved is mostly paperwork that has to match the code exactly.
Most rejections come from the same few gaps: privacy answers that don't match
what an SDK actually collects, no in-app account deletion, purchases missing from
the first review, a missing terms link, or a reviewer who couldn't log in. This
skill closes those gaps first, keeps the listings as files in the repo, and then
submits with a gradual rollout.

## Reads / writes

- Reads: `profile.yaml` (`product.*`, `stack.*`, `ids.*`, `monetization.model`,
  `environments`), `.product/brief.md` (positioning, keywords, competitors),
  `.product/validation.md` (core loop, monetization), `.product/status.md`,
  `docs/legal/data-inventory.md` and `docs/legal/store-declarations.md` (owned by
  `compliance`: the single source for SDKs, data collected and privacy answers).
- Writes, in the user's repo:
  - `store/listing.md` (master copy for both stores, from [templates/listing.md](templates/listing.md))
  - `store/review-notes.md` (from [templates/review-notes.md](templates/review-notes.md))
  - `store/submission-checklist.md` (from [templates/submission-checklist.md](templates/submission-checklist.md))
  - the automation metadata folders if the user opts in (see step 9)
- Owns keys: `phases.distribution`.

## Before you start

- If `.product/profile.yaml` is missing, tell the user to run the `start` skill.
- Distribution comes after release, operate and monetize. `phases.release`
  should be `done` (a signed build reached TestFlight and Play internal testing),
  and `phases.operate` and `phases.monetize` `done` or `skipped`: crash reporting,
  the kill switch and the update gate ship in the reviewed build, and the paywall
  and legal pages must work for review. If one isn't, say which and route to it
  (`release-flow`/`release-build`, `observability`/`feature-flags`/`incident-runbook`,
  `monetization`/`compliance`). You can still draft listings in parallel.
- `docs/legal/data-inventory.md` must exist and be current. If `compliance` hasn't
  run, run its data-inventory step (step 1) first; this skill keeps no inventory
  of its own.
- `ids.ios_bundle_id` and `ids.android_package` must be set (owned by `environments`).
- If `monetization.model` is `iap`, `subscription` or `hybrid`, the products must
  already exist in both consoles and be verified server-side (the `monetization`
  skill). Submitting an app whose paywall shows nothing gets it rejected.
- Legal pages must be live at public URLs: privacy policy always, terms/EULA for
  subscriptions, and a web account-deletion page for Play when the app has
  accounts. The `compliance` skill writes them. Without them, stop here.
- The user must hold the developer accounts (Apple Developer Program, Play
  Console). The agent never creates accounts or pays fees.

## Ask the user

Ask once, together:

1. **Listing languages.** `product.markets` lists countries, not languages.
   Derive candidate store locales from them (e.g. `KR` → `ko`, `BR` → `pt-BR`,
   `CA` → `en-CA` + `fr-CA`; `global` → the source language plus the top
   markets in the brief), check them against each store's supported locale list,
   and ask the user to confirm. Default: the primary language written first,
   others translated by a fluent human. Machine-translated listings read badly
   and cost installs.
2. **Release style.** Default: App Store phased release on, and a Play staged
   rollout starting small (for example 5–10%) and widening every day or two if
   crash and review signals are clean. Why: a bad build then reaches only a few users.
   The percentages and pace are the user's call.
3. **Manual or automatic release after approval.** Default: manual ("hold for
   me"), so launch day is chosen, not set by when review finished. Play's
   equivalent is managed publishing.
4. **Automation.** Default: keep the listings as files in the repo and push them
   with a CLI tool (fastlane `deliver`/`supply`, or EAS Metadata for the Apple side
   on Expo). Hand-editing in two consoles drifts quickly. Alternative: edit in the
   consoles and keep `store/listing.md` as the source copy.
5. **Demo account for review.** If any feature is behind login, a paywall or a
   region check, who creates a reviewer account, and can it bypass one-time codes?
6. **Play account type.** Personal or organization, and when it was created. New
   personal accounts may have to run a closed test with a minimum number of
   testers for a minimum number of days before production access. Look up
   the current rule in the Play Console Help and record the date.

## Steps

1. **Look up the volatile requirements now** and record each with its source URL
   and date in `store/submission-checklist.md`: the required screenshot sizes per
   device class for both stores, Play's target API level requirement, Apple's
   minimum SDK / Xcode requirement for uploads, the privacy-manifest and
   required-reason API rules, and the Play closed-testing rule if it applies.
   Never rely on remembered values; these change every year.
2. **Read the data inventory** (`docs/legal/data-inventory.md`, owned by
   `compliance`) before touching any privacy form. Check it's current per
   [references/privacy-declarations.md](references/privacy-declarations.md):
   every runtime dependency in today's lockfiles has a row. If one is missing,
   update the inventory through `compliance` (its step 1), not a copy here.
3. **Fill the privacy declarations from the inventory:** Apple App Privacy and the
   Play Data safety form, starting from `docs/legal/store-declarations.md` if
   `compliance` drafted it. Every row in the inventory maps to an answer. If an SDK
   is used for tracking (cross-app or cross-site advertising, data brokers), the
   app needs App Tracking Transparency on iOS. If nothing tracks, don't show the
   ATT prompt at all. Prepare the answers as text in the checklist; the user pastes
   or confirms them in the consoles (most of these forms have no public API).
4. **Privacy manifests:** make sure the app's privacy manifest exists and declares
   its required-reason API use and collected data, and that each third-party SDK
   on Apple's list ships its own manifest at a recent enough version. Stack
   detail: [references/flutter.md](references/flutter.md),
   [references/expo.md](references/expo.md), [references/native.md](references/native.md).
5. **Store-policy features in the app.** Verify in the running build, not in the code:
   - account deletion reachable from inside the app when accounts can be created,
     and a web deletion URL for Play;
   - privacy policy link in the app and in both listings;
   - for subscriptions: price, period and renewal terms near the buy button, a
     terms/EULA link and a privacy link in the paywall, and restore purchases;
   - the ATT purpose string is honest and the prompt only appears if the app tracks;
   - login options meet the store's current rules for third-party sign-in (check
     Apple's guideline on sign-in options);
   - export compliance: declare encryption use in the app config so every
     upload doesn't stop to ask (stack files show where).
6. **Write the listing** in `store/listing.md` using
   [references/listing-checklist.md](references/listing-checklist.md): name,
   subtitle / short description, full description, keywords, promotional text,
   category, support URL, marketing URL, privacy policy URL, "what's new". Keep
   claims true and avoid other brands' names in keywords. Plan screenshots per
   required size: the first two must show the core loop from `validation.md`. An app
   preview / promo video is optional.
7. **Ratings and forms.** Prepare answers for Apple's age-rating questionnaire and
   Play's content rating (IARC) questionnaire, Play's target audience and ads
   declaration, app access (the demo account), and any government/financial/
   health declarations that apply. Answer honestly: wrong answers can lead to removal later.
8. **Review notes and demo account.** Fill `store/review-notes.md`: what the app
   does in two lines, how to reach every gated feature, the demo credentials
   (stored in the console field, never committed — the file holds a placeholder),
   where purchases are, and any hardware or region the reviewer needs. If IAPs or
   subscriptions are new, attach them to this version for review; Apple reviews
   first-time purchases together with the binary.
9. **Automation (if chosen).** Use [references/automation.md](references/automation.md):
   pull the current console metadata into the repo first (so nothing is
   overwritten), then put listing text in the tool's folder layout. The
   [templates/Fastfile](templates/Fastfile) has metadata-only lanes. Credentials
   (App Store Connect API key, Play service account) live in CI secrets or the
   user's keychain, never in git.
10. **Dry run.** Run the tool's validate/precheck mode, or walk the console's
    submission page, and list everything still blocking. Fix, then show the user
    the full checklist with every item ticked or explained.
11. **Submit** (after the user's yes): Apple — select the build, attach purchases,
    set phased release and manual/automatic release, submit for review. Play —
    create the production release (or the closed test, if that rule applies) from
    the tested build, set the rollout percentage, send for review, with managed
    publishing on if the user wants to choose the go-live moment.
12. **If rejected**, follow [references/review-and-rejections.md](references/review-and-rejections.md):
    read the cited guideline, change the app or metadata, reply in the
    Resolution Center (Apple) or the policy email / Policy status page (Play) saying
    what changed, and resubmit. Don't argue without a change unless the reviewer
    is factually wrong. Then show it with evidence and ask for clarification.
13. **After approval:** release (or let managed publishing / manual release wait for
    the user), then widen the rollout per
    [references/release-rollout.md](references/release-rollout.md), watching the
    crash-free rate and reviews (`observability`) before each step.

## Confirm before

- Every upload of a build, metadata push or screenshot upload to either console.
- Running `compliance`'s inventory step here, if it changes `docs/legal/`.
- Every "Submit for review" / "Send for review", and every release to production.
- Each rollout increase, pause/halt or full release.
- Changing pricing, availability (countries) or the Play account/app settings.
- Replying publicly to reviews, or sending messages to App Review / Play support.
- Anything that costs money (developer program fees, paid screenshot/translation services).

## Done when

- `store/listing.md`, `store/review-notes.md` and
  `store/submission-checklist.md` exist; every requirement in the checklist has a
  source URL and a check date.
- Every SDK in the lockfiles appears in `docs/legal/data-inventory.md`, and the
  privacy answers match it row by row.
- On a release build: account deletion works, legal links open, the paywall shows
  real products with terms, and ATT appears only if the inventory says the app tracks.
- Both stores show the version as submitted ("Waiting for Review" / "In review"),
  or approved and released.

## Record

- `profile.yaml`: `phases.distribution: in-progress` when you start, `done` once
  both listings are submitted for review.
- `status.md`: submission dates, review outcomes, rejections and the fix, rollout
  plan, any Play closed-test start date and end date.
- ADR (via `decision-record`) for the release style (phased/staged, manual
  release) and if the app adopts ATT or a tracking SDK.

## Next

`admin-dashboard` (optional) or `launch-and-growth`. Watch the rollout with the
`observability` dashboards and `incident-runbook`.
