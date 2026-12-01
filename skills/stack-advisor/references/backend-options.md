# Backend profiles

Pricing and quotas change. Check the official pricing pages during the live-facts
step and model the app's expected usage (users × daily actions × reads/writes).

## Firebase (`stack.backend: firebase`)

- **What it is:** Google's mobile backend: Auth, Firestore (document DB with
  offline sync and realtime listeners), Cloud Storage, Cloud Functions,
  FCM push, Remote Config, Crashlytics, Analytics, App Check, Hosting/App Hosting.
- **Choose when:** document-shaped data, offline-first, realtime, small team,
  wants push/crash/config/analytics in one console.
- **Avoid when:** relational data with complex queries and reporting; strict data
  portability; heavy server-side compute.
- **Security model:** Firestore/Storage Security Rules plus App Check. Server code
  uses the Admin SDK. Rules are code: test them with the emulator.
- **Exit path:** hard. Proprietary APIs and data model. Mitigate by keeping data access
  behind a repository layer in the app.
- **Cost drivers:** document reads/writes/deletes, function invocations and
  compute, storage egress. A chatty listener or an N+1 read pattern can multiply
  the bill, so set **budget alerts** on day one.

## Supabase (`stack.backend: supabase`)

- **What it is:** hosted Postgres with Auth, auto-generated APIs, Row Level
  Security, Realtime, Storage and Edge Functions. Open source, self-hostable.
- **Choose when:** relational data, SQL reporting, joins and transactions;
  portability matters; the team knows SQL; pairing with a Next.js admin.
- **Avoid when:** offline-first sync is central (doable, but more work than
  Firestore), or the team has no SQL experience and no time to learn it.
- **Security model:** Row Level Security policies on every table exposed to
  clients. **A table without RLS exposed via the API is a data leak.** Test the policies.
- **Exit path:** good. It's Postgres; dump and move.
- **Cost drivers:** project plan tier, compute size, database size, egress,
  MAU for auth. Free-tier projects may pause when idle (check the current policy),
  so don't run production on the free tier.

## Custom (`stack.backend: custom`)

- **What it is:** your own API (e.g. Node/TypeScript, Go, Python) on a cloud
  platform, with your own database.
- **Choose when:** an existing backend must be reused; compliance or residency
  requirements; heavy compute or integrations; a team with backend experience.
- **Avoid when:** a small team wants to ship an MVP fast. You will build auth,
  push, file storage, backups and monitoring yourself or wire up vendors.
- **Minimum you must own:** auth (prefer a managed identity provider), input
  validation, rate limiting, backups with tested restore, secrets management,
  structured logging, health checks, and a staging environment.
- **Exit path:** full control.

## Push notifications (all backends)

iOS delivery goes through APNs and Android through FCM. Firebase wraps both. With
Supabase or custom, use FCM directly (it supports iOS too) or a push provider.
Decide in `environments`; record it in an ADR if it's a paid vendor.
