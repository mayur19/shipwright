# Backup and restore

Two numbers frame the plan: **RPO** (how much data you can afford to lose, for
example 24 hours) and **RTO** (how long you can afford to be down while
restoring). The user sets both; the drill measures whether you meet them.

Backup features, retention and pricing change. Check the current docs for the
project's plan and record what you found with the date.

## Firebase (Firestore)

What exists (check availability and cost):

- **Managed scheduled backups** (daily/weekly, with retention), restored into a
  **new database**. Firebase CLI: `firebase firestore:backups:schedules:create`,
  `firebase firestore:backups:list`, `firebase firestore:databases:restore`
  (check `firebase help` for the current names and flags).
- **Point-in-time recovery (PITR)**: lets you read or export data as of a recent
  minute (window limited; check the docs). Export at a time with
  `gcloud firestore export gs://<bucket> --snapshot-time=<RFC3339 minute>`.
- **Managed export/import** to Cloud Storage:
  `gcloud firestore export gs://<bucket>/<prefix> --project=<id> --database='(default)'`
  and `gcloud firestore import gs://<bucket>/<prefix>/ --project=<target> --database=<db>`.
  Exports bill as document reads. Import overwrites documents with the same ID
  in the target.

Drill (recommended): export prod (or staging, if the user won't allow prod reads)
to a bucket, create a separate database in a **non-prod** project
(`gcloud firestore databases create --database=restore-drill --location=<same region> --project=<target>`),
import into it, compare document counts for key collections, then delete the
drill database (`gcloud firestore databases delete --database=restore-drill --project=<target>`).
Cross-project import requires the target project's Firestore service agent to
read the bucket (grant it a storage role on that bucket). `scripts/restore-drill.sh firestore` does all of this.

Also back up: Firebase Auth users (`firebase auth:export <file> --project <id>`
exports users, including password hashes. Treat the file as a secret),
Cloud Storage buckets (object versioning or a copy job), and the Remote Config
template (it keeps version history; also kept in git if `feature-flags` set that up).

## Supabase (Postgres)

What exists (plan-dependent; check the docs):

- **Daily backups** and optionally **PITR** in the dashboard (Database →
  Backups), restored into the same project or a new one.
- **Your own logical dumps:** `supabase db dump` (check `supabase db dump --help`;
  the remote/linked flag names have changed between CLI versions), or `pg_dump`
  with the project's connection string. Supabase's docs describe dumping roles,
  schema and data separately and restoring with `psql`; follow that guide for a
  full-project restore, including the default-privileges note for restoring
  into a new project.
- Storage buckets aren't in database backups: copy objects separately.

Drill (recommended): dump the source with `pg_dump --format=custom`, restore into
a scratch Postgres (a local container or a non-prod project) with `pg_restore`,
compare row counts per table. `scripts/restore-drill.sh postgres` does this.
For a full Supabase restore rehearsal, restore into a fresh non-prod Supabase project.

## Custom backend

- Use the database provider's automated backups + PITR, and make sure backups live
  in a different account or region than the database (a deleted account takes its
  backups with it).
- Encrypt dumps at rest; restrict who can read them; they contain all user data.
- Same drill: restore into a scratch instance, verify counts and a few known
  records, point a staging API at it if practical.

## Drill checklist

1. Write source, target, commands; get the user's yes. Target ≠ production.
2. Note the start time.
3. Back up / export → restore / import.
4. Verify: counts per key table/collection, three known records by ID, app or API
   works against the restored copy if practical.
5. Note the end time (= measured RTO) and the backup timestamp (= RPO achieved).
6. Delete the drill copy and any temporary export (after the user's yes).
7. Record in `backup-restore.md`; open an issue for the next drill (quarterly by default).
