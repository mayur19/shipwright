# Release builds for Expo (EAS Build + Submit)

Check the current EAS docs (Build, Submit, `eas.json` reference, app versions) and
`eas build --help` / `eas submit --help`. Look up EAS pricing for the user's build
volume and record the date; `eas build --local` builds on the user's machine for free.

## Setup

- `npm install -g eas-cli` (or `npx eas-cli`), `eas login`, `eas build:configure`.
- `eas.json` profiles: `development`, `preview` (internal distribution), `production`
  (store). Key settings:
  - `cli.appVersionSource`: `"remote"` (recommended: EAS stores and increments the
    build number) or `"local"` (numbers live in the app config in git).
  - `build.production.autoIncrement: true` with remote versioning.
  - `build.<profile>.environment` / env vars select the backend for that profile
    (`environments` set these up). Production builds must use production config.
- Submit profiles:

  ```json
  {
    "submit": {
      "production": {
        "android": { "track": "internal", "releaseStatus": "completed" },
        "ios": { "ascAppId": "<App Store Connect app Apple ID>" }
      }
    }
  }
  ```

  - Android: `serviceAccountKeyPath` points to the Play service-account JSON
    (gitignored), or upload the key to EAS once so it isn't needed locally.
    Use `"releaseStatus": "draft"` until the app has been published once.
  - iOS: `ascApiKeyPath`, `ascApiKeyId`, `ascApiKeyIssuerId` for API key auth, or let
    EAS use the API key stored with its credentials.
- Credentials: `eas credentials` to create or inspect the iOS distribution cert,
  profiles and the Android upload keystore. **Download a backup of the Android
  keystore** (`eas credentials` → Android → download) and store it with the
  passwords where the user chose; EAS-managed doesn't mean you can skip the backup.
- Export compliance: `expo.ios.config.usesNonExemptEncryption` in the app config.

## Build

```bash
eas build --platform all --profile production
# or locally (free, needs Xcode / Android SDK):
eas build --platform android --profile production --local
```

EAS builds from a clean checkout of the committed project on its servers, which
removes most stale-artifact risk, but it uploads **what is committed and not
ignored**. Make sure the working tree is clean and on the release commit. The
build page shows the version and build number; download the artifact and run
`verify-artifact.sh` on it anyway before submitting.

## Submit to testers

```bash
eas submit --platform ios --id <build id>         # TestFlight
eas submit --platform android --id <build id>     # Play track from the submit profile
# or in one go, after you trust the pipeline:
eas build --platform all --profile production --auto-submit
```

`--latest` submits the most recent build; prefer `--id` so you submit exactly the
build you verified.

## Symbols and source maps

- JS errors need source maps; native crashes need dSYMs and the R8 mapping. Use the
  crash reporter's Expo guide (e.g. Sentry's Expo config plugin uploads source maps
  and debug files during EAS Build). Record what is uploaded where.

## OTA updates (EAS Update)

OTA updates are not store builds. They can fix JS-only bugs between releases, but
must match the native runtime version and follow store rules. Treat an OTA to
production like a release: QA on staging channel first, and confirm before publishing.
