# CI for Flutter

Template: [../templates/ci-flutter.yml](../templates/ci-flutter.yml).

## What runs

| Step | Command | Fails on |
|---|---|---|
| Logic package | `dart pub get && dart analyze --fatal-infos && dart test` | any analyzer info or failing test |
| App deps | `flutter pub get` | resolution errors |
| Analyze | `flutter analyze --fatal-infos` | any info, warning or error |
| Test | `flutter test --coverage` | failing test |
| Coverage gate | `scripts/check-coverage.sh <lcov> <min>` | coverage below the agreed bar |

All on `ubuntu-latest`. No macOS on PRs: Dart code is identical across
platforms, and iOS compilation problems are caught when `release-build` builds
the IPA. If iOS-only native code (plugins, extensions) changes often, add a manual
`workflow_dispatch` iOS build job rather than running macOS on every PR.

## Fit to the repo

- **Flutter version:** `subosito/flutter-action` can read the version from
  `pubspec.yaml` (`flutter-version-file`), which needs an exact `flutter:`
  constraint under `environment:`. Otherwise set `flutter-version:` explicitly.
  Pin it: an unpinned "latest stable" changes under you and breaks CI on a day
  you changed nothing.
- **Caching:** `cache: true` caches the SDK; the action also has `pub-cache`
  options (see its README) for the pub dependencies.
- **Code generation:** if generated files (`*.g.dart`, `*.freezed.dart`) are
  gitignored, run `dart run build_runner build --delete-conflicting-outputs` in each
  package that needs it, in dependency order, before analyze. If they are
  committed, add a step that regenerates and fails on a diff, so stale generated
  code can't merge.
- **Several packages:** one step per package, or a loop over `packages/*/` that
  runs `dart test` for pure Dart packages and `flutter test` for Flutter ones.
- **Root layout** (no `app/`): drop the `working-directory` values and set the
  `mobile` filter to `lib/**`, `test/**`, `pubspec.*`, `android/**`, `ios/**`.

## Formatting

Don't add a repo-wide `dart format --set-exit-if-changed .` gate unless the team
pins one formatter version everywhere; different SDK versions format differently
and the gate will fail on untouched files. If the user wants it, pin the SDK first.

## Integration and E2E tests

Not on every PR by default (they need an emulator). If the user wants them in CI,
add a separate job using an Android emulator action on Linux, triggered on push to
the integration branch or manually, and keep it out of `ci-ok` until it is stable.
