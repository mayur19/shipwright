# Fastlane setup

Check docs.fastlane.tools for each action's current parameters
(`fastlane action <name>` prints them locally).

## Install (per project, pinned)

1. Ruby via the system's version manager; then a `Gemfile` in the folder that holds
   `fastlane/` (e.g. `app/` or repo root):

   ```ruby
   source "https://rubygems.org"
   gem "fastlane"
   ```

2. `bundle install`, commit `Gemfile` and `Gemfile.lock` so every machine and CI run
   the same Fastlane version. Always run it as `bundle exec fastlane ...`.
3. Copy [../templates/Fastfile](../templates/Fastfile) to `fastlane/Fastfile` and set
   the identifiers via environment variables or an `Appfile`.

## Secrets it reads (names, never values in git)

| Variable | What |
|---|---|
| `ASC_KEY_ID`, `ASC_ISSUER_ID` | App Store Connect API key IDs |
| `ASC_KEY_P8_BASE64` | the `.p8` contents, base64 |
| `MATCH_PASSWORD` | passphrase that decrypts the match storage |
| `MATCH_GIT_BASIC_AUTHORIZATION` | base64 `user:token` for a private match repo over HTTPS (CI) |
| `PLAY_SERVICE_ACCOUNT_JSON` | the Play service-account JSON contents |

Locally, keep them in an untracked `fastlane/.env` (gitignored) or the shell's
secret store. In CI, GitHub environment secrets.

## Lanes in the template

| Lane | Does |
|---|---|
| `ios signing` | `setup_ci` on CI, API key, `match(type: "appstore", readonly: is_ci)` |
| `ios build` | native only: `build_app` to `build/ios/` |
| `ios upload ipa:<path>` | `upload_to_testflight` with the API key, not waiting for processing |
| `android build` | native only: `gradle(task: "bundle", build_type: "Release")` |
| `android upload aab:<path> [mapping:<path>]` | `upload_to_play_store` to the `internal` track, binary only (no metadata) |

Flutter builds with `flutter build` between `ios signing` and `ios upload`.
Verification (`verify-artifact.sh`) always runs between build and upload.

## Reading store build numbers

- `latest_testflight_build_number(api_key: ...)` returns the newest TestFlight build.
- `google_play_track_version_codes(track: "internal", json_key_data: ...)` returns
  the version codes on a track (check each track you use).
