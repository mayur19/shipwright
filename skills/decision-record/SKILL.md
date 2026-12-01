---
name: decision-record
description: Writes an Architecture Decision Record (ADR) into .product/decisions/ whenever the project makes a lasting choice, such as stack, database, branching model, monetization, vendor or release policy, and keeps the decision index current, including superseding old decisions. Use when the user says "record this decision", "write an ADR", "why did we choose X", "we're changing our mind about X", or when another Shipwright skill finishes a decision.
license: MIT
metadata:
  version: "0.1.0"
  phase: any
---

# Decision record

Months later nobody remembers *why* the app uses Supabase or why releases go
through staging. An ADR is a one-page note written when the choice is made: the
context, the options, the decision, and what it costs. It stops a project from
re-arguing settled questions and lets a new teammate (or agent) catch up in minutes.

## Reads / writes

- Reads: `.product/decisions/` (existing ADRs), `.product/profile.yaml`.
- Writes: `.product/decisions/NNNN-<slug>.md`, `.product/decisions/README.md` (index).

## Before you start

If `.product/` is missing, create just `.product/decisions/` so the record isn't lost,
and suggest the `start` skill afterwards.

## When an ADR is required

Write one when a choice is **expensive to reverse** or **will be questioned later**:

- stack: mobile framework, backend, database, admin dashboard, CI provider
- data model foundations, auth providers, multi-tenant approach
- branching model, review policy, release cadence, environment layout
- monetization model, ad network, payment provider
- any paid vendor or service, and any decision to *not* do something important
  (e.g. "no staging environment for now")

Not needed for: library versions, code style, naming, anything reversible in an hour.

## Steps

1. Find the next number: highest `NNNN` in `.product/decisions/` + 1, zero-padded
   to four digits. Start at `0001`.
2. Copy [templates/adr.md](templates/adr.md) to
   `.product/decisions/NNNN-<kebab-title>.md`. Keep the title short and phrased as the decision:
   "use-supabase-for-backend", not "backend-discussion".
3. Fill it from the conversation. Rules:
   - **Context** states the forces (constraints, requirements, facts with dates)
     in neutral terms. Someone who disagrees with the decision should agree with the context.
   - **Options** lists the real alternatives considered, each with its main pro
     and con. Two to four options; "do nothing" counts when it was real.
   - **Decision** is one or two sentences, active voice: "We will ...".
   - **Consequences** lists what gets easier, what gets harder, the cost, and
     **the trigger that would make us revisit** this decision (a number, an event).
   - Cite sources for any external facts (pricing, limits) with the date checked.
4. Status: `Accepted` if the user agreed in this conversation; otherwise `Proposed`,
   and ask the user to accept or reject it.
5. **Superseding:** if this replaces an earlier ADR, set the old one's status to
   `Superseded by NNNN` (edit only that line) and set `Supersedes: <old>` in the
   new one. Never delete or rewrite old ADRs; history is the point.
6. Update `.product/decisions/README.md` with one line per ADR:
   `| NNNN | Title | Status | Date |`. Create the file with that table header if missing.

## Confirm before

- Marking an ADR `Accepted` when the user hasn't explicitly agreed.

## Done when

- The ADR file exists, has every template section filled (no placeholders left),
  and appears in the index.

## Record

Add a line to the current `status.md` entry: `ADR NNNN: <title> (<status>)`.

## Next

Return to the skill that triggered the decision.
