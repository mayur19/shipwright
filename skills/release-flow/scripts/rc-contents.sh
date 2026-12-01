#!/usr/bin/env bash
# List what a release candidate would ship: the PRs merged in a commit range, their
# linked issues, and whether each PR body contains QA steps.
# Read-only: it changes nothing locally or on GitHub.
#
# Usage: rc-contents.sh <from-ref> <to-ref> [qa-heading-regex]
#   rc-contents.sh v1.4.1 origin/dev
#   rc-contents.sh v1.4.1 origin/main "QA steps"
#
# Finds PR numbers from squash-merge subjects "... (#123)" and merge commits
# "Merge pull request #123 ...". Linked issues are GitHub's closing references
# plus any "Refs/Closes/Fixes/Resolves #N" in the PR body (any case), de-duplicated.
# Needs: git, gh (authenticated), jq.
set -euo pipefail

if [[ $# -lt 2 ]]; then
  sed -n '2,14p' "$0" >&2
  exit 2
fi

from_ref="$1"
to_ref="$2"
qa_regex="${3:-QA steps}"

for tool in git gh jq; do
  command -v "$tool" >/dev/null || { echo "error: $tool is not installed" >&2; exit 1; }
done

git rev-parse --verify --quiet "$from_ref^{commit}" >/dev/null \
  || { echo "error: unknown ref: $from_ref (run git fetch --tags?)" >&2; exit 1; }
git rev-parse --verify --quiet "$to_ref^{commit}" >/dev/null \
  || { echo "error: unknown ref: $to_ref" >&2; exit 1; }

prs=$(git log --format='%s' "$from_ref..$to_ref" \
  | grep -oE '\(#[0-9]+\)$|Merge pull request #[0-9]+' \
  | grep -oE '[0-9]+' \
  | sort -n -u || true)

commit_count=$(git rev-list --count "$from_ref..$to_ref")
echo "Range: $from_ref..$to_ref ($commit_count commits)"
echo

if [[ -z "$prs" ]]; then
  echo "No PR references found in commit subjects. Check the range or the merge style."
  exit 0
fi

echo "| PR | Title | Linked issues | QA steps |"
echo "|---|---|---|---|"

missing_qa=0
while read -r pr; do
  [[ -n "$pr" ]] || continue
  if ! json=$(gh pr view "$pr" --json number,title,body,closingIssuesReferences 2>/dev/null); then
    echo "| #$pr | (could not read PR) | | ? |"
    continue
  fi
  title=$(jq -r '.title | gsub("\\|"; "/")' <<<"$json")
  issues=$(jq -r '
    [ (.closingIssuesReferences[]?.number),
      ((.body // "")
        | [scan("(?i)\\b(?:refs|closes|fixes|resolves):?\\s*#([0-9]+)")[0] | tonumber][]) ]
    | unique | map("#\(.)") | join(" ")' <<<"$json")
  if jq -r '.body // ""' <<<"$json" | grep -qiE "$qa_regex"; then
    qa="yes"
  else
    qa="MISSING"
    missing_qa=$((missing_qa + 1))
  fi
  echo "| #$pr | $title | ${issues:-none} | $qa |"
done <<<"$prs"

echo
if [[ "$missing_qa" -gt 0 ]]; then
  echo "$missing_qa PR(s) have no QA steps. Add them to the PR before QA starts."
fi
