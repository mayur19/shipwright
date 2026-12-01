# Runbook: launch day

- Date: <YYYY-MM-DD> · On duty: <names, hours> · Comms channel: <where the team talks>

## Before going public

1. Store builds: approved and released (or scheduled) in every launch market.
2. Production backend healthy; budget alerts set; kill switches reachable in the admin console / flag tool.
3. Landing page and deep links pass checks.

## Watch (every 2–3 hours on day 1, then daily for a week)

| Signal | Where | Act if |
|---|---|---|
| Crash-free users | crash dashboard | drops below <target>: see incident runbook |
| Sign-up / auth errors | backend logs | any spike |
| Purchase verification failures | server logs | any failure: check store status, secrets |
| Store reviews | both consoles | reply within a day |
| Support inbox | <tool> | reply within <n> hours |
| Costs | cloud billing | spend faster than expected |

## If something breaks

Follow `.product/runbooks/` incident runbook: flip the kill switch first, then
investigate. Post a short honest update where you announced the launch if users are affected.
