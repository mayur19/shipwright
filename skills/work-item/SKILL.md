---
name: work-item
description: Implements exactly one GitHub issue the way the project agreed. Reads the issue and its acceptance criteria, branches from the integration branch named in .product/workflow.md, writes tests first for logic, keeps the diff minimal and in scope, files new findings as new issues, runs the project's local checks (analyze, lint, typecheck, tests) for the stack, opens a pull request with Refs and QA steps, then fixes CI failures and answers human and AI review comments until the PR is ready. Never merges its own PR and never uses production credentials. Use when the user says "work on issue 42", "implement #42", "pick up the next ticket", "fix this bug", "build this feature", "open a PR for this", "address the review comments", or "CI is failing on my PR".
license: MIT
metadata:
  version: "0.1.0"
  phase: any
---

# Work item

One issue, one branch, one focused PR. This is the everyday loop. It is also where
discipline slips: scope grows, tests come later, and a "quick fix" lands
unreviewed. This skill keeps each change small, tested, linked to its issue and
easy for a human to verify.

## Reads / writes

- Reads: the issue (`gh issue view <n>`), `.product/workflow.md` (integration
  branch, review policy, closing rule), `AGENTS.md`, `profile.yaml`
  (`stack.*`, `workflow.*`, `ids.repo`).
- Writes: code and tests on a branch, a PR, comments on the issue and PR, new
  issues for out-of-scope findings.
- Owns keys: none. Doesn't change `profile.yaml`.

## Before you start

- If `.product/workflow.md` is missing, run `git-strategy` (and `issue-workflow`)
  first, or ask the user which branch to target and whether PRs are required.
- Read the issue in full, including comments. If it has no acceptance criteria,
  or they're ambiguous, **stop and propose criteria** in an issue comment (after
  the user agrees), rather than guessing. Building the wrong thing is the most
  expensive bug.
- Check the issue isn't already assigned or `status:in-progress` with someone else,
  and that there's no open PR for it (`gh pr list --search "<n>"`).
- Work with dev credentials only. If a step seems to need production access, stop
  and hand that step to the user.

## Ask the user

Only when unclear. Otherwise proceed:

1. **Which issue?** If not given, offer the top `status:ready` issues by priority
   (`gh issue list --label status:ready`) and let the user pick.
2. **Draft PR or ready PR?** [**draft** if CI is slow or costly and the work will
   take several pushes; **ready** for small changes]
3. **Anything ambiguous in the acceptance criteria** (one question each, with your
   proposed answer).

## Steps

1. **Claim it** (after the user confirms). Comment on the issue that work has started and set
   `status:in-progress` (if the repo uses status labels).
2. **Branch** from the latest integration branch in `workflow.md` (`main` for trunk,
   `dev` for promotion):
   ```bash
   git fetch origin
   git switch -c <type>/<issue#>-<short-slug> origin/<integration-branch>
   ```
   `<type>` is one of feat, fix, refactor, docs, test, chore, perf, ci.
3. **Plan in five lines** in your head or in a PR draft: which files, which tests,
   what is out of scope. If the plan touches more than one feature or seems over
   ~400 changed lines, propose splitting the issue first.
4. **Tests first for logic.** For a bug: write a test that reproduces it and watch
   it fail. For a feature: write tests for the acceptance criteria in the domain
   / core module, watch them fail, then implement. UI-only changes get widget or
   component tests where the project has them. Run the tests and see them pass.
5. **Implement the minimum** that meets the acceptance criteria, following
   `AGENTS.md`: immutable models, typed errors, localized strings, feature
   folders. No drive-by refactors, renames or repo-wide formatting. Format only
   the files you touched.
6. **New findings become new issues.** If you notice another bug, a needed
   refactor or a missing test outside this issue's scope, file it (search for
   duplicates first; the user confirms) and link it in the PR. Don't fix it here,
   and don't write it in a markdown file.
7. **Run the local checks** for the stack. The commands are in `AGENTS.md`;
   defaults are in [references/checks-by-stack.md](references/checks-by-stack.md).
   All must be clean before you push. If a check fails for a reason that existed
   before your change, confirm on the base branch, file it as an issue, and say
   so in the PR. Don't silence it.
8. **Commit** in small logical commits: `<type>: <description>`. Check
   `git diff --staged` for secrets, debug prints and unrelated files.
9. **Push and open the PR** (after confirmation):
   ```bash
   git push -u origin HEAD
   gh pr create --base <integration-branch> --title "<type>: <outcome>" \
     --body-file <filled-template> [--draft]
   ```
   Fill the repo's `.github/pull_request_template.md`, or
   [templates/pr-body.md](templates/pr-body.md) if there is none. It needs `Refs #<n>`
   (or `Closes #<n>` if `workflow.md` says so), what changed, how it was tested,
   and **QA steps** a tester can follow on a real build. See
   [references/pr-and-review.md](references/pr-and-review.md).
10. **Watch CI.** `gh pr checks <pr> --watch`. On failure, read the failing job's
    log (`gh run view <run-id> --log-failed`), reproduce locally, fix, push. Don't
    re-run blindly; a flaky test gets an issue.
11. **Address review comments**, human and AI alike, per
    [references/pr-and-review.md](references/pr-and-review.md): fix what's right,
    reply with reasons where you disagree, and push follow-up commits (no force-push
    once review has started, unless the user asks). Re-request review when done.
12. **Hand off.** When checks are green and comments are answered, mark the PR
    ready (if draft), set `status:in-review`, and tell the user it's ready for
    their merge decision. **Never merge your own PR, enable auto-merge on it, or
    push to a protected branch**, even if the rules would let you. Merging
    follows the review policy in `workflow.md`.

## Confirm before

- Pushing the branch and opening the PR.
- Posting comments on the issue or PR, including the step 1 claim comment
  (one yes for the claim is enough; review replies follow the user's go-ahead
  for the PR).
- Creating new issues for findings, or editing the issue's acceptance criteria.
- Any change outside the issue's scope, any new dependency, any migration or
  change to security rules or policies.
- Anything touching production: deploys, data, credentials. Those go to the user.

## Done when

- Every acceptance criterion is met and covered by a test or a QA step.
- Local checks are clean, and CI (`ci-ok` or the repo's checks) is green on the PR.
- The PR has `Refs #<n>`, what changed, how it was tested, and numbered QA steps
  with expected results.
- Every review thread is fixed or answered; out-of-scope findings are filed as issues.
- The user has been told the PR is ready; the PR is not merged by you.

## Record

- Issue comment: PR link and anything the tester must know.
- `status.md` (only if the project logs per-PR work there): one line with issue,
  PR and state.

## Next

Another `work-item`, or the release skills (`release-flow`) when the user is
ready to cut a release candidate.
