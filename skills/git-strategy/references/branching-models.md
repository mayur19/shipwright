# Branching models

Shipwright offers exactly two. Both keep CI in front of every protected branch;
they differ in whether there is a staging gate between "merged" and "shipped".

## `trunk` (recommended for solo builders and early products)

```
feature/123-login ──PR──▶ main ──tag v1.4.0──▶ release build
```

- One long-lived branch: `main`. Work happens on short-lived branches named
  `<type>/<issue#>-<slug>` that live hours to a few days.
- PRs merge into `main` (with the methods the user allowed) once checks the user
  required pass (and approvals, if required).
- Releases are cut from a commit on `main` and tagged (`v<marketing>`; RC tags
  `v<marketing>-rc<build>`, e.g. `v1.4.2-rc57`). The `release-flow` skill builds from tags.
- Hotfix: a fix PR into `main`, then a patch tag (`v<x.y.z+1>`).
- Unfinished work hides behind feature flags (the `feature-flags` skill), not
  long-lived branches.

Why: the least ceremony that still keeps broken code out of `main`. Merge
conflicts stay small because branches are short.

## `promotion` (recommended when you want a staging QA gate)

```
feature/123-login ──PR──────▶ dev ──fast-forward──▶ staging ──fast-forward──▶ main
                                    │                      │                        │
                              dev backend           staging backend +           prod backend +
                                                    QA of the RC                store release
```

- Three long-lived branches at all times: `dev` (integration, default branch),
  `staging` (release candidate under QA), `main` (what's in production).
- Feature PRs merge into `dev`. Nothing else merges anywhere.
- **Promotion is a fast-forward push of an existing SHA**, never a merge or a PR
  merge: `scripts/promote.sh dev staging`, and after QA passes,
  `scripts/promote.sh staging main`. GitHub's PR merge button always makes a new
  commit (merge, squash or rebase), which would mean the SHA in production was
  never tested on staging.
- Because promotion fast-forwards, `dev`, `staging` and `main` are either identical
  or strictly ahead of each other. If `staging` is ever not an ancestor of `dev`,
  something was pushed to it directly; the script refuses and you investigate.
- Hotfix: a fix PR into `dev`, then an expedited promotion of that SHA
  dev → staging (fast QA) → main, by fast-forward. If `dev` already holds
  unreleased work, hide it behind a flag or revert it on `dev` first, so the
  hotfix promotion ships only the fix. Never patch `main` directly; it breaks the chain.
- If the user chose it, only the promoter account(s) can push to `staging` and
  `main`; the `promotion-release-push` ruleset enforces it.
- CI must run on **push** to `dev` (and ideally `staging`/`main`) so that the exact
  SHA being promoted has a green `ci-ok`.

Why: the build testers approved is the build users get, and `staging` always
shows what's about to ship.

## Choosing

| Question | trunk | promotion |
|---|---|---|
| Environments | `[dev, prod]` | `[dev, staging, prod]` |
| Team | solo / small | team, or solo who wants a QA pass |
| Release QA | on a TestFlight / internal build from a tag | on staging builds from `staging` |
| Overhead | lowest | one promotion command per release step |

Switching later is possible: trunk → promotion means creating `dev` and
`staging` from `main`, changing the default branch and re-applying rulesets.
Record the switch in an ADR.
