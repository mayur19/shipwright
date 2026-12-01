---
name: git-strategy
description: Creates the GitHub repository and sets up how code flows into it. Asks solo or team, whether PRs are required, how many approvals (0 allowed), AI code review (Claude, Codex, both or none) and the branching model (trunk or dev to staging to main promotion with fast-forward-only releases), then asks the merge methods, stale-approval, required-check and promoter policies and applies branch rulesets as code with the GitHub API, an optional single aggregate required check, merge settings and a semver plus build-number versioning scheme, and writes .product/workflow.md. Use when the user says "create the repo", "set up GitHub", "branch protection", "rulesets", "branching strategy", "git flow", "trunk-based", "require reviews", "code review bot", "Claude review", "Codex review", "versioning", or at the source-control phase.
license: MIT
metadata:
  version: "0.1.0"
  phase: source-control
---

# Git strategy

How code reaches the main branch decides how often production breaks. This skill
sets up the lightest workflow that is still safe for *this* team, with nothing
stricter than the user chose. It's applied as code, so it can be re-applied,
reviewed and changed later.

## Reads / writes

- Reads: `profile.yaml` (`product.*`, `team.*`, `stack.*`, `environments`,
  `ids.repo`), existing `.product/workflow.md`.
- Writes: the GitHub repo (after confirmation), `.github/rulesets/*.json`,
  `scripts/apply-rulesets.sh`, `scripts/promote.sh` (promotion model only),
  `.product/workflow.md` (from [templates/workflow.md](templates/workflow.md),
  keeping any Environments section `environments` already wrote).
- Owns keys: `workflow.branching`, `workflow.require_pr`,
  `workflow.required_approvals`, `workflow.ai_review`, `ids.repo`,
  `phases.source-control` (shared with `issue-workflow`; set `done` when both ran
  or issue tracking was declined).

## Before you start

- If `.product/profile.yaml` is missing, tell the user to run the `start` skill.
- Check `gh auth status`. The user must be signed in with an account that can
  create repos in the target owner (user or org). Don't ask for tokens in chat.
- The local folder should already be a git repo with the scaffold committed. If
  it isn't, run `git init` and commit `.product/` first.
- Check the plan: rulesets on **private** repos may need a paid GitHub plan for
  personal accounts or orgs. Look up the current GitHub plans page at run time,
  record what it says and the date, and tell the user before choosing visibility.

## Ask the user

Ask together, in one message, with the recommendation and the reason:

1. **Owner and name** (`owner/name`) and **visibility** [private: an app's source
   is rarely worth publishing, and public repos expose your workflow files].
2. **Solo or team?** [from `team.mode`]
3. **Require pull requests** for the protected branch? [**yes**: even solo, a PR
   gives CI a place to run before code lands, and it gives you a revert unit]
4. **Required approvals** (0 allowed) [solo: **0**; team: **1**]. GitHub never lets
   you approve your own PR, so a solo dev who requires 1 approval locks themselves
   out unless they are a bypass actor. See [references/rulesets.md](references/rulesets.md).
5. **Dismiss stale approvals on push** (only if approvals > 0) [**yes**: an
   approval was for the code the reviewer saw; new commits should be looked at
   again]
6. **Allowed merge methods** (one or more of squash / merge / rebase) [**squash**:
   one commit per PR on the integration branch, which reads and reverts cleanly.
   Add `merge` if you want to keep each PR's individual commits].
7. **Require the aggregate `ci-ok` check** before merging? [**yes** if PRs are
   required: it keeps red code off the protected branch. It's applied only after
   `ci-pipeline` has made `ci-ok` report once.]
8. **AI code review:** none / claude / codex / both [**one** reviewer is plenty
   to start; it catches real bugs, and two double the comments to triage].
   See [references/ai-review.md](references/ai-review.md).
9. **Branching model** (exactly two options; details in
   [references/branching-models.md](references/branching-models.md)):
   - `trunk`: `main` plus short-lived branches, releases cut from tags. **Recommended
     for solo builders and early products**: the least ceremony that still keeps CI in front of `main`.
   - `promotion`: `dev → staging → main`. Feature PRs merge into `dev` (with the
     method from question 6), and releases move down the chain by fast-forward
     only, so the SHA you tested on staging is byte-for-byte the SHA you ship.
     **Recommended when you want a staging QA gate** (usually with
     `environments: [dev, staging, prod]`).
10. **Promotion model only: restrict pushes to `staging`/`main` to a promoter
    account?** [**yes**: only the person who runs releases can move what testers
    and users get; everyone else's work goes through `dev`]. If yes, which login(s).
11. **Bypass:** may the owner bypass the rules in an emergency? [solo: yes, in
    pull-request mode; team: owners only, and it's logged]

## Steps

1. **Create the repo** (after confirmation). From the project root, with the
   visibility the user chose:
   `gh repo create <owner/name> --<private|public> --source . --remote origin`
   (add `--push` only after the user says yes to pushing). Check `gh repo create --help`.
2. **Set repo merge settings** to the methods the user chose (question 6) and
   delete branches after merge. For example, squash only:
   `gh repo edit <owner/name> --enable-squash-merge --enable-merge-commit=false --enable-rebase-merge=false --delete-branch-on-merge`.
   Set each `--enable-*` flag to `true` or `false` to match the answer.
   Leave auto-merge off unless the user asks: an agent that enables auto-merge on
   its own PR has, in effect, merged it.
3. **Create the long-lived branches.** Trunk: `main`. Promotion: `dev`, `staging`,
   `main`, all at the same commit; set `dev` as the default branch
   (`gh repo edit --default-branch dev`) so PRs target it automatically.
4. **Turn on secret scanning and push protection** (after confirmation) where the
   plan allows (`gh repo edit --enable-secret-scanning --enable-secret-scanning-push-protection`).
   They catch leaked keys before they land.
5. **Write rulesets as code.** Copy the JSON files for the chosen model from
   [templates/rulesets/](templates/rulesets/) into `.github/rulesets/`, and
   [templates/apply-rulesets.sh](templates/apply-rulesets.sh) into `scripts/`.
   [references/rulesets.md](references/rulesets.md) explains each rule and the gotchas.
6. **Apply the rulesets** (after confirmation; it's a branch-protection change).
   Every policy is a flag; pass the user's answers, never a default of your own.
   Run with `--dry-run` first and show the user the rendered JSON:
   ```bash
   scripts/apply-rulesets.sh --repo <owner/name> --model <trunk|promotion> \
     --require-pr <true|false> --approvals <N> --bypass-user <login|none> \
     --merge-methods <squash[,merge][,rebase]> --dismiss-stale <true|false> \
     [--restrict-promotion <true|false> --promoter <login>] --dry-run
   ```
   Then re-run without `--dry-run`. It creates or updates each ruleset by name
   through the REST API, so re-running it is safe. Show the user the rulesets page URL.
7. **Required check (only if the user said yes to question 7).** Require one
   aggregate `ci-ok`, never individual jobs: path-filtered workflows that don't
   run stay "pending" forever and block merges, and a job skipped by an `if:`
   counts as **passing**. The `ci-pipeline` skill creates a `ci-ok` job that
   always runs and fails if any needed job failed, was cancelled or was wrongly
   skipped (pattern in the rulesets reference). Only after `ci-ok` has run once
   on the repo, re-run the apply script with the same flags plus
   `--with-status-check`. Requiring a check that has never reported blocks every
   merge. If the user said no, skip this step and record "no required check".
8. **Promotion model only:** copy [templates/promote.sh](templates/promote.sh) to
   `scripts/`. It checks that the move is a fast-forward, that `ci-ok` passed on
   the exact SHA, shows what ships, asks for a yes, then pushes that SHA. An agent
   asks the user first and then passes `--yes` (without a terminal and without
   `--yes` the script refuses). CI must run on **push** to `dev` as well as on
   PRs, so the merged SHA itself has a green `ci-ok` before it's promoted.
9. **Versioning:** set the scheme from [references/versioning.md](references/versioning.md):
   semver marketing version plus a build number that only ever goes up, and bump
   **both** for every release candidate. Record where each lives for this stack.
10. **AI review:** set up the chosen reviewer(s) with
    [references/ai-review.md](references/ai-review.md). It stays advisory unless
    the user explicitly wants it required.
11. **Write `.product/workflow.md`** from the template: model, branches, every
    answer above (PRs, approvals, dismiss stale, merge methods, required check,
    promoter restriction, bypass), versioning, AI review.
12. **Push** (after confirmation) and verify the protection without test commits:
    - `gh api repos/<owner>/<repo>/rules/branches/<branch>` for each protected
      branch lists the rules GitHub now enforces there (REST "Get rules for a
      branch"). Compare them with the user's answers.
    - Re-run `scripts/apply-rulesets.sh ... --dry-run` with the recorded flags; every
      ruleset should say "would update" (none missing) with the same JSON.
    - If PRs are required, open the first real PR (e.g. the CI one) and check the
      merge box shows the expected requirements.

## Confirm before

- Creating the repository (and its visibility), and the first push.
- Turning on secret scanning and push protection.
- Applying or changing any ruleset, the default branch or merge settings.
- Installing a GitHub App, adding a repo secret for an AI reviewer, or anything
  that adds paid usage (Actions minutes, API tokens).
- Deleting or force-updating any branch.

## Done when

- `gh repo view <owner/name>` works and `origin` points at it.
- `gh api repos/<owner>/<name>/rulesets` lists exactly the rulesets for the chosen
  model and answers (no promoter ruleset if the user declined it).
- `gh api repos/<owner>/<repo>/rules/branches/<branch>` shows, for each protected
  branch, the approval count, merge methods, dismiss-stale setting and bypass the
  user chose.
- `.product/workflow.md` matches what was applied.

## Record

- `profile.yaml`: `ids.repo`, `workflow.branching`, `workflow.require_pr`,
  `workflow.required_approvals`, `workflow.ai_review`; `phases.source-control:
  in-progress` (or `done` if `issue-workflow` already ran or was declined).
- ADR (via `decision-record`): branching model, review policy and bypass, AI review choice.
- `status.md`: repo URL, model, what's still owed (status-check ruleset after
  `ci-pipeline` if the user chose one, AI reviewer install).

## Next

`issue-workflow` if it hasn't run, then `testing-strategy`, then `ci-pipeline`
(which re-runs step 7 with `--with-status-check` if the user chose a required check).
