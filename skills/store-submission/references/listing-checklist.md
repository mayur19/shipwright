# Listing checklist

Character limits, screenshot sizes and required device classes change. Look them
up in App Store Connect Help ("Screenshot specifications", "App information") and
the Play Console Help ("Add preview assets", "Store listing") at submission time,
and record the values with the date in `store/submission-checklist.md`.

## Fields

| Field | App Store Connect | Google Play | Notes |
|---|---|---|---|
| App name | Name | App name | Brand plus one descriptive word if it fits. Names must not include other brands or prices. |
| Short line | Subtitle | Short description | The core benefit in plain words. |
| Keywords | Keywords field (hidden) | none; Play indexes the description | Comma-separated, no spaces wasted, no competitor names, don't repeat words from the name. |
| Long text | Description | Full description | First lines matter most. Describe the core loop, then key features, then the subscription terms if any. |
| Promo text | Promotional text (editable without review) | none | Use for seasonal messages. |
| What's new | Release notes per version | Release notes per release | Human-readable; "bug fixes" alone wastes the slot. |
| Category | Primary + optional secondary | App category + tags | Pick where competitors from `brief.md` rank. |
| Support URL | required | contact email required, website optional | A page that actually answers questions, plus an email. |
| Marketing URL | optional | website optional | The landing page from `launch-and-growth` if live. |
| Privacy policy URL | required | required | Public URL, matches the in-app link. |
| Terms / EULA | Use Apple's standard EULA or a custom one; for subscriptions add a terms link in the description | link in description | A missing terms link on a subscription app is a common rejection. |
| Copyright | required | none | "YYYY <legal entity>". |
| Age / content rating | Age rating questionnaire | IARC questionnaire | Answer for the content and features (user chat, gambling-like mechanics, ads). |
| Pricing and availability | price tier and countries | countries, free/paid | Country list should match `product.markets`. |

## Visual assets

- **Screenshots:** for every device class the store currently requires (look it
  up). If the app supports tablets, tablet screenshots are required too. Capture
  from release builds with realistic demo data; no placeholder text, no debug banners.
- First two screenshots: the core loop and the main outcome. Captions are short
  and readable at thumbnail size.
- Localize screenshots where the UI is localized.
- **App icon:** comes from the build on iOS; Play needs a separate hi-res icon.
- **Feature graphic:** required by Play.
- **App preview (iOS) / promo video (Play):** optional. Only add one if it shows real
  app footage; previews must be captured from the app.

## Localized listings

- One folder per locale (see `automation.md`). Translate name, subtitle, keywords
  and description separately per market. Keywords are not translations; research them.
- Human review for every language that ships. Record who reviewed in `status.md`.

## Before you submit the listing

- Every URL opens without login.
- No claims you can't support ("#1", "best", medical/financial promises).
- No mention of the other platform ("also on Android") in the Apple listing, and
  vice versa.
- Prices are not written into screenshots (they vary by country).
