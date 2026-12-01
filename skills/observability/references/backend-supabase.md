# Backend observability: Supabase

Features differ by plan (log retention, log drains, metrics endpoint). Check the
current Supabase docs and pricing for the project's plan and record what's available.

## Logs

- The dashboard's Logs Explorer covers API, Postgres, Auth, Storage, Realtime and
  Edge Functions logs, queryable with SQL-like filters.
- **Edge Functions:** log JSON objects with `console.log(JSON.stringify({ level, msg, requestId, userId, ... }))`
  so each line is parseable. Generate a `requestId` per request and return it in
  an `x-request-id` header so the app can attach it to error reports.
- **Postgres:** log slow queries and errors; avoid `RAISE NOTICE` with user data.
- Redact before logging (tokens, JWTs, emails, receipts). Never log the
  `service_role` key or the request's `Authorization` header.
- **Log drains** (plan-dependent) can forward logs to an external log/alert tool.
  Check whether the plan includes them.

## Errors

- Sentry (if chosen) covers the app and Edge Functions: initialize the Sentry
  Deno/JS SDK in each function (check Sentry's docs for Supabase Edge Functions) and
  tag `environment` and `release`.

## Alerts

| Signal | Approach |
|---|---|
| App crashes | Crashlytics or Sentry alert rules |
| Edge Function errors / spikes | Sentry alert rule on error count, or a log drain → alerting tool |
| Database health (CPU, connections, disk) | Supabase dashboard reports; the metrics endpoint scraped by a monitoring tool if available on the plan |
| Uptime | an external uptime checker on the REST health path, each Edge Function's health route, the admin site and legal pages |
| Spend | Supabase usage/billing page: spend cap and usage notifications (check the current options); plus alerts on any other vendor |

## Dashboards

Product KPIs come from the analytics tool. Operational health: Supabase reports plus
the Sentry project. If `stack.admin` is `nextjs`, a small "health" page in the
admin can show counts from SQL views (signups today, active subscriptions, failed jobs).
