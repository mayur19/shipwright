#!/usr/bin/env bash
# Apply branch rulesets from .github/rulesets/*.json to a GitHub repo, as code.
# Creates each ruleset, or updates the existing one with the same name, so it is
# safe to re-run. Uses the GitHub REST API through `gh api`.
#
# Usage:
#   scripts/apply-rulesets.sh --repo OWNER/NAME --model trunk|promotion \
#     --require-pr true|false --approvals N --bypass-user LOGIN|none \
#     [--promoter LOGIN] [--with-status-check] [--dir .github/rulesets] [--dry-run]
#
# Placeholders in the JSON files:
#   "__REQUIRED_APPROVALS__" -> integer from --approvals
#   "__BYPASS_ACTORS__"      -> [] or the --bypass-user as a pull_request-mode bypass actor
#   "__PROMOTER_ACTORS__"    -> the --promoter (default: --bypass-user, else the signed-in user)
set -euo pipefail

repo=""
model=""
require_pr="true"
approvals=""
bypass_user=""
promoter=""
with_status_check="false"
dir=".github/rulesets"
dry_run="false"

usage() {
  sed -n '2,14p' "$0" >&2
  exit 2
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --repo) repo="${2:-}"; shift 2 ;;
    --model) model="${2:-}"; shift 2 ;;
    --require-pr) require_pr="${2:-}"; shift 2 ;;
    --approvals) approvals="${2:-}"; shift 2 ;;
    --bypass-user) bypass_user="${2:-}"; shift 2 ;;
    --promoter) promoter="${2:-}"; shift 2 ;;
    --with-status-check) with_status_check="true"; shift ;;
    --dir) dir="${2:-}"; shift 2 ;;
    --dry-run) dry_run="true"; shift ;;
    -h|--help) usage ;;
    *) echo "unknown argument: $1" >&2; usage ;;
  esac
done

[[ -n "$repo" && "$repo" == */* ]] || { echo "error: --repo OWNER/NAME is required" >&2; exit 2; }
[[ "$model" == "trunk" || "$model" == "promotion" ]] || { echo "error: --model must be trunk or promotion" >&2; exit 2; }
[[ "$require_pr" == "true" || "$require_pr" == "false" ]] || { echo "error: --require-pr must be true or false" >&2; exit 2; }
[[ "$approvals" =~ ^[0-9]+$ ]] || { echo "error: --approvals must be an integer (0 allowed)" >&2; exit 2; }
(( approvals <= 10 )) || { echo "error: --approvals must be 10 or fewer" >&2; exit 2; }
[[ -n "$bypass_user" ]] || { echo "error: --bypass-user LOGIN or --bypass-user none is required" >&2; exit 2; }
[[ -d "$dir" ]] || { echo "error: rulesets directory not found: $dir" >&2; exit 2; }
command -v gh >/dev/null || { echo "error: GitHub CLI (gh) is not installed" >&2; exit 2; }
command -v python3 >/dev/null || { echo "error: python3 is required to render the JSON" >&2; exit 2; }

user_id() {
  gh api "users/$1" --jq '.id'
}

bypass_json="[]"
if [[ "$bypass_user" != "none" ]]; then
  bypass_json="[{\"actor_id\": $(user_id "$bypass_user"), \"actor_type\": \"User\", \"bypass_mode\": \"pull_request\"}]"
fi

promoter_json="[]"
if [[ "$model" == "promotion" ]]; then
  if [[ -z "$promoter" ]]; then
    if [[ "$bypass_user" != "none" ]]; then
      promoter="$bypass_user"
    else
      promoter="$(gh api user --jq '.login')"
    fi
  fi
  promoter_json="[{\"actor_id\": $(user_id "$promoter"), \"actor_type\": \"User\", \"bypass_mode\": \"always\"}]"
  echo "promoter (only account that can push to staging/main): $promoter"
fi

if [[ "$require_pr" == "true" && "$approvals" -ge 1 && "$bypass_user" == "none" ]]; then
  echo "note: $approvals approval(s) required and no bypass. GitHub does not let anyone"
  echo "      approve their own PR, so a solo maintainer will not be able to merge."
fi

files=()
for f in "$dir/$model"-*.json; do
  [[ -e "$f" ]] || continue
  if [[ "$f" == *-required-checks.json && "$with_status_check" != "true" ]]; then
    continue
  fi
  files+=("$f")
done
[[ ${#files[@]} -gt 0 ]] || { echo "error: no $model-*.json files in $dir" >&2; exit 1; }

render() {
  # Substitute placeholders and drop the pull_request rule when PRs are not required.
  python3 - "$1" "$approvals" "$bypass_json" "$promoter_json" "$require_pr" <<'PY'
import json, sys
path, approvals, bypass, promoter, require_pr = sys.argv[1:6]
with open(path, encoding="utf-8") as fh:
    data = json.load(fh)
if data.get("bypass_actors") == "__BYPASS_ACTORS__":
    data["bypass_actors"] = json.loads(bypass)
elif data.get("bypass_actors") == "__PROMOTER_ACTORS__":
    data["bypass_actors"] = json.loads(promoter)
rules = []
for rule in data.get("rules", []):
    if rule.get("type") == "pull_request":
        if require_pr != "true":
            continue
        params = rule.setdefault("parameters", {})
        if params.get("required_approving_review_count") == "__REQUIRED_APPROVALS__":
            params["required_approving_review_count"] = int(approvals)
    rules.append(rule)
data["rules"] = rules
print(json.dumps(data, indent=2))
PY
}

existing_id() {
  gh api "repos/$repo/rulesets?per_page=100&includes_parents=false" \
    --jq ".[] | select(.name == \"$1\") | .id" | head -n 1
}

tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

for f in "${files[@]}"; do
  body="$tmp_dir/$(basename "$f")"
  render "$f" > "$body"
  name="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["name"])' "$body")"
  id="$(existing_id "$name")"
  if [[ "$dry_run" == "true" ]]; then
    if [[ -n "$id" ]]; then
      echo "--- would update ruleset $id '$name' from $f:"
    else
      echo "--- would create ruleset '$name' from $f:"
    fi
    cat "$body"
    continue
  fi
  if [[ -n "$id" ]]; then
    gh api --method PUT "repos/$repo/rulesets/$id" --input "$body" --jq '"updated: \(.name) (id \(.id))"'
  else
    gh api --method POST "repos/$repo/rulesets" --input "$body" --jq '"created: \(.name) (id \(.id))"'
  fi
done

echo "Review: https://github.com/$repo/settings/rules"
