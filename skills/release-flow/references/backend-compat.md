# Backend before app, and the minimum-supported-build gate

Mobile apps can't be updated instantly. When you release version N, users keep
running N-1, N-2 and older for weeks or months (auto-update off, old devices, store
review delays). The backend serves **all of them at once**.

## Rules

1. **Server changes are backward compatible** with every app build still in use:
   - add fields, never rename or remove fields old apps read;
   - new required inputs get server-side defaults for old clients;
   - new enum values must not crash old clients (they should ignore unknown values;
     check that the app actually does);
   - database migrations are expand → migrate → contract across releases, never a
     destructive change in one step;
   - stricter validation (schemas, security rules) must still accept what old
     builds send, or those builds break the moment you deploy.
2. **Deploy the backend first**, confirm it is live (check the deployed version or
   revision, not just "the command succeeded"), then release the app that uses it.
   An app that reaches users before its backend fails for them.
3. **Remove old paths only after the gate** has moved past every build that used them.

## The minimum-supported-build gate

A server-controlled value the app checks at start-up (and on resume):

```
min_supported_build: <integer build number>   # per platform if they differ
update_url_ios / update_url_android           # store links
```

- If the installed build number is lower, the app shows a blocking "Update
  required" screen with a button to the store page. Optionally a softer
  `recommended_build` shows a dismissible prompt.
- Store the value where the app already reads remote config (Firebase Remote
  Config, a Supabase table, or a public config endpoint on the custom server),
  with a safe default compiled in so the app works offline or if the fetch fails.
- **It must ship in the very first production build.** You can only gate builds
  that contain the check.
- Server endpoints can enforce the same rule by reading a build-number header the
  app sends and rejecting below-minimum builds with a clear error.
- Raising the gate is a production change: confirm with the user, and do it only
  after the replacement build is live in both stores (approved and rolled out).

## Pre-promotion compatibility check

Before promoting a release with backend changes, answer in the release record:

- Which app builds are in use? (store consoles / analytics: versions with real sessions)
- Does each of them still work against the new backend? How was it checked?
- Does the release raise `min_supported_build`? If yes, is the replacement live?
