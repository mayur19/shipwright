---
name: feature-flags
description: Adds remote config and feature flags to an iOS and Android app with defaults compiled into the app so it works offline and never blocks on first launch. Sets up a kill switch per risky feature, forced and soft update via min_supported_build and latest_build with a store-link update screen, percentage rollouts, server-driven live ops (promos, banners, events) with safe fallbacks, and a flag registry with an owner and removal date for every flag. Uses Firebase Remote Config, a Supabase config table, a custom config endpoint or a vendor, with edits through the admin dashboard when one exists. Use when the user says "feature flag", "remote config", "kill switch", "force update", "minimum version", "soft update", "roll out to 10%", "turn this off without a release", "promo banner", "live ops", or at the operate phase.
license: MIT
metadata:
  version: "0.1.0"
  phase: operate
---

# Feature flags

A store release takes hours to days, and users update slowly. Remote config is
how you change behaviour in minutes: switch off a broken feature, force users off
a build with a security bug, run a promo, or roll a feature out to 10% first. It
only helps if it was built **before** the emergency and if the app still works
when config can't be fetched.

## Reads / writes

- Reads: `profile.yaml` (`stack.*`, `environments`, `ids.*`), `.product/validation.md`
  (MVP features, to find the risky ones), `.product/runbooks/monitoring.md` if present.
- Writes, in the user's repo:
  - the config client module, compiled-in defaults and the update gate in the app
  - backend config (Remote Config template, a config table migration, or an endpoint)
  - `docs/flags.md` (registry, from [templates/flags.md](templates/flags.md))
  - optionally `scripts/check_flags.py` and a scheduled CI check (step 9)
- Owns keys: `phases.operate` (shared with `observability` and `incident-runbook`).

## Before you start

- If `.product/profile.yaml` is missing, tell the user to run the `start` skill.
- `stack.mobile` and `stack.backend` must be set; if not, run `stack-advisor`.
- Environments exist (`environments` skill): each environment gets its own config
  source, so testing a flag in staging can't flip production.
- The App Store app ID (numeric) and the Android package are needed for update
  links. If the app isn't in the stores yet, leave a placeholder and a note in `status.md`.

## Ask the user

Ask once, together:

1. **Config source.** Recommended by backend:
   - `firebase` → **Firebase Remote Config** (free, conditions, percentage
     targeting, version history with rollback).
   - `supabase` → an **`app_config` table** readable by clients, writable only by
     the service role (or the admin dashboard).
   - `custom` → a **cached `GET /config` endpoint** backed by your database.
   - Any backend → a flag vendor if they want experimentation and targeting
     UIs (check current pricing; add an ADR for a paid vendor).
2. **Which features get a kill switch?** Propose the risky ones: anything with
   payments, third-party APIs that can fail or cost money, new sync/realtime code,
   user-generated content, ads, heavy server cost. Default: every feature that
   could hurt users, data or the bill if it misbehaved.
3. **Update policy.** Default: soft update prompt when a newer build is out
   (dismissible, at most once per version), forced update only for broken or unsafe
   builds. The user decides when to raise the minimum. Forcing too often angers users.
4. **Live ops.** Any promos, banners, seasonal events or announcements planned?
   They become config entries with start/end times and a compiled fallback.
5. **Who may change flags in production, and how.** Default: the admin dashboard
   if `stack.admin` is `nextjs` (with an audit log), else the backend console, by
   named people only. Changes to prod flags get announced to the team.
6. **Flag hygiene.** Default: every flag has an owner and a removal date (for
   example 30–90 days after full rollout); kill switches and the update gate are
   permanent and marked so.

## Steps

1. **Design the flags** with [references/flag-design.md](references/flag-design.md):
   names, types, compiled defaults, which are permanent (kill switches, update
   gate, live-ops slots) and which are temporary (rollouts). Write `docs/flags.md`.
2. **Backend config source.** Follow the backend file:
   [references/backend-firebase.md](references/backend-firebase.md),
   [references/backend-supabase.md](references/backend-supabase.md),
   [references/backend-custom.md](references/backend-custom.md). Create the
   parameters in every environment with the **same keys**; values may differ.
3. **Client config module**, per stack:
   [references/flutter.md](references/flutter.md),
   [references/expo.md](references/expo.md),
   [references/native.md](references/native.md). The rules for every stack:
   - **Compiled-in defaults** for every key, in one file. The app must run fully
     with no network on first launch.
   - **Never block startup on a fetch.** Activate the last fetched values (or the
     defaults) immediately, fetch in the background with a short timeout, and apply
     new values on the next launch or at a safe moment. Kill switches and the update
     gate may also apply live.
   - Typed accessors (`isEnabled(Flag.checkout)`), not string lookups scattered in
     the UI.
   - Validate fetched values: unknown or malformed values fall back to the
     compiled default and are logged as non-fatal. Config is external input.
4. **Kill switches**: wrap each chosen feature's entry points (UI entry, background
   jobs, server endpoint) so "off" hides it cleanly with a friendly message, not a
   crash or a dead button. Enforce on the server too where the feature has a
   server side. A client-only switch doesn't stop old app versions from calling the API.
5. **Update gate** with [references/update-gate.md](references/update-gate.md):
   per-platform `min_supported_build` and `latest_build`, checked at startup and on
   resume; a blocking update screen below the minimum; a dismissible prompt below
   latest; store links from `ids.*`. Defaults compiled in are `0`, so a missing
   config never locks users out.
6. **Percentage rollouts**: deterministic bucketing by a stable ID, so a user
   doesn't flip between variants. Use the config source's percentage conditions
   where available; otherwise `hash(flag_key + stable_id) % 100 < rollout_percent`
   (see flag-design). Log the variant as a crash custom key and an analytics user
   property, so problems can be traced to a variant.
7. **Live ops** with the live-ops section of flag-design: JSON config with
   `id`, `start_at`, `end_at` (UTC), content keys referencing localized strings or
   localized text fields, and a target. The app ignores expired, future or
   invalid entries and shows nothing (or the compiled fallback) when config is missing.
8. **Admin editing.** If `stack.admin` is `nextjs`, add a flags page in the admin
   (via the `admin-dashboard` skill) that edits the config through the backend's
   server-side API, validates types, shows the current value per environment, and
   writes an audit entry (who, when, old → new). Otherwise document the console path in `docs/flags.md`.
9. **Hygiene check (recommended):** copy [scripts/check_flags.py](scripts/check_flags.py)
   to `scripts/` and the workflow [templates/flags-hygiene.yml](templates/flags-hygiene.yml)
   to `.github/workflows/`. It fails when a temporary flag is past its removal date or has no owner.
10. **Test**: unit-test the config module (defaults used offline, malformed value
    falls back, bucketing is stable) and the update-gate logic (below min →
    forced, below latest → soft, missing config → nothing). Then on a staging build:
    flip one kill switch and confirm the feature disappears; set
    `min_supported_build` above the installed build and confirm the blocking
    screen and store link; reset it.

## Confirm before

- Publishing any config change to production (flag values, rollout percentages,
  minimum build, live-ops entries). Show the diff first.
- Raising `min_supported_build` in production. It locks out every user below it.
- Deploying the config table migration, endpoint or admin flags page to shared environments.
- Granting anyone write access to production config.
- Signing up for a paid flag vendor.

## Done when

- The app launches and works in airplane mode on a fresh install (compiled defaults).
- In staging, flipping a kill switch hides the feature within the documented
  delay, and restoring it brings it back.
- In staging, raising `min_supported_build` shows the forced update screen with a
  working store link; raising only `latest_build` shows the soft prompt once.
- Unit tests for defaults, validation fallback, bucketing and the update gate pass in CI.
- `docs/flags.md` lists every flag with type, default, owner, removal date or "permanent".

## Record

- `profile.yaml`: `phases.operate: in-progress` (`done` only when
  `observability` and `incident-runbook` are also done).
- `status.md`: config source, kill switches added, update-gate status, admin path.
- ADR (via `decision-record`) for the config source, and for any paid vendor.
- `profile.yaml`: set `ops.config_source`.

## Next

`incident-runbook` (the levers it lists are the switches built here), then the
monetize phase (`monetization`, `compliance`). `admin-dashboard` (optional, later)
can edit flags without the backend console.
