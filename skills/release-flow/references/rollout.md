# Gradual rollout

A gradual rollout limits how many people get a bad build before you notice.
Look up the current options in the official docs at run time (Play Console Help:
"staged rollouts"; App Store Connect Help: "phased release") and record the date.
The stable concepts:

## Google Play: staged rollout

- A production release can go to a percentage of users and be increased later.
  You can **halt** a staged rollout; users who already got it keep it, so the real
  fix is a new build with a higher version code.
- Automatable: Fastlane `upload_to_play_store` has `track`, `rollout` and
  `release_status`; EAS Submit's `submit.<profile>.android` has `track`,
  `releaseStatus` and `rollout`; the Play Developer API edits endpoint sets
  `userFraction` on a track release (check the API reference).
- Suggested ladder (adjust to the user's risk appetite): small % → wait for
  crash-free rate and reviews → larger % → 100%. Watch crash-free users and ANRs in
  Play Console vitals and your crash reporter before each step.

## App Store: phased release

- For automatic updates, the App Store can release a version gradually over
  several days, and the release can be paused (for a limited total time; check the
  docs). Users can still download it manually from the store at any time, so it's
  a brake, not a wall.
- Enable it in App Store Connect when preparing the version for submission (or via
  the App Store Connect API). Apple's review must pass first.
- If a phased release reveals a problem: pause it, then ship a fixed build.

## Decision table

| Signal during rollout | Action |
|---|---|
| Crash-free rate drops versus the previous version | halt / pause, investigate, hotfix |
| A single severe bug (data loss, payments) | halt / pause immediately, flip the kill switch if one exists |
| Metrics stable after the agreed wait | widen to the next step |
| Backend error rate rises for the new build only | halt; check backend compatibility |

Every rollout change is visible to real users: confirm each step with the user.
