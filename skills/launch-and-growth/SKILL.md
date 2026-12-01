---
name: launch-and-growth
description: Launches a mobile app and sets up growth. Builds a landing page with official App Store and Google Play badges, a smart app banner, Universal Links and Android App Links (apple-app-site-association, assetlinks.json) with store fallback, basic SEO (titles, meta, Open Graph, sitemap, app structured data), ASO (keywords from the market brief, title and subtitle, story screenshots, localized listings, store A/B tests), the native in-app rating prompt at positive moments, a launch checklist (waitlist email, community posts, Product Hunt, press kit), and a funnel review 1 to 2 weeks after launch against the kill criteria. Use when the user says "landing page", "launch my app", "ASO", "app store optimization", "deep links", "universal links", "app links", "get more downloads", "ask for reviews", "rating prompt", "Product Hunt", "press kit", "launch checklist", or at the grow phase.
license: MIT
metadata:
  version: "0.1.0"
  phase: grow
---

# Launch and growth

A good app with no launch plan gets a few downloads from friends and then nothing.
This skill puts the basic growth machinery in place: a page people can find and
share, links that open the app, store listings written for search, a polite way
to ask for ratings, a launch-day plan, and an honest look at the numbers two
weeks later against the kill line set in `validation.md`.

## Reads / writes

- Reads: `profile.yaml` (`product.*`, `product.markets`, `stack.*`, `ids.*`,
  `environments`), `.product/brief.md` (competitors, keywords, audience,
  communities), `.product/validation.md` (core loop, success and kill criteria),
  `docs/legal/` (privacy and terms URLs from `compliance`), the store listing
  drafts from `store-submission`.
- Writes in the user's repo: a `web/` (or chosen) landing site, the
  `.well-known/` files, `docs/growth/aso.md`, `docs/growth/launch-checklist.md`,
  `docs/growth/funnel-review-<date>.md`, the rating-prompt code, and a
  `## Growth` section appended to `.product/runbooks/launch-day.md` (that file is
  owned by `incident-runbook`; this skill never rewrites the rest of it).
- Owns keys: `phases.grow`.

## Before you start

- If `.product/profile.yaml` is missing, tell the user to run the `start` skill.
- The store listings should exist (phase `distribution`), and the privacy policy
  should be live (phase `monetize`). If not, say which items are missing. A landing
  page and ASO work can still start.
- You need the App Store app ID, the Android package name, the iOS Team ID +
  bundle ID, and the Play app-signing certificate SHA-256 (Play Console → App
  integrity) for deep links. Ask the user for the ones not in `ids.*`.
- The user needs a domain. If they don't have one, buying one is their call
  (paid). Recommend it, and **confirm before** any purchase.

## Ask the user

1. **Landing page tech and host:** Recommended: a small static site (plain HTML
   or the framework the team already uses; Next.js if `stack.admin` is
   `nextjs`, so there's one toolchain), hosted on the backend's hosting (Firebase
   Hosting for `firebase`) or any static host. Check free-tier terms live.
2. **Pre-launch waitlist?** Recommended: yes, if launch is more than 2 weeks
   away. An email list is the only launch audience you own. Which email tool
   (check pricing; a free tier usually suffices)?
3. **Listing languages:** `product.markets` holds countries, not languages.
   Derive candidate store locales from them (e.g. `KR` → `ko`, `BR` → `pt-BR`,
   `CA` → `en-CA` + `fr-CA`; `global` → the source language plus the top markets
   in the brief) and ask the user to confirm the list. Check each store's
   supported locale codes. Recommended: localize the listing (not necessarily the
   app) for the top non-English markets in the brief.
4. **Launch channels:** which communities the user actually belongs to (from the
   brief), Product Hunt yes/no, press outreach yes/no. Recommended: 2–3
   communities where they're already a real member. Cold-posting everywhere gets
   removed and annoys people.
5. **Where to ask for ratings:** the positive moment in the core loop
   (e.g. "after the 3rd completed workout"). Pre-filled from `validation.md`.

## Steps

1. **Landing page** per [references/landing-page.md](references/landing-page.md):
   one clear headline from the one-liner, 3 benefit sections with real
   screenshots, **official store badges** used per Apple's and Google's badge
   guidelines (downloaded from their official badge pages, unmodified, linking to
   the listings), waitlist form (if chosen), and footer links to privacy, terms,
   support and the account-deletion page. Fast, mobile-first, accessible.
2. **Smart app banner:** add the `apple-itunes-app` meta tag (Safari on iOS).
   For Android and other browsers, use a small, dismissible custom banner that
   links to Play. It must never block content (search engines penalise intrusive
   interstitials).
3. **Deep links** per [references/deep-links.md](references/deep-links.md):
   publish `/.well-known/apple-app-site-association` and
   `/.well-known/assetlinks.json` from the templates, configure the app for the
   stack, decide which paths open the app, and make every such path also work as a
   web page that falls back to the store badge. Verify with
   [scripts/check-deep-links.sh](scripts/check-deep-links.sh) `<domain>`.
4. **SEO basics:** a unique `<title>` and meta description per page, Open
   Graph and Twitter card tags with a share image, `sitemap.xml`, `robots.txt`,
   canonical URLs, `SoftwareApplication` / `MobileApplication` JSON-LD from
   [templates/structured-data.json](templates/structured-data.json). Only
   include ratings that appear on the page and come from real users. Submit the
   sitemap in the search engines' webmaster tools (the user signs in).
5. **ASO** per [references/aso.md](references/aso.md): build the keyword list
   from `brief.md` (competitor names are off-limits in metadata), write the title,
   subtitle / short description, keywords field and description for each
   store and locale, plan 5–8 screenshots that tell the core-loop story, and set
   up one A/B test per store (Apple Product Page Optimization, Google Play store
   listing experiments). Write all of it to `docs/growth/aso.md` from
   [templates/aso.md](templates/aso.md).
6. **In-app rating prompt** per [references/rating-prompt.md](references/rating-prompt.md):
   native API only, triggered after a positive moment, rate-limited by your own
   logic too, never after an error or on first launch, and never gated
   ("rate us 5 stars to unlock"). Add a separate "Send feedback" entry in
   settings for unhappy users. Don't route people away from the store based on
   their sentiment in a way that violates store policy.
7. **Launch checklist:** copy [templates/launch-checklist.md](templates/launch-checklist.md)
   to `docs/growth/launch-checklist.md` and fill it in: waitlist email draft,
   per-community post drafts (each checked against that community's
   self-promotion rules, read live), Product Hunt plan (check its current rules),
   press kit page (icon, screenshots, one-liner, founder contact, fact sheet), and
   launch-day monitoring (crash dashboard, reviews, support inbox). Then
   **append** the `## Growth` section from
   [templates/launch-day-runbook.md](templates/launch-day-runbook.md) to
   `.product/runbooks/launch-day.md`. That file belongs to `incident-runbook`
   (go/no-go, rollback triggers, levers); if it doesn't exist yet, run
   `incident-runbook` first rather than creating it here. On a re-run, replace
   only the `## Growth` section.
8. **Analytics funnel:** confirm the events exist for: landing visit → store
   click → install → sign-up → first core-loop completion → D1/D7 return →
   paywall view → purchase. Add any missing ones (in a ticket if the
   `issue-workflow` is in use). Use UTM-tagged links per channel so you
   can see what worked.
9. **Funnel review 1–2 weeks after launch:** schedule it with the user. Fill
   [templates/funnel-review.md](templates/funnel-review.md) with real numbers,
   compare against each success and kill criterion in `validation.md`, and
   recommend one of: keep going, fix the biggest drop-off, pivot, or stop. Be
   honest. The kill line was written to be used.

**Never** buy reviews, swap reviews, offer rewards for ratings, ask friends to post
reviews, or write reviews yourself. Both stores prohibit it, and it can get the
app or the developer account removed. Never post in a community as if you were a
customer.

## Confirm before

- Buying a domain or any paid plan (hosting, email tool, ads).
- Deploying the landing page or `.well-known` files to the public domain, and
  changing DNS records.
- Changing live store listings, starting store A/B tests, or submitting new
  screenshots or metadata.
- Sending the waitlist email or any email to users.
- Creating issues (e.g. for missing analytics events).
- Every public post: each community post, the Product Hunt launch, press emails,
  social posts. Show the final text first.
- Pushing this work to the remote.

## Done when

- The landing page is live on HTTPS with badges linking to both listings, legal
  links in the footer, valid Open Graph tags (checked with a share debugger),
  sitemap submitted, and the structured data passing Google's Rich Results Test
  (or explicitly without ratings).
- `check-deep-links.sh <domain>` passes. A link tapped in Notes/Messages (iOS) and
  in a messaging app (Android) opens the app on a device with it installed, and the
  web page with the store fallback on one without it. Android verification reports the domain as verified.
- `docs/growth/aso.md` has metadata for each store and locale within the
  current character limits, a screenshot plan, and one A/B test defined.
- The rating prompt fires only at the chosen moment (shown in a test or log).
- The launch checklist is complete, or each open item has an owner and date.
- `.product/runbooks/launch-day.md` has a `## Growth` section and its other
  sections are unchanged.
- The funnel review is scheduled (date in `status.md`), or done and written up.

## Record

- `profile.yaml`: `phases.grow: done` when the landing page is live and the launch
  checklist is complete; `in-progress` before that.
- `status.md`: landing URL, launch date, channels used, funnel review date
  and outcome.
- ADR via `decision-record` for any paid growth tool, and for the post-review
  decision (continue / pivot / stop).

## Next

Back to `next` for anything left. After the funnel review: a pivot goes to
`validate-idea` (refresh) and a stop is recorded as an ADR. Otherwise keep shipping
with the ongoing workflow skills.
