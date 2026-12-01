# Backend security tests

The client app is public: anyone can call the backend directly with their own
token. Access rules (Firestore Security Rules, Supabase Row Level Security, API
authorisation) are the only thing stopping one user from reading or changing
another user's data. Test them like code: for every collection or table with user
data, test at least **owner allowed**, **other user denied** and **signed-out
denied**, plus every field-level rule (e.g. "a user can't change their own `role`").

All of this runs against a local emulator or local stack. Never against a shared
or production project.

## `stack.backend: firebase`: rules unit tests on the emulator

- Library: `@firebase/rules-unit-testing` (npm), plus the `firebase` JS SDK and the
  Firebase CLI (`firebase-tools`) for the emulator. The emulator needs a Java
  runtime; check the Emulator Suite install page for the minimum version.
- Use a project ID starting with `demo-` (e.g. `demo-test`). Firebase treats
  `demo-` projects as emulator-only, so a mistake can't touch real resources or billing.
- Key API: `initializeTestEnvironment({ projectId, firestore: { rules } })`,
  `testEnv.authenticatedContext(uid, claims)`, `testEnv.unauthenticatedContext()`,
  `testEnv.withSecurityRulesDisabled(fn)` to seed data, `assertSucceeds`,
  `assertFails`, and `testEnv.clearFirestore()` between tests (the emulator keeps
  data for the whole session).
- Start from [../templates/firestore-rules.test.mjs](../templates/firestore-rules.test.mjs)
  (Node's built-in test runner, no extra framework). Put it in a small Node
  package next to `firestore.rules` (e.g. `firebase/tests/`) with `firebase` and
  `@firebase/rules-unit-testing` as dev dependencies.
- Run:

  ```bash
  npx firebase-tools emulators:exec --only firestore --project demo-test "node --test"
  ```

  Add `storage` to `--only` and test Storage rules the same way if the app stores
  files. Test Cloud Functions with the Functions emulator or the official
  `firebase-functions-test` package (check its docs for the current API).

## `stack.backend: supabase`: RLS policy tests with pgTAP

- Tests are SQL files under `supabase/tests/` (e.g. `supabase/tests/database/`),
  run by the Supabase CLI with pgTAP against the local stack:

  ```bash
  supabase db start        # or: supabase start
  supabase test db
  ```

  `supabase test new <name>` creates a new test file.
- Each file: `begin;` → `select plan(n);` → assertions → `select * from finish();` → `rollback;`
  so nothing persists between runs.
- Use the community test helpers (`basejump-supabase_test_helpers`, installed via
  `dbdev` in a `000-setup-tests-hooks.sql` file that runs first) to create users and
  switch identity: `tests.create_supabase_user`, `tests.authenticate_as`,
  `tests.authenticate_as_service_role`, `tests.clear_authentication`,
  `tests.rls_enabled`. Follow the Supabase "Advanced pgTAP testing" guide for the
  exact setup file; the helper version is pinned there.
- Start from [../templates/rls-policies.test.sql](../templates/rls-policies.test.sql).
- Assert denied writes with `throws_ok(..., '42501', ...)` (insufficient privilege)
  and denied reads with `is_empty(...)`. A denied `select` under RLS returns zero
  rows, not an error.
- Also assert `tests.rls_enabled('public')`: a table created without RLS is open to
  every client holding the public key.
- Edge Functions: test their handlers with Deno's test runner against the local stack.

## `stack.backend: custom`: API auth and authorisation tests

Use the server's own test framework (e.g. Vitest or Jest with Supertest for Node,
pytest with the framework's test client for Python, Go's `httptest`). For every
endpoint that touches user data, assert:

| Case | Expected |
|---|---|
| no token | 401 |
| expired or malformed token | 401 |
| valid token, other user's resource | 403 or 404 (pick one and be consistent) |
| valid token, own resource | 2xx |
| valid token, admin-only endpoint, normal user | 403 |
| body tries to set server-owned fields (`role`, `ownerId`, `price`) | ignored or 400 |

Run against a local database (Docker or the framework's test database) seeded per
test. Generate test tokens with the same signing setup as dev, with a test-only key.

## Fail fast on production

Every security-test setup checks its target before running: the project ID starts
with `demo-`, the database host is `localhost` / `127.0.0.1`, or the URL matches the
dev environment. Otherwise it exits with an error.
