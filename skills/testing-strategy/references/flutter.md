# Testing a Flutter app

Check every package's pub.dev page for the latest version, publisher and last
release date before adding it, and record the version and date in `docs/testing.md`.

## The pyramid for Flutter

| Level | What it covers | Tool | Lives in |
|---|---|---|---|
| Unit | logic module rules, use cases, state holders, mappers | `package:test` (pure Dart) / `flutter_test` | `<module>/test/`, `app/test/` |
| Property | invariants of the domain | `kiri_check` or `glados` | next to the unit tests |
| Widget | one screen or widget with fake state and fake repositories | `flutter_test` (`testWidgets`) | `app/test/` |
| Integration | real app wiring on a device, fake or local backend | `integration_test` (SDK) | `app/integration_test/` |
| E2E | 2–5 critical flows on a real build | Maestro (see [e2e.md](e2e.md)) | `e2e/` |

## Setup

```bash
# pure logic package (no Flutter imports)
cd <logic-package> && dart pub add dev:test dev:kiri_check
# app
cd app && flutter pub add dev:mocktail
flutter pub add 'dev:integration_test:{"sdk":"flutter"}'
```

- **Mocks:** `mocktail` needs no code generation. Prefer hand-written fakes for
  repositories (an in-memory implementation of the domain interface); mock only
  what you can't fake.
- **Property-based:** `kiri_check` (`property(...)` + `forAll(arbitrary, ...)`,
  integrated with `package:test`) is actively maintained at the time of writing;
  `glados` is the older, widely used option. Check both on pub.dev and pick the
  maintained one. Fix the seed when reproducing a failure; the library docs name
  the parameter.

## Deterministic tests

- Inject time: pass a `DateTime Function()` or use `package:clock` (`clock.now()`
  in code, `withClock(Clock.fixed(...), ...)` in tests).
- Inject randomness: take a `Random` in the constructor; tests pass `Random(42)`.
  Print the seed in the failure message.
- Fake async time with `package:fake_async` or the widget tester's `tester.pump(duration)`.
  Never `Future.delayed` in a test to "wait long enough".
- Widget tests run with a fixed surface size by default; set it explicitly
  (`tester.view.physicalSize`) for layout tests so they don't depend on defaults.

## Commands

```bash
cd <logic-package> && dart test
cd app && flutter test --coverage            # writes coverage/lcov.info
cd app && flutter test integration_test      # on a running simulator/emulator
```

For a pure Dart package, `dart test --coverage=coverage` writes raw coverage. To
get LCOV, use the `coverage` package (`dart pub global activate coverage`, then
`test_with_coverage` or `format_coverage --lcov`; check `--help` for the flags of
the installed version). Feed each module's `lcov.info` to the coverage-gate script
with that module's threshold.

## Widget test checklist

- Wrap the widget in the same localization delegates and theme the app uses, or
  strings and layout will differ from production.
- Override providers / dependencies with fakes at the top of the test.
- Find by `Key` or semantics label, not by text that will be translated.
- Test the states that matter: loading, empty, error, content.

## Integration tests

- Point the app at the local emulator / local stack or the dev environment via the
  flavor or `--dart-define` set up by `environments`. Never the prod flavor.
- Keep them few: app start, sign-in with a test account, one write and read back.
