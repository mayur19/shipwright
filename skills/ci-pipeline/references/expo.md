# CI for React Native + Expo

Template: [../templates/ci-expo.yml](../templates/ci-expo.yml).

## What runs

| Step | Command | Fails on |
|---|---|---|
| Install | `npm ci` (or `pnpm install --frozen-lockfile` / `yarn install --immutable`) | lockfile drift |
| Typecheck | `npx tsc --noEmit` | any type error |
| Lint | `npm run lint` (ESLint; `npx expo lint` sets it up) | lint errors |
| Health | `npx expo-doctor` | dependency versions incompatible with the SDK |
| Test | `npx jest --ci --coverage` | failing test or `coverageThreshold` miss |

All on `ubuntu-latest`. No native build on PRs: JS/TS changes are covered by the
checks above, and native builds happen in `release-build` (EAS Build or local).
Don't run `eas build` on every PR; it consumes build credits or macOS minutes.

## Fit to the repo

- **Node version:** keep a `.nvmrc` (or `.node-version`) in the app folder and point
  `node-version-file` at it, so local and CI use the same Node.
- **Package manager:** match the lockfile. For pnpm, add `pnpm/action-setup` (or
  the newer `pnpm/setup`, see its README for which pnpm versions each supports)
  before `actions/setup-node` and set `cache: pnpm`.
- **Root layout:** if the Expo app is at the repo root, drop `working-directory`
  and set the `mobile` filter to `src/**`, `app/**`, `assets/**`, `package*.json`,
  `app.json`, `app.config.*`, `eas.json`.
- **Shared code with the admin:** if a `packages/` folder is shared, include it in
  both the `mobile` and `admin` filters.
- **EAS secrets:** PR CI needs none. `EXPO_TOKEN` belongs only to release workflows.
