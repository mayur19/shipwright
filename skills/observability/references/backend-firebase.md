# Backend observability: Firebase

## Structured logs (Cloud Functions)

- Use the functions logger (`firebase-functions/logger` in Node/TypeScript):
  `logger.info("purchase_verified", { requestId, uid, productId })`. Objects become
  structured `jsonPayload` fields in Cloud Logging, so you can filter and build
  metrics on them.
- Use `logger.error` with the error object for failures: Cloud Logging and Error
  Reporting group them.
- Add a `requestId` (from the callable/HTTP context, or generate one) to every log
  line of a request.
- Redact with one helper before logging: drop keys like `token`, `password`,
  `authorization`, `email`, `phone`, `receipt`; truncate long strings. Unit-test it.

## Alerts

| Signal | Where to set it |
|---|---|
| New fatal / regressed / trending crash | Firebase console → Crashlytics alerts (email). For chat, write a function using the Firebase Alerts triggers (`firebase-functions/v2/alerts`, e.g. `onNewFatalIssuePublished`) that posts to a webhook stored in Secret Manager. |
| Function errors / error-rate spike | Cloud Logging log-based metric on `severity>=ERROR` for the function, then a Cloud Monitoring alert policy on its rate. |
| Function failure on schedules | Alert on any ERROR from scheduled functions (they fail silently otherwise). |
| Latency on a critical function | Cloud Monitoring alert on the function's execution-time metric. |
| Firestore / Storage usage spikes | Cloud Monitoring alerts on read/write counts. A sudden jump usually means a client loop. |
| Budget | Cloud Billing → Budgets & alerts on the billing account (thresholds from the user). Budgets alert; they don't cap spend. |
| Uptime | Cloud Monitoring uptime checks on public HTTPS endpoints (App Hosting/Hosting URLs, HTTP functions' health route). Check `gcloud monitoring uptime create --help` or use the console. |

Notification channels (email, chat webhooks, SMS) are created once in Cloud
Monitoring and reused by every policy. Send a test notification.

## Dashboards

- Crashlytics dashboard: crash-free users per version (the rollout signal).
- Analytics: funnel exploration and retention cohorts built from the tracking plan.
- Cloud Monitoring custom dashboard: function errors, execution time, Firestore
  operations, and billing. Link all three from `monitoring.md`.

## Gotchas

- Each environment is its own Firebase project; alerts are configured per project.
  Set prod alerts first; dev usually needs only budget alerts.
- Billing exports to BigQuery make cost-per-day charts possible, but they're an
  opt-in with its own cost. Ask first.
