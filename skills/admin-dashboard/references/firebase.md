# Admin console on Firebase

Check the current Firebase Admin SDK and App Hosting docs at run time. The concepts
below are stable. Package versions and CLI flags change, so run
`firebase --help` and `firebase apphosting --help` before using a command.

## Auth: session cookies + an `admin` custom claim

1. **Sign-in page** (client component) uses the Firebase JS SDK to sign in
   (Google or email), gets the ID token with `user.getIdToken()`, and POSTs it to
   `app/api/session/route.ts`.
2. **Session route** (server) calls the Admin SDK's
   `getAuth().verifyIdToken(idToken)` and rejects the request unless
   `decoded.admin === true`. It also rejects tokens whose `auth_time` is
   more than a few minutes old, so a stolen old token can't mint a session. Then it calls
   `getAuth().createSessionCookie(idToken, { expiresIn })` and sets it as an
   `httpOnly`, `secure`, `sameSite: "lax"` (or `"strict"`) cookie with the
   same max age. Pick a short lifetime (hours, not weeks) for admin sessions.
3. **`requireAdmin()`** (in `server/auth.ts`, `import "server-only"`) reads
   the cookie, calls `getAuth().verifySessionCookie(cookie, true)` (the `true`
   checks revocation, so disabling an admin takes effect immediately), and
   checks `decoded.admin === true`. On failure, redirect pages to `/login` and
   make actions return `{ ok: false, error: "Not authorised" }`.
4. **Sign-out** clears the cookie and calls `getAuth().revokeRefreshTokens(uid)`.

Use `requireAdmin()` in every server component, action and route handler under
`(admin)`. Don't use the client SDK's `onAuthStateChanged` for authorisation. It
only tells the browser who is signed in.

## The Admin SDK on the server

- `server/backend.ts`: `import "server-only"`, then initialise `firebase-admin`
  once (guard with `getApps().length`). **On Firebase App Hosting, call
  `initializeApp()` with no credentials.** The runtime's service account is used
  automatically, so no key file exists anywhere. On other hosts, keep the key in the
  host's secret manager, never in git or a `NEXT_PUBLIC_` variable.
- The Admin SDK bypasses Firestore Security Rules. That's why every action
  must call `requireAdmin()` and validate input first.
- Give the runtime service account only the IAM roles the console needs.

## Audit log in Firestore

- Collection `adminAudit/{autoId}` with fields: `at` (server timestamp),
  `actorUid`, `actorEmail`, `action`, `targetPath`, `before`, `after`,
  `requestId`.
- Write it in the **same batch or transaction** as the change when possible,
  so a change can't land without its audit entry.
- Security Rules (merge into the existing rules file; clients never touch it):

  ```
  match /adminAudit/{entry} {
    allow read, write: if false;   // Admin SDK only; it bypasses rules
  }
  ```

- For true append-only, also make sure no admin action exposes update or delete
  on this collection. Optionally export it to BigQuery or Cloud Logging for
  long-term retention (check pricing).

## Granting the first admin

[../templates/grant-admin-firebase.ts](../templates/grant-admin-firebase.ts)
sets `{ admin: true }` with `getAuth().setCustomUserClaims(uid, claims)`. Note
that this **replaces** all custom claims, so the script merges with existing claims.
The user runs it locally with their own Application Default Credentials
(`gcloud auth application-default login`) against one project at a time. The
admin must sign out and back in (or the console forces a token refresh) before
the claim shows up.

## Hosting: Firebase App Hosting

- One App Hosting **backend per Firebase project** (staging project → staging
  console, prod project → prod console). Never point a staging console at prod data.
- Setup: `firebase init apphosting` in the `admin/` folder (it records the
  backend in `firebase.json`), or create the backend in the Firebase console
  and connect the GitHub repo with `admin/` as the app root directory. Pick
  the live branch to match `workflow.md` (e.g. `staging` for staging, `main`
  for prod).
- Config: `apphosting.yaml` in the app root holds `env` entries. Secrets are
  stored in Cloud Secret Manager and referenced from `apphosting.yaml` by
  name. Check the App Hosting "configure your backend" docs for the current
  syntax and the CLI command that creates a secret.
- Deploy local source: `firebase deploy --only apphosting:<backendId>`
  (requires the pay-as-you-go plan; check pricing). Git-connected backends
  roll out on push to the live branch.
- App Hosting needs the pay-as-you-go plan. **Confirm before** enabling billing,
  and set a budget alert.
