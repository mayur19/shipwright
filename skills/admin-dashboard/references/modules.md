# Starter modules

Build only what the user picked. Each module gets: zod schemas in
`lib/schemas/`, server actions in `server/actions/`, pages under
`app/(admin)/`, and a test that a non-admin is rejected.

## 1. Users lookup + support actions

- Search by exact email, user id or (if stored) username. Avoid full-table
  "list all users" pages. They're slow, and they make bulk data scraping easy.
- User page: account status, sign-in providers, created and last-active dates,
  entitlements (from the `monetization` skill's server-side store), recent
  support-relevant records.
- Support actions (each audited, each with a confirm dialog that names the user):
  disable/enable account, revoke sessions, resend verification, grant a
  goodwill entitlement with an expiry, and start a data export or deletion
  request (the `compliance` skill defines the process).
- Show only the fields support needs. Mask the rest (e.g. partial email in lists).

## 2. Remote config / feature flag editor

- Edit the same flags the app reads (set up by the `feature-flags` skill).
  Don't invent a second flag system.
- Typed editor per flag (boolean, number with min/max, enum, JSON validated by a
  zod schema). A typo in raw JSON is a classic way to take prod down.
- Show the diff and require a confirm before publishing. Audit before/after.
- Kill switches (ads off, purchases off, feature X off) on one page, clearly
  labelled, so they can be flipped in seconds during an incident.

## 3. Content / catalog CRUD

- List, create, edit, archive (prefer soft delete with `archivedAt`; hard
  delete only through a separate audited action).
- Draft → published state, so half-edited content never reaches users.
- Image uploads go through a server action that checks type and size and writes
  to the backend's storage with a server credential.
- Optimistic concurrency: store `updatedAt` and reject a save if it changed
  since the form loaded, so two admins don't overwrite each other.

## 4. KPI page

- 4–6 numbers tied to the success and kill criteria in `.product/validation.md`
  (e.g. new users, activation, D1/D7 retention, paying users, revenue, crash-free users).
- Read from analytics exports or pre-aggregated documents/tables updated by a
  scheduled job, not by scanning raw collections on each page load (slow and costly).
- Label every number with its source and its last-updated time.
