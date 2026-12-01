# Config source: Supabase `app_config` table

## Schema

Apply [../templates/app_config.sql](../templates/app_config.sql) as a migration
(`supabase migration new app_config`, paste, then `supabase db push` to the linked
project once the user confirms). It creates:

- `public.app_config(key text primary key, value jsonb, description, owner, updated_at, updated_by)`
- Row Level Security **on**, with a read-only `select` policy for `anon` and
  `authenticated`. No insert/update/delete policies, so only the service role
  (server code, admin dashboard, SQL editor) can write. **Without RLS this table
  would be writable by anyone with the anon key.**
- `public.app_config_audit` filled by a trigger on every change (old value, new value, who, when).

Don't store secrets here. Every client can read every row.

## Client fetch

- `select key, value from app_config` once at startup (in the background),
  cache the result locally with a fetched-at time, and use cached → compiled
  defaults when offline.
- Minimum refresh interval (for example 15–60 minutes) plus a refresh on resume.
- For live kill switches, optionally subscribe to Realtime changes on the
  table (Realtime must be enabled for the table; check the Supabase docs).

## Percentage rollouts

Store `{"percent": 20}` style values and bucket on the client with the
deterministic hash from flag-design. If an Edge Function or Postgres function
enforces the flag server-side, implement the same hash there and share test vectors.

## Admin dashboard

The Next.js admin writes with the service role key **on the server only** (server
actions / route handlers), validates the value against the flag's type, and sets
`updated_by`. The audit trigger records the rest.

## Per environment

Each Supabase project (dev/staging/prod) has its own table. Seed defaults with a
seed file or migration that inserts every key, so a fresh environment is never empty.
