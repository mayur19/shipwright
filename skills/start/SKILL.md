---
name: start
description: Starts a Shipwright project. Interviews the user about their app idea, team and current state, detects any existing code, creates the .product/ project memory, and maps the journey from idea to App Store and Google Play. Use when the user says "start shipwright", "I have an app idea", "help me build and launch an app", "set up my project the right way", or when another Shipwright skill finds no .product/profile.yaml.
license: MIT
metadata:
  version: "0.1.0"
  phase: setup
---

# Start

Sets up the shared project memory (`.product/`) that every other Shipwright skill
reads, and agrees with the user where their product is today and where it goes next.

## Reads / writes

- Reads: the current directory (existing code, git state), `.product/` if present.
- Writes: `.product/profile.yaml` (from [templates/profile.yaml](templates/profile.yaml)),
  `.product/status.md`, `.product/decisions/` (empty folder).
- Owns keys: `schema`, `product.name|slug|one_liner|platforms`, `team.*`.
- The full contract (layout, keys, phases) is in
  [references/product-contract.md](references/product-contract.md). Read it now.

## Before you start

1. If `.product/profile.yaml` already exists, do not recreate it. Summarise it in
   five lines (product, stack, phases done, next phase) and run the `next` skill.
2. Inspect the working directory for an existing project. Detect, don't ask:

   | Evidence | Meaning |
   |---|---|
   | `pubspec.yaml` with `flutter:` | `stack.mobile: flutter` |
   | `app.json` / `app.config.*` with `expo`, or `expo` in `package.json` | `stack.mobile: expo` |
   | `*.xcodeproj` / `*.xcworkspace` and `build.gradle(.kts)` with no Flutter/RN | `stack.mobile: native` |
   | `firebase.json` or `google-services.json` | `stack.backend: firebase` |
   | `supabase/config.toml` | `stack.backend: supabase` |
   | `next.config.*` | `stack.admin: nextjs` (confirm it is an admin, not a landing site) |
   | `.git/` and `git remote -v` | `ids.repo` |
   | `.github/workflows/` | CI already exists; note it for `ci-pipeline` |

   Detected values are proposals. Show them and ask the user to confirm.

## Ask the user

Ask these together, in one message. Offer the default in brackets.

1. **What are you building?** One or two sentences: who it is for and the problem
   it solves. (This becomes `product.one_liner`.)
2. **Product name?** A working name is fine. ["untitled" is OK; you can rename later]
3. **Where are you today?** idea only / prototype / app already in a store.
4. **Who is building it?** solo, or a team (how many people?).
5. **What languages or frameworks do you already know?** This drives the stack
   recommendation later; "none yet" is a valid answer.
6. **Platforms:** iOS + Android [both], and do you need a web dashboard to manage
   the app (content, users, settings)? [decide later]

## Steps

1. Create `.product/` and `.product/decisions/`. Copy
   [templates/profile.yaml](templates/profile.yaml) to `.product/profile.yaml`.
2. Fill the keys you own from the answers. Derive `product.slug` as lowercase
   hyphenated name. Add `web-admin` to `product.platforms` only if the user said yes.
   Pre-fill any detected `stack.*` / `ids.repo` values the user confirmed.
3. Set starting phases from "where are you today":
   - **idea only**: everything `todo`. First stop is `discover`.
   - **prototype**: ask whether they have validated demand. If yes, mark
     `discover` and `validate` as `skipped` with a reason in `status.md`.
     If the stack is detected and confirmed, mark `stack` `done` and write an ADR
     with the `decision-record` skill noting it was inherited.
   - **already in a store**: mark `discover`, `validate`, `stack` as `skipped`
     and `distribution` as `done`; they mostly need `source-control`, `quality`,
     `release`, `operate`. Ask which hurts most today and start there.
4. Walk the user through the accounts they will need and when they need them,
   using [references/accounts-checklist.md](references/accounts-checklist.md). Some
   take days to approve, so they should start early. Do not create accounts or
   pay for anything yourself.
5. If the folder is not a git repo yet, run `git init` and make `.product/` the
   first commit. Do not create a remote yet (`git-strategy` does that).
6. Show the journey as a short table (phase → what Shipwright will do → what the
   user decides) and name the recommended next skill.

## Confirm before

- Overwriting any existing `.product/` file.
- `git init` in a folder that has files but no git history (ask first; it's harmless
  but the user may have intended another location).

## Done when

- `.product/profile.yaml` exists, parses as YAML, and has `schema: 1`,
  `product.name`, `product.one_liner`, `team.mode`.
- `.product/status.md` has a first entry.

## Record

Append to `.product/status.md`:

```markdown
## <today> — start
- Done: created .product/; state = <idea|prototype|live>; team = <solo|team of N>
- Next: <skill>
- Open: <accounts to create, unanswered questions>
```

## Next

- Idea stage: `market-research`.
- Prototype with validated demand: `stack-advisor` (or `scaffold-project` if the stack is inherited).
- Live app: the phase the user picked; `next` can always recommend.
