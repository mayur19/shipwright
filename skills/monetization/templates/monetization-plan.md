# Monetization: <Product>

- Model: <iap | subscription | ads | hybrid> (from .product/validation.md)
- IAP approach: <in-house | RevenueCat> (ADR NNNN) · Ad network / mediation: <...> (ADR NNNN)
- Commission and pricing checked: <summary>, <source URL>, YYYY-MM-DD

## Products

| Product ID | Type | Entitlement | Price (base) | Trial / offer | iOS status | Android status |
|---|---|---|---|---|---|---|
| | | | | | | |

## Endpoints

| Purpose | Staging URL | Prod URL |
|---|---|---|
| Verify purchase | | |
| App Store Server Notifications V2 | | |
| Google RTDN push (Pub/Sub topic: ...) | | |

## Ads

| Placement | Format | Cap | Kill-switch flag | Test unit in non-prod? |
|---|---|---|---|---|
| | | | | yes |

- Consent: <UMP/TCF regions>, ATT: <yes/no + purpose string>
- app-ads.txt: <URL>, verified YYYY-MM-DD
- Fallback provider: <name, how to switch>

## Test results

Copy the matrix from the skill's testing reference and fill in pass/fail with dates.
