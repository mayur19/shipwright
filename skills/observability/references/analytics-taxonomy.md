# Analytics event taxonomy

Track **few events, well**. A small named set tied to decisions beats hundreds of
auto-generated events nobody reads. Each event must answer a question in
`validation.md`, or it doesn't ship.

## Naming rules

- `snake_case`, `object_action` in past tense: `onboarding_completed`,
  `habit_created`, `paywall_viewed`, `purchase_completed`.
- Lowercase letters, digits and underscores; start with a letter.
- Stay within the tool's limits on name length, parameter count and parameter
  value length. Look them up for the chosen tool (Google Analytics for Firebase
  documents limits and reserved names/prefixes) and note them in the tracking plan.
- Prefer the tool's **recommended/standard event names** where they fit (for
  example standard purchase, sign-up, login, tutorial events), because reports and
  integrations understand them.
- Parameters are `snake_case`, typed, with a fixed set of allowed values when
  possible (`source: "onboarding" | "settings"`). No free text.
- Never rename a live event. Add the new one, run both, then retire the old one,
  noting it in the plan.

## Starter set (map to the funnel)

| Funnel step / KPI | Event | Key params |
|---|---|---|
| Install / first open | tool's automatic first-open event | none |
| Onboarding | `onboarding_started`, `onboarding_completed` | `step_count` |
| Sign-up (if accounts) | standard sign-up event | `method` |
| Activation (first core action) | `<core_action>_completed` (rename to the real action) | `is_first: true/false` |
| Core loop repeated | same event; retention derives from it | |
| Monetization | `paywall_viewed`, standard purchase event, `subscription_started`, `restore_completed` | `placement`, `product_id`, `price_tier` |
| Ads (if any) | `ad_impression` (tool's standard if present) | `format`, `placement` |
| Health | `error_shown` (user-visible error), `permission_result` | `code`, `permission`, `granted` |
| Engagement | `notification_opened`, `share_completed` | `campaign` |

8–15 custom events is a healthy launch set. Screen views come from the
navigation layer automatically or through one hook. Don't fire custom events for them.

## User properties

Allow-list only, low cardinality, no PII: `plan` (free/pro), `app_language`,
`signup_week` cohort, `onboarding_variant`, `notifications_enabled`. Never: email,
name, phone, precise location, free text, raw IDs from other services.

User ID: the backend's opaque ID, if the user consents and the tool supports it.
Clear it on sign-out and on account deletion.

## Consent

Where consent is required, initialize the tool with collection disabled and enable
it after the user agrees. Both Firebase Analytics and most product-analytics SDKs
have a runtime switch and consent-mode settings. Check the current docs.

## Verification

Use the tool's debug or live view while exercising each event on a debug build.
Firebase:

- Android: `adb shell setprop debug.firebase.analytics.app <android.package>`
  (disable with `adb shell setprop debug.firebase.analytics.app .none.`)
- iOS: add `-FIRDebugEnabled` to the scheme's "Arguments Passed On Launch"
  (`-FIRDebugDisabled` to turn off)
- Then open DebugView in the Firebase console.

Tick each event in `docs/tracking-plan.md` with platform and date. Events seen on
only one platform are a bug.

## Funnel → dashboard

Every KPI in `validation.md` must be computable from the plan:

- Activation rate = users with `<core_action>_completed` (first) ÷ new users
- D1/D7/D30 retention = returning users who repeat the core event
- Conversion = purchase / subscription users ÷ active users (or ÷ paywall viewers)

If a KPI can't be computed, add the missing event now. Data from before the event existed is lost for good.
