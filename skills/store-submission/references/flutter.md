# Store submission: Flutter

## Privacy manifest

- The app's manifest lives at `ios/Runner/PrivacyInfo.xcprivacy` and must be
  added to the Runner target in Xcode (check it appears under "Copy Bundle
  Resources"). Create it from Xcode's "App Privacy" file template.
- Plugins bring their own manifests through CocoaPods or Swift Package Manager.
  After `flutter pub upgrade`, check that each plugin on Apple's commonly-used-SDK
  list ships a manifest (look in the plugin's `ios/` resources or its changelog).
  Flutter's own engine framework includes one; check the Flutter release notes for
  your version.
- Declare required-reason APIs your Dart code reaches through plugins (for
  example `shared_preferences` → UserDefaults). The plugin's manifest covers its
  own use; your app manifest covers direct native code in `ios/Runner`.

## Export compliance

Add to `ios/Runner/Info.plist`:

```xml
<key>ITSAppUsesNonExemptEncryption</key>
<false/>
```

Use `<false/>` only if the app uses no encryption beyond what Apple exempts
(standard HTTPS through the OS usually qualifies). Check Apple's export compliance
docs and answer for your app.

## ATT

Only if the inventory says the app tracks: add `NSUserTrackingUsageDescription`
to `Info.plist` and request authorization through a maintained plugin before any
tracking SDK starts. Check the plugin's docs.

## Play target API level

Flutter's default `targetSdk` follows the Flutter version. Check
`android/app/build.gradle(.kts)` (`targetSdk = flutter.targetSdkVersion` or an
explicit number) against the current Play requirement you looked up. Plugins can
also block an upgrade; run a release build after changing it.

## Version numbers

`version: 1.2.3+45` in `pubspec.yaml` → marketing version `1.2.3`, build number /
version code `45`. The build number must increase on every upload to either store.

## Automation

fastlane lives per platform in `ios/fastlane/` and `android/fastlane/`, or one
shared `fastlane/` at the root with `metadata_path` set per platform. Pick one and
record it. Screenshots: integration tests driving the app on simulators/emulators
(the `integration_test` package) can capture them; check the current Flutter
docs for taking screenshots in integration tests.
