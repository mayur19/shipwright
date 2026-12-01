#!/usr/bin/env bash
# Apply branch rulesets from .github/rulesets/*.json to a GitHub repo, as code.
# Creates each ruleset, or updates the existing one with the same name, so it is
# safe to re-run. Uses the GitHub REST API through `gh api`. Every policy value is
# a flag: the script never picks a policy for you (record choices in workflow.md).
#
# Usage:
#   scripts/apply-rulesets.sh --repo OWNER/NAME --model trunk|promotion \
#     --require-pr true|false --approvals N --bypass-user LOGIN|none \
#     --merge-methods squash[,merge][,rebase] [--dismiss-stale true|false] \
#     [--restrict-promotion true|false] [--promoter LOGIN] \
#     [--with-status-check] [--dir .github/rulesets] [--dry-run]
#
#   --merge-methods       methods the PR rule allows (comma-separated, at least one)
#   --dismiss-stale       dismiss approvals when new commits are pushed; required
#                         when --approvals > 0, ignored when it is 0
#   --restrict-promotion  promotion model only (required there): only the promoter
#                         may push to staging/main
#   --with-status-check   also apply the *-required-checks.json ruleset (ci-ok)
#   --dry-run             print the rendered JSON; no write calls to GitHub
#
# Placeholders in the JSON files:
#   "__REQUIRED_APPROVALS__" -> integer from --approvals
#   "__DISMISS_STALE__"      -> boolean from --dismiss-stale
#   "__MERGE_METHODS__"      -> list from --merge-methods
#   "__BYPASS_ACTORS__"      -> [] or the --bypass-user as a pull_request-mode bypass actor
#   "__PROMOTER_ACTORS__"    -> the --promoter (default: --bypass-user, else the signed-in user)
set -euo pipefail

repo=""
model=""
require_pr=""
approvals=""
bypass_user=""
merge_methods=""
dismiss_stale=""
restrict_promotion=""
promoter=""
with_status_check="false"
dir=".github/rulesets"
dry_run="false"

usage() {
  sed -n '2,27p' "$0" >&2
  exit 2
}

die() {
  echo "error: $*" >&2
  exit 2
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --repo) repo="${2:-}"; shift 2 ;;
    --model) model="${2:-}"; shift 2 ;;
    --require-pr) require_pr="${2:-}"; shift 2 ;;
    --approvals) approvals="${2:-}"; shift 2 ;;
    --bypass-user) bypass_user="${2:-}"; shift 2 ;;
    --merge-methods) merge_methods="${2:-}"; shift 2 ;;
    --dismiss-stale) dismiss_stale="${2:-}"; shift 2 ;;
    --restrict-promotion) restrict_promotion="${2:-}"; shift 2 ;;
    --promoter) promoter="${2:-}"; shift 2 ;;
    --with-status-check) with_status_check="true"; shift ;;
    --dir) dir="${2:-}"; shift 2 ;;
    --dry-run) dry_run="true"; shift ;;
    -h|--help) usage ;;
    *) echo "unknown argument: $1" >&2; usage ;;
  esac
done

is_bool() { [[ "$1" == "true" || "$1" == "false" ]]; }

[[ -n "$repo" && "$repo" == */* ]] || die "--repo OWNER/NAME is required"
[[ "$model" == "trunk" || "$model" == "promotion" ]] || die "--model must be trunk or promotion"
is_bool "$require_pr" || die "--require-pr true|false is required"
[[ "$approvals" =~ ^[0-9]+$ ]] || die "--approvals must be an integer (0 allowed)"
(( approvals <= 10 )) || die "--approvals must be 10 or fewer"
[[ -n "$bypass_user" ]] || die "--bypass-user LOGIN or --bypass-user none is required"

if [[ "$require_pr" == "true" ]]; then
  [[ -n "$merge_methods" ]] || die "--merge-methods is required when --require-pr is true (e.g. squash or squash,merge)"
  IFS=',' read -r -a methods <<<"$merge_methods"
  for m in "${methods[@]}"; do
    [[ "$m" == "squash" || "$m" == "merge" || "$m" == "rebase" ]] \
      || die "--merge-methods accepts squash, merge, rebase (got '$m')"
  done
fi

if (( approvals > 0 )) && [[ "$require_pr" == "true" ]]; then
  is_bool "$dismiss_stale" || die "--dismiss-stale true|false is required when --approvals > 0"
else
  dismiss_stale="false"
fi

if [[ "$model" == "promotion" ]]; then
  is_bool "$restrict_promotion" || die "--restrict-promotion true|false is required for the promotion model"
else
  restrict_promotion="false"
fi

[[ -d "$dir" ]] || die "rulesets directory not found: $dir"
command -v gh >/dev/null || die "GitHub CLI (gh) is not installed"
command -v python3 >/dev/null || die "python3 is required to render the JSON"

user_id() {
  gh api "users/$1" --jq '.id'
}

bypass_json="[]"
if [[ "$bypass_user" != "none" ]]; then
  bypass_json="[{\"actor_id\": $(user_id "$bypass_user"), \"actor_type\": \"User\", \"bypass_mode\": \"pull_request\"}]"
fi

promoter_json="[]"
if [[ "$restrict_promotion" == "true" ]]; then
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
  if [[ "$f" == *-release-push.json && "$restrict_promotion" != "true" ]]; then
    continue
  fi
  files+=("$f")
done
[[ ${#files[@]} -gt 0 ]] || { echo "error: no $model-*.json files in $dir" >&2; exit 1; }

render() {
  # Substitute placeholders and drop the pull_request rule when PRs are not required.
  python3 - "$1" "$approvals" "$bypass_json" "$promoter_json" "$require_pr" \
    "$merge_methods" "$dismiss_stale" <<'PY'
import json, sys
path, approvals, bypass, promoter, require_pr, methods, dismiss = sys.argv[1:8]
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
        if params.get("dismiss_stale_reviews_on_push") == "__DISMISS_STALE__":
            params["dismiss_stale_reviews_on_push"] = dismiss == "true"
        if params.get("allowed_merge_methods") == "__MERGE_METHODS__":
            params["allowed_merge_methods"] = [m for m in methods.split(",") if m]
    rules.append(rule)
data["rules"] = rules
leftover = [t for t in ("__REQUIRED_APPROVALS__", "__DISMISS_STALE__", "__MERGE_METHODS__",
                        "__BYPASS_ACTORS__", "__PROMOTER_ACTORS__") if t in json.dumps(data)]
if leftover:
    sys.exit(f"error: unrendered placeholder(s) {leftover} in {path}")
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

if [[ "$dry_run" == "true" ]]; then
  echo "Dry run: nothing was changed."
else
  echo "Review: https://github.com/$repo/settings/rules"
fi
