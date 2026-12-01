---
name: testing-strategy
description: Sets up the test pyramid for a Flutter, React Native with Expo, or native SwiftUI and Kotlin app and its Firebase, Supabase or custom backend. Writes test-first unit tests for business logic, property-based tests for invariants, widget and component tests, integration tests, backend security tests (Firestore rules on the emulator, Supabase RLS with pgTAP, API auth tests) and 2 to 5 end-to-end flows with Maestro. Seeds randomness, quarantines flaky tests with an issue, and agrees a coverage target. Use when the user asks "how should I test this", "set up tests", "write tests", "test coverage", "TDD", "unit tests", "E2E tests", "Maestro", "test my Firestore rules", "test RLS", "flaky test", or at the quality phase.
license: MIT
metadata:
  version: "0.1.0"
  phase: quality
---

# Testing strategy

Tests are what let a small team change code on a Friday without fear. This skill
decides what to test at which level, sets the tools up for the chosen stack, writes
the first real tests in each layer, and writes the rules down so every later change
(by a person or an agent) follows them. `ci-pipeline` then runs them on every PR.

## Reads / writes

- Reads: `profile.yaml` (`stack.*`, `environments`, `team.mode`, `workflow.issue_tracker`),
  `.product/validation.md` (the core loop, which becomes the E2E flows),
  `.product/stack.md`, the repo layout created by `scaffold-project`.
- Writes: test setup and first tests in the repo, `docs/testing.md` (from
  [templates/testing.md](templates/testing.md)), E2E flows under `e2e/`, backend
  security tests, an ADR for the coverage targets.
- Owns keys: `phases.quality` (shared with `ci-pipeline`; set `in-progress` here,
  `ci-pipeline` sets `done` once CI runs these tests).

## Before you start

- If `.product/profile.yaml` is missing, tell the user to run the `start` skill.
- If `stack.mobile` or `stack.backend` is `null`, run `stack-advisor` first.
- If there is no app code yet, run `scaffold-project` first. This skill tests a
  real project, not a plan.
- Inventory what exists: test folders, test dependencies, coverage config, any
  existing E2E or rules tests. Keep working tests; extend rather than replace.
- Find the pure business-logic module (`scaffold-project` creates one). If the app
  has none, business rules are mixed into UI code; note it and propose extracting
  the most important rule first, because that is where tests pay off most.

## Ask the user

Ask in one message, with the defaults pre-filled:

1. **Coverage targets.** [Recommend a high bar (90%+) for the pure logic module,
   where tests are cheap and bugs are expensive, and a pragmatic bar elsewhere
   (around 60–70% for the app, or "no gate, just trend"). Coverage gates on UI code
   tend to produce tests that assert nothing.]
2. **The 2–5 critical flows** for end-to-end tests. [Pre-fill from the core loop
   in `validation.md`, plus sign-up/sign-in and, if the app sells anything, the
   purchase screen up to the store sheet. More than 5 E2E flows become slow and
   flaky faster than they find bugs.]
3. **Where E2E runs.** [Recommend: locally and before each release candidate, not
   on every PR. Device tests in CI are slow and need emulators or macOS runners;
   add them to CI later if the release QA keeps catching regressions.]
4. **Test-first for business logic.** [Recommend yes: write the failing test
   first for every rule in the logic module and for every bug fix. Optional for UI.]

## Steps

1. **Write the pyramid down.** Fill [templates/testing.md](templates/testing.md)
   into `docs/testing.md`: what each level covers, the tools for this stack, the
   commands, the coverage targets and the flaky-test rule. Most tests are unit
   tests (fast, many), fewer are widget/component tests, fewer still are
   integration tests, and only 2–5 are E2E. An inverted pyramid (mostly E2E) is
   slow, flaky and tells you little about *where* something broke.
2. **Set up the stack's test tools** and write the first tests in each layer:
   - `stack.mobile: flutter` → [references/flutter.md](references/flutter.md)
   - `stack.mobile: expo` → [references/expo.md](references/expo.md)
   - `stack.mobile: native` → [references/native.md](references/native.md)

   Before adding a library, check its registry page (pub.dev, npm, Maven Central,
   Swift Package Index) for the latest release date and maintenance. Record the
   version and the date checked in `docs/testing.md`.
3. **Business logic test-first.** For each rule in the logic module, write the
   test, run it and watch it fail, then implement. A test you never saw fail may
   not be testing anything. Bug fixes follow the same order: a failing test that
   reproduces the bug comes first, so the bug can't come back silently.
4. **Property-based tests for invariants.** Pick 2–5 invariants of the domain
   (e.g. "a balance never goes negative", "serialise then parse returns the same
   value", "sorting is stable", "a move never leaves the board") and test them with
   the stack's property-based library (named in each stack reference). Generated
   inputs find the edge cases nobody thinks to write by hand.
5. **Make every test deterministic.** Inject the clock, random number generator and
   ID generator instead of calling them directly. Seed every random source in tests
   and print the seed on failure so a failure can be replayed. Never `sleep` to wait
   for async work; await it or use the framework's fake time. Non-determinism is the
   number one source of flaky tests.
6. **Backend security tests.** Access rules are the only thing between one user and
   another user's data, so they get tests like any other code. Follow
   [references/backend-security.md](references/backend-security.md) for
   `stack.backend` (`firebase`: rules unit tests on the emulator; `supabase`: RLS
   policy tests with pgTAP on the local stack; `custom`: API auth and authorisation
   tests). Test both the allowed and the denied case for every collection or table.
7. **Never test against production.** Unit and widget tests use fakes; integration
   and security tests use the local emulator or local stack (or a dev environment
   from `environments`); E2E runs against dev or staging builds. Make the test
   setup fail fast if it detects a production project ID, URL or key. A test run
   that writes to production can corrupt real users' data.
8. **E2E flows with Maestro** (or the stack's native option). Follow
   [references/e2e.md](references/e2e.md): install and verify the CLI, write one
   flow per critical flow under `e2e/` starting from
   [templates/maestro-flow.yaml](templates/maestro-flow.yaml), give the UI stable
   test IDs, and run each flow on an iOS simulator and an Android emulator or device.
9. **Coverage.** Run the tests with coverage and wire the targets the user chose.
   If `scaffold-project` added a coverage-gate script (`scripts/check-coverage.sh`),
   call it per module with that module's threshold; otherwise the stack reference
   shows how to enforce the threshold. Measure the logic module separately so the
   app's lower number can't hide a gap in the rules.
10. **Flaky-test rule.** A test that fails sometimes without a code change is
    quarantined, not retried blindly: open an issue (label `flaky-test`, with the
    failure output and the seed), mark the test skipped with the issue link in the
    skip reason, and fix or delete it within an agreed time. Automatic retries hide
    real race conditions that users will hit. If `workflow.issue_tracker` is `none`,
    log it in `status.md` instead.
11. **Run everything once from a clean checkout** (fresh dependency install, then
    every test command in `docs/testing.md`) and fix until green.
12. **Commit locally** in logical steps on a branch. Don't push; the user's
    git workflow (from `git-strategy`) decides how it reaches the main branch.

## Confirm before

- Creating issues for flaky tests (they are visible to collaborators).
- Adding a paid testing service (device clouds, hosted E2E). The defaults here
  are free and local; a paid service needs an ADR.
- Any test configuration that would point at a shared or production backend.
- Pushing the branch.

## Done when

- `docs/testing.md` exists with levels, tools, versions with check dates,
  commands and coverage targets, and every command in it passes from a clean checkout.
- The logic module has test-first unit tests and at least 2 property-based tests,
  and meets its coverage target.
- There is at least one widget/component test and one integration test.
- Backend security tests cover the allowed and denied case for every collection
  or table that holds user data, and pass on the emulator or local stack.
- Each agreed critical flow has a Maestro (or native) E2E flow that passed once
  on iOS and once on Android.
- No test reads a production project ID, URL or credential.

## Record

- `profile.yaml`: `phases.quality: in-progress` (`ci-pipeline` sets `done`).
- ADR (via `decision-record`): the coverage targets per module, the E2E tool and
  where E2E runs.
- `status.md`: test commands, coverage numbers today, the E2E flows, any
  quarantined tests with issue links, "Next: ci-pipeline".

## Next

`ci-pipeline` (runs these tests on every PR), then `release-flow`.
