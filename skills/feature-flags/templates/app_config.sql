-- app_config: remote config / feature flags for Supabase.
-- Clients (anon, authenticated) can read. Only the service role writes
-- (server code, admin dashboard, SQL editor). Never store secrets here.

create table if not exists public.app_config (
  key         text primary key check (key ~ '^[a-z][a-z0-9_]*$'),
  value       jsonb not null,
  description text not null default '',
  owner       text not null default '',
  updated_at  timestamptz not null default now(),
  updated_by  text not null default ''
);

create table if not exists public.app_config_audit (
  id         bigint generated always as identity primary key,
  key        text not null,
  old_value  jsonb,
  new_value  jsonb,
  changed_by text not null,
  changed_at timestamptz not null default now()
);

alter table public.app_config enable row level security;
alter table public.app_config_audit enable row level security;

-- Read-only access for app clients. No write policies exist, so RLS denies
-- insert/update/delete for anon and authenticated.
drop policy if exists "app_config is readable by clients" on public.app_config;
create policy "app_config is readable by clients"
  on public.app_config
  for select
  to anon, authenticated
  using (true);

-- Belt and braces: remove write privileges from client roles.
revoke insert, update, delete on public.app_config from anon, authenticated;
revoke all on public.app_config_audit from anon, authenticated;

create or replace function public.app_config_track_change()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if tg_op = 'DELETE' then
    insert into public.app_config_audit (key, old_value, new_value, changed_by)
    values (old.key, old.value, null, current_user);
    return old;
  end if;

  new.updated_at := now();
  insert into public.app_config_audit (key, old_value, new_value, changed_by)
  values (
    new.key,
    case when tg_op = 'UPDATE' then old.value else null end,
    new.value,
    coalesce(nullif(new.updated_by, ''), current_user)
  );
  return new;
end;
$$;

drop trigger if exists app_config_audit_trigger on public.app_config;
create trigger app_config_audit_trigger
  before insert or update or delete on public.app_config
  for each row execute function public.app_config_track_change();

-- Seed the permanent keys with the same values as the compiled defaults.
insert into public.app_config (key, value, description, owner) values
  ('ios_min_supported_build',     '0',  'Force update below this iOS build',          'release owner'),
  ('ios_latest_build',            '0',  'Soft update prompt below this iOS build',    'release owner'),
  ('android_min_supported_build', '0',  'Force update below this Android versionCode', 'release owner'),
  ('android_latest_build',        '0',  'Soft update prompt below this versionCode',  'release owner'),
  ('live_ops_promos',             '[]', 'Scheduled promos and banners (JSON array)',  'growth owner')
on conflict (key) do nothing;
