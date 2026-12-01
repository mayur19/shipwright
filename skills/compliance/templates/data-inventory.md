# Data inventory: <Product>

> Drafted with an AI agent from the code and SDK disclosures. Not legal advice.
> Last reviewed: YYYY-MM-DD by <name>. Re-check whenever an SDK or data field is added.

- Controller: <legal entity>, <address or "not published">, contact: <privacy email>
- Markets: <from profile.yaml product.markets>
- Audience: <adults only | mixed | directed to children> (ADR NNNN)

## Data collected

| # | Data type (Apple / Google category) | Example fields | Purpose(s) | Collected by (SDK / system) | Linked to user | Tracking | Shared with 3rd party | Optional? | Legal basis | Storage + region | Retention + mechanism | Source (URL, date) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | Contact info / Email address | email | account management | backend auth | yes | no | no | required | contract | <provider, region> | until deletion; deleteUser job | code: <path> |
| 2 | Identifiers / Device or other IDs | app instance id | analytics | <analytics SDK> | yes | no | <yes/no> | <...> | consent / LI | | | <SDK disclosure URL>, YYYY-MM-DD |
| 3 | Diagnostics / Crash data | stack traces, device model | app functionality | <crash SDK> | | | | | | | | |

## Processors (vendors)

| Vendor | What they process | Region | DPA accepted (date) | Deletion API? |
|---|---|---|---|---|
| | | | | |

## Permissions

| Permission (iOS key / Android permission) | Why | Inventory row |
|---|---|---|
| | | |

## Applicable rules (checked live)

| Law / policy | Applies? Why | Obligations | Source URL | Date checked |
|---|---|---|---|---|
| GDPR | | | | |
| UK GDPR | | | | |
| US state privacy laws | | | | |
| COPPA / kids rules | | | | |
| Apple Review Guidelines 5.1 | yes | | | |
| Google Play User Data policy | yes | | | |
