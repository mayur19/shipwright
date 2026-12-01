# Hotfix lane

Use it only when production is broken for users (crash, data loss, payments,
security, store rejection) and the fix can't wait for the next scheduled release.
Everything else waits for the normal train.

The hotfix lane follows the same branch rules as every other change (the
`git-strategy` model in `workflow.md`). It is faster, not different: nobody
patches `main` directly, because then the SHA in production was never on the
integration branch, and the next release either loses the fix or conflicts.

## Remote mitigation first

Before building a hotfix, check whether a kill switch or remote config flag can
turn the broken feature off in minutes (`feature-flags`). Then fix calmly.

## Promotion branching (dev → staging → main)

1. **Open an issue** describing impact and how to reproduce. Severity in the title.
2. **Check what else is on `dev`.** List `origin/main..origin/dev`
   ([../scripts/rc-contents.sh](../scripts/rc-contents.sh) `<prod tag> origin/dev`).
   Anything there would ship with the hotfix, because promotion moves the whole
   branch. For each unreleased change, with the user: hide it behind a flag that is
   off in production, or revert it on `dev` through a PR (re-land it after the
   hotfix ships). Don't promote untested features under hotfix pressure.
3. **Branch from `dev`:** `git switch -c fix/<issue>-<slug> origin/dev`.
4. **Smallest possible fix**, test-first (a test that reproduces the bug), and a
   version bump: same marketing major/minor, next patch, next build number.
   Bump in the same PR if `workflow.require_pr` is true.
5. **PR into `dev`** with QA steps. CI must pass; reviews follow the user's
   policy in `workflow.md`.
6. **Expedited promotion** of the merged SHA, by fast-forward only, each step
   confirmed with the user:
   - `scripts/promote.sh dev staging --yes` (after the user's yes), then
     `release-build` for a staging/candidate build.
   - **QA the hotfix build** on a device if the QA gate in `workflow.md` is on
     (even under pressure: an untested hotfix can make things worse). Record it.
   - `scripts/promote.sh staging main --yes` (after the user's yes).
7. **Backend first** if the fix includes server changes; then release the app
   (expedited review can be requested from Apple for critical fixes; check the
   current process).
8. **Tag** `v<version>` on the promoted SHA and publish the release notes; close
   the issue per policy. Re-land anything you reverted in step 2 through normal PRs.
9. **Write a short post-incident note** in `status.md` (or a postmortem via
   `incident-runbook`): what broke, why tests missed it, what test now covers it.

No back-merge is needed: the fix entered through `dev`, so every branch has it.

## Trunk branching (main + tags)

1. **Open an issue** (as above).
2. Unreleased work on `main` should already be behind flags (trunk keeps `main`
   releasable). If something on `main` since the production tag must not ship,
   revert it through a PR first.
3. **Fix PR into `main`**, test-first, with the patch version and next build
   number, and QA steps. CI must pass; reviews follow the user's policy.
4. **QA the hotfix build** from the PR head or the new candidate tag, if the QA
   gate in `workflow.md` is on.
5. **Patch tag** `v<x.y.z+1>` on the merged commit (after confirmation) and
   publish the release; then release the app as in the promotion lane, step 7.
6. Post-incident note, as above.

## Server-only hotfix

If only the backend is broken, fix and deploy the backend through the same PR +
QA path; the app release isn't needed. Keep it backward compatible with every app
build in the field ([backend-compat.md](backend-compat.md)).
