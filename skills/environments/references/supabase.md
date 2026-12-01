# Supabase: one project per environment

## Create projects (confirm each with the user)

Create `<slug>-dev`, `<slug>-prod` (and `<slug>-staging`) in the Supabase
dashboard, or with the CLI if the user prefers (`supabase projects --help`).
Choose the region closest to most users, the same for every environment so
performance testing in staging means something. Each project has its own
database, auth users, storage and keys.

Don't run production on a free-tier project if free projects can be paused for
inactivity. Check the current policy on the official pricing page and record the date.

## Local workflow

```bash
supabase init                      # creates supabase/config.toml (commit it)
supabase start                     # local stack in Docker for development
supabase link --project-ref <dev-ref>
supabase migration new <name>      # schema changes are migrations in git
supabase db push                   # apply migrations to the linked project
```

Link to dev by default. Pushing migrations to staging or prod is a deploy:
re-link (or pass the project ref) deliberately and confirm first. Check
`supabase --help` for current commands; CI-driven migrations are set up by
`ci-pipeline`.

## Public vs secret

| Value | Where it can live |
|---|---|
| Project URL | app config, may be committed |
| Publishable key (`sb_publishable_...`) or legacy `anon` key | app config, may be committed: safe only because RLS restricts it |
| Secret key (`sb_secret_...`) or legacy `service_role` key | server/Edge Functions secrets and CI secrets only; **never** in the app or git |
| Database password / connection string | password manager and CI secrets only |
| Edge Function secrets | `supabase secrets set` per project |

Check the Supabase API keys docs for the current key types.

## Row Level Security

Enable RLS on **every** table in an exposed schema, with explicit policies.
A table without RLS is readable and writable by anyone holding the publishable
key, which is everyone who downloads the app. Test policies with SQL tests or
the client SDK in dev before pushing.

## Access

Developers get dev (and staging) access; prod is owners only. Agents never get
the prod secret key or database password.
