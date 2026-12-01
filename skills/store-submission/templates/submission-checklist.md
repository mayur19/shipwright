# Submission checklist: <Product> <version>

## Requirements looked up this cycle

| Requirement | Current value | Source | Checked |
|---|---|---|---|
| Apple required screenshot sizes | | | YYYY-MM-DD |
| Play screenshot / feature graphic specs | | | |
| Play target API level requirement | | | |
| Apple minimum Xcode / SDK for uploads | | | |
| Privacy manifest / required-reason API rules | | | |
| Play new-account closed testing rule (if personal account) | | | |
| Account deletion rules (Apple + Play) | | | |

## Build

- [ ] Release build from the tagged commit; build number higher than any uploaded
- [ ] Play `targetSdk` meets the requirement above
- [ ] Export compliance key set
- [ ] Privacy manifest present; Xcode privacy report reviewed
- [ ] No debug banners, test ads, staging endpoints or "beta" text

## In-app policy features (checked on the release build)

- [ ] Account deletion in app (and web URL for Play), if accounts exist
- [ ] Privacy policy link opens
- [ ] Paywall: price, period, renewal, terms/EULA + privacy links, restore (subscriptions)
- [ ] ATT prompt only if tracking; purpose strings are honest and specific
- [ ] Consent flow runs before SDKs that need it (if applicable)

## Consoles

- [ ] App Privacy answers match `docs/legal/data-inventory.md`
- [ ] Data safety answers match `docs/legal/data-inventory.md`
- [ ] Age rating + IARC content rating done
- [ ] Target audience, ads declaration, app access done (Play)
- [ ] Agreements, tax and banking complete (needed for paid apps / IAP)
- [ ] IAPs / subscriptions attached to this version (Apple) and active (Play)
- [ ] Listing text, screenshots per required size, URLs
- [ ] Review notes + demo account tested on a clean install today

## Release settings (user's choice)

- Apple: <manual | automatic> release; phased release <on | off>
- Play: track <production | closed>; rollout steps <e.g. 5% → 20% → 50% → 100%>; managed publishing <on | off>

## Past rejections (never again)

| Date | Store | Clause | Cause | Fix |
|---|---|---|---|---|
