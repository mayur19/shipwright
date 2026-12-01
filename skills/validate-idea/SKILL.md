---
name: validate-idea
description: Turns a market brief into a go, pivot or no-go decision. Scores the idea on evidence, cuts the MVP to one core loop, picks a monetization model from live competitor pricing, sets launch success and kill criteria, and proposes cheap validation experiments. Writes .product/validation.md. Use when the user asks "should I build this", "is my idea good", "what should the MVP include", "how should I make money from this app", "define my MVP", or after market-research.
license: MIT
metadata:
  version: "0.1.0"
  phase: validate
---

# Validate idea

Most apps fail from building the wrong thing, not from bad code. This skill makes
the go / no-go call explicit, shrinks the first version to the smallest thing
that tests the idea, and writes down in advance what result would mean "stop".

## Reads / writes

- Reads: `.product/brief.md` (required), `profile.yaml` (`product.*`, `team.*`).
- Writes: `.product/validation.md` (from [templates/validation.md](templates/validation.md)).
- Owns keys: `monetization.model`, `phases.validate`.

## Before you start

If `brief.md` is missing and `phases.discover` isn't `skipped`, run
`market-research` first. If discover was skipped, ask the user for the evidence
they have (interviews, waitlist, existing users) and score on that, noting the gap.

## Ask the user

1. **Goal for this app:** side project / income / venture-scale business? This
   changes the bar for "go". [ask; no default]
2. **Time and money budget** to reach launch: hours per week and cash. [ask]
3. **Unfair advantages:** audience, domain expertise, distribution channel,
   data, partnerships. [none is a valid answer]
4. **Must-have features in their head**, before you cut them. [list]

## Steps

1. **Score** the idea with [references/scorecard.md](references/scorecard.md). Each
   criterion gets 1–5, **with the evidence from the brief that justifies it**. No
   evidence means a score of 2 at most, marked "unverified".
2. **Decide:** go / pivot / no-go, using the thresholds in the scorecard and the
   user's goal. If pivot, propose 1–2 concrete pivots that the evidence supports
   (narrower segment, different platform, different business model). Be direct.
   A clear "no-go" early is a good outcome.
3. **Define the core loop:** the one repeated action that delivers the value
   (e.g. "add expense → see who owes what → settle"). Everything in the MVP serves
   this loop or is required by the stores (account deletion, privacy policy).
4. **Cut the MVP** with MoSCoW. **Must** stays at about 5 user-facing features or
   fewer. Move every "nice" item to Should/Could/Won't, with a one-line reason.
   Show the user what you cut. They decide, but challenge anything that doesn't serve the loop.
5. **Pick monetization** with [references/monetization-models.md](references/monetization-models.md).
   Base the price on what the brief's competitors actually charge (cite them),
   and check the current store commission rates on the official Apple and Google
   pages. Record the date. Monetization changes the backend (receipt validation),
   compliance and store review, so decide it now even if launch is free.
6. **Set success and kill criteria** for the first 4–8 weeks after launch:
   activation, retention (D1/D7/D30), conversion and reviews. Look up current
   category benchmarks from a cited source if available; otherwise mark the
   targets as the user's own goals. Write one kill line: "If <metric> < <value> by
   <date>, we stop or pivot."
7. **Propose 1–3 cheap experiments** to run *before or during* the build (see
   scorecard § Experiments): landing page with waitlist, 5–10 user interviews
   with the script in [references/interview-script.md](references/interview-script.md),
   a fake-door test, or a concierge version. Each has a pass threshold.
8. Write `.product/validation.md`.

## Confirm before

- Anything that publishes (landing pages, ads, posts). Experiments are proposed
  here; running them with external exposure needs the user's yes, and the
  `launch-and-growth` skill can build the landing page.

## Done when

- `validation.md` has scores with evidence, a decision line, the core loop, the
  MoSCoW table, the monetization model with cited prices, and success + kill criteria.

## Record

- `profile.yaml`: `monetization.model`, `phases.validate: done`.
- ADR (via `decision-record`) for the monetization model and for a no-go or pivot.
- `status.md`: decision, MVP size, model.

## Next

- Go: `stack-advisor`.
- Pivot: `market-research` again on the pivoted idea (refresh mode).
- No-go: stop. Summarise what was learned.
