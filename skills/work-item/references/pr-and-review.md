# PRs and the review loop

## Size

Aim for a PR a reviewer can read in 15 minutes: roughly under 400 changed lines,
excluding generated files and lockfiles. Bigger means split the issue
(e.g. data layer first, UI second, each shippable or behind a flag).

## Title and body

- Title: `<type>: <outcome in user terms>`. It becomes the squash commit message.
- `Refs #<n>` on its own line. Use `Closes #<n>` only when `workflow.md` says
  issues close on merge (no QA gate).
- **What changed:** user-facing first, then technical.
- **How it was tested:** the commands you ran, the devices or simulators, the environment.
- **QA steps:** numbered, starting from opening the app, each with an expected
  result, naming the build and environment and any test account. Write them for
  someone who has never seen the code. A QA step like "check it works" is not a step.
- Screenshots or recordings for UI changes; before and after.

## Draft vs ready

Open as draft when CI is expensive or you expect several pushes; mark ready
(`gh pr ready <pr>`) when checks pass. Some AI reviewers skip drafts, so mark
ready when you want their review.

## CI failures

1. `gh pr checks <pr>` → find the failing check.
2. `gh run view <run-id> --log-failed` → read the actual error.
3. Reproduce locally with the same command; fix; push.
4. If it's flaky (passes on re-run, unrelated to the change), file an issue with
   the log and link it. Don't keep re-running.
5. If it fails on the base branch too, it's not yours: file it, mention it in the
   PR, and tell the user. Don't disable the check.

## Review comments (human and AI)

Read them all: `gh pr view <pr> --comments`, plus inline review threads on the
PR page or via `gh api repos/<owner>/<repo>/pulls/<pr>/comments`.

For each thread:

- **Valid:** fix it in a new commit; reply with what changed (commit SHA).
- **Partly valid:** fix the valid part; explain the rest.
- **Disagree:** reply with the reason and evidence (test, doc, spec). The reviewer
  or the user decides; don't argue in circles.
- **Out of scope:** file a new issue, reply with its link.
- Never resolve a thread without acting on it or answering it. Never dismiss a
  human's review.

AI reviewers (Claude, Codex) are advisory, but their comments get the same care.
They often find real bugs. If the same false positive keeps coming back, propose
a rule for `AGENTS.md`.

After addressing everything: push, wait for green, re-request review
(`gh pr edit <pr> --add-reviewer <login>` for humans), and summarise in one comment
what changed since the last review.

## Merging

Not your job. The user (or the reviewer the policy names) merges. Coding agents
never merge their own PRs, never enable auto-merge on them, never push to protected
branches, and never use bypass permissions, even if the account technically has them.
