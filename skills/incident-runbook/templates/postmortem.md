# Postmortem: <short title>

- Date of incident: YYYY-MM-DD · Severity: SEV<n> · Author: <name> · Status: <draft | final>
- Incident issue: <link>

**Blameless.** We look for how the system and process allowed this, not who
made a mistake. "Human error" is never a root cause; ask why the error was possible.

## Summary

<Two or three sentences: what broke, who was affected, how long, how it was fixed.>

## Impact

- Users affected: <number or share, platforms, versions, regions>
- Duration: <start → mitigated → resolved, UTC>
- Data: <none lost / lost / exposed (scope)>
- Money: <refunds, lost revenue, extra cloud cost>
- Store: <reviews, ratings, rejections>

## Timeline (UTC)

| Time | Event |
|---|---|
| | Cause introduced (deploy / release / config change) |
| | First signal (alert / review / user report) |
| | Acknowledged |
| | Lever pulled: <which> |
| | Mitigated |
| | Fixed and verified |

Time to detect: <n> · Time to mitigate: <n> · Time to resolve: <n>

## Root cause and contributing factors

Five whys:

1. Why did users see <symptom>? Because ...
2. Why ...?
3. ...

Contributing factors: <missing test, missing alert, no kill switch, unclear runbook step, ...>

## What went well

- 

## What was hard or lucky

- 

## Actions

Each action is an issue with an owner and a due date. Prefer actions that make the
problem impossible or detected earlier over "be more careful".

| Action | Type (prevent / detect / mitigate / process) | Issue | Owner | Due |
|---|---|---|---|---|
| | | #<n> | | |

## Runbook updates

<What changed in incident-response.md, monitoring.md, flags or tests because of this.>
