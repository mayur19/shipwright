# Secrets and key rotation

Rotation replaces a credential with a new one and retires the old one without
downtime. Do it on a schedule for long-lived keys, immediately when a person with
access leaves, and **at once** when a secret might have leaked.

## Inventory (what to list in `secrets.md`; never values)

Typical secrets for a mobile product:

| Secret | Typical home | Rotation notes |
|---|---|---|
| Backend admin credentials (service-account keys, Supabase `service_role` key, DB passwords) | secret manager / CI secrets | Prefer keyless auth (workload identity federation for CI) over JSON keys where supported. |
| Third-party API keys (payments, email, AI, maps) | secret manager | Most providers allow two active keys, which makes zero-downtime rotation possible. |
| Store credentials (App Store Connect API key, Play service account) | CI secrets + password manager | Revoke in the console after the new key works in CI. |
| Webhook signing secrets (store server notifications, payment webhooks) | secret manager | Some providers support a grace period with both secrets valid. |
| Signing: iOS distribution certificate + profiles; Android upload key | password manager / secure storage + CI secrets | With Play App Signing, a lost or leaked **upload** key can be reset through Play Console support; the app signing key stays with Google. iOS certificates are revoked and re-issued in the Apple Developer portal. |
| OAuth client secrets (sign-in providers) | backend config | Update the provider console and the backend config together. |
| Chat/alert webhooks | secret manager | Regenerate in the chat tool. |

Public identifiers (Firebase client config files, Supabase anon key, public API
keys restricted by app/bundle) are not secrets. Their protection comes from
security rules / RLS / App Check / key restrictions. List them anyway as "public" so nobody panics.

## Zero-downtime rotation (generic)

1. Create the new credential (both valid at once if the provider allows).
2. Store it in the secret manager / CI secrets as a new version.
3. Deploy the consumers (functions, API, CI) so they use the new version.
4. Verify: requests succeed, no auth errors in logs, CI green.
5. Revoke the old credential.
6. Verify again; update "last rotated" in `secrets.md`.

## Leaked secret (SEV1 procedure)

1. **Revoke or restrict first** (disable the key), even if it causes some
   downtime. A live leaked admin key is worse than an outage.
2. Create and deploy a replacement (steps 1–4 above).
3. **Audit** usage of the leaked key: provider logs, cloud audit logs, billing,
   unexpected data access. Decide if user data was exposed (then it's a privacy incident too).
4. Remove the secret from wherever it leaked: git history (rewrite only with the
   user's yes, and assume it's already copied), logs, chat, CI output.
5. Postmortem: how it leaked, and a guard (secret scanning on the repo,
   pre-commit hook, redaction in logs).

## Schedule

The user decides the cadence. Default suggestion: review the inventory quarterly
alongside the restore drill, rotate long-lived admin keys at least yearly, and
rotate immediately on staff changes.
