# Budget alerts on every cloud project

Budget alerts **notify**; they don't stop spending. A runaway loop, a chatty
listener or an abuse spike can burn a month's budget in hours. Alerts are how you
find out the same day. Set them up when the project is created.

## Google Cloud / Firebase

Firebase projects are Google Cloud projects; budgets live in Cloud Billing.

```bash
gcloud billing budgets create \
  --billing-account=<BILLING_ACCOUNT_ID> \
  --display-name="<slug>-prod monthly" \
  --budget-amount=<AMOUNT><CURRENCY> \
  --filter-projects=projects/<PROJECT_ID> \
  --threshold-rule=percent=0.5 \
  --threshold-rule=percent=0.9 \
  --threshold-rule=percent=1.0 \
  --threshold-rule=percent=1.0,basis=forecasted-spend
```

Check `gcloud billing budgets create --help` for current flags. One budget per
project, so a spike points at its environment. Projects without billing (free
tier only) can't incur charges. Add the budget when billing is enabled.

## Supabase

Use the organization's billing settings: check the current spend cap / usage
controls and usage alerts on the official billing docs, and record what is on.
Keep the cap on for dev and staging; decide deliberately for prod, because a cap
can mean degraded service at the limit instead of a bill.

## Custom backend

Use the cloud's native budget alerts (e.g. AWS Budgets, Azure Cost Management
budgets, Google Cloud Billing budgets), one per environment account or project,
with email to at least two people if the team has them.

## Third-party services

Push, email, SMS, maps and AI APIs often bill per call. Set their usage alerts or
hard limits too, and list them in the Environments section of `workflow.md`.

## Record

Amount, thresholds, recipients and the date for each project, in the Environments
section of `workflow.md`. Look up current free-tier limits on official pricing
pages and note the date checked.
