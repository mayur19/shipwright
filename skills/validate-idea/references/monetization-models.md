# Monetization models for mobile apps

Check store commission rates, small-business programs and regional rules on the
official pages at run time (Apple: developer.apple.com, App Store Small Business
Program and current pricing docs; Google: Play Console Help "service fees"). Rules
differ by country and change often (e.g. alternative billing in some regions).

| Model | Fits when | Watch out for | Engineering it adds |
|---|---|---|---|
| **Free** | growth or validation first, or a companion to another business | no revenue signal; decide the eventual model anyway | none |
| **Ads** | high-frequency, broad audience, low willingness to pay | needs large daily usage to earn meaningful money; ad-network policy bans can end revenue overnight; privacy consent (ATT on iOS, consent in EU/UK) | ad SDK, consent flow, mediation, frequency caps, remote kill switch |
| **One-time IAP** (unlock, packs, cosmetics) | clear "pro" feature or content | one-off revenue; must not be pay-to-win if competitive | store products, server-side receipt validation, restore purchases |
| **Subscription** | ongoing value: sync, content, service, tools used weekly | stores require clear terms and easy cancellation; churn; reviewers scrutinise paywalls | entitlements, renewal/refund webhooks, grace periods, restore, paywall |
| **Paid upfront** | niche pro tool with strong brand or audience | discovery is much harder; no trial | minimal |
| **Hybrid** (ads + remove-ads IAP/subscription, freemium + subscription) | common default for consumer apps | complexity; test one variable at a time | union of the above |

## Rules of thumb

- Digital goods consumed in the app must use the store's billing on both platforms
  (with region-specific exceptions). Physical goods and real-world services use a
  normal payment provider. Check the current App Store Review Guideline 3.1 and the
  Google Play Payments policy before deciding.
- Price from evidence: put the brief's competitor prices in a table and position
  relative to them (cheaper / same / premium) with a reason.
- Decide now even if launch is free. Adding subscriptions later means a data model
  change, server webhooks, a store review, and maybe a privacy-label update.
- Never sell gameplay or competitive advantage in a game marketed as fair. It
  damages trust and reviews.
