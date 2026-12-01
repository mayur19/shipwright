# <App name> <version> (<build>)

Released: YYYY-MM-DD · Tag: `v<version>` · Candidate: `v<version>-rc<build>`

## What's new (user-facing; reuse for the store "What's new" text)

- <Benefit-first sentence a user understands, no ticket numbers>
- <...>
- Bug fixes and performance improvements.

Store text limits and localisation: check the current limits in App Store Connect
and Play Console; write the source language first, then translations.

## Changes (internal)

| PR | Title | Issue | QA |
|---|---|---|---|
| #<n> | <title> | #<n> | Verified / Waived (<who>) |

## Backend

- Deployed to production before the app: <yes/no, revision/version, date>
- Compatibility: <which app builds were checked against the new backend>
- `ios_min_supported_build` / `android_min_supported_build`: <unchanged / raised from X to Y on DATE>

## Rollout

- Google Play: staged rollout <start %> → <steps> · status: <in progress / complete / halted>
- App Store: phased release <on/off> · status: <...>

## Known issues

- <issue and workaround, or "none known">
