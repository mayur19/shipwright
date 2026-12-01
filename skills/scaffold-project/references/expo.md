# Expo (React Native) scaffold

Check the current Expo SDK version and its supported Node version on the official
docs first, and record both with the date. Expo SDK upgrades are regular; staying
within the supported range avoids most build failures.

## 1. Create

```bash
# repo-root layout (into the current, empty folder)
npx create-expo-app@latest . --template default

# monorepo layout
npx create-expo-app@latest app --template default
```

The `default` template includes TypeScript and Expo Router (file-based navigation).
Use it. `blank-typescript` is the fallback if the user wants to choose navigation
themselves. Use one package manager (npm, pnpm, yarn or bun) and commit its lockfile.
Write the Node major you develop on to `.nvmrc` in the app folder
(`node --version | sed 's/^v//; s/\..*//' > app/.nvmrc`); CI reads it.

Install native-aware packages with `npx expo install <pkg>` rather than plain
`npm install`; it picks versions that match the SDK.

## 2. Pure core module

Two options; recommend (a) for a single app and (b) for a monorepo with a server:

- (a) `src/domain/`: a folder that must not import `react`, `react-native`,
  `expo*` or the backend SDK. Enforce with ESLint `no-restricted-imports` scoped to
  that folder (an `overrides` / flat-config `files` entry).
- (b) a workspace package (`packages/<name>-core`) with its own `package.json`
  that has **no** React dependency, built and tested on its own.

Either way, put rules, calculations and validation there, with the highest
coverage gate (Jest `coverageThreshold` scoped to that path, or
`scripts/check-coverage.sh` on its LCOV output).

## 3. Layout

```
app/                      # Expo Router routes only: thin screens that compose features
src/
  core/                   # config, api client, theme, i18n setup, error mapping
  features/<feature>/{ui,state,domain,data}/
  domain/                 # pure core (option a)
  i18n/                   # locale JSON files
```

Keep route files thin. Expo Router treats every file under `app/` as a route,
so put components elsewhere.

## 4. Strict analysis

- `tsconfig.json`: keep `"strict": true` (the default template sets it) and add
  `"noUncheckedIndexedAccess": true` and `"noImplicitOverride": true`.
- ESLint: `npx expo lint` sets up Expo's ESLint config. Add rules banning
  explicit `any` (`@typescript-eslint/no-explicit-any`) and the import restriction above.
- Typecheck in CI with `npx tsc --noEmit`; Metro does not typecheck.

## 5. Immutable models and typed errors

- Models: TypeScript `type`s with `readonly` fields (`Readonly<T>`,
  `ReadonlyArray<T>`); update with spread (`{ ...item, done: true }`), never mutate.
- Validate external data (API responses, deep links, storage) with a schema
  library such as `zod` at the data-layer boundary, and derive types from schemas.
- Typed errors: return a discriminated union
  `type Result<T, E> = { ok: true; value: T } | { ok: false; error: E }` (hand-written
  or a small library). Only the UI layer turns errors into messages.

## 6. State management

Recommend **TanStack Query** for server state plus **Zustand** for small client
state, unless the team already uses something else (Redux Toolkit is the common
alternative). Record it in the ADR.

## 7. Localization

- `npx expo install expo-localization` for the device locale, plus an i18n library
  (e.g. `i18next` + `react-i18next`, or `lingui`). Check the Expo localization guide
  for the currently recommended setup.
- Locale files in `src/i18n/<lang>.json`, source language is the template.
- Localize the app name per language through the app config, as the Expo
  localization guide describes.
- Add a lint rule or review check against string literals in JSX
  (e.g. an i18n ESLint plugin), so hardcoded text is caught in review.

## 8. Tests

Follow the Expo "Unit testing with Jest" guide (`jest-expo` preset). Run with
coverage and `--coverageReporters=lcov` so the coverage script can read it.

## 9. Commands for README / AGENTS.md

```bash
npm install                 # or pnpm/yarn/bun; one only
npx expo start              # environments adds APP_VARIANT
npx expo lint
npx tsc --noEmit
npx jest --coverage
```

## .gitignore additions

The generated `.gitignore` covers `node_modules/`, `.expo/` and native folders.
Append the shared secrets block. If you use Continuous Native Generation (no
committed `ios/` and `android/`), keep those folders ignored.
