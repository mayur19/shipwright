# Backend and admin jobs

Every template contains three backend jobs. Keep the one for `stack.backend`,
delete the other two, and remove them from `ci-ok`'s `needs`.

| `stack.backend` | Job | What it runs | Needs |
|---|---|---|---|
| `firebase` | `firebase-rules` | rules tests on the Firestore emulator with a `demo-` project | Node, Java, `firebase-tools` via `npx` |
| `supabase` | `supabase-db` | `supabase db start` then `supabase test db` (pgTAP, RLS tests) | Supabase CLI (`supabase/setup-cli`), Docker (preinstalled on Ubuntu runners) |
| `custom` | `server` | the server's lint, typecheck and tests against a local DB | the server's language toolchain |

## Firebase

- Tests live where `testing-strategy` put them (template default `firebase/tests/`).
- Functions in TypeScript: add `npm ci && npm run build && npm test` in the
  `functions/` folder as a step, or a separate job with its own filter.
- Add `storage` (and `auth` if rules read custom claims through the Auth
  emulator) to `--only` when those rules have tests.
- Never deploy from PR CI. Deploys belong to the release process, after review.

## Supabase

- `supabase db start` runs only the Postgres container, which is all `supabase test db`
  needs; use `supabase start` if tests need Auth, Storage or Edge Functions.
- Pin the CLI `version` once the project settles (the action reads it from the
  root lockfile if the `supabase` npm package is listed there).
- Migrations are applied to the local DB on start, so a broken migration fails CI.
- Edge Functions: add a step with Deno's test runner if the project has function tests.

## Custom server

- The template shows Node/TypeScript. For other languages swap the setup action
  (`actions/setup-python`, `actions/setup-go`, `actions/setup-java`...) and commands.
- Database: use a `services:` container (e.g. `postgres`) in the job for integration
  tests, with a throwaway password set in the workflow, not a secret.
- Contract: if the app and server share an API schema (OpenAPI, GraphQL), add a step
  that fails when the generated client is out of date.

## Admin (Next.js)

- Runs lint, `tsc --noEmit`, tests (if any) and `next build` (via `npm run build`).
  A build catches server/client component mistakes that lint and types miss.
- The build may need public env vars; give it placeholder values in the job
  `env:`. Real keys stay in the hosting platform, never in CI.
- Delete the job when `stack.admin` is `none`.
