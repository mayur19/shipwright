# Severity levels

Severity is about **user and business impact now**, not about how hard the bug
is. When unsure, pick the higher level; downgrading later is cheap.

| Level | Definition | Generic examples | Response (default; user decides) | Postmortem |
|---|---|---|---|---|
| **SEV1** | Most users can't use the core loop, data is lost or exposed, money is wrong, or a legal/store-policy breach is live | App crashes on launch for a whole version; login down; backend down; data leak or wrong users seeing others' data; purchases charged but not granted at scale; runaway cloud bill; leaked production secret | Drop everything, any hour. Fastest lever first. Comms within the first hour. | Always |
| **SEV2** | A major feature is broken or a significant share of users is hurt, but there's a workaround or the core loop still works | Crash rate spike on one OS version; push notifications not delivered; sync delayed for hours; paywall failing on one platform; a scheduled job failing | Same day. Kill switch or rollback if available. | Always |
| **SEV3** | Minor or cosmetic, small share of users, or no user impact yet | Layout broken on one device; a non-critical endpoint slow; a typo in a translation; an alert that's noisy | Next planned work session; normal ticket. | If it will recur |

## Adapting to the product

Replace the generic examples with this product's own, using `validation.md` (core
loop) and the MVP feature list. Payment, login, user data and the core loop
should all appear under SEV1 or SEV2 explicitly.

## Security and privacy

Any suspected exposure of personal data or credentials is SEV1 until proven
otherwise. Data-protection laws in some markets set deadlines for notifying
regulators and users. Check the obligations for `product.markets` with the
`compliance` skill and note them in `incident-response.md`.

## Roles (scale to team size)

- **Incident lead:** decides, pulls levers, keeps the timeline.
- **Comms:** updates users, store replies, support inbox.
- **Fixer(s):** investigate and ship the fix.

Solo: one person holds all three; write the timeline as you go anyway, because
the postmortem depends on it.
