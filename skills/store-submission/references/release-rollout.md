# Releasing after approval

Approval is not release. Decide the go-live moment and how fast it reaches everyone.

## App Store

- **Manual vs automatic release:** in the version's "App Store Version Release"
  setting, pick manual release to choose launch day, or automatic after approval.
- **Phased release for automatic updates:** spreads the update over several days to
  users with automatic updates on (check Apple's current schedule). Anyone can
  still download it manually from the store page. New downloads get the new
  version immediately.
- **Pause:** a phased release can be paused (and resumed) in App Store Connect,
  or through the App Store Connect API by updating the version's phased release
  state (check the API reference for `appStoreVersionPhasedReleases`). Check the
  current maximum pause duration. Pausing doesn't pull the version from the store.
- **Release to all:** you can complete the phased release early once signals are clean.
- To stop a bad version entirely, fix forward with a new build (and an expedited
  review request if critical), or remove from sale as a last resort.

## Google Play

- **Staged rollout:** release to production with a user fraction (for example 5%,
  then 20%, 50%, 100%). The steps and pace are the user's call; record them.
- **Halt:** a staged rollout can be halted in Play Console, or through the Play
  Developer API by updating the production track release with status `halted`
  inside an edit and committing it; resume with `inProgress`. Users who already
  got the update keep it.
- **Managed publishing:** when on, approved changes wait until you click
  "Publish". Use it to line up a launch date or to bundle listing changes with a release.
- **Testing tracks:** internal (fast, small group), closed (named testers, also
  used for the new-account testing requirement), open (public beta).
- You can't roll back a version code on Play. To undo, ship a new build with a
  higher version code built from the previous good commit.

## Widening checklist (every step)

Before each increase, check and write down:

- crash-free users/sessions for the new version vs the previous one (`observability`)
- error rate on the backend and function failures
- new 1–2 star reviews mentioning the update
- key funnel events still arriving (activation event count is normal)

If any trigger in the user's rollback criteria fires (from the launch-day
runbook in `incident-runbook`), halt or pause first, then investigate.
