-- supabase/tests/database/notes_rls.test.sql
-- Run against the LOCAL stack only: supabase db start && supabase test db
-- Needs the basejump test helpers installed by a setup file that runs first
-- (000-setup-tests-hooks.sql; see the Supabase "Advanced pgTAP testing" guide).
-- Example table: public.notes (id, user_id uuid references auth.users, body text)
-- with RLS policies "owner can select/insert/update own rows". Replace with your tables.
begin;
select plan(5);

-- Every table in public must have RLS on, or any client with the public key can read it.
select tests.rls_enabled('public');

select tests.create_supabase_user('alice@test.com');
select tests.create_supabase_user('bob@test.com');

-- Seed as service role so RLS doesn't block the setup.
select tests.authenticate_as_service_role();
insert into public.notes (user_id, body)
values (tests.get_supabase_uid('alice@test.com'), 'alice note');

-- Owner allowed.
select tests.authenticate_as('alice@test.com');
select results_eq(
  $$ select count(*)::int from public.notes $$,
  array[1],
  'alice sees her own note'
);

-- Other user denied: RLS hides rows, so a denied read returns zero rows.
select tests.authenticate_as('bob@test.com');
select is_empty(
  $$ select * from public.notes $$,
  'bob cannot read alice''s notes'
);

-- Other user cannot write a row owned by someone else.
select throws_ok(
  $$ insert into public.notes (user_id, body) values (gen_random_uuid(), 'spoof') $$,
  '42501',
  null,
  'bob cannot insert a note for another user'
);

-- Signed out denied.
select tests.clear_authentication();
select is_empty(
  $$ select * from public.notes $$,
  'anonymous users cannot read notes'
);

select * from finish();
rollback;
