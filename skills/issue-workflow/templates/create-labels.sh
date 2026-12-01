#!/usr/bin/env bash
# Create or update the issue label set (type, priority, area, status, flaky-test).
# Safe to re-run: `gh label create --force` updates existing labels. Never deletes.
#
# Usage: scripts/create-labels.sh --repo OWNER/NAME [--area NAME]... [--dry-run]
# Example: scripts/create-labels.sh --repo acme/app --area app --area backend --area ci
set -euo pipefail

repo=""
dry_run="false"
areas=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --repo) repo="${2:-}"; shift 2 ;;
    --area) areas+=("${2:-}"); shift 2 ;;
    --dry-run) dry_run="true"; shift ;;
    -h|--help) sed -n '2,7p' "$0" >&2; exit 0 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done

[[ -n "$repo" && "$repo" == */* ]] || { echo "error: --repo OWNER/NAME is required" >&2; exit 2; }
command -v gh >/dev/null || { echo "error: GitHub CLI (gh) is not installed" >&2; exit 2; }

if [[ ${#areas[@]} -eq 0 ]]; then
  areas=(app backend ci release design)
fi

# name|color|description
labels=(
  "type:bug|d73a4a|Something is broken"
  "type:feature|0e8a16|New capability or behavior change"
  "type:chore|c5def5|Maintenance, tooling, refactoring, docs, CI"
  "p0|b60205|Critical: production down, data loss or security; drop everything"
  "p1|d93f0b|High: major feature broken or blocks a release"
  "p2|fbca04|Normal: fix in the next few releases"
  "p3|e4e669|Low: nice to have, polish"
  "flaky-test|f9d0c4|A test that passes and fails on the same code; fix or quarantine it"
  "status:needs-triage|ededed|New; needs priority, area and acceptance criteria"
  "status:ready|0052cc|Triaged with acceptance criteria; can be picked up"
  "status:in-progress|1d76db|Someone (or an agent) is working on it"
  "status:blocked|000000|Waiting on something outside this issue"
  "status:in-review|5319e7|PR open and under review"
  "status:qa-failed|e99695|Failed verification on a test build"
  "status:verified|0e8a16|Verified on a test build; ready to close or ship"
)

for area in "${areas[@]}"; do
  [[ "$area" =~ ^[a-z0-9-]+$ ]] || { echo "error: area '$area' must be lowercase a-z, 0-9, -" >&2; exit 2; }
  labels+=("area:$area|bfdadc|Work in the $area area")
done

for entry in "${labels[@]}"; do
  IFS='|' read -r name color description <<< "$entry"
  if [[ "$dry_run" == "true" ]]; then
    echo "would create/update: $name ($color): $description"
  else
    gh label create "$name" --repo "$repo" --color "$color" --description "$description" --force
  fi
done

echo "Labels in place. Review: https://github.com/$repo/labels"
