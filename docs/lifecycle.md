# How Shipwright works

## One idea, twelve phases, one memory

```
idea ─► discover ─► validate ─► stack ─► foundation ─► source-control ─► quality
                                                                           │
   grow ◄─ admin (optional) ◄─ distribution ◄─ monetize ◄─ operate ◄─ release
```

Store submission comes late on purpose. Review needs the legal pages, the data
inventory and working purchases, and the first store build must already carry
crash reporting and the forced-update gate.

Each phase is one or more skills. You can run them in order (ask **"what's next?"**)
or jump to one directly ("set up CI for my app"). A skill that needs an earlier
decision asks you for it, or sends you to the skill that makes it.

## The `.product/` folder

Agents don't share memory with each other, so Shipwright keeps the project's memory
in files in your repository:

| File | Written by | Contains |
|---|---|---|
| `profile.yaml` | every skill (only its own keys) | machine-readable state: stack, workflow choices, environments, IDs, phase status |
| `brief.md` | `market-research` | competitors, review themes, demand signals, sources |
| `validation.md` | `validate-idea` | scorecard, go/no-go, MVP scope, monetization, kill criteria |
| `stack.md` | `stack-advisor` | chosen stack, why, alternatives, live facts checked |
| `workflow.md` | `git-strategy` | branching, review policy, environments, release cadence |
| `status.md` | every skill | dated log: done / next / open |
| `decisions/` | `decision-record` | ADRs for every lasting choice |
| `runbooks/` | `incident-runbook` (owner), others append | incident, monitoring and launch-day runbooks |

Commit it. It's how a teammate, or a different agent next month, catches up.

The full contract (every key, allowed values, which skill owns it) lives in the
`start` skill: `skills/start/references/product-contract.md`.

## Principles every skill follows

1. **You decide, the agent does.** Questions come with a recommended answer and a
   reason. The agent then does the work.
2. **Facts are checked live.** Prices, quotas, SDK versions and store rules change
   too often to bake in. Skills look them up and record the date.
3. **Nothing irreversible without a yes.** Pushes, deploys, uploads, spending,
   deletions and public posts always need your confirmation.
4. **Policy is yours.** Review requirements, approvals, protection strictness and
   release cadence are asked, never assumed.
5. **Write it down.** Lasting choices become ADRs; every skill run leaves a status entry.

## Switching agents mid-project

Install Shipwright in both agents (see the README), open the same repo, and say
"what's next?". The `next` skill reads `.product/` and continues.
