---
name: ci-pipeline
description: Writes the GitHub Actions CI workflow for a Flutter, React Native with Expo, or native SwiftUI and Kotlin app with a Firebase, Supabase or custom backend and an optional Next.js admin. One aggregate required check (ci-ok) runs only the components a PR touched, fails fast on draft PRs, cancels superseded runs, caches dependencies, uses least-privilege permissions and pinned actions, and keeps expensive macOS runners out of everyday PRs. Optionally makes ci-ok a required check, matching the user's branch policy. Use when the user says "set up CI", "GitHub Actions", "pipeline", "run tests on every PR", "required checks", "ci-ok", "CI is slow", "CI costs too much", "workflow file", or at the quality phase after testing-strategy.
license: MIT
metadata:
  version: "0.1.0"
  phase: quality
---

# CI pipeline

CI is the robot that runs the analyzer and the tests on every change, so broken
code never reaches the main branch unnoticed. This skill writes one workflow with
one stable check, `ci-ok`, that branch protection (if the user wants it) can require.
It runs only what a change touched, so docs-only PRs finish in seconds and the
monthly Actions bill stays small.

## Reads / writes

- Reads: `profile.yaml` (`stack.*`, `workflow.*`, `environments`, `ids.repo`,
  `team.mode`), `.product/workflow.md` (branching and protection choices),
  `docs/testing.md` (the commands from `testing-strategy`), the repo layout.
- Writes: `.github/workflows/ci.yml` (from a template), optionally a
  `.github/dependabot.yml`, a "CI" section in `docs/testing.md`, an ADR.
- Owns keys: `phases.quality` (shared with `testing-strategy`; this skill sets `done`).
- Does not own: branch protection policy (`git-strategy` records it in
  `workflow.md`; this skill only applies the required check if that policy says so).

## Before you start

- If `.product/profile.yaml` is missing, tell the user to run the `start` skill.
- If `stack.*` is `null`, run `stack-advisor` first. `stack.ci` must be `github-actions`.
- If there are no tests yet, run `testing-strategy` first. CI that only runs a
  build gives false confidence.
- If the repo has no GitHub remote (`ids.repo` is `null`), write the workflow
  anyway, and apply the required check later, after `git-strategy` creates the repo.
- Inventory `.github/workflows/`. If CI already exists, audit it against the
  checklist in [references/ci-ok-pattern.md](references/ci-ok-pattern.md) and
  propose changes instead of replacing it.
- Run every command from `docs/testing.md` locally first. CI should run commands
  that already pass on a laptop; debugging a command for the first time in CI is slow.

## Ask the user

Ask in one message:

1. **When CI runs.** [Recommend: on every PR to the integration branch, plus on
   push to the integration branch (and `staging`/`main` if `workflow.branching` is
   `promotion`), so each promotion starts from a green commit.]
2. **Make `ci-ok` a required check?** Don't ask again if `workflow.md` already
   records the answer (`git-strategy` asks it). If it doesn't, ask [Recommend:
   **yes** if PRs are required: red code can't land; no if they push directly,
   where CI still reports on every commit] and record the answer in `workflow.md`.
   Never tighten protection beyond what they chose.
3. **iOS on PRs** (only matters for `stack.mobile: native`). [Recommend: run iOS
   tests on macOS only when iOS code changed. For Flutter and Expo, don't use macOS
   runners on PRs at all; the iOS build is compiled at release time by
   `release-build`. macOS minutes are billed at a large multiple of Linux minutes.]
4. **Dependency update PRs** (Dependabot for actions and packages)? [Recommend:
   yes, weekly, grouped, so action and package versions don't silently rot.]

## Steps

1. **Pick the template** for `stack.mobile` and copy it to `.github/workflows/ci.yml`:
   - `flutter` → [templates/ci-flutter.yml](templates/ci-flutter.yml), details in [references/flutter.md](references/flutter.md)
   - `expo` → [templates/ci-expo.yml](templates/ci-expo.yml), details in [references/expo.md](references/expo.md)
   - `native` → [templates/ci-native.yml](templates/ci-native.yml), details in [references/native.md](references/native.md)
2. **Fit it to the repo, and match the project's package manager.** Use the
   lockfile that exists in each folder (`pnpm-lock.yaml` → pnpm,
   `package-lock.json` → npm, `yarn.lock` → yarn): set the setup action's `cache`,
   `cache-dependency-path` and install/run commands to that manager. The admin job
   ships for pnpm (what `admin-dashboard` scaffolds) and reads `admin/.nvmrc`.
   Edit the `paths-filter` filters and `working-directory`
   values to the real layout (root app or `app/`, `packages/`, `server/`,
   `supabase/`, `admin/`). Keep the backend job for `stack.backend` and delete the
   other two, following [references/backends.md](references/backends.md). Delete the
   `admin` job if `stack.admin` is `none`. Remove deleted jobs from `ci-ok`'s `needs`.
   Set the `push` branches to the user's integration and promotion branches.
3. **Keep the `ci-ok` pattern intact** ([references/ci-ok-pattern.md](references/ci-ok-pattern.md)):
   - one aggregate job named exactly `ci-ok` with `if: always()`, needing every
     other job, that fails if any needed job failed or was cancelled;
   - path selection *inside* the workflow (a `changes` job), never with workflow-level
     `paths:` filters, because a required check that never starts stays "pending"
     and blocks the merge forever;
   - a draft-PR guard that **fails** `ci-ok` (component jobs skip to save minutes).
     A skipped required check counts as passing, so skipping would let a draft merge.
4. **Check the safety settings** in the template stay as they are: top-level
   `permissions: contents: read` (raise per job only where needed); `concurrency`
   per PR/ref with `cancel-in-progress: true`; dependency caching; `timeout-minutes`
   on every job; action versions pinned to a major tag. Look up each action's
   current major version on its GitHub releases page and update the template's tags
   if a newer major exists; record the date. Never put a secret inline; CI for PRs
   needs no secrets at all (see [references/security.md](references/security.md)).
5. **Coverage gates.** Add the coverage-threshold steps the user chose in
   `testing-strategy` (the per-module commands in `docs/testing.md`).
6. **Dependabot (if yes):** copy [templates/dependabot.yml](templates/dependabot.yml)
   to `.github/dependabot.yml`, keep the `github-actions` entry and the stack's
   ecosystems (check the Dependabot docs for supported names, e.g. `swift`), and
   fix the directories. For Expo, upgrade SDK-bound packages with
   `npx expo install --fix` rather than accepting Dependabot bumps blindly.
7. **Validate before pushing.** Parse the YAML (`python3 -c "import yaml,sys;yaml.safe_load(open(sys.argv[1]))" .github/workflows/ci.yml`
   or `actionlint` if installed). Run each job's commands locally once more.
8. **Push a branch and open a PR** (after the user confirms) to prove the
   workflow: `ci-ok` passes; a docs-only change skips the components and still
   passes; a draft PR fails `ci-ok` with the "mark ready for review" message.
9. **Required check (only if `workflow.md` records that the user chose one).**
   `git-strategy` owns the rulesets; this step only re-runs its script with the
   status-check ruleset added. Use the exact flags recorded in `workflow.md`, plus
   `--with-status-check`; run with `--dry-run` first and show the JSON:
   ```bash
   scripts/apply-rulesets.sh --repo <owner/name> --model <trunk|promotion> \
     --require-pr <...> --approvals <N> --bypass-user <...> --merge-methods <...> \
     --dismiss-stale <...> [--restrict-promotion <...>] --with-status-check --dry-run
   ```
   Then re-run without `--dry-run` after the user confirms. `ci-ok` must have
   reported at least once (step 8) before you require it. If `scripts/apply-rulesets.sh`
   is missing because `git-strategy` didn't run, run `git-strategy` (it asks the
   policy and installs the script with its ruleset JSON); don't write a separate
   protection script here. If the plan doesn't support rulesets on a private repo,
   the API returns an error; tell the user and record it. Update the "Required
   check" row in `workflow.md` with the date applied.
10. **CI on promotion.** If CI runs only on PRs and the user promotes by
    fast-forward, the `push` trigger on the promotion branches gives each promoted
    commit a run. `release-flow` checks it is green before promoting further.
11. **Cost note.** Read [references/cost.md](references/cost.md), look up the
    current runner minute rates and the plan's included minutes on GitHub's billing
    docs, and write a one-paragraph estimate into the CI section of `docs/testing.md`
    with the date checked.

## Confirm before

- Pushing the branch and opening the PR that adds the workflow.
- Creating or changing a ruleset / branch protection (`apply-rulesets.sh --with-status-check`).
- Adding any secret to the repository or an environment.
- Enabling larger or paid runners, or macOS jobs on every PR.

## Done when

- `.github/workflows/ci.yml` parses, and on a real PR: `ci-ok` succeeded, the
  touched components ran their analyze/lint/typecheck and tests, and untouched
  components were skipped.
- A draft PR shows `ci-ok` failed with the draft message (or the user waived this check).
- If the user chose it, `ci-ok` is a required check on the protected branches
  (verify with `gh api repos/<owner>/<repo>/rules/branches/<branch>`).
- No secret appears in the workflow; top-level permissions are read-only.

## Record

- `profile.yaml`: `phases.quality: done`.
- ADR (via `decision-record`): the CI triggers, the path-selection layout, the
  required-check decision and the macOS policy.
- `status.md`: the PR that proved CI, typical run time, whether `ci-ok` is required,
  cost estimate with date, "Next: release-flow".

## Next

`release-flow`, then `release-build`.
