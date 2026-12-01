# Release checklist

Copy this list into the release's tracking issue or `status.md` entry and tick it
off. Every unticked box is a reason not to promote.

Release: `<version>` (build `<build>`) · Candidate tag: `v<version>-rc<build>` · Date: YYYY-MM-DD

## Cut the candidate

- [ ] CI green on the integration head (`<sha>`)
- [ ] Contents listed (`rc-contents.sh`); items not ready reverted or held
- [ ] Every included PR has QA steps
- [ ] Version bump landed (PR if `workflow.require_pr`, else confirmed commit): marketing `<version>`, build `<build>` (> every build in both stores)
- [ ] Candidate cut by fast-forward / tag at `<sha>`
- [ ] Pre-release created with notes
- [ ] Backend changes deployed to staging and confirmed (version/revision: `<id>`)
- [ ] Tester builds produced and installed (`release-build`): iOS `<build>` · Android `<build>`

## QA

<If the user turned the QA gate off in `workflow.md` (`## Releases`), delete this
section and the "All items Verified" line below, and note "QA gate: off".>

- [ ] Every included issue has a QA record (Verified / QA failed) on the issue
- [ ] E2E flows passed on iOS and Android (`docs/testing.md`)
- [ ] Smoke on a physical device per platform: install over the previous version, sign in, core loop
- [ ] No new crashes in the crash reporter for the candidate build
- [ ] Waivers (only if the user gave one explicitly): `<item: who, why>`

## Promote to production

- [ ] QA gate on: all items Verified (or explicitly waived)
- [ ] Backend compatible with every app build in use (see backend-compat notes)
- [ ] Production backend deployed first and confirmed (`<id>`)
- [ ] `main` fast-forwarded / production tag `v<version>` at the candidate `<sha>`
- [ ] GitHub release `v<version>` published
- [ ] Store builds uploaded and submitted (`release-build`, `store-submission`)
- [ ] Play staged rollout at `<n>%` · App Store phased release on
- [ ] Crash-free rate checked before each rollout step

## After release

- [ ] Rollout at 100% / phased release complete
- [ ] `ios_/android_min_supported_build` raised? (only if needed, after the new build is live; keys from `docs/flags.md`)
- [ ] Shipped issues closed per policy (`<at production | at QA verified>`)
- [ ] `status.md` updated; next version noted: `<next version>+<next build>`
