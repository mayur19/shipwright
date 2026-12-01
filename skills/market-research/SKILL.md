---
name: market-research
description: Researches a mobile app idea with live web and app-store data. Finds competitors on the App Store and Google Play, captures ratings, pricing and update activity, mines reviews for unmet needs, gathers demand signals and writes a sourced market brief to .product/brief.md. Use when the user says "research my idea", "who are my competitors", "is there a market for this", "analyse the app store for X", "competitor analysis", or at the discover phase of a Shipwright project.
license: MIT
metadata:
  version: "0.1.0"
  phase: discover
---

# Market research

Before writing code, find out who already solves this problem, how well, what
users complain about, and whether anyone is searching for it. Everything here
comes from live sources with links and dates. A brief built from memory is worse
than none.

## Reads / writes

- Reads: `product.one_liner`, `product.platforms`, `team.*` from `profile.yaml`.
- Writes: `.product/brief.md` (from [templates/brief.md](templates/brief.md)).
- Owns keys: `product.markets`, `phases.discover`.

## Before you start

- You need web search and page fetching. If this agent has neither, say so and
  stop. Don't produce a brief from memory.
- If `.product/brief.md` exists, ask whether to refresh it (new dated section) or
  start over.

## Ask the user

1. **Target markets:** which countries or languages first? [their home market + US]
   Store results, competitors and pricing differ by country.
2. **Who exactly is the user?** One sentence persona. [infer from the one-liner and confirm]
3. **Known competitors or inspirations** they already have in mind. [none]
4. **Depth:** quick scan (about 5 competitors, 20 minutes) or deep dive (10–15
   competitors, review mining, sizing). [quick scan for a first pass]

## Steps

1. **Frame the search.** Write 8–15 search terms: the problem in user words, the
   category name, feature words and competitor names. Include terms in each target
   market's language. See [references/research-playbook.md](references/research-playbook.md) § Queries.
2. **Find competitors** on both stores and the web (playbook § Finding competitors).
   Include direct competitors (same job, same platform), indirect ones (same job,
   different form: web app, spreadsheet, paper) and the incumbents users
   would have to leave.
3. **Profile each competitor**. Record only what you observed, with the URL:
   name, developer, store links, rating and rating count per store, Play install
   range, price / IAP / subscription prices, last update date, core features, and
   positioning in their own words. Leave a field blank rather than guess.
4. **Mine reviews** for the top 3–5 competitors (playbook § Review mining). Read
   recent 1–3★ reviews and the 4★ "would be 5 if..." ones. Cluster complaints
   into themes, count them, and quote 1–2 short examples per theme with the source.
5. **Gather demand signals** (playbook § Demand): store autocomplete suggestions,
   search-trend direction, community threads where people ask for this, and
   rating-count growth of competitors as a proxy for downloads. Label each signal's strength.
6. **Size it roughly**, only if the user chose deep dive. Do a bottom-up estimate
   (reachable users × conversion × price) with every assumption stated and its source.
   Never present a top-down "the market is $XB" figure as the opportunity.
7. **Find the gap.** From reviews and the feature grid: what do users want that no
   one does well? Which segment is underserved? What would make someone switch?
   Mark clearly that this section is inference.
8. **Note platform and policy risks** for this category: health, finance, kids,
   gambling-like mechanics, user-generated content, location tracking. Check the
   current App Store Review Guidelines and Google Play policy pages for the
   category and link the relevant sections.
9. Write `.product/brief.md` from the template. Put the sources list (URL + date
   accessed) at the end. Keep it scannable: tables over prose.
10. Give the user a 5-line summary: the competition level, the top 3 user pains,
    the gap, the strongest demand signal, and the biggest risk.

## Confirm before

- Nothing external is changed by this skill. Don't sign up for paid research tools.
  If a paid tool (app-intelligence or keyword-volume services) would add real value,
  name it and let the user decide.

## Done when

- `brief.md` has at least 5 competitors (or an explicit note that fewer exist),
  a review-themes table, at least 3 demand signals, and a sources section where
  every competitor fact links to a URL with an access date.
- Observed facts and inferences are visibly separated.

## Record

- `profile.yaml`: set `product.markets`; set `phases.discover: done`.
- `status.md`: competitors found, top pain, gap, sources count.

## Next

`validate-idea`, which turns this brief into a go / no-go decision and an MVP scope.
