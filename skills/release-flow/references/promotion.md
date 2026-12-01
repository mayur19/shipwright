# Promotion branching (dev → staging → main)

`dev` (or the integration branch named in `workflow.md`) collects merged PRs.
`staging` is the release candidate testers install. `main` is what production runs.
All three move **forward only, by fast-forward**: the commit tested on staging is
byte-for-byte the commit that ships, and the branches never diverge.

## Cut a candidate

```bash
git fetch origin
# 1. integration head is green
gh run list --branch dev --workflow CI --limit 1
# 2. move staging (the script checks fast-forward + ci-ok on the exact SHA,
#    shows what ships, and pushes). Ask the user first, then pass --yes.
scripts/promote.sh dev staging --yes
```

`scripts/promote.sh` (installed by `git-strategy`) never force-pushes: it refuses
if `staging` is not an ancestor of `dev`. If it refuses, someone committed to
staging directly: stop and ask how to reconcile (usually land the stray commit on
dev through a PR first). If the script is missing, install it from the
`git-strategy` skill's `templates/promote.sh` rather than pushing by hand.

If branch rules block your account from pushing to `staging`/`main` (the user
chose promoter-only pushes and you aren't the promoter), the promoter runs the
script. Ask; don't change protection yourself.

## Tag and pre-release

```bash
sha=$(git rev-parse origin/staging)
gh release create "v1.4.2-rc57" --target "$sha" --prerelease \
  --generate-notes --notes-start-tag "<previous release or rc tag>" \
  --title "1.4.2 (57) release candidate"
```

`--generate-notes` builds the list from merged PRs (configurable with
`.github/release.yml` categories by label). Edit the result into the
release-notes template so testers get a readable "What's new".

## Promote to production

```bash
scripts/promote.sh staging main --yes      # after the user confirms
gh release create "v1.4.2" --target "$(git rev-parse origin/main)" \
  --notes-file release-notes.md --title "1.4.2"
```

Promote `main` only to a commit that was cut as a candidate (and passed QA, if
the QA gate in `workflow.md` is on). If `dev` moved on
since the cut, that's fine: `main` takes the staging commit, not dev's head.

## CI on promoted commits

If CI runs on `push` to `staging` and `main` (the `ci-pipeline` default), each
fast-forward produces a run on the same commit. Confirm it is green before the
next step. If CI only runs on PRs, run it manually (`gh workflow run CI --ref staging`)
before promoting.

## Cadence example

| When | What |
|---|---|
| Whenever a batch is ready (e.g. twice a week) | cut a candidate, tester builds, QA |
| Fixed weekday (e.g. weekly) | promote the latest fully verified candidate to production |
| Production hotfix | fix PR into `dev`, then expedited promotion ([hotfix.md](hotfix.md)) |
