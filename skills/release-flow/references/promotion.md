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
# 2. staging can fast-forward (no commits on staging that dev lacks)
git merge-base --is-ancestor origin/staging origin/dev && echo "ff ok"
# 3. move staging (after the user confirms the push)
git push origin origin/dev:refs/heads/staging
```

Pushing `origin/dev:refs/heads/staging` without `--force` succeeds only if it is a
fast-forward, so it can't silently rewrite staging. If step 2 fails, someone
committed to staging directly: stop and ask how to reconcile (usually merge the
stray commit back into dev through a PR first).

If branch rules block direct pushes to `staging`/`main` for everyone, the user
either allows the release manager to bypass for fast-forwards or uses a PR with a
fast-forward-compatible merge. Ask; don't change protection yourself.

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
git fetch origin
git merge-base --is-ancestor origin/main origin/staging && echo "ff ok"
git push origin origin/staging:refs/heads/main      # after the user confirms
gh release create "v1.4.2" --target "$(git rev-parse origin/staging)" \
  --notes-file release-notes.md --title "1.4.2"
```

Promote `main` only to a commit that passed QA as a candidate. If `dev` moved on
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
| Same day as any production hotfix | sync `main` back into `dev` |
