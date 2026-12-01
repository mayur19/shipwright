# Config source: custom `/config` endpoint

## Endpoint

- `GET /config?platform=ios&build=123` → `{"version": 42, "values": {...}}`.
  Public (no auth needed for global flags) or authenticated if values depend on the user.
- Values come from a `config` table (key, value JSON, owner, updated_at, updated_by) with an
  audit table, edited only through an admin API that checks the caller's role.
- Validate every value against a schema on write (type, range); reject invalid edits.
- Cache: in-memory for a short time on the server, plus `Cache-Control: max-age=<n>`
  and an `ETag` so clients get `304 Not Modified` cheaply. Keep `max-age` short
  (minutes) so a kill switch takes effect fast.
- If the endpoint fails, clients must keep working on cached → compiled defaults,
  so a config outage never becomes an app outage.

## Rollouts

Return raw percentages and let the client bucket (works offline), or evaluate on
the server for user-targeted flags and return booleans. If both sides evaluate,
share the hash function and test vectors.

## Server enforcement

Read the same values in request handlers (from the cache) to enforce kill
switches on endpoints. Old app versions don't read new flags, but they still hit your API.

## Vendors

If the team wants experiment analysis, audiences and approval workflows, a flag
vendor or an open-source flag server can replace this endpoint. The client rules
(compiled defaults, non-blocking fetch, typed accessors) stay the same. Record the
choice in an ADR; check pricing at decision time.
