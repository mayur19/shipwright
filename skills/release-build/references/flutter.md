# Release builds for Flutter

Check the Flutter "Build and release an iOS app" / "Android app" and "Obfuscate
Dart code" pages for the current flags; confirm with `flutter build appbundle -h`
and `flutter build ipa -h`.

## Build (clean, every time)

```bash
cd app
flutter clean            # removes build/ so no stale AAB/IPA or compiled Dart survives
flutter pub get
# + codegen if generated files are gitignored

# Android App Bundle
flutter build appbundle --release \
  --obfuscate --split-debug-info=build/symbols/android \
  --dart-define=GIT_SHA="$(git rev-parse HEAD)"
#   (add --flavor prod / -t lib/main_prod.dart if `environments` set up flavors)

# iOS IPA (on a Mac with signing set up)
flutter build ipa --release \
  --obfuscate --split-debug-info=build/symbols/ios \
  --export-options-plist=ios/ExportOptions.plist \
  --dart-define=GIT_SHA="$(git rev-parse HEAD)"
```

- Version and build come from `pubspec.yaml` (`version: x.y.z+n`). Use
  `--build-name` / `--build-number` only if the release process says so; git
  should stay the source of truth.
- Outputs (paths change with flavors; find them with `ls`):
  - AAB: `build/app/outputs/bundle/<variant>/app-<variant>.aab`
  - IPA: `build/ios/ipa/*.ipa`
  - dSYMs: inside `build/ios/archive/Runner.xcarchive/dSYMs/`
  - R8 mapping: `build/app/outputs/mapping/<variant>/mapping.txt`
  - Dart symbols: `build/symbols/android/`, `build/symbols/ios/`
- `ios/ExportOptions.plist`: start from [../templates/ExportOptions.plist](../templates/ExportOptions.plist).
- **Fingerprint:** `GIT_SHA` survives into the binary only if the app reads it
  (`const String.fromEnvironment('GIT_SHA')`), e.g. on an About screen or attached
  to crash reports. Then pass `--expect-string <sha>` to `verify-artifact.sh`.
  Check once on a known build that the string is found.
- **Stale native libraries:** if the verify step finds the wrong version or the
  fingerprint is missing, run `flutter clean`, delete `android/app/build` and
  `ios/build` if present, and rebuild. Never upload the old file "because it's
  probably fine".

## Symbols

- Dart symbols (from `--split-debug-info`) are needed to read obfuscated Dart stack
  traces. Upload them to the crash reporter. Firebase Crashlytics:
  `firebase crashlytics:symbols:upload --app=<FIREBASE_APP_ID> build/symbols/android`
  (check the Crashlytics Flutter docs for the current command and the iOS app ID).
  Sentry and others have their own Flutter plugins or CLIs.
- dSYMs and `mapping.txt`: upload to the crash reporter (Crashlytics Gradle plugin
  / Xcode run script, or Fastlane `upload_symbols_to_crashlytics`); also attach
  `mapping.txt` to the Play upload (`mapping:` in Fastlane).
- Archive all symbol files per build: `symbols-<version>+<build>.zip`, kept with the
  release (not in git).

## Upload

- **Fastlane:** `bundle exec fastlane android upload aab:<path> mapping:<path>` and
  `bundle exec fastlane ios upload ipa:<path>` with [../templates/Fastfile](../templates/Fastfile).
- **Plain CLI, iOS:** `xcrun altool --upload-app --type ios -f build/ios/ipa/<App>.ipa --apiKey <KEY_ID> --apiIssuer <ISSUER_ID>`
  (altool looks for `AuthKey_<KEY_ID>.p8` in `~/.appstoreconnect/private_keys/`).
  Apple marks `--upload-app` deprecated in favour of `--upload-package`; check
  `xcrun altool --help` and the App Store Connect "Upload builds" help. Transporter
  (Mac app) is the GUI alternative.
- **Plain CLI, Android:** upload the AAB in Play Console → internal testing →
  create release; or use Fastlane for automation.
