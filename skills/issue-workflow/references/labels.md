# Label scheme

Four families, plus one standalone label. Every triaged issue has exactly one
`type:*`, one priority, at least one `area:*` and one `status:*`.

| Family | Labels | Set by |
|---|---|---|
| Type | `type:bug`, `type:feature`, `type:chore` | the issue form (automatic) |
| Priority | `p0`, `p1`, `p2`, `p3` | triage |
| Area | `area:<name>`, from the user's chosen areas | triage (the form's Area dropdown is a hint; dropdown answers don't apply labels) |
| Status | `status:needs-triage` → `ready` → `in-progress` → `in-review` → `verified` (plus `blocked`, `qa-failed`) | the person or agent moving the work |
| Flaky | `flaky-test` (with `type:chore` or `type:bug`) | whoever sees a test pass and fail on the same code; CI reruns that "fix" it hide real races |

## Priority meanings

| Label | Meaning | Response |
|---|---|---|
| `p0` | Production down, data loss, security hole, payments broken | Drop everything; hotfix; follow the incident runbook |
| `p1` | Major feature broken, or it blocks the next release | This release |
| `p2` | Normal bugs and planned features | Next few releases |
| `p3` | Polish, nice-to-have | When there's room |

Priority is the user's call. Agents may *propose* a priority in a comment but
don't set `p0`/`p1` themselves.

## Triage rule (write it in workflow.md)

- New issues arrive as `status:needs-triage`.
- Triage (the owner, or a rotating person on a team) adds priority, area and
  acceptance criteria, then moves the issue to `status:ready`.
- **Only if the user chose "require an issue for every PR":** only `status:ready`
  issues are picked up. An issue without acceptance criteria isn't ready, because
  nobody can verify it. If the user made issues optional, write that instead;
  `status:ready` is then a hint, not a gate.

## Closing

PR body says `Refs #n`, not `Closes #n`, when there's a QA gate: the issue stays
open until the change is verified on a test build (`status:verified`), then it's
closed. Without a QA gate (trunk, solo), `Closes #n` is fine. Write the choice
in `workflow.md`.
