# Levers, in order of speed

Pull the fastest lever that stops the harm, then fix properly. Speeds are typical
orders of magnitude, not promises; write the measured time from the dry run into
the runbook.

| # | Lever | Typical speed | Reaches | Use when |
|---|---|---|---|---|
| 1 | **Kill switch / feature flag** | minutes (depends on fetch interval / real-time config) | all builds that have the flag | A specific feature is broken, unsafe or costly |
| 2 | **Server-side config** (rate limits, disable an endpoint, block a version server-side) | minutes | all clients, including old builds | Abuse, cost spike, a bad client version hammering the API |
| 3 | **Backend rollback** (redeploy previous version of functions/API/rules/migrations) | minutes to an hour | all clients | A deploy caused errors; correlate the deploy time with the error spike |
| 4 | **Raise `min_supported_build`** | minutes once a fixed build is live | builds below it | An old build is dangerous (security, data corruption, incompatible backend) |
| 5 | **Halt Play staged rollout / pause App Store phased release** | minutes | stops *new* users getting the bad build | A new app version is bad; users who already have it keep it |
| 6 | **Ship a fix + request expedited review (Apple)** | hours to days | everyone after they update | A critical bug only a new binary can fix |
| 7 | **Remove from sale / unpublish** | hours | stops new downloads; existing installs keep working | Legal, safety or store-policy emergency; last resort |

## Stack-specific detail to write into the runbook

### Kill switches and config (from `feature-flags`)

- Firebase: Remote Config console → parameter → publish; or edit the versioned
  template and `firebase deploy --only remoteconfig`; undo with
  `firebase remoteconfig:rollback -v <version>`.
- Supabase: update the row in `app_config` (admin dashboard or SQL editor as service role).
- Custom: admin API / config table; confirm the cache TTL so you know when it takes effect.

### Backend rollback

- **Firebase:** functions redeploy from the previous git tag
  (`git checkout <tag>` then `firebase deploy --only functions[:name]`); Security
  Rules can be rolled back to a previous release in the console's Rules history
  or redeployed from git; App Hosting / Hosting have rollouts and release
  history to roll back to (check the current console path). Firestore data changes
  aren't rolled back by redeploys; see backup-restore.
- **Supabase:** Edge Functions redeploy from the previous tag
  (`supabase functions deploy <name>`). Database migrations go forward only:
  write a new migration that reverts the change. Have the revert ready **before**
  running risky migrations in prod.
- **Custom:** the platform's "redeploy previous release" (keep at least the last
  few images/releases); database migrations as above.
- Admin dashboard (Next.js): the hosting platform's previous deployment / rollback.

### App-side levers (from `store-submission`)

- Halt Play staged rollout: Play Console → Production → the release → Halt
  rollout; or the Play Developer API (track release `status: halted`). Resume
  later or replace with a fixed build at a higher version code.
- Pause App Store phased release: App Store Connect → the version → Phased
  Release → Pause; or the App Store Connect API (phased release state). Check
  the current maximum pause length.
- You can't roll back a store version. "Rollback" means rebuilding the last good
  commit with a **higher** build number and shipping it.
- Expedited review: Apple's "Request an Expedited App Review" form (App Store
  Connect / Contact Us). Explain user impact in one paragraph. Use sparingly.
- Remove from sale: App Store Connect → Pricing and Availability → remove from
  all countries; Play Console → Advanced settings → Unpublish. Both are
  Confirm-before and reversible, but ranking and reviews can suffer.

### OTA (Expo with EAS Update)

`eas update` can ship a JS fix to a channel in minutes, and EAS Update supports
republishing a previous update to roll back. Check `eas update --help` and the EAS
docs for the current rollback command. Only for JS/asset changes; native crashes need a binary.

## After pulling a lever

1. Write it in the timeline (UTC time, who, what).
2. Watch the signal that triggered it on the dashboard until it recovers.
3. Tell users if they were affected (comms templates).
4. Plan how to undo the lever once fixed (re-enable flag, resume rollout).
