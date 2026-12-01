# Optional GitHub Projects board

Only if the user asked for one. Labels plus saved issue searches are enough for most
solo builders.

The user must grant the `project` scope first (they run it; it opens a browser):

```bash
gh auth refresh -s project
```

Then (after confirmation):

```bash
gh project create --owner <owner-or-@me> --title "<Product>"
# note the project number it prints
gh project link <number> --owner <owner-or-@me> --repo <owner/name>
```

New projects come with a **Status** single-select field. Set its options to
`Todo`, `In progress`, `In review`, `Done` in the project settings (the CLI can
create new fields with `gh project field-create`, but editing the built-in
Status options is easiest in the web UI). Check `gh project --help` for the
current subcommands.

Turn on the project's built-in workflows in the web UI ("Item added to project"
→ Todo, "Pull request merged" / "Item closed" → Done), and auto-add issues from the
repo where the plan supports it.

Keep `status:*` labels as the source of truth if agents do the work. Agents read
labels with `gh issue list --label ...` more reliably than board columns.
Record the board URL in the Issue tracking section of `workflow.md`.
