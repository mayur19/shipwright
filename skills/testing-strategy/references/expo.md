# Testing a React Native + Expo app

Check every package on npm (latest version, last publish, weekly downloads) before
adding it, follow the current Expo "Unit testing" guide for the setup, and record
versions and the date in `docs/testing.md`.

## The pyramid for Expo

| Level | What it covers | Tool | Lives in |
|---|---|---|---|
| Unit | logic module rules, hooks without UI, reducers/stores, mappers | Jest | `src/**/__tests__/` or `*.test.ts` |
| Property | invariants of the domain | `fast-check` | next to the unit tests |
| Component | one screen or component with fake data | Jest + `jest-expo` preset + React Native Testing Library | `*.test.tsx` |
| Integration | data layer against the local emulator / local stack | Jest (node environment) | `tests/integration/` |
| E2E | 2–5 critical flows on a dev or preview build | Maestro (see [e2e.md](e2e.md)) | `e2e/` |

## Setup

```bash
npx expo install jest-expo jest @types/jest -- --save-dev
npm install --save-dev @testing-library/react-native fast-check
```

Then set `"preset": "jest-expo"` in the Jest config and add a `"test": "jest"`
script, as the Expo guide shows. If the guide's install command differs from the
one above for the current SDK, use the guide's.

- **Property-based:** `fast-check`: `fc.assert(fc.property(fc.integer(), (n) => ...))`.
  On failure it prints the seed and path; pass `{ seed, path }` as the second
  argument of `fc.assert` to replay it.
- **Mocks:** mock at the boundary (the repository or API client module) with
  `jest.mock`. Don't mock React Native internals beyond what `jest-expo` already does.

## Deterministic tests

- `jest.useFakeTimers()` plus `jest.setSystemTime(new Date('2026-01-01'))` for
  anything time-based; restore with `jest.useRealTimers()` in `afterEach`.
- Inject a random function (`() => number`) into logic instead of calling
  `Math.random()`; tests pass a seeded generator.
- Await UI updates with Testing Library's `findBy*` / `waitFor`, never fixed sleeps.

## Commands

```bash
npx jest                       # all unit + component tests
npx jest --coverage            # writes coverage/lcov.info
npx tsc --noEmit               # type check (CI runs it too)
```

Set per-folder thresholds with Jest's `coverageThreshold` (a global value plus a
path key for the logic module), so the logic module's higher bar is enforced on
its own. Jest fails the run when a threshold is missed.

## Component test checklist

- Render inside the same providers the app uses (i18n, theme, query client,
  navigation container) via a shared `renderWithProviders` helper.
- Query by role, label or `testID`, not by translated text.
- Cover loading, empty, error and content states.

## Integration tests

- Run the data layer (repositories) against the Firebase emulator or local
  Supabase stack in a Node test environment. See [backend-security.md](backend-security.md).
- Read endpoints from the dev environment config; fail fast if a prod URL or
  project ID is loaded.
