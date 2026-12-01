# Versioning

Two numbers, both bumped **every release candidate**:

| Number | Meaning | iOS name | Android name |
|---|---|---|---|
| Marketing version | what users see, `MAJOR.MINOR.PATCH` | `CFBundleShortVersionString` | `versionName` |
| Build number | strictly increasing integer, never reused | `CFBundleVersion` | `versionCode` |

Why bump the marketing version per candidate too: testers, crash reports, support
emails and store consoles show the marketing version first. If candidates 1 and 2
are both "1.4.0", nobody can tell which one a bug report is about.

Rules:

- The build number increases on every build uploaded to **either** store and is
  never reused, even for a build that was rejected or never released. Keep one
  shared counter for both platforms; it is simpler to reason about.
- The marketing version only goes up. PATCH for candidates and fixes, MINOR for a
  release with new features, MAJOR rarely (a redesign or breaking change).
- The bump is a commit on the integration branch, so the version lives in git and
  every build from that commit carries it. If `workflow.require_pr` is `true`, it
  goes through a PR (or rides in the hotfix PR). If it is `false`, commit it
  directly to the integration branch after the user confirms the push.

## Where the numbers live

| `stack.mobile` | Where | Bump |
|---|---|---|
| `flutter` | `pubspec.yaml` `version: 1.4.2+57` (name+build) | edit the line; `flutter build` flags `--build-name` / `--build-number` override it, but keep git as the source of truth |
| `expo` | `app.json`/`app.config.*`: `expo.version`, `ios.buildNumber`, `android.versionCode` | edit them; or set `cli.appVersionSource: "remote"` + `autoIncrement` in `eas.json` so EAS owns the build number (then record the number EAS assigned) |
| `native` iOS | build settings `MARKETING_VERSION` and `CURRENT_PROJECT_VERSION` | edit in Xcode or with `agvtool new-marketing-version 1.4.2` and `agvtool new-version -all 57` (needs the "Apple Generic" versioning system) |
| `native` Android | `versionName` / `versionCode` in the app module's `build.gradle(.kts)` | edit; or read them from a `version.properties` file both platforms' scripts update |

## Finding the next build number

Take the maximum of: the number in git, the latest build in TestFlight (App Store
Connect), and the highest version code on any Play track. Fastlane can read store
values (`latest_testflight_build_number`, `google_play_track_version_codes`), and
EAS remote versioning tracks it for you. Record the number used in `status.md`.

## Commit message

`chore: bump app version to 1.4.2+57`
