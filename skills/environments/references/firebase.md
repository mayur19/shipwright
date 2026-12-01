# Firebase: one project per environment

## Create projects (confirm each with the user)

```bash
firebase login                       # the user's own account
firebase projects:create <slug>-dev  --display-name "<Name> Dev"
firebase projects:create <slug>-prod --display-name "<Name>"
# and <slug>-staging if chosen
```

Project IDs are global and permanent; if one is taken, add a short suffix and
record the real IDs. Check `firebase projects:create --help` for current options.

Map aliases so every CLI command names its target explicitly:

```bash
firebase use --add                   # interactive: pick project, alias "dev"/"staging"/"prod"
firebase use dev                     # default for local work
```

This writes `.firebaserc` (safe to commit). Deploy commands in docs and scripts
should always pass `--project <alias>`, so nobody deploys to prod because of a
stale `firebase use`.

## Register the apps per project

```bash
firebase apps:create IOS "<Name> Dev" --bundle-id <base>.dev --project dev
firebase apps:create ANDROID "<Name> Dev" --package-name <base>.dev --project dev
firebase apps:sdkconfig IOS <ios-app-id> --out <path>/GoogleService-Info.plist --project dev
firebase apps:sdkconfig ANDROID <android-app-id> --out <path>/google-services.json --project dev
```

Repeat per environment, using the prod IDs in the prod project. Place the files
where the stack reference says (flavor folders / per-config folders). For
Flutter, the FlutterFire CLI can do registration and file placement in one step.

## Public vs secret

- Commit: `google-services.json`, `GoogleService-Info.plist`, generated Dart/JS
  Firebase options, `.firebaserc`, `firebase.json`, security rules files.
  They contain project identifiers and a public API key. The API key identifies
  the project to Google; it doesn't authorize data access. Rules and App Check do.
  Optionally restrict each API key to its app IDs in the Google Cloud console.
- Never commit: service-account JSON (Admin SDK credentials), FCM server
  credentials, any `*-adminsdk-*.json`. Server code on Google infrastructure
  should use its runtime service account (no key file). CI should prefer
  Workload Identity Federation over a downloaded key; if a key is unavoidable,
  store it only as a CI secret.

## Security Rules

- Start every project with deny-by-default rules for Firestore and Storage. Never
  ship "test mode" open rules to staging or prod.
- Rules are code: keep them in the repo, test them with the Emulator Suite
  (`firebase emulators:start`), and deploy per environment with
  `firebase deploy --only firestore:rules --project <alias>`, confirming before
  staging/prod.

## Billing

Some products (e.g. Cloud Functions) need the pay-as-you-go plan. Check the
current plan requirements on the Firebase pricing page and record the date.
Enabling billing is a paid action: confirm first, and add a budget alert in the
same sitting (see budgets reference).

## Access

Give developers access to dev (and staging); keep prod to owners. Agents and CI
get the narrowest role that works, and never a prod owner role.
