# Entitlements data model

Server writes, client reads. Adapt names to the backend.

## `purchase_events` (append-only, raw verified events)

| Field | Type | Notes |
|---|---|---|
| id | string | store transaction id / purchase token + event type (idempotency key) |
| user_id | string | your user id (from appAccountToken / obfuscatedAccountId) |
| platform | `ios` \| `android` | |
| environment | `sandbox` \| `production` | never grant sandbox in prod for real users |
| product_id | string | |
| type | string | purchase, renewal, refund, revoke, expire, grace, hold, recover, change |
| store_payload | json | the verified, decoded payload (no secrets) |
| received_at | timestamp | server time |

## `entitlements` (derived current state, one row per user × entitlement)

| Field | Type | Notes |
|---|---|---|
| user_id | string | |
| entitlement | string | `pro`, `no_ads`, ... |
| product_id | string | product currently granting it |
| platform | `ios` \| `android` \| `grant` | `grant` = goodwill from support |
| status | `active` \| `grace` \| `on_hold` \| `expired` \| `revoked` | |
| expires_at | timestamp \| null | null for lifetime |
| auto_renew | bool | |
| original_transaction_id / purchase_token | string | link back to the store |
| updated_at | timestamp | |

Access rule: `status in (active, grace) and (expires_at is null or expires_at > now)`.

## Rules / policies

- Firebase: `allow read: if request.auth.uid == userId; allow write: if false;`
- Supabase: RLS `select using (auth.uid() = user_id)`; no insert/update/delete policies.
- Custom: the API's DB role used by clients has no write access to these tables.
