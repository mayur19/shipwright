# Children, age gating and kids store programs

Check the current official sources every time: FTC COPPA rule and FAQ, App
Store Review Guidelines § 1.3 (Kids Category) and § 5.1.4, Google Play
**Families** policies (target audience and content, Families Self-Certified Ads
SDK program), and the local laws for each market (e.g. the UK ICO children's code).

## Decide the audience (ADR)

| Audience | What follows |
|---|---|
| Adults / teens only, not appealing to children | state it in the policy; set the age rating honestly; in Play's target audience, don't select child age groups; no child-directed content or marketing |
| Mixed (children may use it) | neutral age screen; children get a restricted experience (no personalised ads, limited data, no social features without parental consent) |
| Directed to children | Apple Kids Category and/or Play Families rules apply in full; COPPA-style parental consent where you collect personal data; only certified ad SDKs or none; no third-party analytics that track |

## Age gate, done properly

- **Neutral:** ask for a birth date or age without hinting at the "right" answer
  or the minimum age, and don't let the user simply go back and change it.
- Store only what you need (an age band, not the full birth date, where possible).
- Where platform age-range signals exist (check Apple's and Google's current
  APIs), consider using them, and record the decision.
- Parental gates (for purchases and outbound links in kids apps) must be hard
  enough for a child, e.g. a question an adult can answer. Check § 1.3 for the current expectation.

## SDK audit for child audiences

For every row in the inventory: is the SDK allowed for children? Ads: only
networks certified for families and configured for child-directed treatment
(e.g. the ad request's child-directed / under-age-of-consent flags). Analytics:
disable advertising identifiers and tracking. Remove any SDK that can't meet
the rules.
