# Rulesets as code

Rulesets are GitHub's current branch-protection mechanism. They live in
`.github/rulesets/*.json` and are applied with `scripts/apply-rulesets.sh`, which
calls the REST endpoints:

- `GET /repos/{owner}/{repo}/rulesets`: list
- `POST /repos/{owner}/{repo}/rulesets`: create
- `PUT /repos/{owner}/{repo}/rulesets/{ruleset_id}`: update

Check the GitHub REST docs ("Rules" under Repositories) for the current schema
before editing the JSON. Rule types used here: `deletion`, `non_fast_forward`,
`pull_request`, `required_status_checks`, `update`.

## Files per model

| File | Model | What it does |
|---|---|---|
| `trunk-main.json` | trunk | `main`: no deletion, no force-push, PR required with N approvals, the chosen merge methods and dismiss-stale setting |
| `trunk-required-checks.json` | trunk | `main`: `ci-ok` must pass (only if the user chose a required check; `--with-status-check`) |
| `promotion-dev.json` | promotion | `dev`: no deletion, no force-push, PR required with N approvals, the chosen merge methods and dismiss-stale setting |
| `promotion-release-branches.json` | promotion | `staging`, `main`: no deletion, no force-push; no bypass at all |
| `promotion-release-push.json` | promotion | `staging`, `main`: only the promoter may push (`update` rule + bypass); applied only with `--restrict-promotion true` |
| `promotion-required-checks.json` | promotion | `dev`, `staging`, `main`: `ci-ok` must pass, no bypass (only if the user chose a required check) |

Required checks are a separate ruleset with **no** bypass actors, because a bypass
actor bypasses every rule in its ruleset. Kept separate, even the promoter can
only push a SHA whose `ci-ok` passed. GitHub evaluates required status checks on
direct pushes too: the commit must already have passing checks from another branch.

If the user said "no PRs required", the script drops the `pull_request` rule but
keeps deletion and force-push protection. Those protect history and cost nothing.

Policy placeholders (`__MERGE_METHODS__`, `__DISMISS_STALE__`,
`__REQUIRED_APPROVALS__`) are filled only from the script's flags, so the JSON
never carries a policy the user didn't choose. The script fails if a placeholder
is left unrendered.

## Verifying

- `scripts/apply-rulesets.sh ... --dry-run` prints the exact JSON it would send,
  and whether each ruleset would be created or updated.
- `gh api repos/<owner>/<repo>/rules/branches/<branch>` (REST "Get rules for a
  branch") lists the rules in force on one branch, from every ruleset. Use it
  instead of test pushes.

## Gotchas

1. **You can't approve your own PR.** With `required_approving_review_count: 1`
   and one maintainer, nothing can merge. Options: 0 approvals (recommended solo),
   or add the owner as a bypass actor in `pull_request` mode (they can merge their
   own PR past the rule, and it's logged). Teams: 1 approval, bypass for owners only.
2. **Require one aggregate check, not each job.** A workflow skipped by `paths:`
   filters never reports, so a required check from it stays *pending* and blocks
   the merge forever. A job skipped by an `if:` reports *success*. Require only
   `ci-ok`, a job that always runs and fails when it should:

   ```yaml
   ci-ok:
     if: always()
     needs: [analyze, test]          # every job that matters
     runs-on: ubuntu-latest
     steps:
       - name: Fail unless every needed job succeeded or was intentionally skipped
         env:
           RESULTS: ${{ join(needs.*.result, ' ') }}
         run: |
           echo "results: $RESULTS"
           for r in $RESULTS; do
             case "$r" in
               success|skipped) ;;
               *) echo "a required job ended with: $r"; exit 1 ;;
             esac
           done
   ```

   Allow `skipped` only for jobs that are skipped *on purpose* by path filters
   inside the workflow. If a job must always run, check `success` only. **A guard
   that skips counts as passing**, so write guards that fail instead.
   `ci-pipeline` owns the real workflow; this is the contract it must meet.
3. **Don't require a check that has never run.** Apply the status-check ruleset
   only after `ci-ok` has reported at least once, or every PR waits for a check
   that never comes.
4. **Strict "up to date" checks** (`strict_required_status_checks_policy: true`)
   force a rebase and full re-run whenever the base moves. Off by default here;
   turn it on if main breaks from semantically conflicting merges.
5. **Rulesets on private repos** may need a paid plan. Check GitHub's plans page at
   run time.
6. **Bypass actors** here are users (`actor_type: User`, id from
   `gh api users/<login> --jq .id`). For a team or a repository role, edit
   the JSON to use `Team` / `RepositoryRole` with the right `actor_id`. Read it from
   an existing ruleset made in the UI (`gh api repos/<o>/<r>/rulesets/<id>`)
   rather than guessing.
7. **Admins aren't exempt by default.** Rulesets apply to admins unless they're in
   the bypass list, which is what you want.
8. **Agents and auto-merge.** Leave repository auto-merge off unless the user asks.
   Agents must never merge, or enable auto-merge on, their own PRs.
