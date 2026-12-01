# Android signing and Play upload access

## Two keys, one of which you hold

With **Play App Signing**, Google keeps the *app signing key* that signs what users
install. You keep an *upload key* that proves uploads come from you. New apps
publishing App Bundles use Play App Signing; check Play Console Help ("Use Play App
Signing") for the current rules.

- If the upload key leaks or is lost, the account owner can request an **upload
  key reset** in Play Console. Google support handles it and it takes time, during
  which you can't ship updates. So: back it up.
- Copy the **SHA-1 and SHA-256 of both keys** from Play Console (App integrity) into
  any service that verifies app signatures: Firebase / Google Sign-In, Android App
  Links (`assetlinks.json`), Maps API key restrictions. A debug-only fingerprint
  there is a classic "works locally, fails from the Play Store" bug.

## Create the upload key

```bash
keytool -genkeypair -v -keystore upload-keystore.jks -storetype JKS \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

- Store it **outside the repo** (e.g. `~/keys/<app>/upload-keystore.jks`).
- Generate strong passwords with the password manager.

## Back it up (do not skip)

1. Save the `.jks` file **and** the store password, key alias and key password in
   the place the user chose (a password manager entry with the file attached, or an
   encrypted vault). Not git, not a chat message, not only the laptop.
2. Test the backup: from the backup copy, run
   `keytool -list -v -keystore <backup copy> -alias upload` and enter the passwords.
   It must print the certificate. Record the SHA-256 shown.
3. Write in `docs/release-build.md` where the backup is (location, not contents)
   and who can reach it.

## Wire signing without committing secrets

Gradle reads the keystore path and passwords from an untracked file or environment
variables, never from `build.gradle(.kts)` literals:

- `android/key.properties` (gitignored) with `storeFile`, `storePassword`,
  `keyAlias`, `keyPassword`, loaded in `signingConfigs { release { ... } }`.
  Flutter's "Build and release an Android app" page shows the exact Kotlin DSL.
- In CI: decode the keystore from a base64 secret into `$RUNNER_TEMP`, write
  `key.properties` there or export the values as environment variables, and delete
  nothing into the workspace that could be uploaded as an artifact.

## Play service account (for automated uploads)

1. In Google Cloud, create a service account in a project linked to the Play
   developer account, and enable the Google Play Android Developer API.
2. Create a JSON key for it (store like any secret; never commit).
3. In Play Console → Users and permissions, invite the service account email with
   only the permissions it needs for this app (release to testing tracks; add
   production later, if automation will ever do that).
4. Check Play Console Help for the current steps; they have moved over the years.

## Upload targets and gotchas

- Upload to the **internal testing** track first. Testers join with an opt-in link.
- The **first** bundle for a new app must be uploaded manually in Play Console.
- While the app has never been published, API uploads may need
  `release_status: draft` (Fastlane) / `releaseStatus: draft` (EAS); the release is
  then rolled out to the track in Play Console.
- Version codes are unique per app across all tracks, forever.
