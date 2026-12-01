# Choosing a build path

| Path | Best for | Signing | Upload | Cost | Downsides |
|---|---|---|---|---|---|
| **Fastlane** | `flutter`, `native` | `match` (shared certs in a private git repo or bucket) | `upload_to_testflight`, `upload_to_play_store` | free (Ruby tool) | Ruby toolchain to maintain; one more config file |
| **EAS Build + Submit** | `expo` | EAS-managed credentials (`eas credentials`) | `eas submit` or `eas build --auto-submit` | free tier + paid tiers (check current pricing); `eas build --local` is free | builds run on Expo's servers unless `--local`; queue times on the free tier |
| **Plain CLI** | any stack, minimal dependencies | Xcode automatic signing; Gradle `signingConfigs` | `xcodebuild -exportArchive` with upload destination or `xcrun altool`; Play Console web upload or the Play Developer API | free | more manual steps; Android has no official upload CLI, so automation needs Fastlane or the API |

Recommendation:

- `expo` → EAS. It knows the Expo project, manages credentials, and handles
  build numbers with remote versioning.
- `flutter` → build with the Flutter CLI, sign and upload with Fastlane (`match`
  for iOS certs, `upload_to_play_store` for Android). One `Fastfile` for both stores.
- `native` → Fastlane `build_app` (gym) and `gradle`, same upload lanes.
- Plain CLI is fine for a solo developer releasing from their own Mac a few times
  a month; move to Fastlane or EAS when a second machine or CI needs to build.

Whatever the path, the per-release discipline is the same: clean build from the
release commit → verify artifact → keep symbols → confirm → upload to testers.
