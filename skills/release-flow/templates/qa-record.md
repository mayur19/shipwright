<!--
Post this as a comment on the issue (gh issue comment <n> --body-file qa-record.md).
One record per QA attempt. Never edit an old record; add a new one.
-->
### QA: <Verified | QA failed> on <version> (<build>)

- **Candidate:** `v<version>-rc<build>` · commit `<short sha>`
- **PR:** #<n> · steps taken from the PR's "QA steps"
- **Tested by:** <name> · **Date:** YYYY-MM-DD
- **Devices:** <device model / OS version> (iOS) · <device model / OS version> (Android)
- **Environment:** <staging | dev> backend

| # | QA step | Expected | Result |
|---|---|---|---|
| 1 | <step from the PR> | <expected> | Pass / Fail |
| 2 | | | |

**Evidence:** <screenshots, screen recording, log excerpt; no personal data>

**If failed:** what happened, how to reproduce, and the follow-up (fix PR #<n> /
reverted in #<n>). A failed item ships only in a new candidate after a fix.
