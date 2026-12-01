# Native: schemes and product flavors per environment

## iOS (Xcode)

- Build configurations per environment, e.g. `Debug-dev`, `Release-dev`,
  `Debug-staging`, `Release-staging`, `Debug-prod`, `Release-prod` (Project →
  Info → Configurations → duplicate).
- One `.xcconfig` file per environment holding `PRODUCT_BUNDLE_IDENTIFIER`,
  the display name variable and non-secret endpoints. Assign it to the matching
  configurations. Commit xcconfigs that hold only public values; keep a
  gitignored `Secrets.xcconfig` for local-only values, with a committed example.
- One **shared** scheme per environment (`<App> Dev`, `<App> Staging`, `<App>`),
  with Run/Test → `Debug-<env>` and Archive → `Release-<env>`.
- Expose the environment to Swift through an `Info.plist` key set from the
  xcconfig, read once at launch into a typed `AppEnvironment` enum. Crash if
  it's missing rather than falling back to prod.
- Firebase: one `GoogleService-Info.plist` per environment in
  `Config/<env>/`, copied into the app bundle by a Run Script phase keyed on the
  configuration name.
- Icons: one app icon set per environment, selected per configuration.

```bash
xcodebuild -list   # confirm scheme and configuration names
xcodebuild -scheme "<App> Dev" -configuration Debug-dev build
```

## Android (Gradle Kotlin DSL)

```kotlin
android {
    flavorDimensions += "env"
    productFlavors {
        create("dev") {
            dimension = "env"
            applicationIdSuffix = ".dev"
            resValue("string", "app_name", "<Name> Dev")
        }
        create("staging") {
            dimension = "env"
            applicationIdSuffix = ".staging"
            resValue("string", "app_name", "<Name> Staging")
        }
        create("prod") {
            dimension = "env"
        }
    }
    buildFeatures { buildConfig = true }
}
```

- If `resValue` for `app_name` conflicts with a `strings.xml` entry in your
  Android Gradle Plugin version, use `src/<flavor>/res/values/strings.xml` instead.
- Per-flavor non-secret values: `buildConfigField("String", "API_BASE_URL", "\"https://...\"")`.
- Firebase: `app/src/<flavor>/google-services.json`.
- Commands: `./gradlew assembleDevDebug`, `./gradlew bundleProdRelease`.

Check the Android Gradle Plugin docs for the installed version; DSL details
(`resValue`, `buildConfig`) change between major versions.
