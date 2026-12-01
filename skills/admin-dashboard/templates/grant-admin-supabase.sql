-- Grants the admin role to ONE user in ONE Supabase project.
-- The USER runs this in that project's SQL editor (staging first, then prod).
-- app_metadata (raw_app_meta_data) can only be changed with elevated access,
-- unlike user_metadata, which the user can edit, so never put roles there.

update auth.users
set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb) || '{"role": "admin"}'::jsonb
where email = 'admin@example.com';   -- replace

-- Check: exactly one row should show role = admin.
select id, email, raw_app_meta_data ->> 'role' as role
from auth.users
where email = 'admin@example.com';

-- Revoke:
-- update auth.users
-- set raw_app_meta_data = raw_app_meta_data - 'role'
-- where email = 'admin@example.com';

-- The user must sign out and in again (or wait for token refresh) to get the new claim.
