<!-- Append this section to .product/runbooks/launch-day.md (owned by the
incident-runbook skill). On a re-run, replace only this "## Growth" section;
never edit the operational sections above it. -->

## Growth

Owner: <name> · Launch channels: <communities, Product Hunt, press> · Comms channel: <where the team talks>

### Before going public (growth side)

- [ ] Landing page live; deep links pass `check-deep-links.sh`
- [ ] Store listings final in every launch locale (`docs/growth/aso.md`)
- [ ] Waitlist email, community posts and Product Hunt copy drafted and approved
      (`docs/growth/launch-checklist.md`); each post checked against that community's rules
- [ ] UTM-tagged link per channel

### Posting schedule

| When (UTC) | Channel | What | Who | Posted |
|---|---|---|---|---|
| <time> | <waitlist email> | <draft link> | <name> | [ ] |
| <time> | <community> | <draft link> | <name> | [ ] |

### Watch (growth signals; operational signals are in the sections above)

| Signal | Where | Act if |
|---|---|---|
| Store reviews | both consoles | reply within a day; a 1-star wave is a rollback trigger above |
| Comments on launch posts | each channel | reply within a few hours, honestly |
| Landing → store click rate | analytics (UTM) | a channel sends traffic that doesn't click: fix the message, not the channel |
| Support inbox | <tool> | reply within <n> hours |

### If something breaks

Follow the rollback triggers and levers above (incident-runbook). Then post a
short, honest update where you announced the launch if users are affected.
