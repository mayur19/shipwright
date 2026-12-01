# Tracking plan: <Product>

Source of truth for analytics. Code must match this file; change this file in the
same PR as the code. Tool: <analytics tool>. Limits checked: <source URL>, YYYY-MM-DD.

## Rules

- Event names: `snake_case`, `object_action`, past tense. Params: `snake_case`, typed, no free text.
- No PII in events, params or user properties (no email, name, phone, precise location).
- Never rename a live event; add the new one and deprecate the old one below.
- Collection waits for consent in: <regions or "not required">.

## KPIs this plan serves (from validation.md)

| KPI | Formula from events | Target |
|---|---|---|
| Activation | users with first `<core_action>_completed` ÷ new users | |
| D1 / D7 / D30 retention | users repeating `<core_action>_completed` on day N | |
| Conversion | purchasers ÷ active users | |

## Events

| Event | Fires when | Params (type: allowed values) | Funnel step / KPI | Owner | iOS verified | Android verified |
|---|---|---|---|---|---|---|
| `onboarding_completed` | last onboarding screen confirmed | `step_count` (int) | Activation | | YYYY-MM-DD | YYYY-MM-DD |
| `<core_action>_completed` | | `is_first` (bool) | Activation, retention | | | |
| `paywall_viewed` | paywall shown | `placement` (string: onboarding, settings, limit_hit) | Conversion | | | |
| purchase (tool standard) | store purchase verified by backend | `product_id`, `value`, `currency` | Conversion | | | |
| `error_shown` | user-visible error | `code` (string) | Health | | | |

## Screen views

Sent from: <router observer / navigation listener>. Screen names: <route names>.

## User properties (allow-list)

| Property | Values | Set when |
|---|---|---|
| `plan` | free, pro | on purchase / expiry |
| `app_language` | ISO code | on launch |

## Deprecated events

| Event | Replaced by | Deprecated on | Remove after |
|---|---|---|---|
