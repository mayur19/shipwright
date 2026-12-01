# Local checks by stack

Use the commands in the repo's `AGENTS.md` first; they win over this list. These
are the defaults Shipwright's `scaffold-project` sets up. Run every line that
applies to the parts of the repo you touched, plus the tests of anything that
depends on them.

## Flutter (`stack.mobile: flutter`)

```bash
flutter pub get
flutter gen-l10n                                          # if strings changed
dart run build_runner build --delete-conflicting-outputs  # if models changed and codegen is used
flutter analyze --fatal-infos
flutter test
# pure core package
(cd packages/<name>_core && dart analyze --fatal-infos && dart test)
```

## Expo (`stack.mobile: expo`)

```bash
npm ci                     # or the repo's package manager, with its lockfile
npx expo lint
npx tsc --noEmit
npx jest
npx expo-doctor            # when dependencies changed; check it exists for the SDK in use
```

## Native (`stack.mobile: native`)

```bash
# iOS
xcodebuild -scheme "<App> Dev" -destination 'platform=iOS Simulator,name=<Device>' test
swift test --package-path ios/Packages/<Name>Core
# Android
(cd android && ./gradlew lint test :core:test)
```

## Backend

| `stack.backend` | Checks when you touched it |
|---|---|
| `firebase` | security rules tests against the Emulator Suite; functions lint, typecheck and unit tests |
| `supabase` | migrations apply cleanly on the local stack (`supabase db reset`); RLS policy tests; Edge Function tests |
| `custom` | the service's lint, typecheck and tests; API contract tests if present |

## Admin (`stack.admin: nextjs`)

The `admin-dashboard` skill's commands, typically lint, typecheck, tests and a
production build.

## Coverage gates

If the repo has a coverage script (e.g. `scripts/check-coverage.sh`), run it for
the core module after the tests. A drop below the gate fails the PR.

## Never

- Don't run a repo-wide formatter. Format only changed files.
- Don't add `// ignore`, `@ts-ignore`, `--no-verify` or disabled tests to get green.
  If a suppression is truly right, explain it in a comment and in the PR.
