# Config source: Firebase Remote Config

## Set up

- One Remote Config template per Firebase project (= per environment). Create
  the parameters from `docs/flags.md` with the same keys everywhere.
- Types: pick Boolean / Number / String / JSON in the console so values are validated.
- Conditions: platform (iOS/Android) for `ios_*` / `android_*` keys if you prefer a single
  key with per-platform values; "user in random percentile" for rollouts; app
  version conditions to target only builds that have the feature.
- Real-time Remote Config lets listening clients receive a new version
  shortly after you publish it. Use it for kill switches and the update gate.

## Versioning in the repo

Keep the template in git so changes are reviewed:

- Pull: `firebase remoteconfig:get -o remoteconfig.template.json` (per project:
  add `--project <alias>`).
- History: `firebase remoteconfig:versions:list --limit 10`.
- Rollback: `firebase remoteconfig:rollback -v <version>` (creates a new version
  copying the old one).
- Publish from the file: `firebase deploy --only remoteconfig`, with the template
  path set in `firebase.json` under `remoteconfig`. Check the Firebase CLI docs for
  the current key and confirm with `firebase deploy --help`.

Every publish to the prod project is a Confirm-before action; show the diff
between the live template (`remoteconfig:get`) and the file first.

## Server enforcement

Cloud Functions can read the same template with the Admin SDK (`getRemoteConfig()`
→ `getTemplate()`) or with server-side Remote Config templates. Cache the
values in memory for a short time; don't fetch per request. Enforce kill switches
server-side for any feature with an endpoint.

## Admin dashboard

A Next.js admin can edit parameters through the Admin SDK on the server
(`getTemplate` → modify → `validateTemplate` → `publishTemplate`), never from the
browser. Use the template's ETag so two editors can't overwrite each other, and write an
audit entry per publish. Check the Admin SDK reference for the current method names.

## Limits and quotas

Fetch throttling and project limits apply (the client default minimum fetch
interval is long; short intervals are for development only). Look up the
current limits in the Remote Config docs.
