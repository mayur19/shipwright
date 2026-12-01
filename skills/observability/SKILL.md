---
name: observability
description: Sets up production visibility for an iOS and Android app and its backend. Wires crash reporting (Crashlytics or Sentry) with symbol upload in release builds, a small snake_case analytics event taxonomy tied to the validation funnel and documented in a tracking plan, screen views, PII-free user properties and consent, structured server logs, alerts on crash-free rate, error spikes, function failures and budget, uptime checks, and one launch KPI dashboard, then verifies events arrive in debug view. Use when the user says "add crash reporting", "Crashlytics", "Sentry", "analytics", "track events", "tracking plan", "DebugView", "alerts", "monitoring", "logging", "uptime", "dashboard", "budget alert", "how do I know if my app is crashing", or at the operate phase.
license: MIT
metadata:
  version: "0.1.0"
  phase: operate
---

# Observability

After launch, the app runs on thousands of devices you can't see. Without crash
reports you learn about bugs from 1-star reviews; without a funnel you can't tell
whether the kill criteria in `validation.md` have fired; without alerts a broken
function or a runaway bill goes unnoticed for days. This skill sets up the
smallest set of signals that answers three questions: is it broken, is it
working for users, and is it costing what we expect.

## Reads / writes

- Reads: `profile.yaml` (`stack.*`, `environments`, `ids.*`, `product.markets`,
  `monetization.model`), `.product/validation.md` (core loop, success and kill
  criteria), `.product/stack.md`, `docs/legal/data-inventory.md` if present.
- Writes, in the user's repo:
  - crash and analytics wiring in the app; structured logging in server code
  - `docs/tracking-plan.md` (from [templates/tracking-plan.md](templates/tracking-plan.md))
  - `.product/runbooks/monitoring.md` (alerts, dashboards, who watches; from
    [templates/monitoring.md](templates/monitoring.md))
  - CI changes for symbol upload in release workflows
- Owns keys: `phases.operate` (shared with `feature-flags` and `incident-runbook`).

## Before you start

- If `.product/profile.yaml` is missing, tell the user to run the `start` skill.
- `stack.mobile` and `stack.backend` must be set; if not, run `stack-advisor`.
- The app must build per environment (`phases.foundation` done). Each environment
  gets its own crash/analytics project or DSN, so test data never pollutes prod.
- If `validation.md` has no success criteria, ask the user for the 3–5 numbers
  they will judge the launch by. The event taxonomy is built from them.

## Ask the user

Ask once, together:

1. **Crash reporting tool.** Recommended: **Crashlytics** if `stack.backend` is
   `firebase` (same console, free, no extra vendor). **Sentry** if the backend is
   `supabase` or `custom`, or if the user wants app and server errors in one place
   with releases and source context. Check current free-tier limits on the
   vendor's pricing page. Trade-offs: [references/crash-reporting.md](references/crash-reporting.md).
2. **Analytics tool.** Recommended: Google Analytics for Firebase when the backend
   is `firebase`; otherwise a product-analytics tool the user picks (an
   open-source/self-hostable one keeps data portable). One tool only. Two tools
   give two sets of numbers that never agree.
3. **Consent.** Do the markets in `product.markets` require opt-in before
   analytics or ads collection? Default: if any market has such a law (for
   example the EU/UK), collection waits for consent there, and crash reporting
   runs only for app-functionality purposes. Confirm with the `compliance` skill.
4. **Where alerts go and who watches.** Email by default; a chat webhook if the team
   uses one. Who is on point during launch week? (The user decides; a solo founder
   is a valid answer.)
5. **Alert thresholds.** Defaults to start from (tune after two weeks of data):
   crash-free users below the previous release by more than one point, or a new
   fatal issue affecting several users; server error rate several times its
   normal baseline for 5–10 minutes; any scheduled function failing twice in a row;
   budget alerts at 50%, 90% and 100% of the monthly amount the user sets.
6. **Monthly infrastructure budget** for the budget alert. [ask; no default]

## Steps

1. **Crash reporting, per stack.** Follow the stack file:
   [references/flutter.md](references/flutter.md),
   [references/expo.md](references/expo.md),
   [references/native.md](references/native.md). In every case:
   - catch fatal and non-fatal errors (framework errors, uncaught async errors, native crashes);
   - tag each report with environment, app version and build number;
   - set a pseudonymous user ID (the backend's opaque user ID), **never** email or name;
   - wire symbol / mapping / source-map upload into the release build so stack
     traces are readable (dSYMs on iOS, R8 mapping and native symbols on Android,
     Dart symbols for obfuscated Flutter builds, JS source maps for Expo). Put it
     in the release CI workflow, with the upload token in CI secrets.
2. **Prove crash reporting works**: build a release-mode build for a non-prod
   environment, trigger a test crash from a hidden debug action, relaunch, and
   confirm a symbolicated stack trace in the console. Remove or hide the trigger
   before shipping.
3. **Design the event taxonomy** with
   [references/analytics-taxonomy.md](references/analytics-taxonomy.md). Start
   from the funnel in `validation.md`: one event per funnel step (install →
   onboarding complete → first core action → core loop repeated → paywall view →
   purchase), plus a few health events. Aim for 8–15 custom events at launch.
   Write `docs/tracking-plan.md`: event name, trigger, parameters, the funnel step
   or KPI it serves, owner.
4. **Instrument** behind a thin analytics wrapper in the app (one module, typed
   methods per event), so event names live in one place and the tool can be
   swapped. Add screen-view tracking from the router/navigation layer, not per
   screen. Set user properties only from an allow-list (plan tier, language,
   cohort week): no PII, no free text.
5. **Consent**: gate analytics (and ads) collection on the consent state where
   required; default collection off until consent in those regions. Store
   the choice and let users change it in settings.
6. **Verify events arrive** in the tool's debug/live view (Firebase DebugView, or
   the vendor's live events) for every event in the plan, on both platforms. Tick
   each one in the tracking plan with the date. **Not verified means not done.**
7. **Server logs.** Use structured (JSON) logs with a severity, a request or
   correlation ID, the user's opaque ID and the operation name. Follow the backend file:
   [references/backend-firebase.md](references/backend-firebase.md),
   [references/backend-supabase.md](references/backend-supabase.md),
   [references/backend-custom.md](references/backend-custom.md).
   Never log tokens, passwords, API keys, full request bodies, emails, phone
   numbers, precise location or payment data. Add a redaction helper and a test for it.
8. **Alerts**, configured as the user chose in question 5, routed to the channel
   from question 4:
   - crash: new fatal issue, regressed issue, crash-free rate drop / velocity alert
   - backend: error-rate spike, function failures, latency on the critical endpoint
   - cost: budget alerts on the cloud billing account (and per-vendor usage alerts)
   - uptime: checks on every public endpoint (API health route, web admin,
     landing page, legal pages the stores link to)
   Send one test alert per channel and confirm it arrived.
9. **One launch dashboard** with the KPIs from `validation.md`: installs,
   activation rate, D1/D7 retention, crash-free users, conversion (if paid),
   store rating, error rate, daily cost. Build it in the analytics tool or the
   admin dashboard (`admin-dashboard` skill), and link it from `monitoring.md`.
10. **Write `.product/runbooks/monitoring.md`**: every alert (what, threshold,
    channel, first response), every dashboard link, who watches what during launch
    week. `incident-runbook` builds on this file.
11. **Update `docs/legal/data-inventory.md`** (owned by `compliance`; if present)
    with the crash and analytics SDKs and the data they collect, so store privacy
    answers stay true. If it doesn't exist yet, note in `status.md` that
    `compliance` must include them.

## Confirm before

- Creating projects, DSNs or paid plans with any vendor, or upgrading a plan.
- Deploying logging/alert changes to shared environments, especially production.
- Adding CI secrets (the user pastes the values; never print them).
- Connecting alerts to a chat workspace or adding people to an alert channel.
- Enabling data export to a warehouse (can cost money and moves user data).

## Done when

- A test crash from a release build shows a symbolicated stack trace in each
  platform's console, for a non-prod environment, and the release CI uploads symbols.
- Every event in `docs/tracking-plan.md` is ticked as seen in debug/live view on
  iOS and Android; screen views appear; no user property holds PII.
- Server logs are JSON with request IDs; the redaction test passes.
- Each alert channel received a test alert; budget alerts exist at the user's thresholds.
- Uptime checks are green for every public endpoint.
- `.product/runbooks/monitoring.md` lists alerts, thresholds, dashboards and owners.

## Record

- `profile.yaml`: `phases.operate: in-progress` (set `done` only when
  `feature-flags` and `incident-runbook` are also done).
- `status.md`: tools chosen, events verified (count), alert channels, budget amount.
- ADR (via `decision-record`) for the crash and analytics tool choice and the
  consent approach.
- `profile.yaml`: set `ops.crash_reporting` and `ops.analytics`.

## Next

`feature-flags`, then `incident-runbook`.
