# Incident response: <Product>

Open this first when something is wrong. Last reviewed: YYYY-MM-DD.
Dashboards and alerts: see `monitoring.md`. Flags: see `docs/flags.md`.

## Who

| Role | Person | Reach via | Backup |
|---|---|---|---|
| Incident lead | | | |
| Comms | | | |
| Fixer(s) | | | |

## Severity

| Level | This product's examples | Respond within (our promise) |
|---|---|---|
| SEV1 | <login down; core loop broken for most users; data exposed; purchases not granted; launch crash; leaked admin key; runaway bill> | <e.g. as soon as seen> |
| SEV2 | <one platform/OS crashing; push not delivered; sync delayed; paywall broken on one platform> | <e.g. same day> |
| SEV3 | <cosmetic; small share of users; noisy alert> | <e.g. next work session> |

Suspected personal-data exposure = SEV1. Notification duties for our markets: <from compliance>.

## Procedure

1. [ ] **Acknowledge**: note the UTC time and start a timeline (below or in an issue).
2. [ ] **Assess**: what's broken, for whom (platform, version, region), since when, still growing?
3. [ ] **Set severity** (round up when unsure).
4. [ ] **Stop the bleeding**: pull the fastest lever that works (table below). Log it.
5. [ ] **Communicate**: `comms.md` (SEV1 within the first hour; SEV2 if users notice).
6. [ ] **Fix**: ticketed PR, normal review rules unless the user's emergency policy says otherwise.
7. [ ] **Verify** on dashboards: the triggering signal is back to normal.
8. [ ] **Undo temporary levers** (re-enable flags, resume rollout) once safe.
9. [ ] **Close** with a resolved message.
10. [ ] **Postmortem** (SEV1/SEV2 always) from `postmortem-template.md` within <n> days.

## Levers (fastest first)

| # | Lever | Exactly how (this stack) | Takes effect in | Who may pull | Confirm-before |
|---|---|---|---|---|---|
| 1 | Kill switch | <flag key(s) → console/admin path> | <measured> | | yes in prod |
| 2 | Server-side config | <rate limit / endpoint disable / version block> | | | yes |
| 3 | Backend rollback | <command or console path, previous tag> | | | yes |
| 4 | Raise min supported build | <ios_/android_min_supported_build → path> | | | yes |
| 5 | Halt Play rollout / pause App Store phased release | <console paths> | | | yes |
| 6 | Fix + expedited review (Apple) | <form path> | hours–days | | yes |
| 7 | Remove from sale | <console paths> | hours | owner only | yes |

Not built yet: <levers + linked issues>

## Timeline (copy per incident)

| Time (UTC) | Who | What happened / what we did |
|---|---|---|
