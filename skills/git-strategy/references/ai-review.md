# AI code review

AI reviewers catch real bugs (null paths, missed error handling, security slips)
and cost little next to a production incident. They are **advisory** by default:
they comment; a human (or the user's approval policy) decides. Their comments
don't count as approvals. Make an AI check *required* only if the user asks.

Before installing, look up the current setup docs and pricing for the chosen
option, and record the date. Installing a GitHub App and adding secrets need
the user's confirmation; both can add paid usage (API tokens, Actions minutes).

## Claude (`workflow.ai_review: claude`)

- Official docs: Claude Code "GitHub Actions" page (code.claude.com/docs) and the
  `anthropics/claude-code-action` repository.
- Quick path: in Claude Code, run `/install-github-app`. It installs the Claude
  GitHub App, stores the auth secret, and opens a PR adding the workflow(s).
- Manual path: install the Claude GitHub App on the repo, add a repo secret
  (`ANTHROPIC_API_KEY`, or `CLAUDE_CODE_OAUTH_TOKEN` for a subscription), and add a
  workflow using `anthropics/claude-code-action@v1` triggered on `pull_request`
  (automatic review) and/or on `@claude` mentions. Copy the current example from
  the action's `examples/` folder rather than writing it from memory.
- There is also a managed "Code Review" feature that reviews PRs without a
  workflow file. Check the docs for availability on the user's plan.
- Project rules for the reviewer go in `CLAUDE.md` / `AGENTS.md`.

## Codex (`workflow.ai_review: codex`)

- Official docs: OpenAI Codex "Code review in GitHub" (developers.openai.com/codex).
- Setup: connect the repo to Codex cloud, then enable **Code review** for the repo
  in Codex settings. Optionally enable automatic reviews for every PR.
- Trigger manually by commenting `@codex review` on a PR.
- Review guidance: Codex reads `AGENTS.md`. Add review rules there (the docs
  describe the section to use).

## Both (`workflow.ai_review: both`)

Works, but expect overlapping comments. Agree which one is primary, or run the
second only on request (mention-triggered).

## Working with AI review comments

The `work-item` skill treats AI comments like human ones: fix real issues, reply
with the reason when declining, and never resolve a thread without acting on it
or answering it. False positives that repeat become a rule in `AGENTS.md`.
