---
name: environments
description: Sets up dev, staging and prod environments for an iOS and Android app. Creates one backend project per environment (Firebase, Supabase or custom), app flavors, schemes or EAS build profiles with distinct bundle IDs and package names so builds co-install and can never hit the wrong backend, decides which client config files are safe to commit, keeps service-account keys and signing keys out of git, turns on app attestation (App Check, Play Integrity, App Attest) with debug tokens for dev, and adds budget alerts on every cloud project. Use when the user says "set up environments", "dev and prod", "staging", "flavors", "schemes", "build variants", "EAS profiles", "separate Firebase projects", "bundle ID", "package name", "App Check", "budget alert", or at the foundation phase after scaffold-project.
license: MIT
metadata:
  version: "0.1.0"
  phase: foundation
---

# Environments

A dev build that writes to the production database is one of the most common ways
small teams lose real user data. This skill gives every environment its own
backend project and its own app identity, so a build can only talk to the backend
it was built for. It also sets the guardrails every cloud project needs from day
one: attestation and budget alerts.

## Reads / writes

- Reads: `profile.yaml` (`product.*`, `team.mode`, `stack.*`, `environments`,
  `ids.*`), `.product/stack.md`, the scaffolded project.
- Writes: flavor/scheme/profile config in the app, per-environment client config
  files, `.env.example`, the **Environments** section of `.product/workflow.md`
  (from [templates/workflow-environments.md](templates/workflow-environments.md);
  create `workflow.md` with just that section if `git-strategy` hasn't run yet).
- Owns keys: `environments`, `ids.ios_bundle_id`, `ids.android_package`,
  `phases.foundation` (sets `done`).

## Before you start

- If `.product/profile.yaml` is missing, tell the user to run the `start` skill.
- If `stack.mobile` or `stack.backend` is `null`, run `stack-advisor`. If no app
  project exists, run `scaffold-project` first.
- Check that the user is signed in to the backend's CLI with **their** account.
  Don't use or ask for production credentials beyond what this setup needs, and
  never paste keys into chat.

## Ask the user

Ask in one message:

1. **Which environments?**
   - `[dev, prod]`: recommended for a solo builder before launch. Two is enough
     while there are no real users to protect.
   - `[dev, staging, prod]`: recommended once real users exist, for teams, or when
     you want a QA gate where a release candidate is tested against prod-like data
     before shipping.
   You can add staging later; this skill is re-runnable.
2. **Base bundle ID / package name** (reverse-DNS, e.g. `com.yourcompany.app`).
   [the one used in `scaffold-project`; the **prod** ID is permanent once uploaded
   to a store]
3. **Per-environment IDs:** recommended `<base>.dev`, `<base>.staging`, and
   `<base>` for prod. Distinct IDs let all builds sit side by side on one phone,
   show which build is which, and make it impossible for a staging build to be
   uploaded as the production app. If the user wants staging to **share** the prod
   ID, explain the trade-off from [references/app-ids.md](references/app-ids.md)
   and record the choice in an ADR.
4. **Monthly budget alert amount per project** [a small amount above expected
   spend; alerts notify, they don't cap spending].

## Steps

1. **Plan the matrix** and show it before creating anything:

   | | dev | staging | prod |
   |---|---|---|---|
   | Backend project | `<slug>-dev` | `<slug>-staging` | `<slug>-prod` |
   | iOS bundle ID / Android package | `<base>.dev` | `<base>.staging` | `<base>` |
   | App display name | `<Name> Dev` | `<Name> Staging` | `<Name>` |
   | Attestation | debug provider | enforced (after testing) | enforced |
   | Who has access | developers | developers + testers | owners only |

2. **Create one backend project per environment.** Never share a database between
   environments, and never point dev at prod "just to test something". Follow the
   backend reference:
   - `stack.backend: firebase` → [references/firebase.md](references/firebase.md)
   - `stack.backend: supabase` → [references/supabase.md](references/supabase.md)
   - `stack.backend: custom` → [references/custom.md](references/custom.md)
3. **Create app variants** with distinct IDs, names and icons per environment, each
   bound to its own backend config:
   - `stack.mobile: flutter` → [references/flutter.md](references/flutter.md)
   - `stack.mobile: expo` → [references/expo.md](references/expo.md)
   - `stack.mobile: native` → [references/native.md](references/native.md)

   The environment is chosen **at build time** (flavor, scheme, profile), never by
   a runtime toggle a user or tester could flip.
4. **Sort config into public and secret** with
   [references/secrets.md](references/secrets.md). Public client config
   (`google-services.json`, `GoogleService-Info.plist`, Firebase options, a
   Supabase URL and publishable/anon key) may be committed. They identify the
   project; security comes from Security Rules / Row Level Security plus
   attestation. Service-account keys, the Supabase secret/service-role key,
   signing keys, API secrets and webhook secrets never go in git. Put them in the
   cloud's secret manager or CI secrets. Write `.env.example` from
   [templates/env.example](templates/env.example) with placeholder values only.
5. **Turn on app attestation** per environment with
   [references/attestation.md](references/attestation.md): debug provider and
   registered debug tokens for dev and simulators, real providers (App Attest /
   DeviceCheck on iOS, Play Integrity on Android) for staging and prod. Turn
   enforcement on deliberately, one environment at a time, after checking the
   metrics show that legitimate traffic passes. Enforcing too early locks out
   your own testers.
6. **Add budget alerts on every cloud project** with
   [references/budgets.md](references/budgets.md). Do it today, not after the
   first surprise bill. Look up the current free-tier limits and pricing on the
   official pages and record the date.
7. **Verify isolation:** build and run dev, then staging (if any). Confirm in each
   backend console that data from a test action landed only in the matching
   project. Install two variants side by side on one device.
8. **Write the Environments section** of `.product/workflow.md` and update the
   README and `AGENTS.md` run commands with the per-environment flags.

## Confirm before

- Creating each cloud project, app registration or database (shows in the user's
  cloud account; some backends need billing enabled, which can cost money).
- Enabling a paid plan or billing on any project.
- Enforcing attestation in staging or prod.
- Deploying security rules, policies or functions to staging or prod.
- Creating or downloading any service-account key (prefer keyless options; see
  the secrets reference).

## Done when

- `environments` and both `ids.*` are set; each environment has its own backend project.
- Each variant builds and runs, shows its own name, and talks only to its own backend
  (checked in the consoles).
- `git ls-files` shows no secret (`.env`, keystore, service-account JSON, secret key).
- Attestation is on in every environment (debug in dev); enforcement state is recorded.
- Every cloud project has a budget alert; amounts and dates are recorded.

## Record

- `profile.yaml`: `environments`, `ids.ios_bundle_id` and `ids.android_package`
  (the **prod** IDs), `phases.foundation: done`.
- `.product/workflow.md` Environments section: the matrix, enforcement state,
  budget amounts, where each secret lives (names only, never values).
- ADR (via `decision-record`): environment count, ID scheme (especially if staging
  shares the prod ID), backend project naming.
- `status.md`: what was created, what is still unenforced, open owner tasks.

## Next

`git-strategy`, then `issue-workflow`.
