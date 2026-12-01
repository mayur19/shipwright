# Listings as files: automation options

Keeping the listing in the repo means changes go through review, history shows
what changed, and both stores stay in sync. Verify each command with the tool's
`--help` before running it, because these tools evolve.

## Option A: fastlane (all stacks, recommended)

- `fastlane deliver init`: creates the App Store metadata folders from the
  existing App Store Connect listing. Run `fastlane deliver download_metadata` and
  `fastlane deliver download_screenshots` to refresh later.
- `fastlane supply init`: downloads the existing Play listing into the metadata folder.
- Layout (default `fastlane/metadata/`):
  - Apple: `<locale>/name.txt`, `subtitle.txt`, `description.txt`, `keywords.txt`,
    `promotional_text.txt`, `release_notes.txt`, `support_url.txt`,
    `marketing_url.txt`, `privacy_url.txt`; non-localized files like
    `copyright.txt` and `primary_category.txt` at the top; `review_information/`
    for review contact and notes (put demo credentials there only through
    environment-injected values, never committed).
  - Play (`fastlane/metadata/android/`): `<locale>/title.txt`,
    `short_description.txt`, `full_description.txt`, `changelogs/<versionCode>.txt`,
    `images/phoneScreenshots/`, `images/featureGraphic.png`, etc.
- Push metadata only (no binary): see the lanes in `templates/Fastfile`. `deliver`
  runs `precheck` before submitting; Play uploads can use `validate_only` first.
- Auth: an App Store Connect API key (`app_store_connect_api_key` action, key
  path from an environment variable) and a Play service-account JSON
  (`json_key`), both stored as CI secrets or local files ignored by git.
- Gradual release flags exist on both: `phased_release` (deliver) and `rollout`
  / `release_status` / `track` (supply). The user still decides the values.

## Option B: Expo (EAS)

- `eas submit` uploads builds to both stores.
- `eas metadata:pull` / `eas metadata:push` sync the Apple listing with
  `store.config.json`. At the time of writing EAS Metadata did not cover Google
  Play, so pair it with fastlane `supply` (or the console) for Play. Check the
  current EAS docs.

## Option C: APIs directly

- App Store Connect API (versions, localizations, phased release, review
  submissions) and Google Play Developer API (edits: listings, tracks, rollout).
  Only worth it when fastlane doesn't cover a need.

## What stays manual

Apple App Privacy answers, most Play App content declarations (Data safety,
content rating questionnaire, target audience) and agreements/tax/banking are
filled in the consoles. Keep the answers as text in `docs/legal/store-declarations.md`
(from `compliance`) and `store/submission-checklist.md` so they are versioned anyway.
