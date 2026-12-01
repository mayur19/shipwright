# Flag design

## Kinds of flags

| Kind | Example key | Lifetime | Compiled default |
|---|---|---|---|
| Kill switch | `chat_enabled` | permanent | the shipped state (usually `true`) |
| Release / rollout | `new_onboarding_rollout_percent` | temporary: remove after 100% | `0` |
| Update gate | `ios_min_supported_build`, `ios_latest_build`, `android_...` | permanent | `0` |
| Operational value | `max_upload_mb`, `sync_interval_seconds` | permanent | today's value |
| Live ops | `live_ops_promos` (JSON) | permanent slot, entries expire | `[]` |
| Experiment | `paywall_variant` | temporary: remove after the decision | control variant |

Why a kill switch defaults to "on": the compiled default is what the app does
offline and on the very first launch. A feature that defaults off could never work
offline. The switch works once the app has fetched config at least once, which is
true for almost every active user.

## Naming

- `snake_case`, feature first: `checkout_enabled`, `checkout_rollout_percent`.
- Booleans end in `_enabled`; percentages end in `_percent`; platform-specific keys
  start with `ios_` / `android_`.
- Same keys in every environment. Never encode the environment in the key.

## Registry fields (every flag)

key · type · compiled default · description · owner · created · removal date or
`permanent` · kill switch (yes/no) · server-enforced (yes/no) · current prod value
· where to change it.

**A flag that can't be turned off is a bug:** if switching it off would crash the
app, leave a dead screen, or corrupt data, fix the code path before shipping it.
Test both states.

## Evaluation rules

1. Read the active value; if missing or invalid → compiled default.
2. Validate types and ranges (`0 ≤ percent ≤ 100`, URLs are https, JSON parses
   against the expected shape). Invalid → default and a non-fatal log.
3. Evaluate once per session for UI flags (no mid-screen flips), but live for kill
   switches and the update gate if the config source supports real-time updates.

## Percentage rollouts

Use the config source's built-in percentile targeting when it has one (Firebase
"user in random percentile" conditions). Otherwise bucket deterministically:

```
bucket = fnv1a_32(flag_key + ":" + stable_id) mod 100
enabled = bucket < rollout_percent
```

- `stable_id`: the signed-in user's opaque ID, else an install ID stored locally.
- Including the flag key means users land in different buckets per flag.
- Use the same hash on the server when the server enforces the flag; add a
  unit test with fixed vectors so app and server agree.
- Ramp: 1–5% → 20% → 50% → 100%, watching crash-free rate and errors for the
  variant between steps. The user decides the steps.

## Live ops (promos, banners, events)

Shape (JSON value):

```json
[
  {
    "id": "spring_sale_2026",
    "type": "banner",
    "start_at": "2026-04-01T00:00:00Z",
    "end_at": "2026-04-08T00:00:00Z",
    "title_key": "promo_spring_title",
    "body_key": "promo_spring_body",
    "cta_route": "/paywall?placement=spring_sale",
    "min_build": 0,
    "platforms": ["ios", "android"]
  }
]
```

- Text uses localization keys that ship in the app, or a per-locale text map
  with a fallback locale, so a missing translation never shows a raw key.
- The client ignores entries that are outside their time window (UTC), have an
  unknown `type`, a route that doesn't exist in this build, or `min_build` above
  the running build.
- Missing or broken config → no promo. Never an error screen.
- Prices always come from the store SDK at runtime, never from config.
- Schedule entries ahead of time and test them in staging by setting the window to "now".

## Removing a flag

After full rollout and one stable release: delete the code path for "off",
delete the key from code defaults, then from the config source (in that order, so
old builds still get a value), and mark it removed in the registry.
