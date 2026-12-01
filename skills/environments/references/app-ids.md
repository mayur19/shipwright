# App IDs per environment

## Recommended scheme

| Environment | iOS bundle ID | Android applicationId | Display name |
|---|---|---|---|
| dev | `<base>.dev` | `<base>.dev` | `<Name> Dev` |
| staging | `<base>.staging` | `<base>.staging` | `<Name> Staging` |
| prod | `<base>` | `<base>` | `<Name>` |

- Prod has **no suffix**: it is the ID that ships to the stores and can never
  change after the first upload.
- Register each iOS bundle ID in the Apple Developer account (and each
  Android package in the backend project) before the first build of that variant.
- Give non-prod variants a visibly different icon (a "DEV"/"STG" banner) and name.
  Testers then always know which backend they are touching.
- Android: use `applicationId` (with `applicationIdSuffix` per flavor), not the
  Kotlin `namespace`, to change the installed identity. The namespace stays the same.

## Why distinct IDs

- **Co-install:** dev, staging and prod sit side by side on one phone. Without this,
  installing staging over prod wipes the tester's real data.
- **No wrong-backend builds:** each ID is registered only in its own backend project,
  so a misconfigured build fails to start instead of writing to the wrong database.
- **Store safety:** only the prod ID exists as a store app record, so a staging
  build can't be uploaded as a production release by mistake.
- **Clean telemetry:** crash and analytics data separate by app ID.

## If the user wants staging to share the prod ID

Some teams make staging = the prod ID built against the staging backend, so the
staging build goes through the same TestFlight / Play testing track as prod.

| Gain | Cost |
|---|---|
| One store app record; testers use the normal store testing tracks | Staging and prod can't co-install; installing one replaces the other |
| In-app purchase products and push setup shared with prod | Easy to upload a staging-backend build to a production track by mistake |
| Fewer bundle IDs and profiles to manage | Crash and analytics data mix unless tagged by environment |

If they choose it anyway: tag every build with its environment in crash reports
and analytics, show the environment on a debug/about screen, and add a CI check
that a build uploaded to a production track was built with the prod backend
config. Record the decision in an ADR.
