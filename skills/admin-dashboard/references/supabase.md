# Admin console on Supabase

Follow the official guide "Setting up Server-Side Auth for Next.js"
(supabase.com/docs/guides/auth/server-side/nextjs) for the current client code.
It changes between releases, so check it at run time.

## Auth: `@supabase/ssr` + an `admin` role in `app_metadata`

- Install `@supabase/supabase-js` and `@supabase/ssr`. Create a browser client
  (`createBrowserClient`) for the login page and a server client
  (`createServerClient`) that reads and writes auth cookies.
- The request proxy file refreshes the session cookie. It is `middleware.ts`
  in older Next.js and `proxy.ts` in newer releases. Use the one that matches
  the installed version, because the wrong filename silently never runs.
- **Authorise with verified claims only.** In `requireAdmin()`, call
  `supabase.auth.getClaims()` (verifies the JWT) or `supabase.auth.getUser()`
  (asks the Auth server). **Never trust `getSession()` in server code.** Its
  user object comes from a cookie the client controls.
- Store the role in **`app_metadata`** (only the service role can change it),
  never `user_metadata` (the user can edit it). Check
  `claims.app_metadata?.role === "admin"`.
- Turn on MFA for admin accounts and check the assurance level (`aal2`) in
  `requireAdmin()` if the user agreed to enforce it.

## Database access: RLS first, service role rarely

- Prefer the **user's own session** plus RLS policies that let admins through:

  ```sql
  create policy "admins can read profiles" on public.profiles
    for select to authenticated
    using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');
  ```

  Then even a bug in an action can't exceed what the policy allows.
- Use the **service role key** only for operations RLS can't express (e.g.
  `auth.admin` user management). Keep it in `server/backend.ts`
  (`import "server-only"`), read it from a server-only env var, and never prefix
  it `NEXT_PUBLIC_`. It bypasses RLS completely.
- Generate types with `supabase gen types typescript` (check `supabase gen
  types --help`) and share them with the app.

## Audit log in Postgres

[../templates/audit-log.sql](../templates/audit-log.sql) creates
`admin_audit` with RLS enabled, no client policies, and revokes
`update`/`delete` from the API roles. Insert it from the same server action,
ideally inside a Postgres function (`rpc`) that does the change and the audit
insert in one transaction. Put it in a migration under `supabase/migrations/`.

## Granting the first admin

[../templates/grant-admin-supabase.sql](../templates/grant-admin-supabase.sql)
sets `role: admin` in `raw_app_meta_data` for one email. The user runs it in
the SQL editor of each project (staging, then prod) themselves. The admin signs
out and in again to get a token with the new claim.

## Hosting

- Vercel or any Node host that runs Next.js. Check current plans, limits and
  commercial-use terms on the official pricing page. Some free tiers forbid
  commercial use.
- One project/deployment per environment, each with its own `NEXT_PUBLIC_SUPABASE_URL`,
  publishable (anon) key and server-only service key, pointing at the matching
  Supabase project.
- Restrict the Supabase Auth redirect URLs to the console's exact domains.
