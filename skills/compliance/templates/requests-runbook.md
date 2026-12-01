# Runbook: privacy requests (access, export, correction, deletion, opt-out)

- Intake: <privacy email> and the web form at <URL>. In-app deletion handles most deletion requests automatically.
- Deadlines (checked YYYY-MM-DD, sources in data-inventory.md): <law: N days, extension rules>.
- Owner: <person>. Log every request in <tracker, private> with dates.

## Steps

1. **Acknowledge** within <N> days using the template below.
2. **Verify identity:** the request must come from the account's email, or the user
   confirms through a sign-in link. Never send data to an unverified address.
3. **Act:**
   - Access/export: run `<export job or admin action>`; deliver a JSON/CSV file via
     an expiring link; include the categories, purposes and recipients from the inventory.
   - Correction: update in the admin console (audited).
   - Deletion: run `deleteUser` (same job as in-app); confirm third-party deletions.
   - Opt-out of sale/sharing / withdraw consent: set the user's consent flags; confirm ad SDK settings.
4. **Respond** with what was done, and close the log entry.
5. Refusals or partial answers: explain why (e.g. legal retention) and how to complain to the regulator.

## Acknowledgement template

> We received your privacy request on <date>. To protect your account, please confirm
> it's you by <method>. We will respond by <date>.
