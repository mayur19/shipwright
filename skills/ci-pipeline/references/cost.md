# CI cost

Look these up at run time on GitHub's billing docs ("Actions runner pricing" and
"About billing for GitHub Actions") and record the date. Don't quote numbers from
memory; they change.

- Per-minute rates for Linux, Windows and macOS standard runners. macOS has been
  roughly an order of magnitude more expensive per minute than Linux.
- Included minutes per month for the user's plan, and whether usage on public
  repositories is free for standard runners.
- Whether included minutes are consumed at a multiplier for macOS on the user's plan.

## Levers, in order of impact

1. **No macOS on everyday PRs.** Flutter/Expo: none at all in PR CI. Native: only
   when `ios/` changed. iOS release builds run at release time only.
2. **Path selection** (the `changes` job): docs, backend-only and admin-only PRs
   skip the mobile job.
3. **`cancel-in-progress`**: a new push to a PR cancels the superseded run.
4. **Caching** SDKs and dependencies (Flutter SDK, pub, npm, Gradle).
5. **Draft PRs skip components** until ready for review.
6. **`timeout-minutes`** stops a hung job from burning hours.
7. **Per-label or per-event jobs:** if a workflow runs on `issues`/`labeled` events
   (project boards, automation), gate each job on the specific label or action it
   cares about. Every event starts a runner, and ungated automation can quietly
   become the largest share of minutes.

## Estimate template (write into docs/testing.md)

```
CI cost check (YYYY-MM-DD, source: <URL>):
- Typical PR: <N> Linux minutes; iOS-touching PR (native only): +<M> macOS minutes
- Expected PRs/month: <P> → ~<total> minutes vs <included> included on <plan>
- First thing to cut if it grows: <lever>
```
