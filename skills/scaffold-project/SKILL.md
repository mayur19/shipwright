---
name: scaffold-project
description: Creates the app project for the chosen stack (Flutter, React Native with Expo, or native SwiftUI and Kotlin) with the official creator tools, then lays it out by feature with UI, state, domain and data layers, a framework-free business-logic module with a high coverage bar, strict lint and analyzer settings, immutable models, typed errors, localization from day one, a secrets-blocking .gitignore before the first commit, .editorconfig, a README and an AGENTS.md for coding agents. Use when the user says "create the project", "scaffold the app", "set up the codebase", "flutter create", "create-expo-app", "new Xcode project", "project structure", "folder structure", or at the foundation phase after stack-advisor.
license: MIT
metadata:
  version: "0.1.0"
  phase: foundation
---

# Scaffold project

The first commit sets habits that last for years. This skill creates the app with
the platform's own creator tool, then adds the structure that keeps it maintainable:
feature folders, a pure business-logic core with real tests, strict analysis,
immutable models, typed errors, localized strings and a `.gitignore` that stops
secrets from ever reaching git.

## Reads / writes

- Reads: `profile.yaml` (`product.name`, `product.slug`, `stack.*`, `team.*`),
  `.product/stack.md`, `.product/validation.md` (MVP features become the first
  feature folders).
- Writes: the app project, `.gitignore`, `.editorconfig`, `README.md`, `AGENTS.md`,
  `CLAUDE.md`, an ADR for the layout and state-management choice.
- Owns keys: `phases.foundation` (shared with `environments`; set `in-progress` here,
  `environments` sets `done`).
- Does not own: bundle IDs and package names (`environments` sets `ids.*`). Use a
  placeholder base ID here and tell the user `environments` finalises it.

## Before you start

- If `.product/profile.yaml` is missing, tell the user to run the `start` skill.
- If `stack.mobile` or `stack.backend` is `null`, run `stack-advisor` first.
- If app code already exists, don't re-create it. Audit it against the
  checklist in [references/layout.md](references/layout.md), propose the gaps as
  a list, and fix only what the user approves.
- The admin dashboard (`stack.admin: nextjs`) is **not** created here; the
  `admin-dashboard` skill owns it.
- Check that the creator tool is installed and current (see the stack reference).
  Look up the current stable version on the official site and record it with the date.

## Ask the user

Ask in one message:

1. **Base identifier** in reverse-DNS form, e.g. `com.yourcompany.appname`. [the
   domain they own, reversed; it is hard to change after the first store upload]
2. **Repo layout:** app at the repo root, or a monorepo with `app/` plus
   `packages/` (and later `server/`, `admin/`)? [monorepo if a backend or admin
   will live in the same repo; root otherwise]
3. **State management** (Flutter and Expo only) [the stack reference names one
   recommended default; keep the team's existing choice if they have one]
4. **Languages at launch:** source language and any others. [source language
   only, but wire localization anyway: adding a language later is then just
   translation, not a refactor]

## Steps

1. **Create the project with the official creator.** Follow the stack reference:
   - `stack.mobile: flutter` → [references/flutter.md](references/flutter.md)
   - `stack.mobile: expo` → [references/expo.md](references/expo.md)
   - `stack.mobile: native` → [references/native.md](references/native.md)

   Use only the platforms in `product.platforms` (iOS and Android). Don't add web
   or desktop targets nobody asked for; each one is more surface to build and test.
2. **Write `.gitignore` before anything is committed.** Start from the creator's
   generated file, then append [templates/gitignore-secrets](templates/gitignore-secrets).
   It blocks `.env*`, keystores, signing certificates, provisioning profiles,
   service-account JSON and private keys. A secret that reaches git stays in its
   history even after you delete the file, so it must be rotated.
   Public client config files (Firebase `google-services.json` /
   `GoogleService-Info.plist`, a Supabase publishable key) are identifiers, not
   secrets; `environments` decides whether to commit them.
3. **Lay out by feature, with layers.** Create the folder structure in
   [references/layout.md](references/layout.md): one folder per MVP feature, each
   with `ui/`, `state/`, `domain/`, `data/`, plus a shared `core/` for app-wide
   plumbing. Add one example feature end to end (screen → state → use case →
   repository) so later work has a pattern to copy.
4. **Create the pure business-logic module.** A separate package or module with
   **no UI-framework imports** that holds rules, calculations and validation. It
   is the most-tested code in the app and the easiest to test. Set its coverage
   gate high (recommend 90%+; record the number the user picks) and the app's
   gate lower. The stack reference shows how to create it and enforce "no
   framework imports".
5. **Turn on strict analysis.** Strict compiler or analyzer flags plus the lint
   set from the stack reference. Treat warnings as errors in CI from day one; it
   is cheap now and painful to retrofit.
6. **Immutable models and typed errors.** Models are immutable value types with
   copy-with-changes. Business logic returns a result type (success or a typed
   failure) instead of throwing; only the outer layers turn failures into UI.
   The stack reference names the idiomatic tools.
7. **Wire localization.** Set up the platform's localization system and move every
   user-visible string from the template into it, including the app name. Add a
   lint or review rule against hardcoded strings. Pick the source-of-truth
   language and note it in `AGENTS.md`.
8. **Add `.editorconfig`** from [templates/editorconfig](templates/editorconfig).
9. **Write `README.md`** from [templates/README.md](templates/README.md): what the app
   is, prerequisites, and the exact commands to install, run, test and analyze.
   Run each command yourself and paste the ones that worked.
10. **Write `AGENTS.md`** from [templates/AGENTS.md](templates/AGENTS.md), filled in
    for this stack: structure, conventions, the commands, and the "do not" list.
    Then write `CLAUDE.md` from [templates/CLAUDE.md](templates/CLAUDE.md), which
    only points to `AGENTS.md` so the two never drift.
11. **Verify:** run the analyzer, the tests (with coverage for the core module) and
    a debug build for iOS and Android. Fix until all are clean.
12. **Commit locally** in logical steps (creator output; structure and tooling;
    example feature). Before the first commit, run `git status` and check that no
    file matching the secrets patterns is staged. Don't push; `git-strategy`
    creates the remote.

**Formatter warning (write it into `AGENTS.md`):** format only the files you
change. Never run a repo-wide formatter as a drive-by in a feature PR. Formatter
versions differ between machines, and one sweeping reformat buries the real change
in thousands of lines and causes merge conflicts for everyone. If the repo needs a
reformat, do it once, alone, in its own PR, with the formatter version pinned.

## Confirm before

- Overwriting or restructuring existing code (audit mode).
- Adding a paid dependency or service (none should be needed here).
- Nothing is pushed or deployed by this skill.

## Done when

- The analyzer reports zero issues with the strict settings.
- Tests pass, and the core module meets its coverage gate.
- Debug builds run on an iOS simulator and an Android emulator or device.
- The template's user-visible strings come from localization files.
- `git ls-files` shows no `.env`, keystore, `.p12`, `.p8`, `.jks`, `.mobileprovision`
  or service-account JSON.
- `README.md`, `AGENTS.md`, `CLAUDE.md`, `.editorconfig` exist, and the README
  commands work as written.

## Record

- `profile.yaml`: `phases.foundation: in-progress` (`environments` completes it).
- ADR (via `decision-record`): repo layout, state management, the core-module
  coverage gate, and the lint set.
- `status.md`: creator tool version and date checked, the commands, the base ID
  placeholder, "Next: environments".

## Next

`environments`, then `git-strategy`.
