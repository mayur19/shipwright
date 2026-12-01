---
name: next
description: Shows where a Shipwright project stands and runs the next step. Reads .product/profile.yaml and status.md, checks that finished phases really are finished, and recommends (or starts) the next skill. Use when the user asks "what's next", "where are we", "what should I do now", "continue", "resume the project", or returns to a Shipwright project after a break or from a different agent.
license: MIT
metadata:
  version: "0.1.0"
  phase: any
---

# Next

The router. Works out the next useful step from the project memory and hands off to
the right skill, so the user never has to remember the order.

## Reads / writes

- Reads: `.product/profile.yaml`, `.product/status.md`, the repo itself.
- Writes: `phases.*` only when it finds a phase marked wrongly (after confirming),
  plus a `status.md` entry.

## Before you start

If `.product/profile.yaml` is missing, run the `start` skill instead.

## Steps

1. Read `profile.yaml` and the three newest entries in `status.md`.
2. **Verify phases marked `done`.** Cheap checks only, no builds:

   | Phase | Evidence it is really done |
   |---|---|
   | `discover` | `.product/brief.md` exists with a sources section |
   | `validate` | `.product/validation.md` has a go/no-go line |
   | `stack` | `stack.mobile` and `stack.backend` set; `.product/stack.md` exists |
   | `foundation` | app source tree exists; `environments` is set |
   | `source-control` | `git remote -v` shows a remote; `workflow.branching` set |
   | `quality` | a CI workflow file exists in `.github/workflows/` |
   | `release` | release workflow or build scripts exist; `status.md` shows a build reached TestFlight / Play internal testing |
   | `distribution` | `status.md` records both store submissions |
   | `operate` | crash reporting SDK in dependencies; `.product/runbooks/` exists |
   | `monetize` | purchase or ads SDK present if `monetization.model` needs one; legal page URLs recorded |
   | `grow` | landing page URL recorded in `status.md` |

   If evidence is missing, tell the user what's missing and offer to reset that
   phase to `in-progress`. Don't reset without a yes.
3. **Pick the next phase:** the first phase in contract order that is `todo` or
   `in-progress`. Skip `admin` if `web-admin` is not in `product.platforms`.
   If the user asked for something specific, do that instead and say which
   earlier phases it would normally depend on.
4. **Check prerequisites** for the chosen phase:
   - `stack` needs `brief.md` (or a `skipped` discover phase).
   - `foundation` needs `stack.*`.
   - `quality` needs `source-control`.
   - `release` and `distribution` need the Apple and Google accounts. Ask whether
     they are approved.
   - `monetize` with IAP or subscriptions needs signed agreements and banking in both
     store consoles.
5. **Report** in this shape, no longer:

   ```
   <Product> · <stack or "stack not chosen"> · <team mode>
   Done: discover, validate, stack
   Now:  foundation → scaffold-project, then environments
   Why:  <one line>
   Open: <blocking items from status.md, max 3>
   ```

6. Ask: "Start `<skill>` now?" On yes, follow that skill's `SKILL.md`. If the
   skill is not installed, say so and name the install command from the
   Shipwright README.

## Phase → skills

| Phase | Skills, in order |
|---|---|
| discover | `market-research` |
| validate | `validate-idea` |
| stack | `stack-advisor` (writes ADRs with `decision-record`) |
| foundation | `scaffold-project`, `environments` |
| source-control | `git-strategy`, `issue-workflow` |
| quality | `testing-strategy`, `ci-pipeline` |
| release | `release-flow`, `release-build` |
| distribution | `store-submission` |
| operate | `observability`, `feature-flags`, `incident-runbook` |
| admin | `admin-dashboard` |
| monetize | `monetization`, `compliance` |
| grow | `launch-and-growth` |

Ongoing work after setup: `work-item` (implement one ticket the agreed way),
`decision-record` (any lasting choice), `release-flow` (every release).

## Done when

The user has a clear next step and either started it or said not now.

## Record

Append a `status.md` entry only if you changed a phase or the user made a
decision. Pure status checks leave no trace.
