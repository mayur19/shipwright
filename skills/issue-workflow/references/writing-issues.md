# Writing good issues

An issue is ready when someone who wasn't in the conversation can implement it
and someone else can verify it.

## Shape

- **Title:** `<type>: <outcome>`, e.g. `feat: show an empty state after sign-up`.
- **Problem:** who is affected and what it costs them. No solution here.
- **Acceptance criteria:** observable outcomes as checkboxes. "Tap X → see Y",
  not "refactor the Z service". Include the unhappy path (offline, error, empty).
- **Out of scope:** what this issue deliberately leaves out. It stops scope creep
  in the PR.
- **One issue, one deliverable.** If the criteria cover two screens or two
  releases, split it and link the parts from a parent issue with a task list.

## Turning findings into issues

When an audit, review, test run or agent session finds problems:

1. Search open issues for duplicates (`gh issue list --search "<keywords>"`).
2. One issue per independent problem, with evidence (file and line, log excerpt,
   screenshot, steps).
3. Group a batch under a parent issue with a task list if there are many.
4. Show the list to the user before creating them; they decide what's worth tracking.

Never write findings to a markdown file "to file later". Files have no owner, no
status, no link to the fix and no verification.

## Seeding the backlog from the MVP

For each "Must" feature in `.product/validation.md`: one `type:feature` issue,
problem from the validation doc, three to six acceptance criteria, `status:ready`
once the user agrees. Create them with `gh issue create --repo <owner/name>
--title ... --body-file ... --label ...`, after showing the list.
