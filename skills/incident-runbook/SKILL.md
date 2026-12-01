---
name: incident-runbook
description: Writes the operating runbooks for a live iOS and Android app into .product/runbooks/. Covers SEV1-SEV3 severity levels with examples, the response levers in order of speed (kill switch, server config, backend rollback, raising the minimum supported build, halting the Play staged rollout or pausing the App Store phased release, expedited review, removal from sale), status and store-reply templates, a blameless postmortem template with actions as issues, a tested database backup and restore drill into a non-prod project, a launch-day runbook with go/no-go and rollback triggers, and secret and key rotation steps. Use when the user says "incident", "outage", "the app is down", "users can't log in", "runbook", "postmortem", "rollback", "launch day plan", "go/no-go", "backup", "restore", "disaster recovery", "rotate keys", "leaked secret", or at the operate phase.
license: MIT
metadata:
  version: "0.1.0"
  phase: operate
---

# Incident runbook

Incidents happen at bad times, to tired people. The runbook is the plan written
while calm: how bad is this, which lever stops the bleeding fastest, what to tell
users, and how to make sure it doesn't happen again. A backup that has never been
restored is only a hope, so this skill also runs a real restore drill.

## Reads / writes

- Reads: `profile.yaml` (`stack.*`, `environments`, `ids.*`, `team.*`,
  `monetization.model`), `.product/workflow.md` (branches, how prod deploys),
  `.product/runbooks/monitoring.md` (alerts, dashboards; from `observability`),
  `docs/flags.md` (kill switches; from `feature-flags`), `store/` files if present.
- Writes to `.product/runbooks/`:
  - `incident-response.md` (severity, levers, roles; from [templates/incident-response.md](templates/incident-response.md))
  - `comms.md` (from [templates/comms.md](templates/comms.md))
  - `postmortem-template.md` (from [templates/postmortem.md](templates/postmortem.md))
  - `launch-day.md` (from [templates/launch-day.md](templates/launch-day.md)).
    This skill owns the file; `launch-and-growth` appends a `## Growth` section
    to it. On a re-run, keep that section as it is.
  - `backup-restore.md` (plan + drill log; from [templates/backup-restore.md](templates/backup-restore.md))
  - `secrets.md` (inventory and rotation steps, **no secret values**; from [templates/secrets.md](templates/secrets.md))
- Owns keys: `phases.operate` (shared with `observability` and `feature-flags`).

## Before you start

- If `.product/profile.yaml` is missing, tell the user to run the `start` skill.
- Best after `observability` and `feature-flags`: the runbook points at real
  alerts and real kill switches. If they're missing, write the runbook anyway,
  mark those levers "not built yet", and list running those skills as the first action.
- At least one non-prod environment must exist for the restore drill
  (`environments`). If prod is the only one, the drill target is a new
  throwaway project the user creates. The agent doesn't create billable projects.

## Ask the user

Ask once, together:

1. **Who responds, and how are they reached?** Solo is fine; then the runbook is
   for future-you at 2 a.m. For a team, an incident lead and a comms person for SEV1.
   Default: the founder leads everything; one backup contact if possible.
2. **Response expectations per severity.** Default (adjust freely): SEV1 —
   respond as soon as seen, any hour; SEV2 — same day; SEV3 — next planned work
   session. These are the user's promises, not industry rules.
3. **Where users hear about incidents.** Default: in-app banner via live-ops
   config (from `feature-flags`) plus replies to store reviews; a status page or
   social account only if they already have one.
4. **Backup policy.** Default: the backend's managed daily backups or
   point-in-time recovery, plus a restore drill now and every quarter. Check what the
   current plan includes and its cost before enabling anything paid.
5. **Launch date and the go/no-go owner**, if a launch is coming.

## Steps

1. **Severity levels.** Adapt [references/severity-levels.md](references/severity-levels.md)
   to the product with real examples from its features (payments, login, the
   core loop, data). Put them at the top of `incident-response.md`.
2. **Levers, in order of speed.** Fill the levers table in `incident-response.md`
   from [references/levers.md](references/levers.md), with the **exact** console
   path or command for this stack: which kill switches exist (`docs/flags.md`),
   how to roll back the backend (`stack.backend`), how to raise
   `min_supported_build`, how to halt the Play rollout and pause the App Store
   phased release, when to request expedited review, and how to remove from sale.
   Every lever lists who may pull it and whether it needs a Confirm-before.
   If `stack.mobile` is `expo` and the app uses EAS Update, add the OTA
   republish/rollback lever for JS-only fixes; for `flutter` and `native` there's
   no OTA lever, so a binary fix always goes through review.
3. **Response procedure**: acknowledge → assess severity → stop the bleeding with
   the fastest lever → communicate → fix → verify on dashboards → close → postmortem
   (SEV1/SEV2 always, SEV3 if it'll recur). Write it as a checklist in `incident-response.md`.
4. **Comms templates** in `comms.md`: in-app banner text, status/social post,
   store review reply, support email reply, and a resolved message. Short, honest,
   no blame, no promises of dates you don't control. Localize for every listing language.
5. **Postmortem template** in `postmortem-template.md`: blameless, timeline in
   UTC, impact (users, duration, money), root cause and contributing factors (5
   whys), what went well, and actions. **Each action becomes an issue** in the
   tracker (`issue-workflow`) with an owner and due date; the postmortem links them.
6. **Backup and restore**, following [references/backup-restore.md](references/backup-restore.md)
   for `stack.backend`:
   - confirm what backups exist now (managed backups, PITR, scheduled exports), their
     retention and where they live; turn on what's missing after the user's yes;
   - **run a restore drill** into a non-prod project or database:
     [scripts/restore-drill.sh](scripts/restore-drill.sh) covers Firestore
     (export → import into a separate database) and Postgres (dump → restore into a
     scratch database with row-count comparison);
   - verify the restored data (counts, a few known records, the app pointed at it
     if practical), time it, then delete the drill copy;
   - record the date, duration, recovery point and problems in `backup-restore.md`,
     and schedule the next drill as an issue.
   Also back up what isn't in the database: auth users (if the backend stores them
   separately), file storage buckets, remote config history, signing keys and
   store credentials (in a password manager, with a second person or recovery path).
7. **Secrets inventory and rotation.** List every secret in `secrets.md` with name,
   purpose, where it's stored (CI secrets, secret manager, password manager),
   who can rotate it, and when it was last rotated. **Never the value.** Write
   rotation steps per secret from [references/secret-rotation.md](references/secret-rotation.md).
   Include the "leaked secret" procedure: revoke first, then rotate, then audit usage.
8. **Launch-day runbook** in `launch-day.md`: pre-flight checks (T-7, T-1, T-0),
   who watches which dashboard and when, go/no-go criteria and owner, rollback
   triggers with numbers (crash-free drop, error rate, payment failures, a 1-star
   wave), the lever for each trigger, and the comms ready to send.
9. **Dry run.** Walk the user through one SEV2 scenario on staging: flip a kill
   switch, post a test banner, halt and resume nothing in prod, and time it. Fix
   any step that was unclear in the runbook.

## Confirm before

- Enabling paid backup features (PITR, scheduled backups, larger retention) or
  creating storage buckets that bill.
- Running the restore drill: show the source, the target and the commands; the
  target must not be production. Deleting the drill copy afterwards.
- Pulling any lever in production during a dry run (don't; use staging).
- Rotating or revoking any key or secret (it breaks whatever still uses the old one).
- Creating issues (postmortem actions, the next restore drill, "not built yet" levers).
- Posting publicly, replying to reviews, or emailing users.
- Requesting expedited review or removing the app from sale.

## Done when

- `.product/runbooks/` has `incident-response.md`, `comms.md`,
  `postmortem-template.md`, `launch-day.md`, `backup-restore.md` and `secrets.md`.
- Every lever in `incident-response.md` names an exact path or command for this
  stack, or is marked "not built yet" with a linked issue.
- A restore drill into a non-prod target succeeded, with counts verified and the
  date, duration and recovery point recorded; the next drill is an issue.
- `secrets.md` lists every secret the app and CI use (no values), each with rotation steps.
- The staging dry run was done and the runbook updated from it.

## Record

- `profile.yaml`: set `phases.operate: done` if `observability` and
  `feature-flags` are done too (crashes reported, kill switch works, runbook
  exists); otherwise `in-progress`.
- `status.md`: runbooks written, drill date + result + duration, next drill date,
  open "not built yet" levers.
- ADR (via `decision-record`) for the backup policy and the severity/response
  expectations if a team will be held to them.

## Next

`monetization` and `compliance` (phase `monetize`), then `store-submission`
(phase `distribution`). Re-run this skill before each major launch and after
every SEV1.
