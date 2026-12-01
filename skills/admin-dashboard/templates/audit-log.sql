-- Append-only admin audit log for Postgres / Supabase.
-- Put this in a migration (e.g. supabase/migrations/<timestamp>_admin_audit.sql).

create table if not exists public.admin_audit (
  id          bigint generated always as identity primary key,
  at          timestamptz not null default now(),
  actor_id    uuid        not null,
  actor_email text        not null,
  action      text        not null,          -- e.g. 'flag.update', 'user.disable'
  target      text        not null,          -- e.g. 'flags/new_paywall', 'users/<id>'
  before      jsonb,
  after       jsonb,
  reason      text,
  request_id  text
);

create index if not exists admin_audit_target_idx on public.admin_audit (target, at desc);
create index if not exists admin_audit_actor_idx  on public.admin_audit (actor_id, at desc);

-- RLS on with no policies: API clients (anon/authenticated) can neither read nor write.
alter table public.admin_audit enable row level security;

-- Belt and braces: nobody using the API roles may change history.
revoke update, delete, truncate on public.admin_audit from anon, authenticated;

-- Optional: let admins read the log through their own session.
create policy "admins read audit" on public.admin_audit
  for select to authenticated
  using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

-- Inserts come from server code (service role) or from security-definer
-- functions that perform the change and the insert in one transaction.
