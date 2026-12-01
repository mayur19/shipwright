---
name: admin-dashboard
description: Builds a secure Next.js (App Router, TypeScript) admin console for a mobile app, with server-side admin auth (Firebase custom claims, Supabase app_metadata roles with RLS, or custom RBAC), validated server actions, an append-only audit log, security headers, rate limiting and separate staging and prod deployments. Starts with user lookup and support actions, a remote config and feature flag editor, content or catalog CRUD, and a KPI page. Use when the user asks for an "admin panel", "admin dashboard", "back office", "internal tool", "CMS for my app", "support console", "manage users", "edit feature flags without a release", or at the admin phase.
license: MIT
metadata:
  version: "0.1.0"
  phase: admin
---

# Admin dashboard

The admin console is the most powerful client your backend has. It can read every
user and change live config. That makes it the easiest way to leak data or break
production. This skill builds a small Next.js console where every page and every
write is checked on the server, every change is logged, and no backend credential
ever reaches a browser.

## Reads / writes

- Reads: `profile.yaml` (`stack.*`, `environments`, `product.*`, `ids.repo`),
  `.product/stack.md`, `.product/workflow.md`, `.product/validation.md` (what the
  team needs to manage), existing feature-flag or remote-config setup from the
  `feature-flags` skill.
- Writes: an `admin/` app in the user's repo (or the folder the user picks),
  `.product/runbooks/admin-access.md`, an ADR via `decision-record`.
- Owns keys: `phases.admin`; may add `web-admin` to `product.platforms`.

## Before you start

- If `.product/profile.yaml` is missing, tell the user to run the `start` skill.
- If `stack.admin` is `none`, explain in two lines what an admin console would
  give them (support lookups, live-ops changes without a release, content editing
  by non-engineers) and that the backend's own console is fine until a
  non-engineer needs access. Ask whether to skip. On the user's say-so, set
  `phases.admin: skipped` and stop. If they want one now, route to
  `stack-advisor` to change `stack.admin` (that skill owns the key).
- If `stack.admin` is `null`, route to `stack-advisor`.
- `stack.backend` and `environments` must be set. The console needs a staging
  backend to point at before it touches prod. If `environments` has no
  non-prod entry, say so and recommend running `environments` first.
- Check the current Next.js, Node.js LTS and zod versions on their official
  sites and record them with the date.

## Ask the user

Ask in one message:

1. **Who gets access?** Just you, or support and content people too? Recommended:
   start with one role, `admin`, and add `support` (read plus safe actions)
   only when someone else joins. Each extra role is more code to get wrong.
2. **Which modules first?** Recommended order: users lookup + support actions,
   remote config / flags, content or catalog CRUD, KPI page. Drop any the
   product doesn't need (a utility app may have no catalog).
3. **Where does it live?** Recommended: an `admin/` folder in the same repo as
   the app, so shared types and validation schemas stay in one place. A separate
   repo makes sense only if different people own it.
4. **Hosting:** Recommended: Firebase App Hosting for `firebase`; Vercel or
   any Node host for `supabase` and `custom`. Check the current free tier and
   commercial-use terms on the official pricing page and tell the user the date
   checked. Ask before choosing a paid plan.
5. **Sign-in method for admins:** Recommended: Google or email sign-in through
   the existing backend auth, with MFA turned on for admin accounts if the
   provider supports it. Admins are your highest-value accounts to attack.

## Steps

1. **Scaffold** in the chosen folder. Check `npx create-next-app@latest --help`
   first, then run (pnpm shown; match the repo's package manager):

   ```bash
   pnpm create next-app admin --ts --app --eslint --tailwind --src-dir --import-alias "@/*" --use-pnpm
   ```

   Use `--no-tailwind` if the user doesn't want Tailwind. If the CLI still
   prompts, answer to match these flags. Then pin the toolchain so CI runs what
   your laptop runs (the `ci-pipeline` admin job reads both):
   `node --version | sed 's/^v//; s/\..*//' > admin/.nvmrc` (the Node major, or
   the major your host deploys on) and, in `admin/`,
   `pnpm pkg set packageManager="pnpm@$(pnpm --version)"`. Commit
   `admin/pnpm-lock.yaml`. Then install
   `zod` and `server-only`. `server-only` makes the build fail if a server
   module is imported into client code, which is the cheapest guard against
   leaking credentials.
2. **Lay out the code** so the trust boundary is visible:

   ```
   admin/src/
     app/(auth)/login/        # public: sign-in page only
     app/(admin)/...          # every page here calls requireAdmin() first
     server/auth.ts           # import "server-only"; requireAdmin(), getSession()
     server/backend.ts        # import "server-only"; admin SDK / service client
     server/audit.ts          # import "server-only"; writeAudit()
     server/actions/*.ts      # "use server"; one file per module
     lib/schemas/*.ts         # zod schemas shared by forms and actions
   ```

3. **Server-side auth and the admin role.** Follow the backend file:
   [references/firebase.md](references/firebase.md),
   [references/supabase.md](references/supabase.md) or
   [references/custom.md](references/custom.md). Whatever the backend:
   - `requireAdmin()` runs on the server in **every** admin page, layout, server
     action and route handler. It verifies the session with the backend (not
     just by decoding a cookie) and checks the role. Hiding a button in the UI
     is not access control.
   - The request proxy (called `middleware` in older Next.js and `proxy` in
     newer releases; check the docs for the installed version) may redirect
     signed-out users for convenience, but never rely on it alone. Server
     actions can be called directly, without going through your pages.
   - Never read the role from anything the client can edit (local storage, a
     form field, a query string, an unverified JWT).
4. **Writes go through validated server actions.** Copy
   [templates/admin-action.ts](templates/admin-action.ts) as the pattern for
   every write: `requireAdmin()` → `schema.safeParse(input)` → read the current
   value → write → `writeAudit({ before, after })` → `revalidatePath`. Reject
   invalid input with a clear message. Return `{ ok, error }`; don't throw raw
   backend errors to the browser (they leak internals).
5. **Append-only audit log.** Every write records who (uid + email), what
   (action + target id), before, after, when (server timestamp) and a request id.
   Clients can never write, update or delete it. Use the rules or SQL in the backend
   reference. Without it, you can't answer "who changed the price?" or
   "who refunded this user?".
6. **Keep credentials out of the bundle.**
   - Only `NEXT_PUBLIC_*` variables reach the browser. Never put a service-role
     key, an admin SDK private key or an API secret in one.
   - Server secrets go in the host's secret manager per environment, never in
     git. Add `.env*` (except `.env.example`) to `.gitignore` before the first
     commit.
   - After `next build`, run
     [scripts/check-client-bundle.sh](scripts/check-client-bundle.sh) `admin`.
     It fails if a secret-looking string shows up in client chunks.
7. **Security headers, CSP and rate limits.** Apply
   [references/security.md](references/security.md): copy
   [templates/security-headers.ts](templates/security-headers.ts) into
   `next.config.ts` `headers()`, add rate limits on sign-in and on every
   write action, and set `X-Robots-Tag: noindex` so the console never shows
   up in search.
8. **Build the start modules** from [references/modules.md](references/modules.md),
   in the order the user picked. Each module ships with its zod schemas, its
   server actions, and a test that a non-admin gets rejected.
9. **Environments.** Create one deployment per backend environment (at least
   staging and prod), each with its own env vars pointing only at the matching
   backend project. Show the environment name in a coloured banner on every
   page (for example, amber for STAGING and red for PROD), so nobody edits prod
   thinking it's staging. Deploy steps are in the backend reference.
10. **First admin.** Write the grant script for the backend
    ([templates/grant-admin-firebase.ts](templates/grant-admin-firebase.ts) or
    [templates/grant-admin-supabase.sql](templates/grant-admin-supabase.sql)).
    **The user runs it themselves**, with their own credentials, once per
    environment. The agent never holds prod admin credentials. Document how
    to grant and revoke access in `.product/runbooks/admin-access.md` from
    [templates/admin-access-runbook.md](templates/admin-access-runbook.md).
11. **Tests and CI.** Add tests for `requireAdmin()` (no session, a valid
    non-admin, an admin, a revoked session) and for each action's schema. Add
    `typecheck`, `lint`, `test` and `build` scripts, and ask the `ci-pipeline`
    skill (or edit its workflow) to run them for changes under `admin/`.
12. **Smoke test on staging** after the user approves the deploy: sign in as
    a non-admin (expect a rejection), sign in as an admin, make one change in each
    module, and confirm one audit entry per change with the correct before and after.

## Confirm before

- Each deploy to staging, and separately each deploy to prod.
- Creating a hosting project or backend, connecting a GitHub repo to a host,
  or turning on a paid plan or billing.
- Setting or rotating production secrets (the user enters values; never paste
  them into chat).
- Running anything against the prod backend, including the grant-admin
  script (the user runs it).
- Pushing the new `admin/` code to the remote.

## Done when

- `pnpm build` (or the repo's equivalent) passes, and `check-client-bundle.sh` passes.
- Tests prove a signed-out user and a signed-in non-admin get rejected by pages
  **and** by every server action.
- Staging is deployed, and the smoke test shows audit entries with before and after values.
- Response headers on staging include the CSP, `X-Frame-Options` (or CSP
  `frame-ancestors`), `Strict-Transport-Security` and `X-Robots-Tag: noindex`.
- Prod is deployed (if the user approved), and the first admin was granted by the user.
- `.product/runbooks/admin-access.md` explains grant, revoke and emergency lockout.

## Record

- `profile.yaml`: `phases.admin: done` (or `skipped`); add `web-admin` to
  `product.platforms` if missing.
- `status.md`: modules shipped, the staging and prod URLs, the hosting choice and
  the date its pricing was checked, open items (e.g. MFA not yet enforced).
- ADR via `decision-record`: hosting provider, role model and audit-log storage.

## Next

`launch-and-growth` (phase `grow`). The admin console is where entitlement
lookups (`monetization`) and data-deletion requests (`compliance`) get handled;
add those modules if those skills ran before this one.
