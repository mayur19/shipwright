# Workflow: <Product>

How code moves from an idea to production in this repo. Skills and people read
this before branching, opening a PR or releasing. Change it with a PR (and an ADR
for policy changes), never silently.

Last updated: YYYY-MM-DD

## Repository

- Repo: `<owner/name>` (<private/public>)
- Default branch: `<main | dev>`
- Merge method: squash only; branches deleted after merge
- Secret scanning + push protection: <on / not available on plan (checked YYYY-MM-DD)>

## Branching: `<trunk | promotion>`

<trunk>
- `main` is always releasable. Work on `<type>/<issue#>-<slug>` branches from `main`.
- PRs squash-merge into `main`. Releases are tagged `v<version>` on `main`.

<promotion>
- `dev` (integration, default) → `staging` (release candidate under QA) → `main` (production).
- Feature PRs squash-merge into `dev`. Nothing else merges anywhere.
- Promotion is fast-forward only, with `scripts/promote.sh dev staging` and
  `scripts/promote.sh staging main`, run by the promoter(s): `<login(s)>`.
- Hotfixes go through `dev` and are promoted like any change.

Branch names: `<type>/<issue#>-<slug>`, type ∈ feat, fix, refactor, docs, test, chore, perf, ci.
Commits: `<type>: <description>`.

## Review policy (the user's choice)

| Setting | Value |
|---|---|
| PR required on protected branch(es) | <yes / no> |
| Required approvals | <0 / 1 / 2> |
| Bypass | <none / owner `<login>` in pull-request mode> |
| Required check | `ci-ok` (aggregate). <applied YYYY-MM-DD / owed after ci-pipeline> |
| AI review | <none / claude / codex / both>; advisory |
| Who merges | <the author after green checks / a reviewer>; **coding agents never merge their own PRs** |

Rulesets live in `.github/rulesets/` and are applied with `scripts/apply-rulesets.sh`.

## Versioning

- Marketing version: semver. Build number: one integer, only goes up, shared by iOS and Android.
- Every release candidate bumps both.
- Lives in: `<file/setting for this stack>`. Remote build-number management: <yes / no>.

## Issue tracking

<Filled in by issue-workflow: tracker, labels, templates, board.>

## Release cadence

<Filled in by release-flow: how often staging is cut and production ships; the user's choice.>

## Environments

<Filled in by environments: the environment matrix, attestation, budgets, secret locations.>
