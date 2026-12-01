# Flutter scaffold

Check the current stable Flutter version on the official site and run
`flutter doctor` first. Fix every red item before creating anything; a broken
toolchain shows up later as confusing build errors.

## 1. Create

```bash
# repo-root layout
flutter create --org <reverse.dns.base> --project-name <dart_package_name> \
  --platforms=ios,android .

# monorepo layout
flutter create --org <reverse.dns.base> --project-name <dart_package_name> \
  --platforms=ios,android app
```

- `--org` sets the bundle ID prefix and Android package prefix. `environments`
  adds per-environment suffixes later.
- `--project-name` must be a valid Dart package name (lowercase, underscores).
- `--empty` gives a minimal `main.dart` if you'd rather not delete the counter demo.
- Confirm flags with `flutter create --help` for the installed version.

## 2. Pure core package

```bash
dart create -t package packages/<name>_core
```

Reference it from the app's `pubspec.yaml` with a path dependency
(`path: ../packages/<name>_core` or `path: packages/<name>_core`). The core
package's `pubspec.yaml` must **not** depend on `flutter`. Add a test that fails if
any file under `lib/` imports `package:flutter`, so the rule enforces itself:

```bash
! grep -rn "package:flutter" packages/<name>_core/lib
```

Coverage for the core package (writes LCOV):

```bash
cd packages/<name>_core
dart pub global activate coverage
dart pub global run coverage:test_with_coverage
../../scripts/check-coverage.sh coverage/lcov.info 90
```

App coverage: `flutter test --coverage` writes `coverage/lcov.info`.

## 3. Layout

```
lib/
  main.dart            # thin: bootstrap only
  app.dart             # MaterialApp/CupertinoApp, router, localization delegates
  core/                # config, router, theme, error mapping, logging
  features/<feature>/{ui,state,domain,data}/
  l10n/                # app_<lang>.arb files
```

## 4. Strict analysis

`analysis_options.yaml`:

```yaml
include: package:flutter_lints/flutter.yaml   # or a stricter community set

analyzer:
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true
  exclude:
    - "**/*.g.dart"
    - "**/*.freezed.dart"

linter:
  rules:
    - avoid_dynamic_calls
    - prefer_const_constructors
    - prefer_final_locals
    - always_declare_return_types
    - avoid_print
```

Run `flutter analyze --fatal-infos` (app) and `dart analyze --fatal-infos` (core).
Check the lint rule names against the official linter rules index; rule sets change.
A stricter community lint package is a reasonable upgrade; record the choice in the ADR.

## 5. Immutable models and typed errors

- Models: `freezed` + `json_serializable` with `build_runner` for code generation
  (`dart run build_runner build --delete-conflicting-outputs`). Decide whether
  generated files are committed or gitignored and regenerated in CI; write the
  choice in `AGENTS.md`. Gitignoring them keeps diffs clean but means every fresh
  checkout must run codegen before analyze.
- Typed errors: return `Either<Failure, T>` (e.g. from `fpdart`) or a hand-written
  sealed `Result` class. Define `Failure` as a sealed class so `switch` is exhaustive.

## 6. State management

Recommend **Riverpod** (compile-safe, testable without widgets) unless the team
already ships with another (Bloc is the common alternative). Choose one and write
it in the ADR; mixing two is the real mistake. Navigation: `go_router` (maintained
by the Flutter team).

## 7. Localization

Follow the official internationalization guide (it changes between releases):

```bash
flutter pub add flutter_localizations:"{sdk: flutter}" intl:any
```

- `pubspec.yaml`: `flutter: generate: true`.
- `l10n.yaml` at the app root, e.g. `arb-dir: lib/l10n`,
  `template-arb-file: app_<source-lang>.arb`, `output-localization-file: app_localizations.dart`.
- `flutter gen-l10n` regenerates. Read the guide's notes on where generated files
  go and how to build the delegate list for the installed version.
- Give each ARB key an `@key` description; translators need the context.

## 8. Commands for README / AGENTS.md

```bash
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs   # if using codegen
flutter analyze --fatal-infos
flutter test --coverage
flutter run            # environments adds --flavor <env>
```

## .gitignore additions

The generated Flutter `.gitignore` is a good base. Append the shared secrets block,
plus `coverage/` and, if chosen, `*.g.dart` / `*.freezed.dart`.
