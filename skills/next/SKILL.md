---
name: next
description: Shows where a Shipwright project stands and runs the next step. Reads .product/profile.yaml and status.md, checks that finished phases really are finished, and recommends (or starts) the next skill. Use when the user asks "what's next", "where are we", "what should I do now", "continue", "resume the project", or returns to a Shipwright project after a break or from a different agent.
license: MIT
metadata:
  version: "0.1.0"
  phase: any
---

# Next

The router. It works out the next useful step from the project memory and hands
off to the right skill, so the user never has to remember the order.

## Reads / writes

- Reads: `.product/profile.yaml`, `.product/status.md`, the repo itself.
- Writes: `phases.*` only when it finds a phase marked wrongly (after confirming),
  plus a `status.md` entry when something changed.

## Before you start

If `.product/profile.yaml` is missing, run the `start` skill instead.

## Ask the user

Usually nothing. Ask only when:

- **They asked for a specific phase** that skips unfinished prerequisites:
  "`<phase>` normally needs `<prereq>` first. Do it anyway, or do `<prereq>` first?"
  [recommend: prerequisites first, unless the user has a reason]
- **A phase marked `done` is missing its evidence** (step 2): "Reset `<phase>` to
  in-progress?" [recommend: yes]

## Steps

1. Read `profile.yaml` and the three newest entries in `status.md`.
2. **Verify phases marked `done`.** Cheap checks only, no builds:

   | Phase | Evidence it is really done |
   |---|---|
   | `discover` | `.product/brief.md` exists with a sources section |
   | `validate` | `.product/validation.md` has a decision line |
   | `stack` | `stack.mobile` and `stack.backend` set; `.product/stack.md` exists |
   | `foundation` | app source tree exists; `environments` is set |
   | `source-control` | `git remote -v` shows a remote; `workflow.branching` set |
   | `quality` | a CI workflow file exists in `.github/workflows/` |
   | `release` | `status.md` shows a build reached TestFlight / Play internal testing |
   | `operate` | crash reporting SDK in dependencies; `ops.config_source` set; `.product/runbooks/` exists |
   | `monetize` | `docs/legal/data-inventory.md` exists; legal page URLs recorded; purchase/ads SDK present if `monetization.model` needs one |
   | `distribution` | `status.md` records both store submissions |
   | `admin` | `admin/` exists and a deployed URL is recorded in `status.md` |
   | `grow` | landing page URL recorded in `status.md` |

   Ask before resetting anything (see Ask the user).
3. **Pick the next phase:** the first phase in contract order that is `todo` or
   `in-progress`. Skip `admin` if `web-admin` is not in `product.platforms`.
   If the user asked for something specific, do that instead.
4. **Check prerequisites** for the chosen phase:
   - `stack` needs `brief.md` and `validation.md` (or those phases `skipped`).
   - `foundation` needs `stack.*`.
   - `quality` needs `source-control`.
   - `release` needs the Apple and Google developer accounts. Ask if they're approved.
   - `operate` needs a build pipeline (`release`), so the gates can be tested on a
     TestFlight / Play internal build.
   - `monetize` with IAP or subscriptions needs paid-apps agreements, tax and
     banking completed in both store consoles.
   - `distribution` needs `operate` and `monetize` done. The first store build must
     carry crash reporting and the forced-update gate, and review needs the
     legal pages, the data inventory and working purchases.
5. **Report** in this shape, no longer:

   ```
   <Product> · <stack or "stack not chosen"> · <team mode>
   Done: discover, validate, stack
   Now:  foundation → scaffold-project, then environments
   Why:  <one line>
   Open: <blocking items from status.md, max 3>
   ```

6. Ask: "Start `<skill>` now?" On yes, follow that skill's `SKILL.md`. If the
   skill isn't installed, say so and point to the install section of the
   Shipwright README.

## Phase → skills (contract order)

| Phase | Skills, in order |
|---|---|
| discover | `market-research` |
| validate | `validate-idea` |
| stack | `stack-advisor` (records ADRs with `decision-record`) |
| foundation | `scaffold-project`, `environments` |
| source-control | `git-strategy`, `issue-workflow` |
| quality | `testing-strategy`, `ci-pipeline` |
| release | `release-flow`, `release-build` |
| operate | `observability`, `feature-flags`, `incident-runbook` |
| monetize | `monetization`, `compliance` |
| distribution | `store-submission` |
| admin | `admin-dashboard` (optional) |
| grow | `launch-and-growth` |

Ongoing work after setup: `work-item` (implement one ticket the agreed way),
`decision-record` (any lasting choice), `release-flow` (every release).

## Confirm before

- Changing any `phases.*` value (step 2 reset, or marking a phase `skipped`).
- Starting the next skill. The user says yes first (step 6). That skill's own
  Confirm-before rules then apply.

## Done when

The user has a clear next step and either started it or said not now.

## Record

Append a `status.md` entry only if you changed a phase or the user made a
decision. Pure status checks leave no trace.

## Next

The skill chosen in step 3, once the user agrees.
