# Hotfix lane

Use it only when production is broken for users (crash, data loss, payments,
security, store rejection) and the fix can't wait for the next scheduled release.
Everything else waits for the normal train.

## Steps (promotion branching)

1. **Open an issue** describing impact and how to reproduce. Severity in the title.
2. **Branch from `main`**, not from `dev`: `git switch -c hotfix/<issue>-<slug> origin/main`.
   `dev` contains unreleased work that must not sneak into a hotfix.
3. **Smallest possible fix**, test-first (a test that reproduces the bug), and a
   version bump: same marketing major/minor, next patch, next build number.
4. **PR to `main`** with QA steps. CI must pass.
5. **QA the hotfix build** (`release-build` from the hotfix branch or PR head) on a
   device. Even under pressure: an untested hotfix can make things worse.
6. **Merge to `main`** in a way that keeps `main` linear, then fast-forward
   `staging` to `main` so the branches stay identical.
7. **Backend first** if the fix includes server changes; then release the app
   (expedited review can be requested from Apple for critical fixes; check the
   current process).
8. **Sync back the same day:** merge `main` into `dev` through a PR (or
   fast-forward `dev` if it has no new commits). Skipping this re-introduces the
   bug at the next release, because `dev` doesn't have the fix.
9. **Tag** `v<version>` and publish the release notes; close the issue per policy.
10. **Write a short post-incident note** in `status.md` (or a runbook via
    `incident-runbook`): what broke, why tests missed it, what test now covers it.

## Server-only hotfix

If only the backend is broken, fix and deploy the backend through the same PR +
QA path; the app release isn't needed. Keep it backward compatible with every app
build in the field ([backend-compat.md](backend-compat.md)).

## Remote mitigation first

Before building a hotfix, check whether a kill switch or remote config flag can
turn the broken feature off in minutes (`feature-flags`). Then fix calmly.
