# Admin console on a custom backend

With a custom API, the console is a **backend-for-frontend**. The browser talks
only to Next.js, and Next.js talks to your API from the server.

## Auth and roles (RBAC)

- Reuse the API's identity provider (OIDC, your own auth service, or a hosted
  auth product). Use a maintained auth library for Next.js rather than writing
  session handling by hand, and check its current docs.
- Store sessions in `httpOnly`, `secure` cookies. Never keep tokens in local storage.
- Model roles in the API's database: `users`, `roles`, `user_roles`, and a
  permission list per role (`users:read`, `users:refund`, `config:write`...).
  Start with one `admin` role.
- `requireAdmin()` (or `requirePermission("config:write")`) verifies the
  session on the server and loads the roles from the API or a signed token.
- **Enforce again in the API.** The admin endpoints check the caller's role
  themselves, so a bug in the console can't bypass them.

## Calling the API

- Server actions call admin endpoints with the admin's access token (preferred,
  so the API knows the real actor) or with a server-to-server credential kept
  in the host's secret manager.
- Admin endpoints live under a separate path prefix (e.g. `/admin/*`) with
  stricter rate limits and logging.

## Audit log

An append-only table in the API database (same columns as the templates:
`at`, `actor_id`, `actor_email`, `action`, `target`, `before`, `after`,
`request_id`). The database role the API uses gets `INSERT` and `SELECT` only,
no `UPDATE`/`DELETE`. Write the audit row in the same transaction as the change.

## First admin

A one-off script or SQL statement that inserts the `admin` role for one user,
run by the user against each environment. Use the same shape as
[../templates/grant-admin-supabase.sql](../templates/grant-admin-supabase.sql)
adapted to your schema.

## Hosting

Any Node host or container platform. Run one deployment per environment, each
pointing only at the matching API base URL.
