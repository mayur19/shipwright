# Release builds for native apps

Confirm flags with `xcodebuild -help`, `./gradlew tasks` and the Xcode / Android
Gradle Plugin release notes for the installed versions.

## iOS (Xcode)

```bash
rm -rf build/ios                       # clean output folder: no stale archive or IPA
xcodebuild clean -scheme <AppScheme> -configuration Release

xcodebuild archive \
  -project <App>.xcodeproj -scheme <AppScheme> -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath build/ios/<App>.xcarchive

xcodebuild -exportArchive \
  -archivePath build/ios/<App>.xcarchive \
  -exportOptionsPlist ExportOptions.plist \
  -exportPath build/ios/export \
  -allowProvisioningUpdates \
  -authenticationKeyPath <path/to/AuthKey.p8> \
  -authenticationKeyID <KEY_ID> \
  -authenticationKeyIssuerID <ISSUER_ID>
```

- Version: `MARKETING_VERSION` / `CURRENT_PROJECT_VERSION` build settings.
- [../templates/ExportOptions.plist](../templates/ExportOptions.plist): method
  `app-store-connect` (older Xcode used `app-store`). With `destination` set to
  `export` you get an IPA to verify; set it to `upload` to upload directly during
  export (then verify the archive's `Info.plist` first instead).
- dSYMs: `build/ios/<App>.xcarchive/dSYMs/`. Make sure the Release configuration
  has "Debug Information Format" = DWARF with dSYM File.
- Upload a verified IPA with Fastlane (`upload_to_testflight`), `xcrun altool`
  (see `xcrun altool --help`; `--upload-package` supersedes `--upload-app`) or Transporter.

## Android (Gradle)

```bash
cd android
./gradlew clean
./gradlew bundleRelease          # or bundle<Flavor>Release
```

- Version: `versionCode` / `versionName` in the app module's `build.gradle(.kts)`.
- Output: `app/build/outputs/bundle/<variant>/app-<variant>.aab`.
- Enable R8 for release (`isMinifyEnabled = true`) and keep
  `app/build/outputs/mapping/<variant>/mapping.txt`; upload it with the bundle and
  to the crash reporter. Native (NDK) code: also upload native debug symbols as the
  Play Console and the crash reporter describe.
- Signing reads `key.properties` / environment variables (see
  [android-signing.md](android-signing.md)).

## Fingerprint

Embed the commit SHA at build time so `verify-artifact.sh --expect-string` can
find it: a `buildConfigField` (Android) and an Info.plist value set from a build
setting (iOS), shown on the About screen and attached to crash reports.

## Fastlane

The [../templates/Fastfile](../templates/Fastfile) `build` lanes wrap the same
steps (`build_app` / `gradle`) and the `upload` lanes push the verified artifacts.
