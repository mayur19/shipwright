# Layout and conventions (all stacks)

The shape below is the same in every stack; only the file names change. Use it
for new projects, and as the audit checklist for existing ones.

## Feature-first, layered inside

```
<app source root>/
  core/                 # app-wide plumbing: config, routing, theme, DI, logging, errors
  features/
    <feature>/          # one per MVP feature, e.g. auth, onboarding, expenses
      ui/               # screens and widgets/components: render state, send intents
      state/            # view models / controllers / stores: hold screen state
      domain/           # use cases + feature models (pure; may live in the core module)
      data/             # repositories, API/DB clients, DTOs and mappers
  l10n/ or resources/   # localization source files
<core module>           # pure business rules: no UI framework, no network, no DB
```

Why feature-first: a change to "expenses" touches one folder, two people can work
on two features without conflicts, and deleting a feature is deleting a folder.
Organising by type (`screens/`, `models/`, `services/`) spreads every change across
the whole tree.

## Dependency rule

`ui → state → domain ← data`. Domain depends on nothing app-specific. Data
implements domain interfaces (repository pattern), so the backend can be mocked in
tests and swapped later. UI never calls the backend directly.

## The pure core module

- Holds rules, calculations, validation, state machines: anything you would hate
  to get wrong.
- No imports of the UI framework, the backend SDK, the network or the clock.
  Pass time, randomness and IDs in as parameters so tests are deterministic.
- Gets the highest coverage gate in the repo (recommend 90%+). For invariants,
  add property-based tests where the language has a mature library.
- Models are JSON-serialisable plain data. If logic ever has to run on a server
  too (validation, anti-cheat, pricing), it can be ported or shared.

## Conventions checklist

| Area | Rule | Why |
|---|---|---|
| Models | immutable; updates return a new copy | no hidden side effects; safe across async |
| Errors | business logic returns success-or-typed-failure; never throws | the compiler forces callers to handle failure |
| Strings | every user-visible string in localization files | translation later is data entry, not a refactor |
| `any` / `dynamic` | banned unless a comment justifies it | type holes hide bugs |
| File size | 200–400 lines typical, 800 max | small files review and merge cleanly |
| Functions | small (< 50 lines), shallow nesting (≤ 4 levels) | readable and testable |
| Config | no hardcoded URLs, keys or magic numbers; use config per environment | `environments` swaps them per flavor |
| Validation | validate input at boundaries (forms, API responses, deep links) | never trust external data |
| Formatting | format only files you touch; no repo-wide reformat in a feature PR | formatter-version churn floods diffs |

## Example feature

Scaffold one thin vertical slice so later work has a pattern: a screen that shows
a list from a repository backed by an in-memory fake, a state holder, one use
case in the core module with tests, and one localized string. Delete or replace it
once a real feature lands.

## Coverage gate

Use [../templates/check-coverage.sh](../templates/check-coverage.sh) with any tool
that writes an LCOV file (Flutter/Dart, Jest). Copy it to `scripts/` in the repo
and call it from local checks and CI (`ci-pipeline` wires CI):

```bash
scripts/check-coverage.sh coverage/lcov.info 90
```

Native Kotlin and Swift produce other formats; the native reference covers them.
