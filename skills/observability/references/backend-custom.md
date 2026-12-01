# Backend observability: custom backend

## Logs

- Write JSON lines to stdout; let the platform collect them. One line per event:
  `{"ts":..., "level":"info", "msg":"purchase_verified", "request_id":..., "user_id":..., "route":..., "duration_ms":...}`.
- Use a structured logger for the language (pino for Node, structlog or the
  standard `logging` with a JSON formatter for Python, `slog` for Go) with a
  redaction list configured centrally (`authorization`, `cookie`, `password`,
  `token`, `email`, `phone`, card fields).
- Middleware assigns a `request_id` (or accepts an incoming one), logs one line
  per request with status and duration, and returns the ID in a response header.
- Log at `error` only for things a human should look at. Expected client errors
  (400s, auth failures) are `info`/`warn`, or the error-rate alert becomes noise.

## Health and uptime

- `GET /healthz`: process is up (no dependencies). `GET /readyz`: can reach the
  database and critical dependencies. Uptime checks hit `/healthz` from outside;
  the platform's health check uses `/readyz`.
- External uptime checks also cover the admin site, landing page and legal pages.

## Metrics and alerts

- Request rate, error rate (5xx ÷ total) and latency (p95) per route, from the
  platform's built-in metrics or an OpenTelemetry exporter to the chosen tool.
- Alerts: 5xx rate above baseline for 5–10 minutes; p95 latency on the critical
  path; failed background jobs; database connections/disk near limits; certificate
  expiry; budget thresholds on the cloud account.
- Errors to Sentry (or the platform's error reporting) with `release` = the deployed
  git SHA, so a spike maps to a deploy.

## Dashboards

One operational dashboard (traffic, errors, latency, saturation, cost) and the
product KPI dashboard from the analytics tool. Link both from `monitoring.md`.
