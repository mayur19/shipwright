# AGENTS.md

Instructions for coding agents and humans working in this repository. Keep this
file short and true; update it in the same PR that changes a convention.

## Project

- Product: <name>: <one-liner>
- Stack: <mobile> + <backend> (+ <admin>), CI on GitHub Actions
- Project memory: `.product/` (`profile.yaml`, `workflow.md`, `decisions/`). Read
  `.product/workflow.md` before branching or opening a PR.

## Structure

| Path | What lives here |
|---|---|
| `<app source root>/core/` | app-wide plumbing: config, routing, theme, errors |
| `<app source root>/features/<feature>/` | `ui/`, `state/`, `domain/`, `data/` per feature |
| `<core module path>` | pure business logic: no UI framework, backend SDK, network or clock |
| `<localization path>` | localization files; `<source language>` is the source of truth |

## Conventions

1. Immutable models; updates return a new copy. No mutable setters.
2. Business logic returns success-or-typed-failure. It never throws.
3. No hardcoded user-visible strings. Use the localization files.
4. No `any` / `dynamic` unless a comment justifies it.
5. Many small files: 200-400 lines typical, 800 max. Functions under 50 lines.
6. Validate external data (API responses, user input, deep links) at the boundary.
7. Tests first for logic. Core module coverage gate: <N>%.
8. No hardcoded URLs or keys. Configuration comes from the active environment.

## Commands

```bash
<install>
<codegen / l10n generation>
<analyze or lint>          # must be clean before every commit
<typecheck, if separate>
<test with coverage>
<run against dev>
```

## Do not

- Do not commit `.env*`, keystores, signing certificates, provisioning profiles,
  service-account JSON or any private key.
- Do not point a dev build at the production backend.
- Do not run a repo-wide formatter. Format only the files you change; a reformat
  of the whole repo is its own PR with a pinned formatter version.
- Do not add a paid dependency or service without an ADR in `.product/decisions/`.
- Do not merge your own PR, push directly to protected branches, or use
  production credentials.
- Do not write findings or bug lists into markdown files. File an issue instead.

## Code review rules

<Optional: rules an AI reviewer should apply, e.g. "flag any business logic that
throws", "flag user-visible string literals".>
