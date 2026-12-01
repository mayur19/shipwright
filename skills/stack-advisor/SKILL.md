---
name: stack-advisor
description: Recommends the tech stack for an iOS and Android app, covering the mobile framework (Flutter, React Native with Expo, or native SwiftUI and Kotlin), the backend (Firebase, Supabase or custom) and an optional Next.js admin dashboard. Interviews the user about their idea, skills, budget and native-feature needs, checks current versions and pricing live, then explains one recommendation with alternatives and records the choice. Use when the user asks "which stack should I use", "Flutter or React Native", "Firebase or Supabase", "native or cross-platform", "what should I build my app with", or at the stack phase.
license: MIT
metadata:
  version: "0.1.0"
  phase: stack
---

# Stack advisor

The stack decides how fast the user can ship, who they can hire, what it costs to
run and how painful it is to change later. This skill makes one clear
recommendation fitted to *this* idea and *this* team. It is not a menu. The user
makes the final call, and every later Shipwright skill adapts to it.

## Reads / writes

- Reads: `.product/brief.md`, `.product/validation.md` (MVP features, monetization),
  `profile.yaml` (`product.*`, `team.*`).
- Writes: `.product/stack.md` (from [templates/stack.md](templates/stack.md)), an ADR.
- Owns keys: `stack.mobile`, `stack.backend`, `stack.admin`, `stack.ci`,
  `product.platforms` (adds or removes `web-admin`), `phases.stack`.

## Before you start

- Read the MVP feature list from `validation.md`. If it's missing, ask the user
  for the 5 most important features. You can't choose a stack without them.
- If the project already has code (`start` detected a stack), the default
  recommendation is **keep it** unless a hard requirement rules it out. Rewrites
  cost more than they seem to.

## Ask the user

Ask in one message. Pre-fill what you can infer from the brief and validation and
ask the user to correct it.

1. **Team skills:** languages people already ship in (TypeScript/React, Dart,
   Swift, Kotlin, none). Who will maintain this in a year?
2. **Native features** the MVP or the next 12 months need, picking from:
   home-screen widgets, watch / CarPlay / Android Auto, background location,
   Bluetooth / hardware, AR, health data, background audio, heavy camera/video
   processing, on-device ML, deep OS integrations (Siri/Shortcuts, Live Activities).
3. **Data shape:** mostly documents per user (notes, settings, chats), or
   relational with joins and reporting (orders, inventory, bookings)?
4. **Realtime / offline:** must it work offline? Live multi-user updates
   (chat, collaboration, multiplayer)?
5. **UI style:** heavily branded or custom (games, rich animation), or
   platform-standard look?
6. **Web:** do they need a web dashboard to manage content, users, settings or
   support? A public web app too?
7. **Constraints:** data residency or compliance (health, finance, EU-only
   hosting), existing backend or API to reuse, monthly budget for infrastructure.

## Steps

1. Score the options with [references/decision-matrix.md](references/decision-matrix.md).
   Hard requirements filter first (e.g. Apple Watch app → native or a native
   module plan), then weights rank what's left.
2. Read the profiles of the top candidates:
   [references/mobile-options.md](references/mobile-options.md),
   [references/backend-options.md](references/backend-options.md),
   [references/admin-options.md](references/admin-options.md).
3. **Check live facts** for the top 2 combinations. For each, look up and cite
   with the date:
   - the current stable version and release cadence (official site or release notes)
   - any announced deprecation or major breaking migration in progress
   - free-tier limits and the price drivers that matter for this app (reads, MAU,
     storage, function invocations, egress) on the official pricing page
   - support for every native feature the user listed (official docs or the
     maintained plugin/package, with its last release date)
   - the minimum iOS/Android versions supported, compared with the target market's
     device base if relevant
4. **Present the recommendation** in this shape:

   ```
   Recommended: <Mobile> + <Backend> (+ <Admin>) on GitHub Actions
   Why (fit to you): 3 bullets tied to their answers
   What it costs: free-tier fit for the MVP; first price driver to watch
   Trade-offs you accept: 2 bullets
   Alternative 1: <combo>: choose it if <condition>
   Alternative 2: <combo>: choose it if <condition>
   Exit path: how hard it is to move off the backend later
   ```

   Keep it opinionated. If two options are honestly tied, say so and break the
   tie with the team's existing skills.
5. Let the user choose. Answer follow-ups, but don't reopen settled points unless
   a new fact appears.
6. Write `.product/stack.md` from the template, including the rejected
   alternatives and the live facts with sources.
7. Record the decision as an ADR with the `decision-record` skill (one ADR for
   the whole stack; separate ADRs only if the user decides parts separately).

## Confirm before

- Nothing external. No accounts or projects are created here; `environments` does that.

## Done when

- `stack.mobile`, `stack.backend`, `stack.admin`, `stack.ci` are set to allowed
  values; `stack.md` exists with sources; the ADR is `Accepted`.

## Record

- `profile.yaml`: the `stack.*` keys; update `product.platforms`; `phases.stack: done`.
- `status.md`: the chosen combo, the ADR number, the first cost driver to watch.

## Next

`scaffold-project`, then `environments`.
