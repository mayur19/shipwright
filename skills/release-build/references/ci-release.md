# Optional GitHub Actions release workflows

Templates (in `templates/workflows/`):

- [release-flutter.yml](../templates/workflows/release-flutter.yml): Flutter build + Fastlane upload
- [release-native.yml](../templates/workflows/release-native.yml): Xcode/Gradle via Fastlane
- [release-eas.yml](../templates/workflows/release-eas.yml): EAS Build, verify, EAS Submit

## Design rules (keep them when adapting)

- **Manual trigger only** (`workflow_dispatch`) with the tag or commit to build as
  an input. Uploads never happen on every push.
- **A protected environment** (e.g. `release`) holds every signing secret. In the
  repository settings, add required reviewers to it if the user wants a second
  pair of eyes, or restrict it to the release tags/branches. Jobs without
  `environment: release` can't read those secrets.
- **Least privilege:** `permissions: contents: read`. Nothing in these workflows
  needs to write to the repo.
- **Secrets are decoded into `$RUNNER_TEMP`** and never echoed. GitHub masks secret
  values in logs, but not transformed versions (e.g. a decoded file printed with `cat`).
- **Same verification as local:** clean build, `scripts/verify-artifact.sh`, then upload.
- **Symbols as artifacts:** upload dSYMs, `mapping.txt` and Dart symbols with
  `actions/upload-artifact`, with a retention the user chooses, and to the crash reporter.
- **macOS only for iOS** jobs; Android builds on Linux.
- **No concurrent releases:** a `concurrency` group without cancel-in-progress, so
  a second run waits instead of killing an upload halfway.

## Secrets to create (names used by the templates)

| Secret | Used by |
|---|---|
| `ANDROID_UPLOAD_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` | Flutter / native Android signing |
| `PLAY_SERVICE_ACCOUNT_JSON` | Play upload (Fastlane) |
| `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8_BASE64` | App Store Connect (Fastlane) |
| `MATCH_PASSWORD`, `MATCH_GIT_BASIC_AUTHORIZATION` | Fastlane match |
| `EXPO_TOKEN` | EAS (credentials stay on EAS) |

Create them with `gh secret set <NAME> --env release` (it prompts for the value,
so it never lands in shell history) after the user confirms.

## Adapt before first run

- Paths (`app/`, `android/`, `ios/`), flavors, scheme names, Ruby/Gemfile location.
- Look up each action's current major version and update the tags; record the date.
- Do one run per platform with the user watching. Compare the uploaded build's
  version, build and SHA-256 with the run log.
