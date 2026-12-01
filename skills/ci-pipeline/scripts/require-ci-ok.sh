#!/usr/bin/env bash
# Require the `ci-ok` check on chosen branches with a GitHub repository ruleset.
# Default is a dry run that prints the ruleset JSON. Pass --apply to create or
# update it (this changes branch protection: get the user's explicit yes first).
#
# Usage:
#   require-ci-ok.sh --repo owner/name --branch main [--branch staging ...] [--strict] [--apply]
#
#   --strict  also require PR branches to be up to date with the target before merging
#             (strict_required_status_checks_policy). Off by default: it forces extra
#             rebases and CI runs, which small teams rarely need.
#
# Needs: gh (authenticated with admin rights on the repo), jq.
# This only adds the required check. Review/approval rules are a separate choice
# made in git-strategy; this script never adds them.
set -euo pipefail

RULESET_NAME="ci-ok required"
CHECK_NAME="ci-ok"

repo=""
strict=false
apply=false
branches=()

usage() {
  sed -n '2,15p' "$0" >&2
  exit 2
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --repo) repo="${2:-}"; shift 2 ;;
    --branch) branches+=("${2:-}"); shift 2 ;;
    --strict) strict=true; shift ;;
    --apply) apply=true; shift ;;
    -h|--help) usage ;;
    *) echo "error: unknown argument: $1" >&2; usage ;;
  esac
done

[[ -n "$repo" ]] || { echo "error: --repo owner/name is required" >&2; usage; }
[[ ${#branches[@]} -gt 0 ]] || { echo "error: at least one --branch is required" >&2; usage; }
command -v jq >/dev/null || { echo "error: jq is not installed" >&2; exit 1; }

include_json=$(printf '%s\n' "${branches[@]}" | jq -R '"refs/heads/" + .' | jq -s '.')

body=$(jq -n \
  --arg name "$RULESET_NAME" \
  --arg check "$CHECK_NAME" \
  --argjson include "$include_json" \
  --argjson strict "$strict" \
  '{
    name: $name,
    target: "branch",
    enforcement: "active",
    conditions: { ref_name: { include: $include, exclude: [] } },
    rules: [
      {
        type: "required_status_checks",
        parameters: {
          strict_required_status_checks_policy: $strict,
          required_status_checks: [ { context: $check } ]
        }
      }
    ]
  }')

echo "Ruleset for $repo:"
echo "$body"

if [[ "$apply" != true ]]; then
  echo
  echo "Dry run. Re-run with --apply after the user confirms."
  exit 0
fi

command -v gh >/dev/null || { echo "error: gh is not installed" >&2; exit 1; }

existing_id=$(gh api "repos/$repo/rulesets" --jq ".[] | select(.name == \"$RULESET_NAME\") | .id" | head -n 1)

if [[ -n "$existing_id" ]]; then
  echo "Updating existing ruleset $existing_id"
  echo "$body" | gh api --method PUT "repos/$repo/rulesets/$existing_id" --input - >/dev/null
else
  echo "Creating ruleset"
  echo "$body" | gh api --method POST "repos/$repo/rulesets" --input - >/dev/null
fi

echo "Done. Verify:"
gh api "repos/$repo/rulesets" --jq '.[] | "\(.id)\t\(.name)\t\(.enforcement)"'
