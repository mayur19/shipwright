#!/usr/bin/env bash
# Promote a tested commit down the chain by fast-forward only (dev -> staging -> main).
# The SHA that reaches main is exactly the SHA that was tested on staging.
#
# Usage: scripts/promote.sh <from-branch> <to-branch> [--check ci-ok] [--remote origin] [--yes]
# Example: scripts/promote.sh dev staging
#
# Refuses to run unless:
#   - <to> is an ancestor of <from> (a pure fast-forward; no merge, no rewrite)
#   - the required check passed on the exact SHA being promoted
# Then shows what ships and asks for an explicit "yes" before pushing.
#   --yes  skip the prompt. Use it only when the person already confirmed this exact
#          promotion (e.g. an agent that asked first). Without --yes and without a
#          terminal, the script stops with an error instead of pushing.
set -euo pipefail

if [[ $# -lt 2 ]]; then
  sed -n '2,14p' "$0" >&2
  exit 2
fi

from="$1"
to="$2"
shift 2
check_name="ci-ok"
remote="origin"
assume_yes="false"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --check) check_name="${2:-}"; shift 2 ;;
    --remote) remote="${2:-}"; shift 2 ;;
    --yes) assume_yes="true"; shift ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done

command -v gh >/dev/null || { echo "error: GitHub CLI (gh) is not installed" >&2; exit 2; }

git fetch --quiet "$remote" "$from" "$to"
from_sha="$(git rev-parse "$remote/$from")"
to_sha="$(git rev-parse "$remote/$to")"

if [[ "$from_sha" == "$to_sha" ]]; then
  echo "$to is already at $from ($from_sha). Nothing to promote."
  exit 0
fi

if ! git merge-base --is-ancestor "$to_sha" "$from_sha"; then
  echo "error: $remote/$to is not an ancestor of $remote/$from; this is not a fast-forward." >&2
  echo "       Something landed on $to directly. Investigate before promoting; never force-push." >&2
  exit 1
fi

repo="$(gh repo view --json nameWithOwner --jq '.nameWithOwner')"
conclusion="$(gh api "repos/$repo/commits/$from_sha/check-runs?check_name=$check_name" \
  --jq '[.check_runs[] | .conclusion] | if length == 0 then "missing" else (if all(. == "success") then "success" else "not-success" end) end')"

if [[ "$conclusion" != "success" ]]; then
  echo "error: check '$check_name' on $from_sha is '$conclusion', not success." >&2
  echo "       Wait for CI on $from (it must run on push, not only on PRs), or fix it first." >&2
  exit 1
fi

echo "Promoting $from -> $to"
echo "  $to:   $to_sha"
echo "  $from: $from_sha  ($check_name: success)"
echo
echo "Commits that will ship to $to:"
git log --oneline --no-decorate "$to_sha..$from_sha"
echo
if [[ "$assume_yes" == "true" ]]; then
  echo "--yes given: promotion already confirmed."
elif [[ ! -t 0 ]]; then
  echo "error: no terminal to ask for confirmation, and --yes was not given." >&2
  echo "       Confirm the promotion with the person, then re-run with --yes. Nothing was pushed." >&2
  exit 3
else
  read -r -p "Push $from_sha to $remote/$to? Type 'yes' to continue: " answer
  if [[ "$answer" != "yes" ]]; then
    echo "Aborted. Nothing was pushed."
    exit 1
  fi
fi

git push "$remote" "$from_sha:refs/heads/$to"
echo "Done: $to is now $from_sha."
