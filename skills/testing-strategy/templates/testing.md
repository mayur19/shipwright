# Testing

How this repo is tested, and the rules every change follows. Keep it current: if a
command here stops working, fixing this file is part of the change.

- Last reviewed: YYYY-MM-DD · Stack: <mobile> + <backend>

## The pyramid

| Level | Covers | Tool (version, date checked) | Location | Command |
|---|---|---|---|---|
| Unit | business rules, use cases, state holders | | | |
| Property | invariants listed below | | | |
| Widget / component | one screen with fakes | | | |
| Integration | app or data layer against local backend | | | |
| Backend security | rules / RLS / API auth | | | |
| E2E | critical flows below | Maestro | `e2e/flows/` | `maestro test e2e/flows/` |

## Rules

1. **Business logic is test-first.** Write the failing test, watch it fail, then
   implement. Every bug fix starts with a test that reproduces the bug.
2. **Deterministic.** Clock, randomness and IDs are injected. Random sources are
   seeded and the seed is printed on failure. No sleeps in tests.
3. **Never against production.** Fakes for unit/widget tests, local emulator or
   local stack for integration and security tests, dev/staging builds for E2E.
4. **Security rules are code.** Every collection/table with user data has owner
   allowed, other user denied and signed-out denied tests.
5. **Flaky tests are quarantined, not retried.** Open an issue labelled
   `flaky-test` with the output and seed, skip the test with the issue link in the
   reason, and fix or delete it within <N> days.

## Invariants (property-based tests)

| Invariant | Test file |
|---|---|
| | |

## Critical flows (E2E)

| Flow | File | Last passed (iOS / Android) |
|---|---|---|
| | | |

## Coverage targets

| Module | Target | Today | Enforced by |
|---|---|---|---|
| Logic module | <e.g. 90%> | | |
| App | <e.g. 60% or "trend only"> | | |

## Quarantined tests

| Test | Issue | Since |
|---|---|---|
| | | |
