# Flags: <Product>

Every remote-config key lives here. Change this file in the same PR as the code.
Config source: <Firebase Remote Config | Supabase app_config | /config endpoint | vendor>.
How to change prod values: <admin dashboard page | console path>, by <named people>.

`removal` is a date (YYYY-MM-DD) for temporary flags or `permanent`.
`scripts/check_flags.py` reads the table below; keep its columns and order.

| key | type | default | owner | removal | kill_switch | server_enforced | description |
|---|---|---|---|---|---|---|---|
| ios_min_supported_build | int | 0 | <name> | permanent | no | no | Force update below this iOS build |
| ios_latest_build | int | 0 | <name> | permanent | no | no | Soft update prompt below this iOS build |
| android_min_supported_build | int | 0 | <name> | permanent | no | no | Force update below this versionCode |
| android_latest_build | int | 0 | <name> | permanent | no | no | Soft update prompt below this versionCode |
| live_ops_promos | json | [] | <name> | permanent | no | no | Scheduled promos and banners |
| <feature>_enabled | bool | true | <name> | permanent | yes | yes | Kill switch for <feature> |
| <feature>_rollout_percent | int | 0 | <name> | YYYY-MM-DD | no | no | Gradual rollout of <feature> |

## Change log (production)

| Date | Key | Old → new | By | Why |
|---|---|---|---|---|

## Removed flags

| Key | Removed on | PR |
|---|---|---|
