# Research playbook

How to get real data with ordinary web search and page fetching. Store pages and
third-party sites change layout often. If a source won't load or blocks automated
access, use another one and note the gap. Never invent a number.

## Queries

Build queries from four angles, in each target market's language:

| Angle | Examples (for a "split bills with roommates" app) |
|---|---|
| Problem, in user words | "split rent with roommates app", "who owes what roommates" |
| Category | "expense sharing app", "bill splitting app" |
| Feature | "split bills receipt scan", "recurring shared expenses" |
| Competitor | "<competitor> alternative", "<competitor> vs", "apps like <competitor>" |

"<competitor> alternative" and "apps like" queries surface lists of competitors
and the reasons people leave them.

## Finding competitors

- **App Store:** web search `site:apps.apple.com <term>`. Listing URLs look like
  `apps.apple.com/<country>/app/<name>/id<digits>`. Change the country code to check
  other markets.
- **Google Play:** web search `site:play.google.com/store/apps <term>`. Listings
  show the install range ("100K+ downloads"), rating, rating count, "Updated on",
  "Contains ads" and "In-app purchases".
- **Curated lists:** "best <category> apps <current year>" articles, Reddit/forum
  threads asking for recommendations, Product Hunt.
- Note when a competitor appears only on one platform. That's a possible opening.

## Competitor fields

| Field | Where | Notes |
|---|---|---|
| Rating + count | both store pages | rating count is the best public proxy for scale |
| Installs | Play only (range) | Apple publishes no download counts |
| Pricing | store page "In-App Purchases" / "Price" | record currency and country |
| Last updated | both store pages | > 12 months without an update suggests an abandoned app: an opening, or a sign the market is dead |
| Size of team | developer page, website, LinkedIn | solo dev vs funded company changes the threat |
| Positioning | first lines of the description | their words, quoted |

## Review mining

1. Open the store page reviews (or a review aggregator if store pages don't load
   fully). Prefer **recent** reviews; complaints about bugs fixed years ago don't count.
2. Read about 30–50 reviews per top competitor, weighted to 1–3★ and the "4★ but..." ones.
3. Tag each complaint with a theme: missing feature, too expensive, ads, bugs/crashes,
   sync/data loss, onboarding, privacy, support, platform missing.
4. Table: theme → count → example quote (short) → source URL.
5. Also note what people **praise**. That's the baseline you must match.

## Demand

| Signal | How | Strength |
|---|---|---|
| Store autocomplete | type the problem into store search via web results or a suggestion tool; note suggestions | medium |
| Search trend direction | a public search-trends tool for the main terms over 5 years, per market | medium (direction only, not volume) |
| Community asks | Reddit, forums, Q&A sites: "is there an app that..." threads, and their dates and upvotes | strong if recent and repeated |
| Competitor growth | rating count now vs a dated snapshot (archive services) | medium |
| Willingness to pay | competitors charging money and still well rated; complaints about price vs about value | strong |
| Keyword volume | paid ASO tools only. Say so; don't estimate it yourself | n/a unless the user has one |

## Sizing (bottom-up only)

```
reachable users in launch market  (source)
× share who have the problem      (source or stated assumption)
× share you can reach in year 1   (assumption, justify)
× conversion to paying            (category benchmark from a cited source, or assumption)
× annual revenue per payer        (from competitor pricing)
= year-1 revenue range (low / mid / high)
```

Every line gets a source or the word **assumption**. Ranges, not single numbers.

## Ethics and limits

- Read public pages only. Don't log in, bypass paywalls, or ignore robots rules.
- Quote reviews briefly. Don't republish whole reviews or reviewer names.
