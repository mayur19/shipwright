# Incident comms: <Product>

Rules: short, honest, no blame, no technical jargon, no promised times you don't
control. Say what users should do (if anything). Translate into every listing
language before you need it. Every public post is Confirm-before.

## In-app banner (via live-ops config)

- Investigating: "Some people are having trouble with <feature>. We're on it and will update here."
- Workaround: "<Feature> is temporarily unavailable. Your data is safe. You can still <core action>."
- Resolved: "<Feature> is working again. Sorry for the trouble."

## Status / social post

> **<Short title>** (<YYYY-MM-DD HH:MM UTC>)
> We're seeing <problem> affecting <who>. <Your data is safe. | We're investigating whether data was affected.>
> Next update by <time> or sooner.

Resolved:

> **Resolved: <Short title>**
> From <start> to <end> UTC, <what users experienced>. The cause was <plain-language cause>. <What we've done so it doesn't happen again.> Sorry for the disruption.

## Store review reply

> Thanks for letting us know, and sorry about this. A bug in version <x.y> caused <problem>. Version <x.y+1> fixes it and is rolling out now. Please update from the store. If it still happens, write to <support email> and we'll help directly.

(Keep it specific to the review; don't paste identical replies everywhere.)

## Support email reply

> Hi <name>,
> Thanks for reporting this. We've confirmed <problem> and <are fixing it | fixed it in version x.y>. <Workaround if any.> <If a purchase is involved: how it will be restored or refunded, and through which store.>
> We'll write again when it's fully resolved.

## Purchases affected

Refunds for store purchases are handled by Apple / Google; point users to the
store's refund request page. If the backend failed to grant a purchase, restore
access server-side first, then reply.

## Data / privacy incident

Use wording reviewed with the `compliance` skill. Follow the notification duties
for each market. Don't speculate about scope before you know it.
