# App Store Optimization

Store search is the biggest free channel. Character limits, fields and
experiment tools change: check the current App Store Connect and Play Console
help pages and record the limits you used.

## Keywords

1. Start from `brief.md`: the problem words users use, competitor category
   terms, and the review language from competitor listings (what users call the
   thing). Don't put competitor brand names in your metadata. Both stores prohibit it.
2. For each candidate, note relevance (1–5) and an estimate of popularity and
   difficulty (from the stores' own search suggestions, plus any ASO tool the
   user already pays for; mark estimates as estimates).
3. Pick a primary keyword for the title, 2–3 for the subtitle / short description,
   and fill the rest per the store's rules.

## Fields

| | Apple | Google |
|---|---|---|
| Indexed for search | app name, subtitle, keyword field (comma-separated, no spaces, no repeats of words already in name/subtitle) | title, short description, full description |
| Not a ranking lever | description (for conversion) | — (description is indexed, so write naturally; no keyword stuffing) |
| Promo text | changeable without a new version | — |

Write for humans first: the title reads as "<Brand>: <primary benefit
keyword>". No ALL CAPS, emoji spam, "#1", "free" or price claims where policy forbids them.

## Screenshots that tell a story

- 5–8 frames. Frame 1–2 carry most of the conversion: the core outcome in a
  short caption ("See who owes what in 3 taps") over a real screen.
- Order: outcome → core loop steps → differentiator → social proof/trust →
  call to action. One idea per frame, large captions readable at thumbnail size.
- Use the device sizes each store currently requires (check the required set).
  Localize captions for each listing language.
- Optional app preview video: the first seconds must show the app in use.

## Localization

Localize the name/subtitle/keywords/screenshots for each market in
`product.markets`. Even an English-language app benefits from localized
metadata. Have a native speaker check it; don't ship raw machine translation
for primary markets.

## Experiments

- **Apple Product Page Optimization:** test icon, screenshots, preview video
  (check what can be tested and how many treatments). **Custom product pages**
  for specific ad or community campaigns.
- **Google Play store listing experiments:** test icon, graphics, short and full
  description per locale. **Custom store listings** per country or campaign.
- One variable at a time. Run until the console reports a confident result. Record
  the hypothesis and result in `docs/growth/aso.md`.

## Ratings and reviews

- Reply to reviews, especially negative ones, politely and with a fix date when
  you have one. Both consoles support replies.
- Never incentivise, buy, swap or fake reviews.
