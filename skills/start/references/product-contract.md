# The `.product/` contract

Shipwright skills run in different agents (Claude Code, Codex, Antigravity) that
share no conversation memory. They hand work to each other through files in the
user's repository, under `.product/`. Every skill reads what it needs from here
and writes its results back. Commit this folder; it is the project's memory.

## Layout

```
.product/
  profile.yaml      # machine-readable state: the only file skills parse
  brief.md          # idea, market research, competitors (with sources + dates)
  validation.md     # go/no-go scorecard, MVP scope, monetization model
  stack.md          # chosen stack, why, and the alternatives that were rejected
  workflow.md       # branching, review policy, environments, release cadence
  status.md         # human log: what was done, what's next, open questions
  decisions/        # ADRs: NNNN-short-title.md
  runbooks/         # incident, monitoring, admin-access and launch-day runbooks
```

## `profile.yaml` schema (version 1)

`templates/profile.yaml` in the `start` skill is the starting file. Rules:

- Unknown is `null`, never a guess. A skill that needs a `null` value asks the
  user or routes to the skill that decides it.
- Skills update only the keys they own (table below) and preserve everything else,
  including comments and key order.
- Exception: `start` may pre-fill `stack.*` and `ids.repo` with values it *detected
  in existing code and the user confirmed*, and may mark phases `skipped`/`done`
  for a project that is already past them. Those phases' owner skills may revise
  the values later.
- `phases.<phase>` is one of `todo`, `in-progress`, `done`, `skipped`.

| Key | Allowed values | Owner skill |
|---|---|---|
| `schema` | `1` | `start` |
| `product.name`, `product.slug`, `product.one_liner` | string | `start` |
| `product.platforms` | list of `ios`, `android`, `web-admin` | `start`, `stack-advisor`, `admin-dashboard` |
| `product.markets` | list of ISO country codes or `global` | `market-research` |
| `team.mode` | `solo`, `team` | `start` |
| `team.size` | integer | `start` |
| `team.skills` | list, e.g. `typescript`, `dart`, `swift`, `kotlin` | `start` |
| `stack.mobile` | `flutter`, `expo`, `native` | `stack-advisor` |
| `stack.backend` | `firebase`, `supabase`, `custom` | `stack-advisor` |
| `stack.admin` | `nextjs`, `none` | `stack-advisor` |
| `stack.ci` | `github-actions` | `stack-advisor` |
| `workflow.branching` | `trunk`, `promotion` | `git-strategy` |
| `workflow.require_pr` | `true`, `false` | `git-strategy` |
| `workflow.required_approvals` | integer, `0` allowed | `git-strategy` |
| `workflow.ai_review` | `none`, `claude`, `codex`, `both` | `git-strategy` |
| `workflow.issue_tracker` | `github`, `none` | `issue-workflow` |
| `environments` | list, e.g. `[dev, prod]` or `[dev, staging, prod]` | `environments` |
| `ids.ios_bundle_id`, `ids.android_package` | reverse-DNS string | `environments` |
| `ids.repo` | `owner/name` | `git-strategy` |
| `ops.crash_reporting` | `crashlytics`, `sentry`, or another tool name | `observability` |
| `ops.analytics` | `firebase-analytics`, `posthog`, or another tool name, or `none` | `observability` |
| `ops.config_source` | `firebase-remote-config`, `db-table`, or a vendor name | `feature-flags` |
| `release.cadence` | free text, e.g. `testers: on demand; prod: weekly` | `release-flow` |
| `release.close_issues_at` | `verified`, `released` | `release-flow` |
| `monetization.model` | `free`, `ads`, `iap`, `subscription`, `paid`, `hybrid` | `validate-idea` |
| `phases.*` | see above | the skill of that phase |

## Phases (in order)

| Phase key | Skills | Done when |
|---|---|---|
| `discover` | `market-research` | `brief.md` has competitors, demand signals and sources |
| `validate` | `validate-idea` | `validation.md` has a go/no-go and an MVP scope |
| `stack` | `stack-advisor` | `stack.*` set, `stack.md` written, ADR recorded |
| `foundation` | `scaffold-project`, `environments` | app builds and runs per environment |
| `source-control` | `git-strategy`, `issue-workflow` | branch rules applied as the user chose |
| `quality` | `testing-strategy`, `ci-pipeline` | CI runs tests on every PR or push |
| `release` | `release-flow`, `release-build` | a signed build reached TestFlight and Play internal testing |
| `operate` | `observability`, `feature-flags`, `incident-runbook` | crashes reported, kill switch and forced-update gate work, runbook exists |
| `monetize` | `monetization`, `compliance` | purchases verified server-side (if any); data inventory done; legal pages live |
| `distribution` | `store-submission` | both store listings submitted for review |
| `admin` | `admin-dashboard` | optional; console deployed or phase `skipped` |
| `grow` | `launch-and-growth` | landing page live, launch checklist done |

Why this order: store review needs the legal pages, the data inventory and (for
paid apps) working purchases from `monetize`. The forced-update gate and crash
reporting from `operate` must ship in the **first** store build, or old installs
can never be forced to update and early crashes go unseen. `release` comes first
because both of those are tested on TestFlight and Play internal builds.

Phases may run out of order when the user asks. `next` recommends the earliest
phase that is not `done` or `skipped`, and says when a prerequisite is missing.

## Files in the user's repo (outside `.product/`)

Skills put working files where the product's code lives, so they're versioned and reviewed like code:

| Path | Written by |
|---|---|
| `AGENTS.md`, `CLAUDE.md`, `README.md` | `scaffold-project` |
| `.github/workflows/`, `.github/rulesets/`, `.github/ISSUE_TEMPLATE/`, `.github/pull_request_template.md` | `ci-pipeline`, `git-strategy`, `issue-workflow` |
| `scripts/` (apply-rulesets, promote, check-coverage, labels) | `git-strategy`, `scaffold-project`, `issue-workflow` |
| `.github/workflows/release-*.yml` | `release-build` |
| `.github/workflows/flags-hygiene.yml`, `scripts/check_flags.py` | `feature-flags` |
| `docs/testing.md` | `testing-strategy` |
| `docs/release-checklist.md` | `release-flow` |
| `docs/release-build.md` (where signing secrets live; never the values) | `release-build` |
| `docs/tracking-plan.md` | `observability` |
| `docs/flags.md` | `feature-flags` |
| `docs/monetization.md` | `monetization` |
| `docs/legal/` (incl. `data-inventory.md`: the single SDK and data inventory) | `compliance` |
| `docs/growth/` | `launch-and-growth` |
| `store/` (listing metadata, review notes; privacy answers are derived from `docs/legal/data-inventory.md`) | `store-submission` |

Shared files have one owner. Others append a section and never overwrite it:
`.product/runbooks/launch-day.md` is owned by `incident-runbook`;
`docs/legal/data-inventory.md` by `compliance`; the forced-update gate
(`ios_`/`android_min_supported_build`, `ios_`/`android_latest_build`) by `feature-flags`.

## `status.md` format

Newest entry first. One entry per skill run:

```markdown
## 2026-12-01 — stack-advisor
- Done: chose Flutter + Supabase + no admin (ADR 0003)
- Next: scaffold-project
- Open: confirm Apple Developer account is enrolled (user)
```
