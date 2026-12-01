# Monitoring: <Product>

What we watch, where, and what to do first. `incident-runbook` links here.
Last reviewed: YYYY-MM-DD.

## Tools

| Signal | Tool / project (per environment) | Console link |
|---|---|---|
| Crashes | <Crashlytics / Sentry>: prod <id>, staging <id> | |
| Analytics | <tool>: prod property <id> | |
| Server logs | <Cloud Logging / Supabase Logs / platform> | |
| Uptime | <tool> | |
| Billing | <billing account / vendor usage pages> | |

## Alerts

| Alert | Condition (threshold) | Channel | First response |
|---|---|---|---|
| New fatal crash | new issue affecting ≥ <n> users | <email/chat> | Open the issue, check version; see incident-runbook levers |
| Crash-free users drop | below previous release by > <n> pts | | Pause phased release / halt staged rollout |
| Server error spike | 5xx or ERROR logs > <n>× baseline for <m> min | | Check last deploy; roll back if correlated |
| Scheduled job failure | 2 consecutive failures | | Rerun manually; check logs |
| Budget | <50/90/100>% of <amount>/month | | Find the cost driver; kill-switch the feature if runaway |
| Uptime | <endpoint> down for <m> min | | Check platform status page, then our deploys |

Test alert sent per channel: <channel> on YYYY-MM-DD.

## Dashboards

- Launch KPIs: <link> (installs, activation, D1/D7, crash-free users, conversion, rating, cost/day)
- Operations: <link> (errors, latency, function failures, DB load)

## Who watches

| Window | Person | Watches | Cadence |
|---|---|---|---|
| Launch week | <name> | crash-free rate, reviews, error rate, cost | <e.g. morning + evening> |
| Steady state | <name> | weekly KPI review | weekly |
