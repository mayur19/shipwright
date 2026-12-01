# Workflow: <Product>

How code moves from an idea to production in this repo. Skills and people read
this before branching, opening a PR or releasing. Change it with a PR (and an ADR
for policy changes), never silently.

Last updated: YYYY-MM-DD

## Repository

- Repo: `<owner/name>` (<private/public>)
- Default branch: `<main | dev>`
- Merge methods allowed: <squash / merge / rebase, as chosen>; branches deleted after merge
- Secret scanning + push protection: <on / not available on plan (checked YYYY-MM-DD)>

## Branching: `<trunk | promotion>`

<trunk>
- `main` is always releasable. Work on `<type>/<issue#>-<slug>` branches from `main`.
- PRs merge into `main` (allowed methods above). Releases are tagged `v<version>` on `main`.
- Hotfix: a fix PR into `main`, then a patch tag (`v<x.y.z+1>`).

<promotion>
- `dev` (integration, default) → `staging` (release candidate under QA) → `main` (production).
- Feature PRs merge into `dev` (allowed methods above). Nothing else merges anywhere.
- Promotion is fast-forward only, with `scripts/promote.sh dev staging` and
  `scripts/promote.sh staging main`. Pushes to `staging`/`main` restricted to a
  promoter: <yes, `<login(s)>` / no>.
- Hotfix: a fix PR into `dev`, then an expedited promotion dev → staging → main
  (fast-forward). Unreleased work already on `dev` is hidden behind a flag or
  reverted first. `main` is never patched directly.

Branch names: `<type>/<issue#>-<slug>`, type ∈ feat, fix, refactor, docs, test, chore, perf, ci.
Commits: `<type>: <description>`.

## Review policy (the user's choice)

| Setting | Value |
|---|---|
| PR required on protected branch(es) | <yes / no> |
| Required approvals | <0 / 1 / 2> |
| Dismiss stale approvals on push | <yes / no / n/a (0 approvals)> |
| Allowed merge methods | <squash / merge / rebase> |
| Bypass | <none / owner `<login>` in pull-request mode> |
| Required check | <`ci-ok` (aggregate), applied YYYY-MM-DD / `ci-ok`, owed after ci-pipeline / none (user's choice)> |
| Promoter-only pushes to staging/main | <yes: `<login(s)>` / no / n/a (trunk)> |
| AI review | <none / claude / codex / both>; advisory |
| Who merges | <the author after green checks / a reviewer>; **coding agents never merge their own PRs** |

Rulesets live in `.github/rulesets/` and are applied with `scripts/apply-rulesets.sh`.
Apply command with the flags that match this table (re-run it after any change):

```bash
scripts/apply-rulesets.sh --repo <owner/name> --model <trunk|promotion> \
  --require-pr <true|false> --approvals <N> --bypass-user <login|none> \
  --merge-methods <list> --dismiss-stale <true|false> \
  [--restrict-promotion <true|false> --promoter <login>] [--with-status-check]
```

## Versioning

- Marketing version: semver. Build number: one integer, only goes up, shared by iOS and Android.
- Every release candidate bumps both.
- Lives in: `<file/setting for this stack>`. Remote build-number management: <yes / no>.

## Issue tracking

<Filled in by issue-workflow: tracker, labels, templates, board.>

## Releases

<Filled in by release-flow: cadence, QA gate before production (yes/no), close policy, rollout, minimum-build gate, hotfix lane; the user's choices.>

## Environments

<Filled in by environments: the environment matrix, attestation, budgets, secret locations.>
