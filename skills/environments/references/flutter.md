# Flutter: flavors per environment

Official guides: Flutter "flavors" docs for Android and for iOS. Read them for the
installed Flutter version; the summary below is the shape, not a substitute.

Use lowercase flavor names that match `environments`: `dev`, `staging`, `prod`.
The Flutter CLI matches the iOS build configuration suffix case-sensitively.

## Android (`android/app/build.gradle.kts`)

```kotlin
android {
    // ...
    flavorDimensions += "env"
    productFlavors {
        create("dev") {
            dimension = "env"
            applicationIdSuffix = ".dev"
        }
        create("staging") {
            dimension = "env"
            applicationIdSuffix = ".staging"
        }
        create("prod") {
            dimension = "env"
        }
    }
}
```

- App name per flavor: `android/app/src/<flavor>/res/values/strings.xml` with
  `app_name`, and `android:label="@string/app_name"` in the manifest.
- Icons per flavor: `android/app/src/<flavor>/res/mipmap-*`.
- Firebase: `android/app/src/<flavor>/google-services.json` (the Google Services
  Gradle plugin picks the flavor folder).

## iOS (Xcode)

- Shared schemes named `dev`, `staging`, `prod` (Product → Scheme → New Scheme;
  tick **Shared**).
- Build configurations `Debug-<flavor>`, `Profile-<flavor>`, `Release-<flavor>`
  duplicated from Debug/Profile/Release; assign them in each scheme
  (Run/Test/Analyze = Debug-, Profile = Profile-, Archive = Release-).
- Per configuration: `PRODUCT_BUNDLE_IDENTIFIER`, a user-defined `APP_DISPLAY_NAME`
  used by `CFBundleDisplayName`, and an app icon set per flavor.
- If there is a `Podfile`, add every new configuration to the `project 'Runner'`
  map (`'Debug-dev' => :debug`, `'Release-dev' => :release`, ...).
- Firebase: copy the right `GoogleService-Info.plist` per configuration (a Run
  Script build phase keyed on `${CONFIGURATION}`), or use Dart-side options below.

## Dart side

- `appFlavor` (from `package:flutter/services.dart`) returns the flavor name,
  or `null` without `--flavor`. Fail fast if it is `null` or unknown instead of
  defaulting to prod.
- Map flavor → config in one place (`core/config/`): backend URL/keys, feature
  defaults, log level.
- Firebase: generate one options file per environment with the FlutterFire CLI,
  run once per project, e.g.

  ```bash
  flutterfire configure --project=<slug>-dev --out=lib/firebase_options_dev.dart \
    --ios-bundle-id=<base>.dev --android-package-name=<base>.dev
  ```

  Confirm the flags (including the ones that write the native config files to
  flavor folders) with `flutterfire configure --help`; they change between releases.
- Non-secret per-build values can also come from `--dart-define-from-file=<file>`
  (check `flutter run --help`). Never put secrets there; anything compiled into
  the app can be extracted.

## Commands

```bash
flutter run --flavor dev
flutter build appbundle --flavor prod
flutter build ipa --flavor prod
```

Set `default-flavor: dev` in `pubspec.yaml` (see the pubspec docs) so a plain
`flutter run` never builds prod by accident.
