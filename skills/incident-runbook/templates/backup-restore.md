# Backup and restore: <Product>

RPO target (max data loss): <e.g. 24 h> · RTO target (max restore time): <e.g. 4 h>
Owner: <name> · Backup features checked: <source URL>, YYYY-MM-DD

## What is backed up

| Data | Mechanism | Frequency | Retention | Location | Cost noted |
|---|---|---|---|---|---|
| Database (prod) | <managed backups / PITR / scheduled export> | | | | |
| Auth users | <export / included in DB> | | | | |
| File storage | <versioning / copy job> | | | | |
| Remote config | <version history + git> | | | | |
| Signing keys, store credentials | password manager (+ recovery path) | on change | | | |

## Restore procedure (production, real incident)

1. Declare SEV1; stop writes if data is being corrupted (kill switch / maintenance flag).
2. Pick the restore point (before the corruption started; check the timeline).
3. Restore into a **new** database/project first; never over the live one.
4. Verify (counts, known records, app against the copy).
5. Cut over: <how: point the backend at the restored DB / copy affected records back>.
6. Re-enable writes; monitor; comms.

Exact commands for this stack:

```
<from the incident-runbook skill's backup-restore reference>
```

## Drill log

| Date | Source → target | Backup timestamp (RPO achieved) | Duration (RTO measured) | Verified | Problems | Next drill issue |
|---|---|---|---|---|---|---|
| YYYY-MM-DD | prod → <non-prod project/db> | | | counts + 3 records | | #<n> |
