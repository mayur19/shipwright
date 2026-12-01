<!-- Title: <type>: <what changed>, e.g. "fix: keep the app open after saving the profile" -->

Refs #<issue-number>

## What changed

<!-- 1-5 bullets, in user terms first, then the technical change. -->
-

## Why

<!-- The problem from the issue, in one or two sentences. -->

## How it was tested

<!-- What you ran and what passed. Delete lines that don't apply. -->
- [ ] Unit tests added or updated (tests written first for logic)
- [ ] Analyzer / lint / typecheck clean
- [ ] Ran the app on: <iOS simulator / Android emulator / device>, environment: <dev>
- [ ] Other:

## QA steps

<!--
Steps a tester who has never seen the code can follow on a test build.
Number them, start from opening the app, and give the expected result for each.
Include the build/environment to use and any test account or data needed.
-->
Build / environment: <e.g. staging build 1.4.1 (58)>

1. <step> → **Expected:** <result>
2. <step> → **Expected:** <result>

Edge cases to try:
-

## Screenshots / recordings

<!-- Before and after, for any UI change. -->

## Checklist

- [ ] Scope matches the issue; new findings were filed as new issues, not fixed here
- [ ] No hardcoded user-visible strings; new strings are localized
- [ ] No secrets, keys or personal data in code, logs or this description
- [ ] Docs / `AGENTS.md` updated if a convention or command changed
