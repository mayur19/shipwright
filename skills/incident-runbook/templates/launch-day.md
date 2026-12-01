# Launch day: <Product> <version>

Launch date: YYYY-MM-DD · Go/no-go owner: <name> · Go/no-go time: <HH:MM UTC>

## Pre-flight

### T-7 days
- [ ] Release build approved in both stores; release set to manual / managed publishing
- [ ] Phased release (Apple) and staged rollout plan (Play) agreed: <steps>
- [ ] Restore drill done within the last quarter (`backup-restore.md`)
- [ ] Kill switches tested in staging; `min_supported_build` lever tested
- [ ] Alerts send to the right people; test alert received (`monitoring.md`)
- [ ] Budget alerts set; quotas / rate limits checked against expected launch traffic
- [ ] Comms translated and ready (`comms.md`); support inbox monitored
- [ ] Production reviewer/demo account still works

### T-1 day
- [ ] No deploys to production after <time> except fixes
- [ ] Backend: latest backup exists; on-call contacts confirmed
- [ ] Dashboards open and bookmarked: launch KPIs, crashes, ops, billing
- [ ] Landing page, store links, legal pages load (uptime green)

### T-0
- [ ] Final check: crash-free rate on the release candidate in testing tracks
- [ ] Go/no-go (below)
- [ ] Release in App Store Connect / publish in Play Console (Confirm-before)
- [ ] Announce (launch-and-growth plan)

## Go / no-go criteria

Go only if all are true:

- [ ] No open SEV1/SEV2
- [ ] Crash-free sessions on the RC ≥ <target> in testing
- [ ] Purchases (if any) verified end-to-end in production sandbox/testing
- [ ] Backend error rate at baseline for the last <n> hours
- [ ] The person on point is available for the next <n> hours

## Who watches what

| Time window (UTC) | Person | Watches | Check every |
|---|---|---|---|
| First 2 hours | | crashes (new version), backend errors, sign-ups/activation events arriving | 15 min |
| Rest of day 1 | | crash-free rate, reviews, support inbox, cost | 1–2 h |
| Days 2–7 | | KPI dashboard, rollout widening decisions | morning + evening |

## Rollback triggers (numbers agreed in advance)

| Trigger | Threshold | Lever | Who decides |
|---|---|---|---|
| Crash-free users drop | below <n>% or <n> pts under previous version | Pause phased release / halt staged rollout; kill switch if one feature | |
| New fatal crash | affects ≥ <n> users in <n> min | Kill switch if mapped; else halt rollout | |
| Backend error rate | > <n>× baseline for <n> min | Backend rollback | |
| Purchases failing | > <n>% failed verifications | Kill switch on paywall entry; fix server | |
| Cost spike | > <n> per hour | Kill switch the costly feature; server rate limits | |
| 1-star wave | > <n> new 1–2★ reviews mentioning the same bug in <n> h | Halt rollout; reply with comms template | |

## After launch day

- [ ] Widen rollout per plan when signals are clean (Confirm-before each step)
- [ ] Day-7 review against `validation.md` success criteria
- [ ] Postmortem for any SEV1/SEV2; retro for the launch itself

<!-- launch-and-growth appends a "## Growth" section (channels, posting schedule, growth signals) below. Keep it on re-runs. -->
