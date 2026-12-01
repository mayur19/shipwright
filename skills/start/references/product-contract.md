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
  runbooks/         # incident and launch-day runbooks (written by operate skills)
```

## `profile.yaml` schema (version 1)

`templates/profile.yaml` in the `start` skill is the starting file. Rules:

- Unknown is `null`, never a guess. A skill that needs a `null` value asks the
  user or routes to the skill that decides it.
- Skills update only the keys they own (table below) and preserve everything else,
  including comments and key order.
- `phases.<phase>` is one of `todo`, `in-progress`, `done`, `skipped`.

| Key | Allowed values | Owner skill |
|---|---|---|
| `schema` | `1` | `start` |
| `product.name`, `product.slug`, `product.one_liner` | string | `start` |
| `product.platforms` | list of `ios`, `android`, `web-admin` | `start`, `stack-advisor` |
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
| `distribution` | `store-submission` | both store listings submitted for review |
| `operate` | `observability`, `feature-flags`, `incident-runbook` | crashes reported, kill switch works, runbook exists |
| `admin` | `admin-dashboard` | optional; console deployed or phase `skipped` |
| `monetize` | `monetization`, `compliance` | purchases verified server-side; legal pages live |
| `grow` | `launch-and-growth` | landing page live, launch checklist done |

Phases may run out of order when the user asks. `next` recommends the earliest
phase that is not `done` or `skipped`, and says when a prerequisite is missing.

## `status.md` format

Newest entry first. One entry per skill run:

```markdown
## 2026-12-01 — stack-advisor
- Done: chose Flutter + Supabase + no admin (ADR 0003)
- Next: scaffold-project
- Open: confirm Apple Developer account is enrolled (user)
```
