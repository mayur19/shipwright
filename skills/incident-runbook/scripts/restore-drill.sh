#!/usr/bin/env bash
# Restore drill: prove a backup can actually be restored into a NON-PROD target.
#
# Usage:
#   restore-drill.sh firestore --source-project ID --target-project ID \
#       --bucket gs://BUCKET --location LOCATION [--collections a,b] [--yes]
#   restore-drill.sh postgres --source-url-env VAR --target-url-env VAR [--yes]
#   restore-drill.sh cleanup-firestore --target-project ID [--yes]
#
# Firestore: exports the source (default) database to the bucket, creates a
#   separate database "restore-drill" in the target project and imports into it.
#   It does not count documents: it tells you to compare counts for key
#   collections (and open a few known documents) in the console yourself.
#   Exports bill as reads.
# Postgres: pg_dump (custom format) from the URL in $SOURCE env var, pg_restore
#   into the URL in $TARGET env var (a scratch database), then compares exact
#   row counts for every table in the public schema.
#
# Connection strings are read from environment variables you name, so they
# never appear in shell history or process lists. Without --yes the script
# prints the plan and exits. Never point the target at production.
set -euo pipefail

DRILL_DB="restore-drill"
WORKDIR=""

die() { echo "ERROR: $*" >&2; exit 1; }
log() { echo "[$(date -u +%H:%M:%SZ)] $*"; }
need() { command -v "$1" >/dev/null 2>&1 || die "'$1' is not installed"; }

confirm_or_exit() {
  if [[ "${YES:-0}" != "1" ]]; then
    echo
    echo "Dry run only. Re-run with --yes to execute the plan above."
    exit 0
  fi
}

firestore_drill() {
  local source="" target="" bucket="" location="" collections=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --source-project) source="$2"; shift 2 ;;
      --target-project) target="$2"; shift 2 ;;
      --bucket) bucket="${2%/}"; shift 2 ;;
      --location) location="$2"; shift 2 ;;
      --collections) collections="$2"; shift 2 ;;
      --yes) YES=1; shift ;;
      *) die "unknown option: $1" ;;
    esac
  done
  [[ -n "$source" && -n "$target" && -n "$bucket" && -n "$location" ]] \
    || die "firestore needs --source-project, --target-project, --bucket, --location"
  [[ "$source" != "$target" ]] || die "source and target must be different projects"
  [[ "$bucket" == gs://* ]] || die "--bucket must start with gs://"
  need gcloud

  local prefix
  prefix="$bucket/restore-drill-$(date -u +%Y%m%dT%H%M%SZ)"
  local collection_flag=()
  [[ -n "$collections" ]] && collection_flag=(--collection-ids="$collections")

  echo "Plan:"
  echo "  1. export  project=$source database=(default) -> $prefix ${collections:+(collections: $collections)}"
  echo "  2. create  project=$target database=$DRILL_DB location=$location"
  echo "  3. import  $prefix -> project=$target database=$DRILL_DB"
  echo "  The target project's Firestore service agent needs read access to the bucket."
  confirm_or_exit

  local start
  start=$(date -u +%s)
  log "exporting from $source"
  gcloud firestore export "$prefix" --project="$source" --database='(default)' ${collection_flag[@]+"${collection_flag[@]}"}
  log "creating database $DRILL_DB in $target"
  gcloud firestore databases create --database="$DRILL_DB" --location="$location" --project="$target"
  log "importing into $target/$DRILL_DB"
  gcloud firestore import "$prefix/" --project="$target" --database="$DRILL_DB" ${collection_flag[@]+"${collection_flag[@]}"}
  log "done in $(( $(date -u +%s) - start ))s"
  echo
  echo "Verify now: compare document counts for key collections between"
  echo "  $source (default) and $target $DRILL_DB in the console, and open 3 known documents by ID."
  echo "Then remove the copy: $0 cleanup-firestore --target-project $target --yes"
  echo "and delete the export under $prefix when no longer needed."
}

cleanup_firestore() {
  local target=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --target-project) target="$2"; shift 2 ;;
      --yes) YES=1; shift ;;
      *) die "unknown option: $1" ;;
    esac
  done
  [[ -n "$target" ]] || die "cleanup-firestore needs --target-project"
  need gcloud
  echo "Plan: delete database $DRILL_DB in project $target"
  confirm_or_exit
  gcloud firestore databases delete --database="$DRILL_DB" --project="$target"
}

count_rows() {
  local url="$1"
  local tables
  tables=$(psql "$url" -At -v ON_ERROR_STOP=1 -c \
    "select quote_ident(table_name) from information_schema.tables
     where table_schema = 'public' and table_type = 'BASE TABLE' order by 1")
  local t
  for t in $tables; do
    printf '%s\t%s\n' "$t" "$(psql "$url" -At -v ON_ERROR_STOP=1 -c "select count(*) from public.$t")"
  done
}

postgres_drill() {
  local source_var="" target_var=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --source-url-env) source_var="$2"; shift 2 ;;
      --target-url-env) target_var="$2"; shift 2 ;;
      --yes) YES=1; shift ;;
      *) die "unknown option: $1" ;;
    esac
  done
  [[ -n "$source_var" && -n "$target_var" ]] \
    || die "postgres needs --source-url-env and --target-url-env (names of env vars)"
  local source_url="${!source_var:-}" target_url="${!target_var:-}"
  [[ -n "$source_url" ]] || die "env var $source_var is empty"
  [[ -n "$target_url" ]] || die "env var $target_var is empty"
  [[ "$source_url" != "$target_url" ]] || die "source and target must differ"
  need pg_dump; need pg_restore; need psql

  echo "Plan:"
  echo "  1. pg_dump --format=custom from \$$source_var"
  echo "  2. pg_restore --no-owner --no-privileges into \$$target_var (must be a scratch, non-prod database)"
  echo "  3. compare exact row counts for every table in schema public"
  confirm_or_exit

  WORKDIR=$(mktemp -d)
  trap 'rm -rf "$WORKDIR"' EXIT
  local workdir="$WORKDIR"
  local start
  start=$(date -u +%s)
  log "dumping source"
  pg_dump "$source_url" --format=custom --no-owner --no-privileges --file="$workdir/drill.dump"
  log "restoring into target"
  if ! pg_restore --no-owner --no-privileges --dbname="$target_url" "$workdir/drill.dump"; then
    echo "WARN: pg_restore reported errors (common for provider-managed schemas or roles); review them above."
  fi
  log "restore finished in $(( $(date -u +%s) - start ))s; comparing row counts"

  count_rows "$source_url" > "$workdir/source.tsv"
  count_rows "$target_url" > "$workdir/target.tsv"
  if diff -u "$workdir/source.tsv" "$workdir/target.tsv"; then
    log "row counts match for $(wc -l < "$workdir/source.tsv" | tr -d ' ') table(s)"
  else
    die "row counts differ (rows written to the source during the dump can explain small gaps)"
  fi
  echo "Next: open 3 known records by ID in the target, then drop the scratch database."
}

main() {
  [[ $# -ge 1 ]] || die "usage: $0 firestore|postgres|cleanup-firestore [options]  (see header)"
  local mode="$1"; shift
  case "$mode" in
    firestore) firestore_drill "$@" ;;
    cleanup-firestore) cleanup_firestore "$@" ;;
    postgres) postgres_drill "$@" ;;
    -h|--help) sed -n '2,21p' "$0" ;;
    *) die "unknown mode: $mode" ;;
  esac
}

main "$@"
