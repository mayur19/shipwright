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

The `feature-flags` skill owns the gate: the config keys, the compiled-in
defaults, the forced and soft update screens and how to test them. This skill
only decides *when* to move it. Use the same key names `feature-flags` set up
(see the project's `docs/flags.md`):

| Key | Meaning |
|---|---|
| `ios_min_supported_build` / `android_min_supported_build` | builds below this see the blocking "Update required" screen |
| `ios_latest_build` / `android_latest_build` | builds below this see a dismissible update prompt |

- If the app has no gate yet, run `feature-flags` (or ticket it). **It must ship
  in the very first production build.** You can only gate builds that contain
  the check.
- Server endpoints can enforce the same rule by reading a build-number header the
  app sends and rejecting below-minimum builds with a clear error.
- Raise `*_latest_build` only after the new build is live in that store; raise
  `*_min_supported_build` only after the replacement build is live in both stores
  (approved and rolled out), and only with the user's confirmation. It locks out
  everyone below it.

## Pre-promotion compatibility check

Before promoting a release with backend changes, answer in the release record:

- Which app builds are in use? (store consoles / analytics: versions with real sessions)
- Does each of them still work against the new backend? How was it checked?
- Does the release raise `ios_min_supported_build` / `android_min_supported_build`?
  If yes, is the replacement live in that store?
