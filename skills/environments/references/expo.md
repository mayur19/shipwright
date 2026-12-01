# Expo: app variants and EAS build profiles

Official guides: Expo "Configure multiple app variants" and "Environment variables
in Expo" / "EAS environment variables". Check them for the installed SDK.

## 1. Dynamic app config

Static settings stay in `app.json`; per-variant values move to `app.config.ts`
(start from [../templates/expo/app.config.ts](../templates/expo/app.config.ts)).
It reads `APP_VARIANT` and sets per variant:

- `name` (`<Name> Dev`, `<Name> Staging`, `<Name>`)
- `ios.bundleIdentifier` and `android.package` (`<base>.dev`, `<base>.staging`, `<base>`)
- `ios.googleServicesFile` / `android.googleServicesFile` per environment (Firebase)
- `extra` values the app reads at runtime via `expo-constants` (non-secret only)

Unknown or missing `APP_VARIANT` must fail the config evaluation, not fall back
to production.

## 2. EAS build profiles

Map one profile per environment in `eas.json` (start from
[../templates/expo/eas.json](../templates/expo/eas.json)):

| Environment | Profile | `APP_VARIANT` | EAS `environment` |
|---|---|---|---|
| dev | `development` | `development` | `development` |
| staging | `preview` | `preview` | `preview` |
| prod | `production` | (unset → prod) | `production` |

Changing the bundle ID or package means EAS asks for new credentials (keystore,
provisioning profile) for that variant; that is expected.

Local dev server per variant: add `"dev": "APP_VARIANT=development npx expo start"`
to `package.json` scripts.

## 3. Environment variables

- `EXPO_PUBLIC_*` variables are inlined into the JavaScript bundle. They're
  **public**: use them only for URLs and publishable keys.
- Values needed only at build time (e.g. a Sentry auth token) go in EAS environment
  variables with **secret** or **sensitive** visibility, created with the EAS CLI
  (`eas env --help` lists the current subcommands) or on the EAS website. A
  "secret" EAS variable is still public if your client code embeds it.
- Commit `.env.example`; gitignore `.env*`.

## 4. Commands

```bash
eas build --profile development --platform ios
eas build --profile preview --platform android
eas build --profile production --platform all
```

Run `eas build --help` for current flags. Building on EAS uses the user's Expo
account and build quota; confirm before the first cloud build.
