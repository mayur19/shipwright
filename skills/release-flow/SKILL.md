---
name: release-flow
description: Runs the release process for an iOS and Android app from merged PRs to production. Agrees the cadence, cuts release candidates (fast-forward dev to staging or a tag on trunk), bumps the marketing version and build number for every candidate, generates release notes from merged PRs, creates a GitHub pre-release, walks QA of every included issue using its PR's QA steps and records pass or fail, promotes only fully verified releases, orders backend deploys before app releases with a minimum-supported-build gate, uses Play staged rollout and App Store phased release, and handles hotfixes. Use when the user says "cut a release", "release candidate", "RC", "promote to staging", "promote to main", "ship to production", "release notes", "version bump", "QA the release", "hotfix", "staged rollout", "phased release", "release cadence", or at the release phase.
license: MIT
metadata:
  version: "0.1.0"
  phase: release
---

# Release flow

Shipping is a process, not a button. This skill turns "a pile of merged PRs" into a
release users can trust: a numbered candidate, notes that say what changed, every
change verified on a real build, the backend ready before the app needs it, and a
gradual rollout that can be stopped. It runs once to set the process up and again
for every release.

## Reads / writes

- Reads: `profile.yaml` (`workflow.branching`, `workflow.issue_tracker`,
  `environments`, `stack.*`, `ids.repo`), `.product/workflow.md`, `docs/testing.md`
  (E2E flows), merged PRs and their linked issues on GitHub.
- Writes: a `## Releases` section in `.product/workflow.md` (cadence, branches,
  tags, rollout and close policy), `docs/release-checklist.md` (from
  [templates/release-checklist.md](templates/release-checklist.md)), per release a
  GitHub release with notes (from [templates/release-notes.md](templates/release-notes.md))
  and QA records on issues (from [templates/qa-record.md](templates/qa-record.md)),
  version bumps in the app.
- Owns keys: `phases.release` (shared with `release-build`; set `in-progress` here,
  `release-build` sets `done` when a signed build reaches TestFlight and Play internal testing).

## Before you start

- If `.product/profile.yaml` is missing, tell the user to run the `start` skill.
- If `workflow.branching` is `null`, run `git-strategy` first. The flow differs
  for `promotion` (dev → staging → main) and `trunk` (main + tags).
- If CI doesn't exist yet, run `ci-pipeline` first. Never cut a candidate from a
  red commit.
- If `environments` has no staging/dev build that testers can install, note it:
  QA then happens on the internal-testing build from `release-build`.
- **Setup or release?** If `workflow.md` has no `## Releases` section, do the
  one-time setup (Ask + steps 1–3). Otherwise skip to the per-release steps.

## Ask the user

One-time setup, in one message:

1. **Cadence.** [Recommend: ship to testers whenever a batch of merged work is
   ready (e.g. every few days), and to production on a fixed rhythm (e.g. weekly,
   same weekday). A rhythm makes releases boring, and small releases are easy to
   QA and easy to roll back.]
2. **When to close issues.** [Recommend: close when the release reaches production
   users. Alternative: close at "QA verified" on staging, if the user tracks
   "done" as "verified". Either way, record which.]
3. **Rollout.** [Recommend: Play staged rollout starting small (e.g. 5–20%) and
   App Store phased release on, so a bad build reaches few people and can be paused.
   Look up the current Play and App Store options at run time.]
4. **Minimum supported build gate.** [Recommend: yes, add a server-controlled
   minimum build number that the app checks at start-up and uses to show an
   "update required" screen. Without it you can never retire an old, broken or
   insecure client.]
5. **Who QAs.** [Recommend: the person who didn't write the change, on a real
   device; solo founders QA their own, the next day.]

## Steps

**One-time setup**

1. Read the branching model in `workflow.md` and the matching reference:
   `promotion` → [references/promotion.md](references/promotion.md);
   `trunk` → [references/trunk.md](references/trunk.md). Agree the tag format
   (default `v<version>` for production, `v<version>-rc<build>` for candidates).
2. Write the `## Releases` section of `workflow.md` (cadence, close policy,
   rollout, gate, hotfix lane) and copy the checklist template to
   `docs/release-checklist.md`, filled in for this stack and backend.
3. If the user wants the minimum-build gate and the app has none, open a ticket
   for it (or implement it through the normal PR flow) following
   [references/backend-compat.md](references/backend-compat.md). It must ship in a
   build *before* you ever need it.

**Per release candidate**

4. **Check the integration branch is green** (CI passed on its head commit) and
   list what would ship with [scripts/rc-contents.sh](scripts/rc-contents.sh)
   (`<last release tag>..<integration branch>`): PRs, linked issues, and any PR
   missing QA steps. Show the list; the user removes anything not ready (revert
   or hold it).
5. **Bump the version: marketing version AND build number, for every candidate**,
   via a PR (see [references/versioning.md](references/versioning.md)). Each
   candidate gets a unique, increasing pair, so testers, crash reports and the
   stores never confuse two builds. The build number must be higher than any build
   ever uploaded to either store.
6. **Cut the candidate.** Promotion: fast-forward `staging` to the integration
   head. Trunk: tag the commit on `main`. Fast-forward keeps one commit identity
   across branches, so what was tested is exactly what ships.
7. **Release notes and pre-release.** Create a GitHub pre-release at that commit
   with notes generated from merged PRs, then edit them into the
   [templates/release-notes.md](templates/release-notes.md) shape (user-facing
   "What's new" plus the internal list):
   `gh release create <tag> --target <sha> --prerelease --generate-notes --notes-start-tag <previous tag>`.
8. **Deploy the backend to staging first**, if the candidate includes backend
   changes, and confirm the deployed version. Then hand off to `release-build` for
   the candidate's tester builds.
9. **QA every included issue** on the installed candidate build, using the "QA
   steps" from each PR. Record the result on the issue with
   [templates/qa-record.md](templates/qa-record.md): build tested, device, OS,
   pass/fail, evidence. Run the E2E flows from `docs/testing.md` once per platform.
   **Never skip staging QA, and never infer a waiver** ("it's tiny", "they're busy").
   Only the user can waive, explicitly, per release, and the waiver is recorded.
10. **Failures.** A failed item gets a fix PR (or is reverted), then a **new
    candidate** from step 4 with a new version and build. Never patch a build that
    testers already have.

**Promote to production**

11. **Gate:** every included issue is Verified (or explicitly waived by the user),
    CI is green on the candidate commit, and the backend is compatible with every
    app build still in use ([references/backend-compat.md](references/backend-compat.md)).
12. **Backend first:** deploy backend changes to production and confirm them
    *before* the app release goes out. New server code must still serve the old app.
13. **Promote the code.** Promotion: fast-forward `main` to the candidate commit.
    Trunk: create the production tag on the candidate commit. Then create the
    non-prerelease GitHub release `v<version>`.
14. **Release the app** with `release-build` (production binaries if they differ
    from the candidate's) and `store-submission` (review, then staged rollout and
    phased release per [references/rollout.md](references/rollout.md)). Watch crash
    and error rates before widening the rollout.
15. **Close out:** close shipped issues per the agreed policy, with a comment
    naming the release; update `status.md`.

**Hotfix** (production is broken): follow [references/hotfix.md](references/hotfix.md).
Branch from `main`, PR to `main`, QA the hotfix build, fast-forward, and sync
`main` back into the integration branch the same day.

## Confirm before

- Every push: version-bump PRs, fast-forwarding `staging` or `main`, pushing tags.
- Creating or editing GitHub releases (visible to collaborators, public on public repos).
- Every backend deploy to staging or production.
- Every store upload, submission, rollout increase, pause or halt.
- Closing issues; skipping any QA item (only on the user's explicit waiver).

## Done when

- Setup: `workflow.md` has a `## Releases` section and `docs/release-checklist.md` exists.
- Per candidate: tag + pre-release exist with notes; version and build are higher
  than the previous candidate's; every included issue has a QA record.
- Per production release: `main` (or the production tag) points at the verified
  candidate commit; the backend was deployed first; the release is published;
  shipped issues are closed per policy.

## Record

- `profile.yaml`: `phases.release: in-progress` (`release-build` sets `done`);
  set `release.cadence` and `release.close_issues_at` at setup.
- ADR (via `decision-record`) for the cadence, close policy, rollout and the
  minimum-build gate (once, at setup).
- `status.md` per release: version + build, tag, included issues with QA result,
  backend deploy, rollout state, what's next. If a waiver was given, record who and why.

## Next

`release-build` for the binaries, then `store-submission` for review and rollout.
After launch, `observability` and `incident-runbook`.
