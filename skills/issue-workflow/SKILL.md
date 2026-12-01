---
name: issue-workflow
description: Sets up GitHub Issues as the single place for bugs, features, chores and findings. Installs issue forms (bug, feature, chore) with acceptance criteria, an issue template config, a label set (type, priority p0 to p3, area, status) created by a script, a pull request template with Refs, what changed, how it was tested and QA steps a tester can follow, and an optional GitHub Projects board. Use when the user says "set up issues", "issue templates", "bug report form", "labels", "PR template", "project board", "kanban", "how do we track bugs", "backlog", or at the source-control phase after git-strategy.
license: MIT
metadata:
  version: "0.1.0"
  phase: source-control
---

# Issue workflow

Bugs written in chat, notes or markdown files get lost, duplicated and never
verified. This skill makes the issue tracker the single source of truth: every bug,
idea and finding becomes an issue with acceptance criteria. Every PR then links an
issue and says how a tester can check it.

## Reads / writes

- Reads: `profile.yaml` (`ids.repo`, `stack.*`, `team.mode`, `workflow.*`),
  `.product/workflow.md`.
- Writes: `.github/ISSUE_TEMPLATE/{bug,feature,chore}.yml`,
  `.github/ISSUE_TEMPLATE/config.yml`, `.github/pull_request_template.md`,
  `scripts/create-labels.sh`, the **Issue tracking** section of `.product/workflow.md`,
  and (only if the user requires an issue per PR) an issues-first rule in `AGENTS.md`.
- Owns keys: `workflow.issue_tracker`, `phases.source-control` (shared with
  `git-strategy`; set `done` when both have run).

## Before you start

- If `.product/profile.yaml` is missing, tell the user to run the `start` skill.
- If `ids.repo` is `null`, run `git-strategy` first; issues need a GitHub repo.
- Check `gh auth status`. A Projects board needs the `project` scope
  (`gh auth refresh -s project`); ask the user to run that themselves.

## Ask the user

1. **Use GitHub Issues as the tracker?** [**yes**: it sits next to the code and PRs,
   `Refs #n` links them automatically, and every agent can read it with `gh`.
   Choose `none` only if the team already lives in another tracker; then the PR
   template links that tracker instead.]
2. **Areas** for `area:*` labels [proposed from the stack, e.g. `app`, `backend`,
   `ci`, `release`, `design`, plus `admin` if `stack.admin` is `nextjs`].
3. **Project board?** [**no** for solo, because labels and filters are enough;
   **yes** for teams, a simple Todo / In progress / In review / Done board]
4. **Blank issues allowed?** [**no**: forms make reporters give reproduction steps
   and acceptance criteria]
5. **Require an issue for every PR?** [**yes** for teams: every change has an
   owner, acceptance criteria and a place to record QA. **Optional** for solo: an
   issue for every one-line fix is ceremony; still file bugs and findings as issues]

## Steps

1. **Issue forms.** Copy [templates/ISSUE_TEMPLATE/](templates/ISSUE_TEMPLATE/) into
   `.github/ISSUE_TEMPLATE/`: `bug.yml`, `feature.yml`, `chore.yml` and
   `config.yml` (set `blank_issues_enabled` from the answer; point the contact link
   at the user's support channel or remove it). Edit the `area` dropdowns to the
   chosen areas. They use GitHub's issue-forms schema; check the GitHub docs
   ("Syntax for issue forms") if you change field types.
2. **Labels.** Copy [templates/create-labels.sh](templates/create-labels.sh) to
   `scripts/`, then run it (after confirmation; it changes the repo's labels):
   ```bash
   scripts/create-labels.sh --repo <owner/name> --area app --area backend --area ci
   ```
   It uses `gh label create --force`, so re-running updates colors and
   descriptions instead of failing. The label scheme and when to use each label
   are in [references/labels.md](references/labels.md). Ask before deleting
   GitHub's default labels; the script never deletes.
3. **PR template.** Copy [templates/pull_request_template.md](templates/pull_request_template.md)
   to `.github/pull_request_template.md`. The **QA steps** section is the important
   one: numbered steps a tester who never read the code can follow on a real build,
   with the expected result for each.
4. **Board (if yes).** Follow [references/board.md](references/board.md):
   `gh project create`, link it to the repo, add a Status field. Keep it to four
   columns; boards with ten columns go stale.
5. **Rule in `AGENTS.md` (only if the user requires an issue for every PR):**
   "Findings, bugs and ideas become GitHub issues (with acceptance criteria),
   never markdown bug lists or TODO files. Work that isn't in an issue doesn't get
   a PR. Only `status:ready` issues are picked up." Explain to the user why: a
   list in a file has no owner, no status, no link to the fix and no verification.
   If issues are optional, skip the rule and record "issue per PR: optional".
6. **Write the Issue tracking section** of `.product/workflow.md`: tracker,
   whether every PR needs an issue, label scheme, triage rule (who sets priority
   and when; the `status:ready` pick-up rule only if issues are required), the board URL if any, and
   how issues close (merged PR with `Refs` → verified → closed; see
   [references/writing-issues.md](references/writing-issues.md)).
7. **Seed the backlog** (after confirmation): offer to turn the MVP "Must" list in
   `.product/validation.md` into feature issues with acceptance criteria, using
   [references/writing-issues.md](references/writing-issues.md). Show the list
   first; create only what the user approves.
8. Commit the templates and script on a branch and open a PR (the repo's rules
   apply to this change too).

## Confirm before

- Creating or updating labels, creating issues, creating or linking a project board.
- Deleting any existing label or template (never by default).
- Pushing the branch and opening the PR.

## Done when

- The "New issue" page on GitHub shows the three forms (and no blank option if declined).
- `gh label list --repo <owner/name>` shows the type, priority, area, status and
  `flaky-test` labels.
- A test PR body is pre-filled with the template.
- `workflow.md` has the Issue tracking section with the issue-per-PR answer; if
  the answer was yes, `AGENTS.md` has the issues-first rule.

## Record

- `profile.yaml`: `workflow.issue_tracker`; `phases.source-control: done` if
  `git-strategy` has run.
- `status.md`: labels created, board URL, number of seeded issues.
- ADR only if the user chose a tracker other than GitHub Issues.

## Next

`git-strategy` if it hasn't run; otherwise `testing-strategy`, then
`ci-pipeline` (quality phase). For day-to-day work on an issue, use `work-item`.
