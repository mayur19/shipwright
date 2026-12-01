# Trunk-based releases (main + tags)

Everything merges to `main`. Releases are **tags** on `main` commits, not branches.

## Cut a candidate

1. Confirm CI is green on the chosen `main` commit (usually the head).
2. Bump version + build (see [versioning.md](versioning.md)): via a PR if
   `workflow.require_pr` is true, otherwise a confirmed direct commit to `main`.
   That commit is the candidate.
3. Tag and pre-release it:

   ```bash
   sha=$(git rev-parse origin/main)
   gh release create "v1.4.2-rc57" --target "$sha" --prerelease \
     --generate-notes --notes-start-tag "<previous tag>"
   ```

4. Tester builds come from the tag, not from "whatever main is now", so the build
   is reproducible: `release-build` checks out the tag.

## Promote to production

Create the production tag on the **same commit** as the verified candidate:

```bash
gh release create "v1.4.2" --target "<candidate sha>" --notes-file release-notes.md
```

Work merged to `main` after the candidate is not in this release. That's the point:
production gets what was tested.

## Keeping main releasable

- Unfinished features hide behind feature flags (`feature-flags` skill), so `main`
  can be released at any time.
- If a merged change must be held back from a release, revert it on `main`
  (and re-land later) rather than cutting around it.

## Hotfixes on trunk

A fix PR into `main`, then a patch tag (`v1.4.3`) on the merged commit. Work on
`main` since the production tag is either behind flags or reverted first, so the
patch release ships only the fix. See [hotfix.md](hotfix.md).
