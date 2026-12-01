# Contributing to Shipwright

Shipwright is a set of **doing-mode** skills: the agent does the engineering work
(creates the repo, writes CI, configures environments, ships builds) while the
user makes the decisions. Every skill must load unchanged in Claude Code, Codex
and Antigravity. `python3 tests/validate.py` enforces the mechanical rules below;
reviewers enforce the rest.

## 1. Skill anatomy

```
skills/<skill-name>/
  SKILL.md        # required: frontmatter + the procedure (<= 500 lines, aim for 120-250)
  references/     # detail loaded on demand: one file per stack or topic
  templates/      # files the skill copies into the user's repo (workflows, forms...)
  scripts/        # deterministic helpers (bash or python3 stdlib); no secrets
```

A skill is installed **as one folder**. It may link only to files inside its own
folder. To point at another skill, name it in plain text ("run the `stack-advisor`
skill").

## 2. Frontmatter: portable keys only

```yaml
---
name: stack-advisor            # == directory name; a-z 0-9 single hyphens; <= 64
description: Recommends ... Use when ...   # one line, <= 1024 chars
license: MIT
metadata:
  version: "0.1.0"
  phase: stack                 # phase key from the .product contract
---
```

Allowed keys: `name`, `description`, `license`, `compatibility`, `metadata`,
`allowed-tools`. Anything else, such as Claude-only `disable-model-invocation` or
`argument-hint`, is a hard error on some surfaces, so it is rejected.

Write the description for the agent's skill router, not for humans: lead with
what the skill does, then "Use when ..." with the phrases a user would actually
say. Mention the trigger words (e.g. "CI", "GitHub Actions", "pipeline").

Note: the validator's frontmatter parser handles `key: value` lines and one
nested map. Keep descriptions on a single line.

## 3. Body structure

Every `SKILL.md` uses these sections, in this order:

1. **`# <Title>`** plus a 1–2 sentence purpose.
2. **`## Reads / writes`**: which `.product/` files and `profile.yaml` keys it reads,
   and which it owns. The contract is defined in the `start` skill.
3. **`## Before you start`**: preconditions. If `.product/profile.yaml` is missing,
   tell the user to run the `start` skill (or create it from the `start` template).
   If a required key is `null`, ask or route to the skill that owns it.
4. **`## Ask the user`**: the decisions that belong to the user, as a short list
   of questions with a **recommended default and why**. Ask them together, once.
5. **`## Steps`**: numbered, concrete, executable. Branch by stack with
   "If `stack.mobile` is `flutter`, follow [references/flutter.md](references/flutter.md)".
6. **`## Confirm before`**: the exact actions that need an explicit "yes" (see §5).
7. **`## Done when`**: verifiable checks the agent runs before calling it done.
8. **`## Record`**: what to append to `status.md`, which `profile.yaml` keys and
   phase to update, and when to write an ADR (with the `decision-record` skill).
9. **`## Next`**: the skill(s) that naturally follow.

## 4. Voice and portability

- **Tool-agnostic.** Write "ask the user", "search the web", "read the file",
  "run the command". Never name a vendor tool (`AskUserQuestion`, `WebSearch`,
  ...); the validator rejects them.
- **Opinionated.** Recommend one way and say why. Mention alternatives only where
  the user must choose, and keep that to a short trade-off table.
- **Explain the why in one line.** The users are builders who never learned the
  engineering discipline. Each non-obvious step gets one sentence on what goes
  wrong without it.
- **Never hardcode volatile facts.** Prices, quotas, SDK versions, store policy
  deadlines and API levels change. Tell the agent to check the official source at
  run time and record the date it checked. Stable concepts are fine to state.
- **Ask, don't assume, for policy.** Review requirements, approvals, branch
  protection strictness, release cadence and spending are the user's call.
  Shipwright ships no default approval policy.
- **Commands must be real.** Every CLI command and config key in a skill must
  exist in the current official docs. If unsure, tell the agent to check
  `--help` or the docs rather than inventing flags.

## 5. Safety gates (doing mode)

The agent acts, but it must stop and get an explicit "yes" before anything that is
hard to undo or visible outside the machine:

- pushing to a remote, creating a public repo, changing branch protection
- deploying to any shared environment, especially production
- uploading a build or submitting to App Store Connect or Google Play
- anything that costs money: paid plans, domains, developer accounts, ads
- deleting data, rotating keys, changing DNS
- sending email, posting publicly, contacting third parties

Secrets: never print, commit or paste them into chat. Store them in the platform's
secret manager or CI secrets. Signing keys and service-account JSON stay out of
git (`.gitignore` them first). Agents should not hold production credentials
unless the user explicitly hands them over for one task.

## 6. Research skills

Skills that research (market, competitors, store policy) must cite a source URL
and an access date for every factual claim. They must separate **observed** data
(what a page or store listing showed) from **inferred** conclusions, and say when
data was unavailable instead of filling the gap.

## 7. Checks before you open a PR

```bash
python3 -m unittest discover -s tests   # validator unit tests
python3 tests/validate.py               # all skills + manifests
bash -n install.sh
```

Bump `version` in **both** `.claude-plugin/plugin.json` and `plugin.json` for a
release (the validator checks they agree).
