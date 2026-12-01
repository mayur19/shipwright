# Versioning

Two numbers, both required by the stores:

- **Marketing version**, semver `MAJOR.MINOR.PATCH` (e.g. `1.4.2`): what users see.
  MAJOR for breaking or big redesigns, MINOR for features, PATCH for fixes.
- **Build number**, an integer that **only ever goes up**, across all versions and
  both platforms (e.g. `57`). The stores reject a build number they've already
  seen for the app. Keep one shared counter for iOS and Android, so a build
  number identifies the same commit on both.

**Bump both for every release candidate.** A new RC that reuses the marketing
version is easy to confuse with the last one in TestFlight, Play Console, crash
reports and support tickets. Example sequence: `1.4.0 (57)` RC → QA finds a bug →
`1.4.1 (58)` RC → ships.

## Where the numbers live

| Stack | Marketing version | Build number |
|---|---|---|
| Flutter | `pubspec.yaml` `version: 1.4.1+58` (before `+`) | after `+` |
| Expo | `version` in app config | `ios.buildNumber` / `android.versionCode`, or let EAS manage it remotely (`cli.appVersionSource: "remote"` + `autoIncrement` in `eas.json`) |
| Native iOS | `MARKETING_VERSION` build setting | `CURRENT_PROJECT_VERSION` |
| Native Android | `versionName` | `versionCode` |

If a build service manages the build number remotely, record that it's the
source of truth, so nobody bumps it by hand as well.

## Tags

- Release: `v1.4.1` on the exact commit that shipped (trunk: on `main`;
  promotion: on `main` after the fast-forward).
- Release candidate (optional): `v1.4.1-rc.1`.
- Tags are pushed with confirmation (`git push origin v1.4.1`). The `release-flow`
  skill automates building from tags.

## Bump commits

The version bump is its own small PR (`chore: bump version to 1.4.1+58`), so the
bump and the code it ships are separately visible in history.
