# Store submission: Expo (React Native)

## Privacy manifest

Declare the app's privacy manifest in the app config under `ios.privacyManifests`
(it accepts the same keys as `PrivacyInfo.xcprivacy`, such as
`NSPrivacyAccessedAPITypes` with `NSPrivacyAccessedAPIType` and
`NSPrivacyAccessedAPITypeReasons`). Expo writes it at prebuild. Run
`npx expo install --fix` so Expo SDK libraries are at versions that ship their own
manifests. Check third-party native libraries individually. See the Expo guide
"Privacy manifests" (search the Expo docs) for the current details.

## Export compliance

In the app config:

```json
{ "expo": { "ios": { "config": { "usesNonExemptEncryption": false } } } }
```

This sets `ITSAppUsesNonExemptEncryption` in the built Info.plist. Use `false` only
if the app uses no non-exempt encryption; check Apple's export compliance docs.

## ATT

Only if the app tracks: add `NSUserTrackingUsageDescription` via `ios.infoPlist`
(or the tracking library's config plugin) and request permission before any
tracking SDK starts.

## Play target API level

Each Expo SDK sets a default target SDK. Check the Expo SDK release notes against
the current Play requirement. If the app's SDK is too old, upgrading Expo is
the fix, so plan it before submission week.

## Versions

`version` in the app config is the marketing version. `ios.buildNumber` /
`android.versionCode` must increase per upload; EAS can manage them remotely
(`cli.appVersionSource: "remote"` in `eas.json`, with `autoIncrement` in the build
profile). Check the EAS docs on app versions.

## OTA updates and review

EAS Update can ship JS/asset changes without review. Store rules allow bug
fixes and small changes but not changing the app's primary purpose or adding
features that need review. Anything in the review notes must work in the
binary under review, not only after an update.

## Automation

- `eas submit -p ios` / `eas submit -p android` upload builds (`submit` profiles
  in `eas.json`).
- `eas metadata:pull` then edit `store.config.json` and `eas metadata:push` for
  the Apple listing. For the Play listing use fastlane `supply` or the console.
