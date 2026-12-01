# The `ci-ok` pattern

## Why one aggregate check

Branch protection (rulesets) requires checks **by name**. If you require each
component job (`flutter`, `admin`, `supabase-db`...), then every time you add,
rename or split a job you must edit the protection settings. And a docs-only PR
either runs everything (slow, costly) or leaves required checks missing (blocked).
One job, `ci-ok`, that depends on all others solves both: protection names one
stable check, and the workflow decides internally what to run.

## How GitHub treats skipped and missing checks

From GitHub's "Troubleshooting required status checks" docs (re-check them if
behaviour seems different):

| Situation | What a required check shows |
|---|---|
| Job skipped by an `if:` condition | **Success** |
| Workflow not started because of workflow-level `paths:` / `paths-ignore:` | **Pending forever**, merge blocked |
| Job failed or cancelled | Failure |

Consequences built into the templates:

1. **Path selection lives inside the workflow** (`changes` job with
   `dorny/paths-filter`), so the workflow always starts and `ci-ok` always reports.
2. **`ci-ok` has `if: always()`** so it runs even when a dependency failed or was
   skipped, then fails explicitly if any needed job's result is not `success` or
   `skipped`. Without `always()`, a failed dependency makes `ci-ok` *skipped*, which
   counts as success.
3. **The draft guard fails instead of skipping.** If `ci-ok` were skipped for drafts,
   a required `ci-ok` would show success and a draft could merge. Component jobs
   skip for drafts (saves minutes); `ci-ok` fails with "mark ready for review". The
   `ready_for_review` trigger type re-runs CI when the PR leaves draft.
4. **`changes` must succeed.** If change detection itself fails, every component
   is skipped; `ci-ok` checks the `changes` result so that can't pass silently.
5. **Workflow edits run everything** (`ci` filter → `run_all`), because a broken
   workflow change could otherwise hide behind skipped jobs.

## Audit checklist for existing CI

- [ ] Exactly one required check name, and it's an aggregate job with `if: always()`.
- [ ] No workflow-level `paths:` filter on a workflow that produces a required check.
- [ ] Drafts: required check fails (not skipped) or the user accepted the risk.
- [ ] `permissions:` set at top level to read-only; jobs raise only what they need.
- [ ] `concurrency` with `cancel-in-progress: true` keyed by PR number or ref.
- [ ] Dependency caching on every setup action that supports it.
- [ ] `timeout-minutes` on every job (the default is hours; a hung job burns minutes).
- [ ] Actions pinned to a major version tag at least (or a full commit SHA if the
      user wants maximum supply-chain safety, with Dependabot to update them).
- [ ] No secrets used by `pull_request` jobs; no `pull_request_target` running PR code.
- [ ] macOS runners only where iOS code must compile or test, and only when it changed.
- [ ] Each component runs its analyzer/linter, type check (if any) and tests.

## Adding a component later

1. Add a filter under `changes` and an output for it.
2. Add the job with `needs: changes` and the `run_all || <filter>` condition.
3. Add the job to `ci-ok`'s `needs`. Protection settings don't change.
