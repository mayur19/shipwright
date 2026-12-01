# End-to-end flows

E2E tests drive a real build like a user would. They are the slowest and flakiest
tests you own, so keep 2–5 of them, one per critical flow, and make each one count.

## Tool choice

| Option | Stacks | Why choose it |
|---|---|---|
| **Maestro** (recommended) | Flutter, Expo, native | one YAML flow runs on iOS and Android; works on any UI framework; tolerant of timing; free CLI |
| `integration_test` | Flutter | Dart-only, already in the SDK; good for in-app integration, weaker for system dialogs |
| Detox | Expo / React Native | gray-box sync with the JS thread; more setup (needs a dev build) |
| XCUITest + Compose/Espresso | native | first-party; two separate suites to maintain |

Maestro has a paid cloud; the CLI is free and is all this skill needs.

## Install and verify Maestro

Follow the official "How to install Maestro CLI" page (docs.maestro.dev). At the
time of writing, it uses an install script (`curl -fsSL "https://get.maestro.mobile.dev" | bash`)
or Homebrew on macOS, and needs a recent Java runtime (check the page for the
minimum). Verify with:

```bash
maestro --help
maestro --version
```

Pin the version for the team and CI (the install page documents a
`MAESTRO_VERSION` variable) and record it in `docs/testing.md`.

## Writing flows

- One file per flow under `e2e/flows/`, starting from
  [../templates/maestro-flow.yaml](../templates/maestro-flow.yaml).
- `appId` is the bundle ID / package of the **dev or staging** build from
  `environments`, never the production ID.
- Select elements by test ID, not by visible text that will be translated:
  - Flutter: `Semantics(identifier: ...)` (check the current Flutter docs; older
    projects used semantics labels)
  - Expo / React Native: `testID`
  - SwiftUI: `.accessibilityIdentifier(...)`; Compose: `Modifier.testTag(...)` with
    test tags exposed as resource IDs (`testTagsAsResourceId`)
- Pass test accounts as variables (`maestro test -e TEST_EMAIL=... flow.yaml`),
  read from a local untracked env file or CI secrets. Use dedicated test accounts in
  the dev environment, never real users.
- Start each flow from a clean state (`launchApp` with `clearState: true`) so flows
  don't depend on each other's leftovers.

## Running

```bash
maestro test e2e/flows/                 # all flows on the booted simulator/emulator
maestro test e2e/flows/sign-in.yaml     # one flow
```

Run every flow on one iOS simulator and one Android emulator or device before each
release candidate (`release-flow` puts this on the checklist). Stores test on real
hardware, so try one physical device per platform before a production release.

## Keeping E2E reliable

- Wait for elements (`extendedWaitUntil`, `assertVisible`), never fixed sleeps.
- Stub or seed the backend data the flow needs; don't depend on yesterday's data.
- A flaky E2E flow is quarantined like any other flaky test: issue + skip + fix.
