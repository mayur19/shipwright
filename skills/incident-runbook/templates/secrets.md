# Secrets inventory: <Product>

**No secret values in this file, ever.** Names, locations and procedures only.
Last reviewed: YYYY-MM-DD · Review cadence: <user's choice, e.g. quarterly>

## Inventory

| Name | Purpose | Stored in | Used by | Who can rotate | Last rotated | Rotation cadence |
|---|---|---|---|---|---|---|
| <BACKEND_ADMIN_CREDENTIAL> | server admin access | <secret manager> | functions / API | | | |
| <ASC_API_KEY> | App Store Connect uploads | CI secrets + password manager | release CI | | | |
| <PLAY_SERVICE_ACCOUNT> | Play uploads | CI secrets + password manager | release CI | | | |
| <ANDROID_UPLOAD_KEYSTORE> | sign uploads | password manager + CI secrets | release CI | | | on leak only |
| <IOS_DISTRIBUTION_CERT> | sign iOS builds | keychain / CI | release CI | | | before expiry |
| <WEBHOOK_SECRET> | verify store/payment webhooks | secret manager | backend | | | |
| <CRASH_UPLOAD_TOKEN> | symbol upload | CI secrets | release CI | | | |

## Public identifiers (not secrets)

<Client config files, anon/public keys restricted by app. Protected by rules / RLS / App Check / key restrictions.>

## Rotation steps per secret

### <Name>
1. Create new: <where>
2. Store: <secret manager / CI secret name>
3. Deploy consumers: <what to redeploy>
4. Verify: <what to check>
5. Revoke old: <where>

## If a secret leaks

Revoke first → replace → audit usage (logs, billing, data access) → remove from
where it leaked → postmortem. Treat as SEV1.
