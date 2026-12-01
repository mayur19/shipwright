# Store submission: native (SwiftUI + Kotlin/Compose)

## iOS

- **Privacy manifest:** File → New → File → "App Privacy" in Xcode creates
  `PrivacyInfo.xcprivacy`; add it to the app target. Declare tracking, tracking
  domains, collected data types and required-reason APIs (`NSPrivacyAccessedAPITypes`).
  Each extension target (widgets, share extension) that calls required-reason
  APIs needs its own.
- **SDK manifests:** Swift packages and pods on Apple's list must include
  manifests. Xcode can generate a privacy report from an archive (Organizer →
  right-click the archive → Generate Privacy Report). Read it before submitting.
- **Export compliance:** `ITSAppUsesNonExemptEncryption` in Info.plist (`NO` only if
  exempt; check Apple's docs).
- **ATT:** `NSUserTrackingUsageDescription` plus
  `ATTrackingManager.requestTrackingAuthorization` before tracking starts, and only
  if the app tracks.
- **Versions:** `MARKETING_VERSION` and `CURRENT_PROJECT_VERSION` build settings;
  the build number increases on every upload.

## Android

- **Target API level:** `targetSdk` in `app/build.gradle.kts` must meet the
  current Play requirement (look it up). Read the platform behaviour-change notes
  for that level and test the affected features (permissions, notifications,
  background work, foreground services).
- **Permissions:** remove unused ones. Sensitive permissions (location in
  background, SMS/call log, all-files access, exact alarms, and others) need a
  Play declaration with a video or justification. Check the current list.
- **Versions:** `versionName` and `versionCode`; the version code increases on every upload.

## Automation

fastlane in `ios/fastlane/` and `android/fastlane/` (or a shared root folder),
using `deliver` for App Store metadata and `supply` for Play. Xcode UI tests can
capture screenshots on simulators (fastlane `snapshot`), and Compose UI tests or
fastlane `screengrab` on Android. Check each tool's current docs.
