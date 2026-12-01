# SDK and data inventory: <Product>

Source of truth for Apple App Privacy, the Play Data safety form and the privacy
policy. Re-check whenever a dependency is added or upgraded.
Last full review: YYYY-MM-DD (from lockfiles at commit <sha>).

## Runtime SDKs

| SDK (package) | Version | Data collected | Purpose | Linked to user? | Tracking? | Shared with 3rd party? | Waits for consent? | Has privacy manifest? | Source (URL, date) |
|---|---|---|---|---|---|---|---|---|---|
| <crash SDK> | | crash logs, diagnostics, device ID | app functionality / analytics | | no | | | | |
| <analytics SDK> | | app interactions, install ID | analytics | | | | | | |
| <ads SDK, if any> | | advertising ID, coarse location, interactions | advertising | | usually yes | yes | yes | | |

## The app's own collection

| Data | Where stored | Purpose | Linked? | Optional? | Deletable on request? |
|---|---|---|---|---|---|
| Email / user ID | | account | yes | | yes |
| User content | | app functionality | | | |
| Purchase history | | app functionality | | | |

## Resulting declarations

- Tracking (ATT needed): <yes/no, because ...>
- Apple App Privacy: <data types → purposes → linked/tracking>
- Play Data safety: collected <...>; shared <...>; encrypted in transit <yes>; deletion request <in app + URL>
- Required-reason APIs in the app manifest: <category → reason code>
