# Landing page

## Structure (one page is enough to start)

1. **Hero:** headline (the one-liner, in the user's words, not jargon), one
   sentence of support, the two store badges, one phone screenshot or short
   loop video.
2. **3 benefits**, each with a real screenshot. Show the core loop.
3. **Social proof** only if real (press quotes, real review excerpts with permission).
4. **Waitlist form** (pre-launch) or the badges again (post-launch).
5. **Footer:** privacy policy, terms, support email/page, account-deletion page,
   press kit, company name.

## Store badges

- Download the badges from the official sources and follow each brand's rules:
  Apple's **App Store marketing guidelines** (badge artwork from Apple's
  marketing resources/tools site) and Google Play's **badge guidelines** (badge
  generator on the Play site / partner marketing hub). Check the current pages.
- Use the localized badge for each page language. Don't recolour, animate,
  crop or redraw them. Keep the required clear space and minimum size, and give both
  badges equal size and prominence.
- Link each badge directly to the store listing (App Store URL with the app ID;
  Play URL with `?id=<package>`). Add UTM-style campaign parameters on Play links
  if you want install attribution (check Google's current campaign-URL builder).

## Smart app banner

```html
<meta name="apple-itunes-app" content="app-id=<APP_STORE_ID>, app-argument=https://<domain>/<path>">
```

Safari on iOS shows it automatically, with an Open button if the app is installed.
Other browsers ignore it, so show your own small, dismissible banner on Android
(remember the dismissal), linking to Play or the App Link. No full-screen
"get the app" interstitials. Search engines penalise them, and users bounce.

## Performance and accessibility

- Static or pre-rendered HTML, compressed images (modern formats with fallbacks),
  explicit image sizes to avoid layout shift, no heavy tracking scripts before
  consent.
- Check Core Web Vitals with Lighthouse / PageSpeed Insights and fix red items.
- Semantic headings, alt text, contrast, keyboard focus.

## SEO checklist

- `<title>` ≈ "<Product>: <benefit>"; meta description = 1–2 sentence pitch.
- `<link rel="canonical">`, `lang` attribute, `hreflang` if localized pages exist.
- Open Graph: `og:title`, `og:description`, `og:image` (a 1200×630-style share
  card; check current recommended sizes), `og:url`, `og:type`; Twitter card tags.
- `robots.txt` allowing crawl (except private paths) and pointing to `sitemap.xml`.
- JSON-LD from `templates/structured-data.json`. Google requires a rating or
  review for the app rich result. Use only real ratings shown on the page. If
  you have none yet, keep the markup without them and accept no rich result.
- Submit the sitemap in Google Search Console and Bing Webmaster Tools
  (the user verifies the domain; a DNS change needs a confirm).

## Waitlist

- One email field, a clear promise ("one email at launch, no spam"), double opt-in
  where the law or the email tool requires it, and a link to the privacy policy.
- Store sign-ups in the chosen email tool, or in the backend with a consent timestamp.
- Add the email tool to the compliance data inventory.
